import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/completion_preview.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_completion.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_start_result.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/price_option_section.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/price_quote.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/work_file_ref.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/work_upload.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/seller_orders_repository.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/answer_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/negotiation_inbox.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/work_events.dart';

/// Buyurtma topilmadi (kodli 404 yoki ro'yxatda ham yo'q).
class SellerOrderNotFound implements Exception {
  const SellerOrderNotFound();

  @override
  String toString() => 'SellerOrderNotFound';
}

/// Sotuvchi buyurtmasi tafsiloti va amallari: qabul/rad (biriktirish),
/// ishni boshlash, natija bilan yakunlash, bekor qilish, bekor qilishni
/// so'rash, qo'shimcha to'lov. Har amaldan keyin buyurtma qayta o'qiladi.
/// Shu buyurtmaga oid hodisalarda ham yangilanadi.
///
/// Web: `components/marketplace/order/OrderDetailPage.tsx`,
/// `useOrderDetail.ts`, `OrderActions.tsx`, `StartWork.tsx`,
/// `CompleteOrderDialog.tsx`, `CancellationRequest.tsx`, `SupplementalDialog.tsx`.
final sellerOrderProvider = AsyncNotifierProvider.autoDispose.family<SellerOrderController, SellerOrder, String>(
  SellerOrderController.new,
);

class SellerOrderController extends AsyncNotifier<SellerOrder> {
  SellerOrderController(this.orderId);

  final String orderId;

  Timer? _later;
  StreamSubscription<Map<String, dynamic>>? _events;
  StreamSubscription<void>? _reconnects;

  SellerOrdersRepository get _repo => ref.read(sellerOrdersRepositoryProvider);

  @override
  Future<SellerOrder> build() async {
    ref.onDispose(() {
      _later?.cancel();
      _events?.cancel();
      _reconnects?.cancel();
    });
    final socket = ref.read(userSocketProvider);
    _events = socket.events.listen((ev) {
      final o = state.value;
      if (WorkEvents.concernsOrder(ev, orderId: orderId, workId: o?.workId ?? '', roomId: o?.roomId ?? '') ||
          WorkEvents.roomChanged(ev, o?.roomId ?? '')) {
        _refreshSoon();
      }
    });
    _reconnects = socket.reconnected.listen((_) => _refreshSoon());
    // Narx takliflarini eslab qolish (buyurtma hali ko'rinmasa ham javob
    // berish uchun) — buyurtma sahifasi birinchi ochilganda yoqiladi va
    // ilova bo'yi tinglaydi (shell ham yoqishi mumkin).
    ref.read(negotiationInboxProvider);
    return _load();
  }

  Future<SellerOrder> _load() async {
    final o = await ref.read(sellerOrdersRepositoryProvider).detail(orderId);
    if (o == null) throw const SellerOrderNotFound();
    return o;
  }

  void _refreshSoon() {
    _later?.cancel();
    _later = Timer(const Duration(milliseconds: 500), () => unawaited(refresh().catchError((_) {})));
  }

  /// Qayta o'qish. Buyurtma ko'rinib turgan bo'lsa, xato tashlanadi.
  /// Buyurtma endi topilmasa (masalan, rad etilgach boshqa ijrochiga
  /// berilgan) — [SellerOrderNotFound] holati o'rnatiladi va ekran "topilmadi"
  /// ko'rinishiga o'tadi (web `useOrderDetail`: `setStatus("missing")`).
  Future<void> refresh() async {
    try {
      final next = await _load();
      if (ref.mounted) state = AsyncData(next);
    } on SellerOrderNotFound catch (e, st) {
      if (ref.mounted) state = AsyncError(e, st);
    } catch (e, st) {
      if (!ref.mounted) return;
      if (state.hasValue) rethrow;
      state = AsyncError(e, st);
    }
  }

  /// Amaldan keyin yangilash (xato bo'lsa jim — hodisa keyin yangilaydi).
  Future<void> _after() async {
    if (!ref.mounted) return;
    try {
      await refresh();
    } catch (_) {}
  }

  SellerOrder get _order => state.requireValue;

  /// Biriktirishni qabul qilish (`POST /orders/{id}/accept`) — umumiy
  /// [answerProvider] orqali (bosh sahifa va Buyurtmalar bilan bitta qoida;
  /// kabinet va javob muddati Live Activity'si u yerda yangilanadi). Muvaffaqiyatda
  /// buyurtma qayta o'qiladi. Muddat tugagan, 409 va 403 — xato sifatida
  /// tashlanadi: eski buyurtma kartasi ([ApiError] ni) o'zi talqin qiladi.
  Future<void> accept() async {
    _throwRefusal(await ref.read(answerProvider.notifier).accept(orderId));
    await _after();
  }

  /// Biriktirishni rad etish.
  Future<void> decline({required String reasonCode, String note = ''}) async {
    _throwRefusal(await ref.read(answerProvider.notifier).decline(orderId, reasonCode: reasonCode, note: note));
    await _after();
  }

  void _throwRefusal(AnswerOutcome outcome) {
    if (outcome == AnswerOutcome.accepted || outcome == AnswerOutcome.declined) return;
    final e = ref.read(answerProvider.notifier).errorOf(orderId);
    if (e != null) throw e;
  }

  /// Ishni boshlash.
  Future<OrderStartResult> start() async {
    final r = await _repo.start(_order);
    await _after();
    return r;
  }

  /// Natija faylini buyurtma chatiga yuklaydi (yakunlashdan oldin).
  Future<WorkFileRef> uploadResultFile(WorkUpload file, String caption) =>
      _repo.uploadToChat(_order.roomId, file, caption);

  /// Natija bilan yakunlash (fayllar avval yuklangan bo'lishi kerak).
  /// Yakunlash ogohlantirishi (null — eski backend).
  Future<CompletionPreview?> completionPreview() => _repo.completionPreview(orderId);

  Future<OrderCompletion> complete({
    required String text,
    required List<WorkFileRef> files,
    bool acknowledged = false,
  }) async {
    final r = await _repo.complete(_order, text: text, files: files, acknowledged: acknowledged);
    await _after();
    return r;
  }

  /// Bekor qilish (server aniq ruxsat bergan bo'lsa).
  Future<void> cancel(String reason) async {
    await _repo.cancel(_order, reason);
    await _after();
  }

  /// Bekor qilishni so'rash (kamida 3 belgi).
  Future<void> requestCancellationReview(String reason) async {
    await _repo.requestCancellationReview(_order, reason);
    await _after();
  }

  /// Qo'shimcha to'lov so'rovi.
  Future<void> requestSupplemental({required List<String> optionIds, required String note}) async {
    await _repo.requestSupplemental(orderId, optionIds: optionIds, note: note);
    await _after();
  }

  /// Xizmat (yoki paket) opsiyalari.
  Future<List<PriceOptionSection>> priceOptions() => _repo.priceOptions(_order);

  /// To'langan va yangi tanlangan opsiyalar bilan narx.
  Future<PriceQuote> quote(List<String> optionIds) {
    final o = _order;
    final paid = o.selectedOptions.map((x) => x.id).where((id) => id.isNotEmpty);
    return _repo.quote(o, [...paid, ...optionIds]);
  }

  /// Natija fayli (havola backendga tegishli bo'lmasa — null).
  Future<DownloadedFile?> download(String url) => _repo.download(url);
}

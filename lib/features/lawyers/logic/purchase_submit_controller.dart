import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/lawyers_repository.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/active_purchase.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_purchase.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/purchase_input.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/price_quote_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/service_purchase_controller.dart';

/// Tanlangan provayder hozir ishlamayapti yoki qabul qilinmadi: boshqa
/// yoqilgan provayder (Click yoki ATMOS) bo'lsa — o'sha taklif qilinadi,
/// bo'lmasa faqat "Yordam". 2026-11-21 dan Telegram zaxirasi yo'q.
const paymentProviderErrors = {
  'payment_provider_not_configured',
  'payment_provider_unavailable',
  'marketplace_payment_provider_invalid',
  'payment_invoice_rejected',
  // BACKEND 2026-11-21 §1: ruxsat etilmagan (422) yoki olib tashlangan (410) provayder.
  'payment_provider_not_allowed',
  'payment_provider_removed',
};

/// Bu xatolardan keyin provayderlar ro'yxati qayta o'qiladi: provayder
/// o'chirilgan yoki ruxsat etilmagan bo'lishi mumkin.
const _staleProviderErrors = {
  'payment_provider_not_configured',
  'marketplace_payment_provider_invalid',
  'payment_provider_not_allowed',
  'payment_provider_removed',
};

/// Xatoda yordam taklif qilinadi (sozlama yoki provayder muammosi; ATMOS
/// shartnomasi: "support state", `auth_failed` — "do not create another order").
const paymentSupportErrors = {
  'payment_provider_auth_failed',
  'payment_provider_checkout_url_rejected',
  'atmos_fiscal_items_amount_mismatch',
};

/// Eskirgan ma'lumot (404): sotuvchi yoki xizmat.
enum StaleKind { none, seller, service }

/// Xarid yuborish holati.
class PurchaseSubmitState {
  const PurchaseSubmitState({
    this.busy = false,
    this.result,
    this.active,
    this.refused = false,
    this.error,
    this.failedProvider = '',
    this.stale = StaleKind.none,
  });

  final bool busy;

  /// Muvaffaqiyatli xarid (buyurtma + to'lov).
  final MarketPurchase? result;

  /// Bu xizmat bo'yicha ochiq buyurtma allaqachon bor (409).
  final ActivePurchase? active;

  /// 403: bu akkauntga xarid yopiq — yuborish tugmasi yashiriladi.
  final bool refused;
  final Object? error;

  /// Tanlangan provayder hozir ishlamayapti ('' — provayder yuborilmagan
  /// yoki xato provayderga oid emas). Ekran boshqa yoqilgan provayderni
  /// taklif qiladi, bo'lmasa — "Yordam".
  final String failedProvider;
  final StaleKind stale;

  PurchaseSubmitState copyWith({
    bool? busy,
    MarketPurchase? result,
    ActivePurchase? active,
    bool? refused,
    Object? error,
    bool clearError = false,
    String? failedProvider,
    StaleKind? stale,
  }) => PurchaseSubmitState(
    busy: busy ?? this.busy,
    result: result ?? this.result,
    active: active ?? this.active,
    refused: refused ?? this.refused,
    error: clearError ? null : (error ?? this.error),
    failedProvider: failedProvider ?? this.failedProvider,
    stale: stale ?? this.stale,
  );
}

/// `POST /marketplace/lawyers/{sellerUserId}/services/{serviceId}/purchase-request`.
///
/// Xatolar (web `PurchaseDialog.tsx` → `submit`):
/// - 409 `marketplace_order_already_active` — mavjud buyurtma ko'rsatiladi;
/// - 403 — rad etildi, yuborish yopiladi;
/// - provayder xatolari — avval shu orada buyurtma ochilmaganmi tekshiriladi
///   (takror buyurtma bo'lmasin), keyin boshqa yoqilgan provayder (Click yoki
///   ATMOS) bilan qayta yuborish taklif qilinadi, bo'lmasa "Yordam";
/// - narx opsiyasi xatolari — opsiyalar qayta yuklanadi;
/// - 404 — sotuvchi yoki xizmat eskirgan, ma'lumot yangilanadi;
/// - 422 — maydon xatolari.
final purchaseSubmitProvider = NotifierProvider.autoDispose
    .family<PurchaseSubmitController, PurchaseSubmitState, PurchaseKey>(PurchaseSubmitController.new);

class PurchaseSubmitController extends Notifier<PurchaseSubmitState> {
  PurchaseSubmitController(this.key);

  final PurchaseKey key;

  @override
  PurchaseSubmitState build() => const PurchaseSubmitState();

  Future<void> submit(PurchaseInput input) async {
    if (state.busy || state.refused || state.result != null) return;
    state = PurchaseSubmitState(busy: true, refused: state.refused);
    try {
      final repo = ref.read(lawyersRepositoryProvider);
      // Bo'sh `lawyerId` — mutaxassisni backend tanlaydi (`POST /orders`).
      final r = key.lawyerId.isEmpty
          ? await repo.purchaseMatch(key.serviceId, input)
          : await repo.purchase(key.lawyerId, key.serviceId, input);
      if (ref.mounted) state = PurchaseSubmitState(result: r);
    } on ApiError catch (e) {
      if (!ref.mounted) return;
      // Javob kelmadi (vaqt tugadi, aloqa uzildi, shlyuz 408/504) yoki provayder
      // hisobni ochishda yiqildi (502): buyurtma backendda yaratilgan bo'lishi
      // mumkin — qayta yuborishdan oldin mijoz buyurtmalari tekshiriladi, takror
      // buyurtma ochilmaydi (Click 2026-11-17 §7, ATMOS 2026-11-17).
      if (e.isNetwork || e.status == 408 || e.status == 502 || e.status == 504) {
        final created = await _createdMeanwhile();
        if (!ref.mounted) return;
        if (created != null) {
          state = PurchaseSubmitState(active: created);
          return;
        }
      }
      final code = e.errorCode;
      final active = ActivePurchase.fromError(e);
      if (active != null) {
        state = PurchaseSubmitState(active: active);
      } else if (e.isForbidden) {
        state = PurchaseSubmitState(refused: true, error: e);
      } else if (paymentProviderErrors.contains(code)) {
        // Telegram bilan qayta yuborilmaydi (2026-11-21). Ekran boshqa yoqilgan
        // provayderni taklif qiladi, bo'lmasa — xato matni va "Yordam".
        // Provayder yuborilmagan bo'lsa (backend tanlagan) — taklif qiladigan
        // narsa yo'q: xato matni va "Yordam" ([PurchaseSubmitState.error]).
        state = input.paymentProvider.isEmpty
            ? PurchaseSubmitState(error: e)
            : PurchaseSubmitState(failedProvider: input.paymentProvider);
        // Provayder o'chirilgan yoki ruxsat etilmagan bo'lishi mumkin (503, 422,
        // 410): ro'yxat qayta o'qiladi — o'chganlari tanlovdan yo'qoladi.
        if (_staleProviderErrors.contains(code)) ref.invalidate(paymentProvidersProvider);
      } else if (code.isNotEmpty) {
        state = PurchaseSubmitState(error: e);
        if (priceOptionErrors.contains(code)) ref.invalidate(priceOptionsProvider(key.serviceId));
      } else if (e.isNotFound) {
        final noService = RegExp("ko'rsatmaydi", caseSensitive: false).hasMatch(e.message ?? '');
        state = PurchaseSubmitState(stale: noService || key.lawyerId.isEmpty ? StaleKind.service : StaleKind.seller);
        ref.invalidate(purchaseSetupProvider(key));
      } else {
        state = PurchaseSubmitState(error: e);
      }
    }
  }

  /// Shu xizmat bo'yicha ochiq buyurtma (so'rov javobsiz qolganda). Topilmasa
  /// yoki ro'yxatni o'qib bo'lmasa null.
  Future<ActivePurchase?> _createdMeanwhile() async {
    try {
      final open = await ref.read(lawyersRepositoryProvider).openOrdersByService();
      final o = open[key.serviceId];
      return o == null ? null : ActivePurchase(orderId: o.id, workId: o.workId, status: o.status);
    } catch (_) {
      return null;
    }
  }

  /// "Hozir tekshirish": buyurtma mijoz ro'yxatidan qayta o'qiladi (holat,
  /// to'lov, mutaxassis qabuli — web `useMarketOrderTracker`), to'lov hali
  /// tasdiqlanmagan bo'lsa `GET /payments/{id}` ham. Xato [PurchaseSubmitState.error] da.
  Future<void> recheck() async {
    final r = state.result;
    if (r == null || state.busy) return;
    final hasOrder = r.orderId.isNotEmpty || r.workId.isNotEmpty;
    final hasPayment = r.payment != null && r.payment!.id.isNotEmpty;
    if (!hasOrder && !hasPayment) return;
    state = state.copyWith(busy: true, clearError: true);
    final repo = ref.read(lawyersRepositoryProvider);
    var next = r;
    try {
      if (hasOrder) {
        final t = await repo.trackOrder(orderId: r.orderId, workId: r.workId);
        if (t != null) next = next.withTrack(phase: t.phase, paid: t.paid, deadlineAt: t.deadlineAt);
      }
      final p = next.payment;
      if (p != null && p.id.isNotEmpty && !next.paidSure) next = next.withPayment(await repo.payment(p.id));
      if (ref.mounted) state = PurchaseSubmitState(result: next);
    } on ApiError catch (e) {
      // Buyurtma o'qilgan bo'lsa, uning holati saqlanadi.
      if (ref.mounted) state = PurchaseSubmitState(result: next, error: e);
    }
  }

  /// Xato yoki boshqa provayder taklifini yopish (forma qayta tahrirlanganda).
  void dismissError() {
    if (state.error == null && state.failedProvider.isEmpty && state.stale == StaleKind.none) return;
    state = PurchaseSubmitState(refused: state.refused, error: state.refused ? state.error : null);
  }
}

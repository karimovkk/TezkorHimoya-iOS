import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/order_negotiation.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/seller_orders_repository.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_order_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/work_events.dart';

/// Kelgan narx takliflari (`marketplace.negotiation_created|updated`),
/// buyurtma id'si bo'yicha eslab qolinadi: to'lovdan oldin buyurtma
/// advokatga ko'rinmaydi (`GET` topmaydi), lekin taklifga javob berish
/// mumkin — buyurtma sahifasi "topilmadi" o'rniga taklif panelini
/// ko'rsatadi. Faqat xotirada (ilova yopilsa — yo'q); hisob almashsa
/// tozalanadi.
///
/// Web: `components/marketplace/order/negotiationStore.ts`
/// (`noteNegotiationEvent`, `MarketWatcher`).
final negotiationInboxProvider = NotifierProvider<NegotiationInbox, Map<String, OrderNegotiation>>(
  NegotiationInbox.new,
);

class NegotiationInbox extends Notifier<Map<String, OrderNegotiation>> {
  StreamSubscription<Map<String, dynamic>>? _events;

  @override
  Map<String, OrderNegotiation> build() {
    // Boshqa hisobga o'tilsa — avvalgi hisobning takliflari ko'rinmaydi;
    // advokat/yurist bo'lmasa — tinglanmaydi.
    final (_, seller) = ref.watch(sessionProvider.select((s) => (s.user?.id ?? '', s.isSeller)));
    ref.onDispose(() => _events?.cancel());
    if (!seller) return const {};
    _events = ref.read(userSocketProvider).events.listen((ev) {
      final n = WorkEvents.negotiationOf(ev);
      if (n != null) note(n);
    });
    return const {};
  }

  /// Taklifni eslab qoladi (o'sha buyurtmaning eng so'nggisi).
  void note(OrderNegotiation n) {
    final id = n.orderId.trim();
    if (id.isEmpty) return;
    final current = state[id];
    final next = OrderNegotiation.latest(current, n);
    if (next == null || identical(next, current)) return;
    state = {...state, id: next};
  }
}

/// Yuklanmagan buyurtmaning eslab qolingan taklifi va unga javob:
/// ochilganda `GET /marketplace/negotiations/{id}` bilan yangilanadi (xato —
/// eslab qolingani qoladi), javob — `PATCH /marketplace/negotiations/{id}`.
/// Javobdan keyin buyurtma qayta tekshiriladi (endi ko'rinishi mumkin).
///
/// Web: `OrderDetailPage.tsx` (`placeholder` + `NegotiationPanel`).
final notedNegotiationProvider = AsyncNotifierProvider.autoDispose
    .family<NotedNegotiationController, OrderNegotiation?, String>(NotedNegotiationController.new);

class NotedNegotiationController extends AsyncNotifier<OrderNegotiation?> {
  NotedNegotiationController(this.orderId);

  final String orderId;

  SellerOrdersRepository get _repo => ref.read(sellerOrdersRepositoryProvider);

  @override
  Future<OrderNegotiation?> build() async {
    ref.listen(negotiationInboxProvider.select((m) => m[orderId]), (prev, next) {
      if (next != null) state = AsyncData(OrderNegotiation.latest(state.value, next));
    });
    final noted = ref.read(negotiationInboxProvider)[orderId];
    if (noted != null && noted.id.isNotEmpty) unawaited(_fresh(noted));
    return noted;
  }

  Future<void> _fresh(OrderNegotiation noted) async {
    try {
      final n = await _repo.negotiation(noted.id);
      // `build` natijasi avval qo'llansin — aks holda yangisining ustidan yozadi.
      await future;
      if (!ref.mounted || (n.id.isEmpty && n.amount <= 0)) return;
      ref.read(negotiationInboxProvider.notifier).note(noted.mergedWith(n));
    } catch (_) {
      // Yangilab bo'lmadi — eslab qolingan taklif ko'rinaveradi.
    }
  }

  /// Qayta o'qish (pastga tortib yangilash).
  Future<void> refresh() async {
    final n = state.value;
    if (n != null && n.id.isNotEmpty) await _fresh(n);
  }

  /// Javob: `accept`, `reject` yoki `counter` (narx bilan).
  Future<void> respond(String action, {num? amount, String note = ''}) async {
    final n = state.value;
    if (n == null || n.id.isEmpty) return;
    final next = await _repo.respondNegotiation(n.id, action, amount: amount, note: note);
    if (!ref.mounted) return;
    final merged = next.id.isEmpty && next.amount <= 0 ? n : n.mergedWith(next);
    state = AsyncData(merged);
    ref.read(negotiationInboxProvider.notifier).note(merged);
    try {
      await ref.read(sellerOrderProvider(orderId).notifier).refresh();
    } catch (_) {}
  }
}

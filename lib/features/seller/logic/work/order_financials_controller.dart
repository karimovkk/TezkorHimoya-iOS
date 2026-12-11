import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/order_financials.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/seller_orders_repository.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_order_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/work_events.dart';

/// Buyurtmaning puli (advokat): `GET /marketplace/me/orders/{id}/financials`
/// — to'lov qatorlari, reja (30/30/40) va hisob-kitob holati. "To'lov"
/// kapsulasi va nazorat ro'yxatining to'lov bosqichlari bitta javobni
/// o'qiydi.
///
/// Qayta o'qiladi (polling yo'q): buyurtma qayta o'qilganda — u esa shu
/// buyurtmaning pul hodisalarida (`marketplace.payout_*`, `checklist_updated`,
/// `order_completed`, `complaint_*`), socket qayta ulanganda va pastga tortib
/// yangilashda qayta o'qiladi (bitta signal — bitta so'rov); buyurtmaga
/// bog'lovchisiz pul hodisasida — to'g'ridan-to'g'ri. Qayta o'qish xato bersa —
/// ko'rsatilgani qoladi; birinchi o'qish xatosi — faqat kapsula ichida.
///
/// Web: `useOrderPayouts.ts`, `OrderPricing.tsx` (`useFinancials`).
final orderFinancialsProvider = AsyncNotifierProvider.autoDispose
    .family<OrderFinancialsController, OrderFinancials, String>(OrderFinancialsController.new);

class OrderFinancialsController extends AsyncNotifier<OrderFinancials> {
  OrderFinancialsController(this.orderId);

  final String orderId;

  /// Ketma-ket kelgan signallar bitta so'rovga yig'iladi.
  static const settle = Duration(milliseconds: 400);

  Timer? _later;
  StreamSubscription<Map<String, dynamic>>? _events;

  SellerOrdersRepository get _repo => ref.read(sellerOrdersRepositoryProvider);

  @override
  Future<OrderFinancials> build() async {
    ref.onDispose(() {
      _later?.cancel();
      _events?.cancel();
    });
    // Shu buyurtmaning hodisasi va qayta ulanish — buyurtma qayta o'qilishi
    // orqali (pastdagi tinglovchi); bog'lovchisiz pul hodisasi — shu yerda.
    _events = ref.read(userSocketProvider).events.listen((ev) {
      if (WorkEvents.isMoneyChange(ev) && !WorkEvents.hasOrderBinding(ev)) reloadSoon();
    });
    ref.listen(sellerOrderProvider(orderId), (prev, next) {
      final a = prev?.value;
      final b = next.value;
      if (a != null && b != null && !identical(a, b)) reloadSoon();
    });
    return _repo.financials(orderId);
  }

  /// Bir oz kutib qayta o'qish (bir nechta signal — bitta so'rov).
  void reloadSoon() {
    _later?.cancel();
    _later = Timer(settle, () => unawaited(reload()));
  }

  /// Qayta o'qish. Xato bo'lsa ko'rsatilgani qoladi; hali hech narsa
  /// ko'rsatilmagan bo'lsa — xato holati (kapsulada "Qayta urinish").
  Future<void> reload() async {
    _later?.cancel();
    try {
      final next = await _repo.financials(orderId);
      if (ref.mounted) state = AsyncData(next);
    } catch (e, st) {
      if (!ref.mounted || state.hasValue) return;
      state = AsyncError(e, st);
    }
  }
}

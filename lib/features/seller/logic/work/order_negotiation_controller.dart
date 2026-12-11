import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/order_negotiation.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/seller_orders_repository.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/order_phase.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_order_controller.dart';

/// Kutish bosqichidagi narx kelishuvi: buyurtmadagi kelishuv, kerak bo'lsa
/// `GET …/negotiations` dan eng so'nggisi. Sotuvchi javobi: qabul, rad
/// yoki o'z narxi.
///
/// Web: `useOrderDetail.ts` (`loadNegotiation`), `NegotiationPanel.tsx`.
final orderNegotiationProvider = AsyncNotifierProvider.autoDispose
    .family<OrderNegotiationController, OrderNegotiation?, String>(OrderNegotiationController.new);

class OrderNegotiationController extends AsyncNotifier<OrderNegotiation?> {
  OrderNegotiationController(this.orderId);

  final String orderId;

  SellerOrdersRepository get _repo => ref.read(sellerOrdersRepositoryProvider);

  @override
  Future<OrderNegotiation?> build() async {
    final order = await ref.watch(sellerOrderProvider(orderId).future);
    final view = SellerOrderView(order);
    if (!view.wantsNegotiation) return order.negotiation;
    try {
      return await _repo.latestNegotiation(order) ?? order.negotiation;
    } on ApiError catch (e) {
      if (e.status == 404 || e.status == 405) return order.negotiation;
      rethrow;
    }
  }

  /// Javob yuboradi (`accept`, `reject`, `counter`) va buyurtmani yangilaydi.
  Future<void> respond(String action, {num? amount, String note = ''}) async {
    final n = state.value;
    if (n == null || n.id.isEmpty) return;
    final next = await _repo.respondNegotiation(n.id, action, amount: amount, note: note);
    if (!ref.mounted) return;
    state = AsyncData(next.id.isEmpty ? n : next);
    try {
      await ref.read(sellerOrderProvider(orderId).notifier).refresh();
    } catch (_) {}
  }
}

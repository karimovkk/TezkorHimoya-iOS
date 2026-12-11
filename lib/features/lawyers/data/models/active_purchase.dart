import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Bu xizmat bo'yicha ochiq buyurtma allaqachon bor: 409
/// `marketplace_order_already_active` (yoki paket varianti),
/// `detail: {order_id, work_id, status}`.
///
/// Web: `marketplace.ts` → `activePurchaseOf`.
class ActivePurchase {
  const ActivePurchase({required this.orderId, required this.workId, required this.status});

  final String orderId;
  final String workId;
  final String status;

  static const codes = {'marketplace_order_already_active', 'marketplace_package_order_already_active'};

  /// Xato 409 va mos kod bo'lmasa null.
  static ActivePurchase? fromError(Object? error) {
    if (error is! ApiError || error.status != 409) return null;
    final detail = dict(error.data['detail']);
    final code = error.errorCode.isNotEmpty ? error.errorCode : str(detail['code'] ?? error.data['code']);
    if (!codes.contains(code)) return null;
    return ActivePurchase.fromJson(detail);
  }

  factory ActivePurchase.fromJson(Map<String, dynamic> j) => ActivePurchase(
        orderId: str(j['order_id']),
        workId: str(j['work_id']),
        status: str(j['status']),
      );
}

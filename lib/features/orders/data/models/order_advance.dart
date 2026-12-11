import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/orders/data/order_text.dart';

/// Avans to'lovi (`payment.target_type == marketplace_advance` yoki
/// `stage == advance`). Mutaxassis qabul qilmaguncha
/// `awaiting_seller_acceptance` holatida turadi.
///
/// Web: `assignmentOf` → `advance` (`law/lib/services/marketplace.ts`).
class OrderAdvance {
  const OrderAdvance({required this.status, required this.amount, required this.currency});

  final String status;
  final num amount;
  final String currency;

  /// Avans bo'lmasa yoki holati bo'lmasa — null.
  static OrderAdvance? tryParse(Map<String, dynamic> d) {
    final pay = dict(d['payment']);
    final stage = str(dict(pay['provider_payload'])['stage'] ?? pay['stage']);
    final isAdvance = str(pay['target_type']) == 'marketplace_advance' || stage == 'advance';
    final status = str(pay['status']);
    if (!isAdvance || status.isEmpty) return null;
    return OrderAdvance(
      status: status,
      amount: uzs(pay, const ['amount']),
      currency: strOrNull(pay['currency']) ?? 'UZS',
    );
  }
}

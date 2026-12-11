import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Pulni qaytarish so'rovi (`resolution.refund`).
///
/// Web: `refundOf` (`law/lib/services/resolution.ts`).
class OrderRefund {
  const OrderRefund({
    required this.requestId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.providerEnabled,
    required this.createdAt,
    required this.updatedAt,
  });

  final String requestId;

  /// null — server summani aytmagan.
  final num? amount;
  final String currency;
  final String status;

  /// To'lov tizimi orqali avtomatik qaytarish yoqilganmi (yo'q — operator
  /// qo'lda qaytaradi).
  final bool providerEnabled;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Holat ham, so'rov id'si ham bo'lmasa — null.
  static OrderRefund? tryParse(Object? v, {Object? providerEnabled}) {
    final d = dict(v);
    final status = str(d['status'] ?? d['refund_status']);
    if (status.isEmpty && str(d['request_id'] ?? d['id']).isEmpty) return null;
    final amount = d['amount'];
    return OrderRefund(
      requestId: str(d['request_id'] ?? d['id'] ?? d['refund_request_id']),
      amount: amount == '' ? null : numOrNull(amount),
      currency: strOrNull(d['currency']) ?? 'UZS',
      status: status,
      providerEnabled: (d['provider_enabled'] ?? providerEnabled) == true,
      createdAt: dateOf(d['created_at']),
      updatedAt: dateOf(d['updated_at']),
    );
  }
}

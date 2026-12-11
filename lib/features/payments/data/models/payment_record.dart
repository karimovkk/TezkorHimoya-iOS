import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/uzs.dart';

/// To'lovlar tarixidagi qator: `GET /payments`.
///
/// `work_id` (PAY-XXXXX) — foydalanuvchiga ko'rsatiladigan raqam; `kind` =
/// `target_type` (`subscription_plan`, eski qatorlarda `subscription`).
/// Web manbasi: `law/lib/services/backend.ts` (`normPaymentHistory`).
class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.workId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.method,
    required this.kind,
    required this.description,
    this.orderId,
    this.createdAt,
    this.receiptUrl,
    this.cancelReason = '',
  });

  /// Ko'rinish uchun holat: 48 soat to'lanmay bekor qilingan to'lov (`cancelled` + `cancel_reason:
  /// "pending_expired"`, backend 2026-12-02) — "Muddati o'tdi".
  static const lapsedStatus = 'pending_expired';

  final String id;
  final String workId;
  final int amount;
  final String currency;
  final String status;
  final String method;
  final String kind;
  final String description;
  final String? orderId;
  final DateTime? createdAt;
  final String? receiptUrl;

  /// `cancel_reason` (backend 2026-12-02).
  final String cancelReason;

  /// Holat yorlig'i uchun ([lapsedStatus] — 48 soat to'lanmay bekor qilingan).
  String get displayStatus {
    final s = status.trim().toLowerCase();
    return (s == 'cancelled' || s == 'canceled') && cancelReason == lapsedStatus ? lapsedStatus : status;
  }

  /// Tarif to'lovi (yoki turi ko'rsatilmagan eski qator).
  bool get isSubscription => kind.isEmpty || kind == 'subscription' || kind == 'subscription_plan';

  factory PaymentRecord.fromJson(Object? v) {
    final d = dict(v);
    return PaymentRecord(
      id: str(d['id']),
      workId: str(d['work_id']),
      amount: uzsOf(d, const ['amount']),
      currency: strOrNull(d['currency']) ?? 'UZS',
      status: str(d['status']),
      method: str(d['method']),
      kind: str(d['kind']),
      description: str(d['description']),
      orderId: strOrNull(d['order_id']),
      createdAt: dateOf(d['created_at']),
      receiptUrl: strOrNull(d['receipt_url']),
      // Backend sababni `provider_payload.cancel_reason` da beradi (2026-12-02 javobi); tepadagisi — zaxira.
      cancelReason: str(dict(d['provider_payload'])['cancel_reason'] ?? d['cancel_reason']).trim().toLowerCase(),
    );
  }

  /// Javob ro'yxat yoki `items` / `data` ichida keladi.
  static List<PaymentRecord> listFromBody(Object? body) =>
      listFrom(body, const ['items', 'data']).map(PaymentRecord.fromJson).toList();
}

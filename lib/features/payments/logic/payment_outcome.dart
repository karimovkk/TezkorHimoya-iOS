import 'package:tezkor_himoya_app/core/payments/payment_info.dart';

/// Kuzatilayotgan to'lov natijasi. Foydalanuvchi qaytib keldi degani to'landi
/// degani emas — faqat `GET /payments/{id}` holati hisobga olinadi.
enum PaymentOutcome {
  /// Hali kutilmoqda (provayder yoki operator tasdig'i).
  waiting,
  paid,
  failed,

  /// 404 / `payment_not_found` — kuzatish to'xtatiladi.
  gone;

  static PaymentOutcome of(PaymentInfo info) {
    if (info.isPaid) return PaymentOutcome.paid;
    if (info.isFailed) return PaymentOutcome.failed;
    return PaymentOutcome.waiting;
  }
}

import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/payments/payment_info.dart';

/// Tarif xaridi javobi: `POST /subscription-plans/{id}/purchase` (MOBILE
/// 2026-11-21 §1.3 — ilova faqat shu yo'lni chaqiradi).
///
/// Asosiy maydonlar: `status`, `subscription_id`, `payment` (Click yoki ATMOS
/// to'lovi, yashirin `payment_url` bilan). Eski `telegram-purchase-request`
/// yo'li ham endi xuddi shu javobni beradi (FRONTEND §1.3): `id`, `work_id`,
/// `payment_id`, `provider`, `payment_url`, `amount`, `base_amount`,
/// `discount_amount`, `plan_slug` — ular ham o'qiladi. Telegram'ga yetkazish
/// haqidagi maydonlar endi yo'q va o'qilmaydi.
class PlanPurchase {
  const PlanPurchase({
    required this.id,
    required this.workId,
    required this.status,
    required this.subscriptionId,
    required this.planId,
    required this.planSlug,
    required this.provider,
    required this.amount,
    required this.baseAmount,
    required this.discountAmount,
    required this.currency,
    this.payment,
  });

  final String id;

  /// SUB-XXXXX — foydalanuvchiga ko'rinadigan raqam.
  final String workId;

  /// `awaiting_payment` — to'lov kutilmoqda; `approved` — tarif darhol faol
  /// (bepul yoki to'liq chegirma).
  final String status;
  final String subscriptionId;
  final String planId;
  final String planSlug;

  /// `click` yoki `atmos` ('' — javobda yo'q).
  final String provider;
  final int amount;
  final int baseAmount;
  final int discountAmount;
  final String currency;

  /// Javobdagi to'lov (`payment` yoki tepadagi `payment_id`). null — to'lov yo'q.
  final PaymentInfo? payment;

  /// Tarif darhol faollashdi: `approved`, yoki to'lovsiz `active` (MOBILE
  /// §1.3: "approved for a free plan"). Bu holatda karta ochilmaydi.
  bool get isActive {
    final s = status.trim().toLowerCase();
    return s == 'approved' || (payment == null && s == 'active');
  }

  factory PlanPurchase.fromJson(Object? v, {String planId = ''}) {
    final d = dict(v);
    final hasPayment = dict(d['payment']).isNotEmpty || str(d['payment_id']).trim().isNotEmpty;
    final payment = hasPayment ? PaymentInfo.fromJson(d) : null;
    return PlanPurchase(
      id: str(d['id']),
      workId: str(d['work_id']),
      status: str(d['status']).trim().toLowerCase(),
      subscriptionId: str(pick(d, const ['subscription_id']) ?? dict(d['subscription'])['id']),
      planId: strOrNull(d['plan_id']) ?? planId,
      planSlug: str(d['plan_slug']),
      provider: str(pick(d, const ['provider', 'payment_provider']) ?? payment?.provider).trim().toLowerCase(),
      amount: intOf(d['amount'] ?? payment?.amount),
      baseAmount: intOf(d['base_amount']),
      discountAmount: intOf(d['discount_amount']),
      currency: strOrNull(d['currency']) ?? payment?.currency ?? 'UZS',
      payment: payment,
    );
  }
}

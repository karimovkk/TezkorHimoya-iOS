import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/plan_quote_campaign.dart';

/// Backend narxi bitta davr uchun (aksiya bilan):
/// `GET /subscription-plans/{id}/quote?billing_period=`.
///
/// Ilova chegirmani o'zi hisoblamaydi — faqat shu summalarni ko'rsatadi.
/// Web manbasi: `law/lib/services/backend.ts` (`planQuoteOf`).
class PlanQuote {
  const PlanQuote({
    required this.months,
    required this.baseAmount,
    required this.discountAmount,
    required this.amount,
    required this.currency,
    this.campaign,
  });

  final int months;

  /// Aksiyasiz narx.
  final int baseAmount;
  final int discountAmount;

  /// Hozir to'lanadigan summa.
  final int amount;
  final String currency;
  final PlanQuoteCampaign? campaign;

  bool get hasDiscount => discountAmount > 0;

  factory PlanQuote.fromJson(Object? v) {
    final d = dict(v);
    return PlanQuote(
      months: intOf(d['months']),
      baseAmount: numOf(d['base_amount']).round(),
      discountAmount: numOf(d['discount_amount']).round(),
      amount: numOf(d['amount']).round(),
      currency: strOrNull(d['currency']) ?? 'UZS',
      campaign: PlanQuoteCampaign.fromJson(d['campaign']),
    );
  }
}

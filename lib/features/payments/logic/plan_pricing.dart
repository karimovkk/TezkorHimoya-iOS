import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/plan_quote.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';

/// Tarif kartasidagi narx. Chegirma ilovada hisoblanmaydi: summalar
/// backendniki, tejash foizi ikki backend summasidan o'qiladi
/// (`law/components/portal/PlansPanel.tsx` `aiPricing`, `personalPricing`).
class PlanPricing {
  const PlanPricing({required this.months, required this.total, required this.perMonth, required this.savePct});

  final int months;

  /// Hozir to'lanadigan summa.
  final int total;
  final int perMonth;
  final int savePct;

  /// AI tariflari: backend narxi (`quote`, aksiya bilan), u yuklanguncha —
  /// tarifning shu davr uchun o'z narxi.
  factory PlanPricing.of(SubscriptionPlan plan, BillingPeriod period, PlanQuote? quote) {
    final months = quote != null && quote.months > 0 ? quote.months : period.months;
    final listed = plan.priceFor(period);
    final total = quote?.amount ?? listed;
    final baseline = plan.monthlyPrice * months;
    final before = quote?.baseAmount ?? listed;
    final perMonth = months > 0 ? (total / months).round() : total;
    final savePct = months > 1 && baseline > 0 && before > 0 && before < baseline
        ? ((baseline - before) / baseline * 100).round()
        : 0;
    return PlanPricing(months: months, total: total, perMonth: perMonth, savePct: savePct);
  }

  /// Boshqa tariflar: tarifning o'z davr narxi, u 0 bo'lsa oylik × oylar
  /// (`personalPricing`); `quote` so'ralmaydi.
  factory PlanPricing.listed(SubscriptionPlan plan, BillingPeriod period) {
    final months = period.months;
    final own = plan.priceFor(period);
    final total = own > 0 ? own : plan.monthlyPrice * months;
    final baseline = plan.monthlyPrice * months;
    final perMonth = months > 0 ? (total / months).round() : total;
    final savePct = baseline > 0 && total > 0 ? ((baseline - total) / baseline * 100).round() : 0;
    return PlanPricing(months: months, total: total, perMonth: perMonth, savePct: savePct);
  }
}

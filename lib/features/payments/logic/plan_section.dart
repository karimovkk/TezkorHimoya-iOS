import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_catalog.dart';

/// Tariflar sahifasidagi bo'lim (`law/components/portal/PlansPanel.tsx`).
///
/// - [ai] — Tezkor Himoya AI (Free / Lite / Pro): muddat 1 / 6 / 12 oy,
///   narx backend `quote` sidan.
/// - [other] — qolgan tariflar: advokat/yurist uchun "Boshqa tariflar",
///   mijoz uchun "Shaxsiy advokatim" ("Shaxsiy advokat" Standard / Premium —
///   mijoz "Boshqa tariflar"ni ko'rmaydi, shuning uchun muddat tanlovi
///   to'qnashmaydi). Muddat 6 / 12 oy (12 oyda — yilni oldindan to'lash), narx
///   tarifning o'z davr narxi (web `personalPricing`), kartada `quote` so'ralmaydi.
enum PlanSection {
  ai,
  other;

  /// Tarif qaysi bo'limda ko'rsatiladi.
  static PlanSection of(SubscriptionPlan plan) => isAiPlanSlug(plan.slug) ? ai : other;

  /// Muddat tugmalari (oylar).
  List<int> get terms => this == ai ? const [1, 6, 12] : const [6, 12];

  /// Sahifa ochilgandagi muddat.
  BillingPeriod get initialPeriod => this == ai ? BillingPeriod.monthly : BillingPeriod.sixMonth;

  /// Kartadagi narx backend `quote` sidanmi (AI tariflari) yoki tarifning
  /// o'z narxidanmi.
  bool get quoted => this == ai;

  /// To'lov sahifasida tanlanadigan davrlar: tarif sotadiganlari, "boshqa"
  /// tariflarda esa faqat 6 va 12 oylik (web'dagi muddat tugmalari kabi).
  List<BillingPeriod> periodsOf(SubscriptionPlan plan) {
    final sellable = plan.sellablePeriods;
    if (this == ai) return sellable;
    final long = sellable.where((p) => terms.contains(p.months)).toList();
    return long.isNotEmpty ? long : sellable;
  }
}

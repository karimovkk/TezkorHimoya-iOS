import 'package:tezkor_himoya_app/core/session/app_user.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_catalog.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_section.dart';

/// Tariflar sahifasidagi oila (tepadagi tanlagich, 2026-11-20 "Vitrina"):
///
/// - [personal] — mijozning "Shaxsiy advokat" tariflari (Standard / Premium);
/// - [ai] — TH AI tariflari (Free / Lite / Pro), hamma rol uchun;
/// - [other] — "Boshqa tariflar" (2026-11-23 dan hech kimga ko'rsatilmaydi — egasi: "kerak emas").
///
/// Muddat tanlovi oila bo'limida ([section]) saqlanadi — to'lov sahifasi
/// shundan boshlaydi.
enum PlanFamily {
  personal,
  ai,
  other;

  /// Muddat va narx qoidalari (AI — 1 / 6 / 12 oy, `quote`; qolganlari —
  /// 6 / 12 oy, tarifning o'z narxi).
  PlanSection get section => this == ai ? PlanSection.ai : PlanSection.other;

  /// Shu rol ko'radigan oilalar, tanlagichdagi tartibda. Mijozda "Shaxsiy
  /// advokat" — tariflari bo'lsa yoki sahifa aynan shu oila uchun ochilgan
  /// bo'lsa ([personalFocus]; sotuvda yo'q bo'lsa — "mavjud emas" izohi).
  static List<PlanFamily> available(PlanCatalog catalog, AppRole role, {bool personalFocus = false}) => [
    if (role == AppRole.client && (catalog.personalPlans.isNotEmpty || personalFocus)) personal,
    if (catalog.aiPlans.isNotEmpty) ai,
    // "Boshqa tariflar" advokat/yuristga ko'rsatilmaydi (2026-11-23, egasi: "kerak emas").
  ];

  /// Sahifa ochilgandagi oila: `?focus=personal` — "Shaxsiy advokat",
  /// `?focus=ai` (AI sahifasidagi kirishlar) — TH AI; oddiy yo'l (profil, yon
  /// menyu, kabinet) — joriy obuna oilasi ([current]); obuna bo'lmasa — TH AI,
  /// u ham bo'lmasa — birinchisi. [available] bo'sh bo'lmasligi kerak.
  static PlanFamily initial(
    List<PlanFamily> available, {
    required bool personalFocus,
    bool aiFocus = false,
    PlanFamily? current,
  }) {
    if (personalFocus && available.contains(personal)) return personal;
    if (aiFocus && available.contains(ai)) return ai;
    if (current != null && available.contains(current)) return current;
    if (available.contains(ai)) return ai;
    return available.first;
  }

  /// Tarif qaysi oilada ko'rsatiladi (rolga qarab).
  static PlanFamily ofPlan(SubscriptionPlan plan, AppRole role) {
    if (isAiPlanSlug(plan.slug)) return ai;
    return role == AppRole.client ? personal : other;
  }

  /// Oiladagi tariflar.
  List<SubscriptionPlan> plansOf(PlanCatalog catalog) => switch (this) {
    personal => catalog.personalPlans,
    ai => catalog.aiPlans,
    other => catalog.otherPlans,
  };

  /// Oilada ajratilgan ("Tavsiya etiladi") tarifmi.
  bool isFeatured(PlanCatalog catalog, SubscriptionPlan plan) => switch (this) {
    personal => catalog.isFeaturedPersonal(plan),
    ai => catalog.isFeaturedAi(plan),
    other => catalog.isFeaturedOther(plan),
  };

  /// Kartalar tartibi: tavsiya etilgani birinchi, qolganlari qimmatidan
  /// arzoniga (teng narxda — katalog tartibi).
  List<SubscriptionPlan> ordered(PlanCatalog catalog) {
    final plans = plansOf(catalog);
    final rest =
        [
          for (final (i, p) in plans.indexed)
            if (!isFeatured(catalog, p)) (i, p),
        ]..sort((a, b) {
          final byPrice = b.$2.monthlyPrice.compareTo(a.$2.monthlyPrice);
          return byPrice != 0 ? byPrice : a.$1.compareTo(b.$1);
        });
    return [...plans.where((p) => isFeatured(catalog, p)), for (final (_, p) in rest) p];
  }
}

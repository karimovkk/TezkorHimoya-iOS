import 'package:tezkor_himoya_app/core/session/app_user.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_subscription.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';

// Tezkor Himoya AI tariflari: Free / Lite / Pro. Web `^lexgo-ai-(free|lite|pro)$`
// ni kutadi, production esa endi `tezkor-himoya-ai-*` qaytaradi
// (docs/backend_samples/subscription-plans.json) — ikkalasi ham qabul qilinadi.
final _aiSlug = RegExp(r'^(lexgo|tezkor-himoya)-ai-(free|lite|pro)$');
final _aiProSlug = RegExp(r'^(lexgo|tezkor-himoya)-ai-pro$');

bool isAiPlanSlug(String slug) => _aiSlug.hasMatch(slug.trim().toLowerCase());

bool isAiProSlug(String slug) => _aiProSlug.hasMatch(slug.trim().toLowerCase());

/// "Shaxsiy advokat" oilasi: `shaxsiy-advokat-standard`, `shaxsiy-advokat-premium`
/// (mijozning "Shaxsiy advokatim" bo'limi; shoshilinch yordam — SOS — faqat shu
/// tarif bilan ishlaydi).
///
/// Sovg'a mahsuloti (`shaxsiy-advokat-gift`) 2026-11-21 dan `billing_type:
/// gift` bilan keladi (MOBILE §2: "Filter on that field instead of the slug")
/// — u [SubscriptionPlan.isGiftOnly] bilan [PlanCatalog.of] da chiqariladi,
/// slug bo'yicha emas.
bool isPersonalPlanSlug(String slug) => slug.trim().toLowerCase().startsWith('shaxsiy-advokat');

/// Tarif rol kaliti: `client` / `yurist` / `advokat` (`advokat_tashkiloti` ham advokat).
String planRoleKey(AppRole role) => switch (role) {
  AppRole.client => 'client',
  AppRole.lawyer => 'yurist',
  AppRole.advocate => 'advokat',
  AppRole.staff => 'staff',
};

/// Tarif kimlarga sotiladi (`law/lib/services/backend.ts` `planAudience`).
List<String> planAudience(SubscriptionPlan plan) {
  final a = plan.audience.trim().toLowerCase();
  if (a == 'personal' || a == 'client') return const ['client'];
  if (a == 'seller') return const ['yurist', 'advokat'];
  if (a == 'business' || a == 'b2b') return const ['business'];
  if (a == 'yurist' || a == 'lawyer') return const ['yurist'];
  if (a == 'advokat' || a == 'advocate') return const ['advokat'];
  final s = plan.slug.toLowerCase();
  if (s.contains('b2b') || s.contains('business')) return const ['business'];
  if (s.contains('shaxsiy')) return const ['client'];
  return const ['yurist', 'advokat'];
}

/// Tarif shu rol uchunmi: `target_roles` bo'lsa u, bo'lmasa `audience`.
bool planForRole(SubscriptionPlan plan, String roleKey) =>
    plan.targetRoles.isNotEmpty ? plan.targetRoles.contains(roleKey) : planAudience(plan).contains(roleKey);

/// Joriy tarifmi: avval id bo'yicha, id bo'lmasa slug bo'yicha (2026-11-21:
/// oila a'zosining obunasida faqat `plan_slug` bo'lishi mumkin), u ham
/// bo'lmasa nom bo'yicha (eski `/clients/me`). Faol bo'lmagan obuna (tugagan,
/// to'lanmagan — [MySubscription.isActive]) joriy hisoblanmaydi: tarifni
/// qayta sotib olish yopilib qolmasin.
bool isCurrentPlan(SubscriptionPlan plan, MySubscription? subscription) {
  if (subscription == null || !subscription.isActive) return false;
  if (subscription.planId.isNotEmpty) return subscription.planId == plan.id;
  final slug = subscription.planSlug.trim().toLowerCase();
  if (slug.isNotEmpty) return slug == plan.slug.trim().toLowerCase();
  final name = subscription.planName.trim();
  return name.isNotEmpty && (plan.title == name || plan.names.values.contains(name));
}

/// Rol bo'yicha ko'rsatiladigan tariflar (`law/components/portal/PlansPanel.tsx`).
///
/// - Faqat faol va sovg'a-faqat bo'lmagan tariflar (`billing_type: gift` —
///   ilovada sovg'a oqimi yo'q, shuning uchun hech kimga ko'rsatilmaydi).
/// - Tartib: shu rol uchun mo'ljallanganlar, keyin `sort_order`, keyin narx.
/// - Mijoz: AI tariflari va "Shaxsiy advokatim" ("Shaxsiy advokat" Standard /
///   Premium, [isPersonalPlanSlug]). Web'da mijozga "Boshqa tariflar"
///   ko'rsatilmaydi (2026-11-10); mobil ilovada egasining 2026-11-18 qarori
///   ustun: SOS shu tarifni talab qiladi, bosh sahifada "Shaxsiy advokatim
///   tariflari" kartasi bor — shuning uchun ular ko'rinadi va sotib olinadi.
/// - Advokat/yurist — AI va boshqa tariflar (o'zgarmagan).
class PlanCatalog {
  const PlanCatalog({required this.aiPlans, required this.otherPlans, this.personalPlans = const []});

  final List<SubscriptionPlan> aiPlans;

  /// Mijozning "Shaxsiy advokatim" tariflari (advokat/yurist uchun bo'sh).
  final List<SubscriptionPlan> personalPlans;

  /// Advokat/yurist uchun qolgan tariflar (mijoz uchun bo'sh).
  final List<SubscriptionPlan> otherPlans;

  bool get isEmpty => aiPlans.isEmpty && personalPlans.isEmpty && otherPlans.isEmpty;

  factory PlanCatalog.of(List<SubscriptionPlan> plans, AppRole role) {
    final key = planRoleKey(role);
    int mine(SubscriptionPlan p) => planForRole(p, key) ? 0 : 1;
    final indexed = plans.where((p) => p.isActive && !p.isGiftOnly).toList().asMap().entries.toList()
      ..sort((a, b) {
        final byRole = mine(a.value) - mine(b.value);
        if (byRole != 0) return byRole;
        final byOrder = a.value.sortOrder.compareTo(b.value.sortOrder);
        if (byOrder != 0) return byOrder;
        final byPrice = a.value.monthlyPrice.compareTo(b.value.monthlyPrice);
        return byPrice != 0 ? byPrice : a.key.compareTo(b.key);
      });
    final sorted = indexed.map((e) => e.value).toList();
    final client = role == AppRole.client;
    return PlanCatalog(
      aiPlans: sorted.where((p) => isAiPlanSlug(p.slug)).toList(),
      personalPlans: client ? sorted.where((p) => isPersonalPlanSlug(p.slug)).toList() : const [],
      otherPlans: client ? const [] : sorted.where((p) => !isAiPlanSlug(p.slug)).toList(),
    );
  }

  /// Ajratilgan AI tarif: Pro bo'lsa — Pro, bo'lmasa (bir nechta bo'lsa) oxirgisi.
  bool isFeaturedAi(SubscriptionPlan plan) {
    if (aiPlans.any((p) => isAiProSlug(p.slug))) return isAiProSlug(plan.slug);
    return aiPlans.length > 1 && aiPlans.last.id == plan.id;
  }

  /// Ajratilgan "Shaxsiy advokat" tarifi: Premium (web obuna sahifasidagi
  /// "Tavsiya etamiz"), u bo'lmasa — boshqa tariflardagidek ikkinchi karta.
  bool isFeaturedPersonal(SubscriptionPlan plan) {
    bool premium(SubscriptionPlan p) => p.slug.trim().toLowerCase().endsWith('-premium');
    if (personalPlans.length < 2) return false;
    if (personalPlans.any(premium)) return premium(plan);
    return personalPlans[1].id == plan.id;
  }

  /// Boshqa tariflarda ikkinchi karta ajratiladi (web bilan bir xil).
  bool isFeaturedOther(SubscriptionPlan plan) => otherPlans.length > 1 && otherPlans[1].id == plan.id;
}

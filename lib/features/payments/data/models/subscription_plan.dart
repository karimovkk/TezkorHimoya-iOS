import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/plan_function.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/uzs.dart';

/// Tarif: `GET /subscription-plans` elementi.
///
/// Nom va imkoniyatlar `{uz, ru, en}` obyekt yoki oddiy matn/ro'yxat bo'lib
/// keladi — joriy tilda ko'rsatish uchun hammasi saqlanadi. Narxlar butun so'm.
/// Web manbasi: `law/lib/services/backend.ts` (`normPlan`, `pickLoc`, `pickLocArr`).
///
/// Imkoniyatlar manbai (2026-11-18 production javobi): `features` —
/// `{uz, ru, en}` marketing ro'yxati (asosiysi), `benefits` — o'sha ro'yxat
/// faqat o'zbekcha, `functions` — texnik funksiyalar (`{key, title, enabled,
/// limit, unit}`), `entitlements` — o'sha funksiyalar `kalit → limit/bool`.
class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.slug,
    required this.title,
    required this.names,
    required this.description,
    required this.monthlyPrice,
    required this.sixMonthPrice,
    required this.yearlyPrice,
    required this.prepaidYearlyPrice,
    required this.audience,
    required this.targetRoles,
    required this.autoChargeProvider,
    required this.billingType,
    required this.sortOrder,
    required this.allowedGiftDurations,
    required this.allowedBillingPeriods,
    required this.featuresByLang,
    required this.fallbackFeatures,
    required this.isGiftable,
    required this.isActive,
    required this.entitlements,
    this.functions = const [],
  });

  final String id;
  final String slug;

  /// `title`, bo'lmasa o'zbekcha nom.
  final String title;

  /// Til → nom (`''` — tilsiz matn).
  final Map<String, String> names;
  final String description;
  final int monthlyPrice;
  final int sixMonthPrice;
  final int yearlyPrice;
  final int prepaidYearlyPrice;

  /// `personal` / `seller` / `business` (yoki eski qiymatlar).
  final String audience;

  /// `client` / `yurist` / `advokat` — bo'lsa, `audience` dan ustun.
  final List<String> targetRoles;
  final String autoChargeProvider;

  /// `gift` — faqat sovg'a sifatida sotiladi.
  final String billingType;
  final num sortOrder;
  final List<int> allowedGiftDurations;

  /// Sotiladigan davrlar (bo'sh — hammasi).
  final List<String> allowedBillingPeriods;

  /// Til → imkoniyatlar (`''` — tilsiz ro'yxat).
  final Map<String, List<String>> featuresByLang;

  /// `features` bo'lmasa — `benefits`.
  final List<String> fallbackFeatures;
  final bool isGiftable;

  /// `is_active` yo'q bo'lsa true.
  final bool isActive;

  /// `ai_requests`, `doc_analysis`, `history_days`, ...
  final Map<String, dynamic> entitlements;

  /// Texnik funksiyalar (`functions`): imkoniyatlar ro'yxati bo'lmasa — shular.
  final List<PlanFunction> functions;

  /// Joriy tildagi nom: til, keyin `uz`, keyin tilsiz matn, keyin `title`.
  String nameFor(String lang) {
    final n = names[lang] ?? names['uz'] ?? names[''];
    return n != null && n.isNotEmpty ? n : title;
  }

  /// Joriy tildagi imkoniyatlar: `features` (til, keyin `uz`, keyin tilsiz),
  /// bo'sh bo'lsa `benefits`, u ham bo'lmasa — yoqilgan `functions` nomlari.
  List<String> featuresFor(String lang) {
    final own = featuresByLang[lang] ?? featuresByLang['uz'] ?? featuresByLang[''];
    if (own != null && own.isNotEmpty) return own;
    if (fallbackFeatures.isNotEmpty) return fallbackFeatures;
    return [
      for (final f in functions)
        if (f.enabled && f.titleFor(lang).isNotEmpty) f.titleFor(lang),
    ];
  }

  /// Davr narxi (0 — backend bermagan).
  int priceFor(BillingPeriod period) => switch (period) {
    BillingPeriod.monthly => monthlyPrice,
    BillingPeriod.sixMonth => sixMonthPrice,
    BillingPeriod.yearly => yearlyPrice,
    BillingPeriod.prepaidYearly => prepaidYearlyPrice,
  };

  /// Oylik narxi 0 — bepul, sotib olish tugmasi yo'q.
  bool get isFree => monthlyPrice == 0;

  /// Faqat sovg'a sifatida sotiladi (`billing_type: gift`, 2026-11-21 dan
  /// `shaxsiy-advokat-gift` ham) — oddiy tariflar ro'yxatida ko'rsatilmaydi.
  bool get isGiftOnly => billingType.trim().toLowerCase() == 'gift';

  /// Oyiga AI so'rovlari (`entitlements.ai_requests`).
  int? get aiRequests => numOrNull(entitlements['ai_requests'])?.round();

  /// Sotiladigan davrlar: `allowed_billing_periods`, bo'lmasa hammasi.
  List<BillingPeriod> get sellablePeriods {
    final allowed = BillingPeriod.listFrom(allowedBillingPeriods);
    return allowed.isNotEmpty ? allowed : BillingPeriod.values;
  }

  factory SubscriptionPlan.fromJson(Object? v) {
    final d = dict(v);
    final names = _names(d['name']);
    final features = _features(d['features']);
    final title = str(d['title']);
    return SubscriptionPlan(
      id: str(d['id']),
      slug: str(d['slug']),
      title: title.isNotEmpty ? title : (names['uz'] ?? names[''] ?? ''),
      names: names,
      description: str(d['description']),
      monthlyPrice: uzsOf(d, const ['monthly_price', 'price']),
      sixMonthPrice: uzsOf(d, const ['six_month_price']),
      yearlyPrice: uzsOf(d, const ['yearly_price']),
      prepaidYearlyPrice: uzsOf(d, const ['prepaid_yearly_price']),
      audience: str(d['audience']),
      targetRoles: listOf(d['target_roles']).map((x) => str(x)).toList(),
      autoChargeProvider: str(d['auto_charge_provider']),
      billingType: str(d['billing_type']),
      sortOrder: numOf(d['sort_order']),
      allowedGiftDurations: listOf(d['allowed_gift_durations']).map((x) => intOf(x)).toList(),
      allowedBillingPeriods: listOf(d['allowed_billing_periods']).map((x) => str(x)).toList(),
      featuresByLang: features,
      fallbackFeatures: listOf(d['benefits']).map((x) => str(x)).toList(),
      isGiftable: boolOf(d['is_giftable']),
      isActive: d['is_active'] != false,
      entitlements: dict(d['entitlements'] ?? d['limits']),
      functions: listOf(d['functions']).whereType<Map>().map(PlanFunction.fromJson).toList(),
    );
  }

  /// Javob ro'yxat yoki `plans` / `items` / `data` ichida keladi.
  static List<SubscriptionPlan> listFromBody(Object? body) =>
      listFrom(body, const ['plans', 'items', 'data']).map(SubscriptionPlan.fromJson).toList();

  static Map<String, String> _names(Object? v) {
    if (v is Map) {
      final out = <String, String>{};
      dict(v).forEach((k, x) {
        final s = x == null ? '' : str(x);
        if (s.isNotEmpty) out[k] = s;
      });
      return out;
    }
    final s = v == null ? '' : str(v);
    return s.isEmpty ? const {} : {'': s};
  }

  static Map<String, List<String>> _features(Object? v) {
    if (v is Map) {
      final out = <String, List<String>>{};
      dict(v).forEach((k, x) {
        if (x is List) out[k] = x.map((e) => str(e)).toList();
      });
      return out;
    }
    if (v is List) return {'': v.map((e) => str(e)).toList()};
    return const {};
  }
}

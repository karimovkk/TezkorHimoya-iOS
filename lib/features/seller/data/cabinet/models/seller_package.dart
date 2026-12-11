import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';

/// Paketning sotuvchidagi holati (web `SellerPackagesSection.stateOf`).
enum PackageState {
  /// Yoqilgan va faol — mijozlar paket uchun sotuvchini tanlay oladi.
  active,

  /// Yoqilgan, lekin to'xtatilgan.
  paused,

  /// Yoqish mumkin.
  available,

  /// Hozircha mos emas (sababi ko'rsatiladi).
  blocked,
}

/// Studio yaratgan xizmat paketi va sotuvchining unga munosabati
/// (`GET /lawyers/me/packages/manage` elementi, web `normSellerPackage`).
/// Narx va tarkibni Tezkor Himoya belgilaydi — sotuvchi faqat yoqadi yoki
/// to'xtatadi.
class SellerPackage {
  const SellerPackage({
    required this.id,
    required this.code,
    required this.title,
    required this.tariff,
    required this.price,
    required this.categoryTitle,
    required this.duration,
    required this.included,
    required this.groupCode,
    required this.groupTitle,
    required this.enabled,
    required this.status,
    required this.eligibility,
  });

  final String id;
  final String code;
  final String title;

  /// `BASIC` | `STANDARD` | `PREMIUM` (katta harflarda) yoki bo'sh.
  final String tariff;
  final int price;
  final String categoryTitle;
  final String duration;

  /// Paketga kiradiganlar (backend matni).
  final List<String> included;

  /// Tarifsiz kod va nom — bir paketning tariflari bitta guruhda.
  final String groupCode;
  final String groupTitle;
  final bool enabled;

  /// `active` | `disabled`.
  final String status;
  final PackageEligibility eligibility;

  PackageState get state => enabled
      ? (status == 'active' ? PackageState.active : PackageState.paused)
      : (eligibility.eligible ? PackageState.available : PackageState.blocked);

  /// Tariflar tartibi: Basic → Standard → Premium → boshqalar.
  int get tierRank => switch (tariff) {
    'BASIC' => 0,
    'STANDARD' => 1,
    'PREMIUM' => 2,
    _ => 3,
  };

  static final _uuid = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$', caseSensitive: false);

  static const tiers = ['BASIC', 'STANDARD', 'PREMIUM'];

  /// Nom yoki kod oxiridagi tarif so'zi olib tashlanadi (web `withoutTier`).
  static String withoutTier(String s, String tariff) {
    if (!tiers.contains(tariff)) return s;
    final re = RegExp('[\\s_·–—-]*\\(?$tariff\\)?\\s*\$', caseSensitive: false);
    final out = s.replaceFirst(re, '').trim();
    return out.isEmpty ? s : out;
  }

  factory SellerPackage.fromJson(Map<String, dynamic> x) {
    final nested = dict(firstNonNull([x['package'], x['service_package']]));
    final p = nested.isNotEmpty ? nested : x;
    final id = str(
      nested.isNotEmpty ? firstNonNull([nested['id'], x['package_id']]) : firstNonNull([x['package_id'], x['id']]),
    ).trim();
    final code = str(firstNonNull([p['package_code'], p['code']])).trim();
    final title = str(firstNonNull([p['title'], p['name']])).trim();
    final tariff = str(p['tariff']).trim().toUpperCase();
    final category = str(p['category_title']).trim();
    final enabled = x['enabled'] == true || x['is_enabled'] == true;
    final st = str(firstNonNull([x['status'], x['seller_status']])).trim().toLowerCase();
    return SellerPackage(
      id: id,
      code: code,
      title: title,
      tariff: tariff,
      price: uzs(p, const ['price', 'standard_price']),
      categoryTitle: _uuid.hasMatch(category) ? '' : category,
      duration: str(p['duration']).trim(),
      included: listOf(p['included']).map((s) => str(s).trim()).where((s) => s.isNotEmpty).toList(),
      groupCode: withoutTier(code, tariff),
      groupTitle: withoutTier(title, tariff),
      enabled: enabled,
      status: enabled && (st.isEmpty || st == 'active' || st == 'enabled') ? 'active' : 'disabled',
      eligibility: PackageEligibility.fromJson(
        dict(firstNonNull([x['eligibility'], x['package_eligibility']])),
        extraRules: x['eligibility_rule_results'],
      ),
    );
  }

  /// Nusxa: yoqilgan holati bilan (amaldan keyin javobda paket kelmasa).
  SellerPackage withState({required bool enabled, required String status}) => SellerPackage(
    id: id,
    code: code,
    title: title,
    tariff: tariff,
    price: price,
    categoryTitle: categoryTitle,
    duration: duration,
    included: included,
    groupCode: groupCode,
    groupTitle: groupTitle,
    enabled: enabled,
    status: status,
    eligibility: eligibility,
  );

  /// Ro'yxat: o'zi, `items`, `packages` yoki `data` ichida.
  static List<SellerPackage> listFromJson(Object? body) => mapList(
    listFrom(body, const ['items', 'packages', 'data']),
    SellerPackage.fromJson,
  ).where((p) => p.id.isNotEmpty).toList();

  /// Amal javobidagi paket (`item`, `seller_package`, `result` yoki o'zi);
  /// `enabled`/`status` bo'lmasa — null.
  static SellerPackage? itemFromJson(Object? body) {
    final d = dict(body);
    final inner = dict(firstNonNull([d['item'], d['seller_package'], d['result']]));
    final src = inner.isNotEmpty ? inner : d;
    if (src.isEmpty || !(src.containsKey('enabled') || src.containsKey('status'))) return null;
    final item = SellerPackage.fromJson(src);
    return item.id.isEmpty ? null : item;
  }
}

/// Paketga moslik (web `SellerPackageEligibility`).
class PackageEligibility {
  const PackageEligibility({
    required this.eligible,
    required this.extendedVerified,
    required this.baseVerified,
    required this.reasons,
    required this.missingServiceIds,
    required this.ruleResults,
  });

  final bool eligible;

  /// Kengaytirilgan tekshiruvdan o'tgan (Premium uchun kerak).
  final bool extendedVerified;
  final bool baseVerified;

  /// Sabab kodlari yoki matnlari (`extended_verification_required` …).
  final List<String> reasons;

  /// Paketdagi, sotuvchida yoqilmagan xizmatlar.
  final List<String> missingServiceIds;

  /// Tarif shartlari natijalari.
  final List<EligibilityRuleResult> ruleResults;

  /// Bajarilmagan shartlar.
  List<EligibilityRuleResult> get failedRules => ruleResults.where((r) => r.passed != true).toList();

  factory PackageEligibility.fromJson(Map<String, dynamic> el, {Object? extraRules}) => PackageEligibility(
    eligible: el['eligible'] != false,
    extendedVerified: el['extended_verified'] == true,
    baseVerified: el['base_verified'] == true,
    reasons: textsOf([el['reasons']]),
    missingServiceIds: listOf(el['missing_service_ids']).map((s) => str(s).trim()).where((s) => s.isNotEmpty).toList(),
    ruleResults: EligibilityRuleResult.listOf([el['eligibility_rule_results'], extraRules]),
  );

  /// Matn yoki `{message|text|reason|label|detail|title|code}` lar — takrorsiz.
  static List<String> textsOf(List<Object?> values) {
    final out = <String>[];
    for (final v in values) {
      final list = v is List ? v : (v is String ? [v] : const []);
      for (final x in list) {
        final s = _text(x);
        if (s.isNotEmpty && !out.contains(s)) out.add(s);
      }
    }
    return out;
  }

  static String _text(Object? v) {
    if (v is String || v is num) return str(v).trim();
    final d = dict(v);
    return str(firstNonNull([d['message'], d['text'], d['reason'], d['label'], d['detail'], d['title'], d['code']]))
        .trim();
  }
}

/// Bitta tarif sharti natijasi (web `EligibilityRuleResult`).
class EligibilityRuleResult {
  const EligibilityRuleResult({required this.ruleId, required this.title, required this.passed, required this.reasons});

  final String ruleId;
  final String title;

  /// Bajarilgan (true), bajarilmagan (false) yoki noma'lum (null).
  final bool? passed;
  final List<String> reasons;

  factory EligibilityRuleResult.fromJson(Object? v) {
    final d = dict(v);
    final rule = dict(d['rule']);
    bool? flag() {
      for (final k in const ['passed', 'eligible', 'satisfied', 'ok', 'matched']) {
        if (d[k] is bool) return d[k] as bool;
      }
      return null;
    }

    return EligibilityRuleResult(
      ruleId: str(firstNonNull([d['rule_id'], d['eligibility_rule_id'], d['id'], rule['id']])).trim(),
      title: str(firstNonNull([d['title'], d['rule_title'], d['name'], rule['title']])).trim(),
      passed: flag(),
      reasons: PackageEligibility.textsOf([
        d['reasons'],
        d['failed_reasons'],
        d['failures'],
        d['failed_conditions'],
        d['messages'],
        d['reason'],
        d['message'],
      ]),
    );
  }

  /// Birinchi bo'sh bo'lmagan ro'yxat.
  static List<EligibilityRuleResult> listOf(List<Object?> values) {
    for (final v in values) {
      if (v is! List) continue;
      final rows = v
          .map(EligibilityRuleResult.fromJson)
          .where((r) => r.ruleId.isNotEmpty || r.title.isNotEmpty || r.reasons.isNotEmpty)
          .toList();
      if (rows.isNotEmpty) return rows;
    }
    return const [];
  }
}

/// Tarif mos kelmagani uchun rad etilgan amal (web `tierFailureOf`):
/// `tier_not_eligible`, `package_tier_not_eligible`, `seller_tier_not_eligible`
/// yoki shart natijalari bilan kelgan xato.
class TierFailure {
  const TierFailure({required this.code, required this.message, required this.reasons, required this.rules});

  static const codes = {'tier_not_eligible', 'package_tier_not_eligible', 'seller_tier_not_eligible'};

  final String code;

  /// Backend xabari (o'zbekcha; bo'sh bo'lishi mumkin).
  final String message;
  final List<String> reasons;
  final List<EligibilityRuleResult> rules;

  /// Bajarilmagan shartlar.
  List<EligibilityRuleResult> get failedRules => rules.where((r) => r.passed != true).toList();

  /// Tarif xatosi bo'lmasa — null.
  static TierFailure? of(Object? e) {
    if (e is! ApiError) return null;
    final top = e.data;
    final detail = dict(top['detail']);
    final ctx = dict(firstNonNull([detail['context'], top['context']]));
    final code = (e.errorCode.isNotEmpty ? e.errorCode : str(firstNonNull([detail['code'], top['code']])))
        .trim()
        .toLowerCase();
    final rules = EligibilityRuleResult.listOf([
      detail['eligibility_rule_results'],
      ctx['eligibility_rule_results'],
      top['eligibility_rule_results'],
      detail['rule_results'],
    ]);
    if (!codes.contains(code) && rules.isEmpty) return null;
    final message = str(detail['message']).trim().isNotEmpty
        ? str(detail['message']).trim()
        : (top['detail'] is String ? (top['detail'] as String).trim() : '');
    final ruleReasons = {for (final r in rules) ...r.reasons};
    final reasons = PackageEligibility.textsOf([detail['reasons'], ctx['reasons'], top['reasons']])
        .where((r) => !ruleReasons.contains(r) && r != message)
        .toList();
    return TierFailure(code: code, message: message, reasons: reasons, rules: rules);
  }
}

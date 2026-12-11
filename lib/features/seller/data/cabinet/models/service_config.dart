import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_coefficient.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_requirement.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_rule.dart';

final _rulesPendingStatus = RegExp(r'^(rules?_pending|pending_rules?|rules?_acceptance_required)$');

/// `GET|PATCH /marketplace/me/services/{id}/configuration` — xizmatning
/// sotuvchi sozlamasi (web `normSellerConfig`). Ma'lumot `configuration`,
/// `config` yoki `seller_service` ichida ham kelishi mumkin; narx chegaralari
/// va mezonlar ko'pincha `pricing_limits` ichida keladi.
///
/// 2026-11-21 (MOBILE §9, FRONTEND §3): `max_price` yo'q. Narxni tizim
/// hisoblaydi (bazaviy narx × tasdiqlangan koeffitsientlar); advokat uni
/// ko'pi bilan 50 % ga tushira oladi. Chegaralar —
/// `pricing_limits.min_allowed` (eng past) va `pricing_limits.max_allowed`
/// (hisoblangan narx — eng yuqori; `recommended_price` ham shu). Eski
/// kalitlar zaxira bo'lib qoladi (`max_price` siz).
///
/// Hamma summa, foiz va "bajarilgan/bajarilmagan" hukmi — backenddan: ilova
/// ularni hisoblamaydi, faqat ko'rsatadi.
class ServiceConfig {
  const ServiceConfig({
    required this.enabled,
    required this.selectedPrice,
    required this.status,
    required this.rulesPending,
    this.serviceId = '',
    this.recommendedPrice = 0,
    this.maximumPrice = 0,
    this.minimumListingPrice = 0,
    this.belowRecommendedAllowed,
    this.maxListingDiscountPercent,
    this.negotiationMinimumPrice = 0,
    this.negotiationAllowed,
    this.negotiationAvailable,
    this.rulesStatus = '',
    this.rulesAccepted,
    this.missingRuleIds = const [],
    this.explanation = PriceExplanation.empty,
    this.selectableRules,
    this.selectedRuleIds,
    this.serviceMaximumPrice = 0,
    this.maxIncreasePercent,
    this.requirements = const [],
    this.coefficients = const [],
    this.currentIncreasePercent,
  });

  /// `enabled` (`is_enabled`, `is_active`); kelmasa null.
  final bool? enabled;

  /// Sozlamadagi narx (`selected_price`, `configured_price`, `price`), so'm.
  final int selectedPrice;
  final String status;

  /// Ijrochi qoidalari hali qabul qilinmagan — xizmat yoqilmaydi.
  final bool rulesPending;

  final String serviceId;

  /// Tavsiya narxi (0 — yo'q). Zaxirasi — `pricing_limits.max_allowed`
  /// (2026-11-21: tavsiya = hisoblangan narx).
  final int recommendedPrice;

  /// Sotuvchi uchun hozirgi eng yuqori narx (0 — belgilanmagan):
  /// `pricing_limits.max_allowed`, keyin eski kalitlar (`maximum_price`).
  final int maximumPrice;

  /// E'londagi eng past narx (backendning o'zi aytadi; ilova hisoblamaydi):
  /// `pricing_limits.min_allowed`, keyin `minimum_listing_price`.
  final int minimumListingPrice;

  /// Tavsiyadan past qo'yish mumkinmi (null — aytilmagan).
  final bool? belowRecommendedAllowed;
  final num? maxListingDiscountPercent;

  /// Kelishuvda mijoz taklif qila oladigan eng past narx (0 — aytilmagan).
  final int negotiationMinimumPrice;

  /// Sotuvchi narx kelishuviga ruxsat berganmi (null — noma'lum).
  final bool? negotiationAllowed;

  /// Bu xizmatda narx kelishuvi umuman mavjudmi (null — aytilmagan).
  final bool? negotiationAvailable;
  final String rulesStatus;
  final bool? rulesAccepted;
  final List<String> missingRuleIds;

  /// Narx izohi (oxirgi saqlashda backend bergan).
  final PriceExplanation explanation;

  /// Sotuvchi o'zi tanlaydigan ixtiyoriy qoidalar (null — bu xizmatda yo'q).
  final List<SelectableRule>? selectableRules;

  /// Hozir tanlangan ixtiyoriy qoidalar (null — aytilmagan).
  final List<String>? selectedRuleIds;

  /// Xizmatning umumiy eng yuqori narxi — mezonlar bajarilsa ochiladi
  /// (`pricing_limits.potential_max_price`; 0 — aytilmagan).
  final int serviceMaximumPrice;

  /// Mezonlar bajarilsa yuqori chegara yana necha foizga oshadi (null — aytilmagan).
  final num? maxIncreasePercent;

  /// Yuqori narx mezonlari (backend holati bilan).
  final List<PriceRequirement> requirements;

  /// Narxni oshiruvchi koeffitsientlar (2026-11-23: `pricing_limits.coefficients`,
  /// bo'lmasa `growth_path`) — foizi va hukmi backenddan.
  final List<PriceCoefficient> coefficients;

  /// Bajarilgan koeffitsientlar narxni necha foizga oshirgan
  /// (`current_increase_percent`; null — aytilmagan).
  final num? currentIncreasePercent;

  /// Narx chegaralari ko'rsatishga arziydi.
  bool get hasLimits => minimumListingPrice > 0 || maximumPrice > 0 || serviceMaximumPrice > 0;

  /// Narxni oshirish yo'li bor (koeffitsient yoki mezon).
  bool get hasGrowth => coefficients.isNotEmpty || requirements.isNotEmpty;

  /// Sotuvchi tanlaydigan qoidalar bor.
  bool get hasRuleChoice => selectableRules != null && selectableRules!.isNotEmpty;

  factory ServiceConfig.fromJson(Map<String, dynamic> j, {String serviceId = ''}) {
    final nested = dict(firstNonNull([j['configuration'], j['config'], j['seller_service']]));
    final src = nested.isNotEmpty ? nested : j;
    final lim = dict(
      firstNonNull([
        src['pricing_limits'],
        src['limits'],
        src['price_limits'],
        src['pricing'],
        j['pricing_limits'],
        j['limits'],
        j['price_limits'],
        j['pricing'],
      ]),
    );
    final status = str(firstNonNull([src['status'], j['status']])).trim().toLowerCase();
    final rulesStatus = str(firstNonNull([src['rules_status'], j['rules_status']])).trim().toLowerCase();
    // Majburiy qoidalar — sotuvchi (ijrochi) qoidalari bo'lsagina hisobga olinadi.
    final requiredRules = src['required_rules'] ?? j['required_rules'];
    final executorRequired = requiredRules is List && _rules(requiredRules).any((r) => !_clientRule(r));
    final state = _rulesState([
      src['rules_accepted'],
      j['rules_accepted'],
      src['rules_acceptance'],
      j['rules_acceptance'],
      executorRequired ? requiredRules : null,
      src['rules'],
      j['rules'],
    ]);
    final flatMissing = _ids(firstNonNull([src['missing_rule_ids'], j['missing_rule_ids']]));
    final rulesAccepted = state.accepted ?? (flatMissing.isNotEmpty ? false : null);
    final requiredMissing = rulesAccepted == false && requiredRules is List
        ? _rules(requiredRules)
              .where((r) => !_clientRule(r) && !_acceptedOf(r))
              .map((r) => str(firstNonNull([r['id'], r['rule_id']])).trim())
              .where((id) => id.isNotEmpty)
              .toList()
        : const <String>[];
    final discount = numOrNull(
      firstNonNull([
        src['maximum_listing_discount_percent'],
        j['maximum_listing_discount_percent'],
        lim['maximum_listing_discount_percent'],
      ]),
    );
    final increase = numOrNull(
      firstNonNull([
        src['maximum_increase_percent'],
        src['max_increase_percent'],
        src['max_price_increase_percent'],
        src['price_increase_percent'],
        lim['maximum_increase_percent'],
        lim['max_increase_percent'],
      ]),
    );
    final selectable = src['selectable_rules'] ?? j['selectable_rules'];
    final chosen = src['selected_rule_ids'] ?? j['selected_rule_ids'];
    final selectableRules = selectable is List
        ? selectable
              .whereType<Map>()
              .map(dict)
              .where((x) => ruleAudienceOf(x['audience']) != RuleAudience.client)
              .map(SelectableRule.fromJson)
              .where((r) => r.id.isNotEmpty && r.sellerSelectable != false)
              .toList()
        : null;
    final selectedRuleIds = chosen is List
        ? _ids(chosen)
        : (selectableRules != null && selectableRules.any((r) => r.selected == true)
              ? selectableRules.where((r) => r.selected == true).map((r) => r.id).toList()
              : null);
    int nonNeg(int v) => v < 0 ? 0 : v;
    final allowedMax = uzs(lim, const ['max_allowed']);
    final allowedMin = uzs(lim, const ['min_allowed']);
    final ownMin = uzs(src, const ['minimum_listing_price']);
    final ownNegMin = uzs(src, const ['negotiation_minimum_price']);
    return ServiceConfig(
      serviceId: str(firstNonNull([src['service_id'], j['service_id']])).trim().isNotEmpty
          ? str(firstNonNull([src['service_id'], j['service_id']])).trim()
          : serviceId,
      enabled: _bool(firstNonNull([src['enabled'], src['is_enabled'], src['is_active']])),
      selectedPrice: uzs(src, const ['selected_price', 'configured_price', 'price']),
      recommendedPrice: _first(
        uzs(src, const ['recommended_price', 'recommended_minimum_price']),
        _first(uzs(lim, const ['recommended_price', 'recommended_minimum_price', 'recommended']), allowedMax),
      ),
      maximumPrice: _first(
        allowedMax,
        _first(uzs(src, const ['maximum_price', 'seller_maximum_price']), uzs(lim, const ['maximum_price', 'maximum'])),
      ),
      minimumListingPrice: nonNeg(_first(allowedMin, ownMin != 0 ? ownMin : uzs(lim, const ['minimum_listing_price']))),
      belowRecommendedAllowed: _bool(firstNonNull([src['below_recommended_allowed'], j['below_recommended_allowed']])),
      maxListingDiscountPercent: discount != null && discount >= 0 ? discount : null,
      negotiationMinimumPrice: nonNeg(ownNegMin != 0 ? ownNegMin : uzs(j, const ['negotiation_minimum_price'])),
      negotiationAllowed: _bool(firstNonNull([src['negotiation_allowed'], src['negotiation_enabled']])),
      negotiationAvailable: _bool(firstNonNull([src['negotiation_available'], j['negotiation_available']])),
      status: status,
      rulesStatus: rulesStatus,
      rulesAccepted: rulesAccepted,
      rulesPending:
          rulesStatus == 'pending' ||
          _rulesPendingStatus.hasMatch(rulesStatus) ||
          _rulesPendingStatus.hasMatch(status) ||
          rulesAccepted == false,
      missingRuleIds: state.missing.isNotEmpty
          ? state.missing
          : (flatMissing.isNotEmpty ? flatMissing : requiredMissing),
      explanation: PriceExplanation.fromJson(firstNonNull([j['price_explanation'], src['price_explanation']])),
      selectableRules: selectableRules,
      selectedRuleIds: selectedRuleIds,
      serviceMaximumPrice: _first(
        uzs(lim, const ['potential_max_price']),
        _first(
          uzs(src, const [
            'potential_max_price',
            'service_maximum_price',
            'overall_maximum_price',
            'absolute_maximum_price',
            'price_ceiling',
            'max_price_cap',
          ]),
          uzs(lim, const ['service_maximum_price', 'overall_maximum_price', 'price_ceiling', 'max_price_cap']),
        ),
      ),
      maxIncreasePercent: increase != null && increase >= 0 ? increase : null,
      coefficients: PriceCoefficient.parseList(lim['coefficients']).isNotEmpty
          ? PriceCoefficient.parseList(lim['coefficients'])
          : PriceCoefficient.parseList(firstNonNull([src['coefficients'], lim['growth_path'], src['growth_path']])),
      currentIncreasePercent: _pct(firstNonNull([lim['current_increase_percent'], src['current_increase_percent']])),
      requirements: PriceRequirement.listOf([
        src['requirements'],
        src['price_requirements'],
        src['unmet_requirements'],
        dict(src['eligibility'])['requirements'],
        j['requirements'],
        j['price_requirements'],
        lim['requirements'],
      ]),
    );
  }

  /// JS `a || b`: birinchisi 0 bo'lmasa — u.
  static int _first(int a, int b) => a != 0 ? a : b;

  /// Manfiy bo'lmagan foiz yoki null.
  static num? _pct(Object? v) {
    final n = numOrNull(v);
    return n != null && n >= 0 ? n : null;
  }

  static bool? _bool(Object? v) => v is bool ? v : null;

  static bool _acceptedOf(Map<String, dynamic> r) =>
      r['accepted'] is bool ? r['accepted'] as bool : str(r['accepted_at']).trim().isNotEmpty;

  /// Web `rulesStateOf`: birinchi aniq javob — bool, qoidalar ro'yxati
  /// (hammasi qabul qilinganmi + qabul qilinmaganlar) yoki `{all_accepted|
  /// accepted|rules_accepted, missing_rule_ids}`.
  static ({bool? accepted, List<String> missing}) _rulesState(List<Object?> values) {
    for (final v in values) {
      if (v is bool) return (accepted: v, missing: const []);
      if (v is List) {
        final rules = _rules(v);
        if (rules.isEmpty) continue;
        final missing = rules
            .where((r) => !_acceptedOf(r))
            .map((r) => str(firstNonNull([r['id'], r['rule_id']])).trim())
            .where((id) => id.isNotEmpty)
            .toList();
        return (accepted: rules.every(_acceptedOf), missing: missing);
      }
      final d = dict(v);
      if (d.isEmpty) continue;
      final flag = _bool(firstNonNull([d['all_accepted'], d['accepted'], d['rules_accepted']]));
      final missing = _ids(firstNonNull([d['missing_rule_ids'], d['pending_rule_ids'], d['missing']]));
      if (flag != null || missing.isNotEmpty) return (accepted: flag ?? missing.isEmpty, missing: missing);
    }
    return (accepted: null, missing: const []);
  }

  /// Id yoki nomi bor qoidalar.
  static List<Map<String, dynamic>> _rules(List<dynamic> v) => v
      .whereType<Map>()
      .map(dict)
      .where(
        (r) =>
            str(firstNonNull([r['id'], r['rule_id']])).trim().isNotEmpty ||
            str(firstNonNull([r['title'], r['name']])).trim().isNotEmpty,
      )
      .toList();

  static bool _clientRule(Map<String, dynamic> r) =>
      ruleAudienceOf(firstNonNull([r['audience'], r['rule_audience']])) == RuleAudience.client;

  /// Takrorsiz id lar (son, matn yoki `{id|rule_id}`).
  static List<String> _ids(Object? v) {
    final out = <String>[];
    for (final x in listOf(v)) {
      final id = (x is Map ? str(firstNonNull([dict(x)['id'], dict(x)['rule_id']])) : str(x)).trim();
      if (id.isNotEmpty && !out.contains(id)) out.add(id);
    }
    return out;
  }
}

/// Sotuvchi o'z xizmatiga qo'sha oladigan ixtiyoriy qoida (web `SelectableRule`).
class SelectableRule {
  const SelectableRule({
    required this.id,
    required this.title,
    required this.preview,
    required this.version,
    required this.body,
    required this.sellerSelectable,
    required this.selected,
  });

  final String id;
  final String title;

  /// Qisqa mazmuni (`body_preview`).
  final String preview;
  final String version;

  /// To'liq matn (oddiy matn yoki cheklangan HTML).
  final String body;
  final bool? sellerSelectable;
  final bool? selected;

  factory SelectableRule.fromJson(Map<String, dynamic> d) => SelectableRule(
    id: str(firstNonNull([d['id'], d['rule_id']])).trim(),
    title: str(firstNonNull([d['title'], d['name']])).trim(),
    preview: str(firstNonNull([d['body_preview'], d['preview'], d['summary']])).trim(),
    version: str(firstNonNull([d['version'], d['rule_version']])).trim(),
    body: str(firstNonNull([d['body'], d['content'], d['text']])),
    sellerSelectable: d['seller_selectable'] is bool ? d['seller_selectable'] as bool : null,
    selected: d['selected'] is bool ? d['selected'] as bool : null,
  );
}

/// Narx izohi (web `explanationOf` / `priceExplanationOf`): matn, qatorlar
/// va omillar (`{label, effect}`).
class PriceExplanation {
  const PriceExplanation({this.text = '', this.lines = const [], this.factors = const []});

  static const empty = PriceExplanation();

  final String text;
  final List<String> lines;
  final List<({String key, String label, String effect})> factors;

  bool get isEmpty => text.isEmpty && lines.isEmpty && factors.isEmpty;

  static String _line(Object? v) {
    if (v is String || v is num) return str(v).trim();
    final d = dict(v);
    return str(firstNonNull([d['text'], d['label'], d['message'], d['title']])).trim();
  }

  static ({String key, String label, String effect}) _factor(Object? v) {
    final d = dict(v);
    return (
      key: str(firstNonNull([d['key'], d['code']])).trim(),
      label: str(firstNonNull([d['label'], d['title'], d['name']])).trim(),
      effect: str(firstNonNull([d['effect'], d['value'], d['delta']])).trim(),
    );
  }

  factory PriceExplanation.fromJson(Object? v) {
    if (v is String) return PriceExplanation(text: v.trim());
    if (v is List) {
      final lines = <String>[];
      final factors = <({String key, String label, String effect})>[];
      for (final x in v) {
        if (x is String || x is num) {
          final s = str(x).trim();
          if (s.isNotEmpty) lines.add(s);
          continue;
        }
        final f = _factor(x);
        // Hech narsani o'zgartirmaydigan omil (×1, summasiz) — izoh emas.
        final neutral = numOf(dict(x)['amount']) == 0 && (f.effect == '1' || f.effect == '1.0' || f.effect == '0');
        if (neutral) continue;
        if (f.label.isNotEmpty && f.effect.isNotEmpty) {
          factors.add(f);
        } else {
          final s = _line(x);
          if (s.isNotEmpty) lines.add(s);
        }
      }
      return PriceExplanation(text: lines.join(' '), lines: lines, factors: factors);
    }
    final d = dict(v);
    if (d.isEmpty) return empty;
    final raw = firstNonNull([d['lines'], d['items'], d['steps'], d['breakdown']]);
    final lines = listOf(raw).map(_line).where((s) => s.isNotEmpty).toList();
    final text = str(firstNonNull([d['text'], d['message'], d['summary'], d['explanation']])).trim();
    return PriceExplanation(
      text: text.isNotEmpty ? text : lines.join(' '),
      lines: lines,
      factors: listOf(d['factors']).map(_factor).where((f) => f.label.isNotEmpty).toList(),
    );
  }
}

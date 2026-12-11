import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_band.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_rule.dart';

/// Xizmat shartlari — mijozga va'da (web `normRuntimeConfig`,
/// `GET /marketplace/services/{id}/runtime-configuration?placement=service_detail`):
/// bajarish muddati, kafolatlar, bajariladigan ishlar ro'yxati, ijrochi
/// qoidalari va narx qoidalari. Sotuvchi formada "mijoz nimani ko'radi"ni
/// shu yerdan ko'radi (web `SellerTermsPreview`: muddat, kafolatlar, ishlar,
/// ijrochi qoidalari).
class ServiceTerms {
  const ServiceTerms({
    required this.serviceId,
    required this.duration,
    required this.guarantees,
    required this.checklist,
    required this.executorRules,
    required this.negotiationAvailable,
    required this.pricing,
  });

  final String serviceId;

  /// Bajarish muddati (yo'q — null).
  final TermsDuration? duration;
  final List<TermsItem> guarantees;

  /// Bajariladigan ishlar (tartib bo'yicha).
  final List<TermsItem> checklist;

  /// Ijrochi qoidalari (mijoznikidan tashqari), takrorsiz.
  final List<ServiceRule> executorRules;
  final bool negotiationAvailable;
  final TermsPricing pricing;

  /// Ko'rsatadigan biror narsa bor (web `factSections(... SELLER_PREVIEW_SECTIONS)`).
  bool get hasAny => duration != null || guarantees.isNotEmpty || checklist.isNotEmpty || executorRules.isNotEmpty;

  factory ServiceTerms.fromJson(Object? raw, {String lang = 'uz'}) {
    final d = dict(raw);
    final guarantees = <TermsItem>[];
    final seenG = <String>{};
    for (final g in listOf(d['guarantees']).map(dict)) {
      final title = str(firstNonNull([g['title'], g['label'], g['name']])).trim();
      if (title.isEmpty) continue;
      final key = str(firstNonNull([g['id'], g['guarantee_id'], g['key']])).trim();
      if (!seenG.add(key.isNotEmpty ? key : title)) continue;
      guarantees.add(TermsItem(title: title, text: str(firstNonNull([g['description'], g['text'], g['body']])).trim()));
    }
    final checklist = <(TermsItem, int, int)>[];
    for (final (i, x) in listOf(d['checklist_preview']).map(dict).indexed) {
      final executor = str(x['executor_title']).trim();
      final client = str(x['client_title']).trim();
      final title = str(firstNonNull([x['title'], x['name'], x['label'], x['text']])).trim();
      final shown = title.isNotEmpty ? title : (executor.isNotEmpty ? executor : client);
      if (shown.isEmpty) continue;
      final order = intOf(firstNonNull([x['sort_order'], x['position']]));
      checklist.add((
        TermsItem(
          title: shown,
          text: str(firstNonNull([x['description'], x['hint']])).trim(),
          required: x['required'] == true || x['is_required'] == true,
        ),
        order > 0 ? order : 1 << 30,
        i,
      ));
    }
    checklist.sort((a, b) => a.$2 != b.$2 ? a.$2.compareTo(b.$2) : a.$3.compareTo(b.$3));
    final rules = <ServiceRule>[];
    final seenR = <String>{};
    for (final r in mapList(d['rules'], ServiceRule.fromJson)) {
      if (r.audience == RuleAudience.client) continue;
      if (r.title.isEmpty && r.body.trim().isEmpty) continue;
      final key = r.id.isNotEmpty ? r.id : (r.ruleKey.isNotEmpty ? r.ruleKey : r.title);
      if (seenR.add(key)) rules.add(r);
    }
    return ServiceTerms(
      serviceId: str(firstNonNull([d['service_id'], d['id']])).trim(),
      duration: TermsDuration.fromJson(d['duration']),
      guarantees: guarantees,
      checklist: [for (final c in checklist) c.$1],
      executorRules: rules,
      negotiationAvailable: d['negotiation_available'] == true,
      pricing: TermsPricing.fromJson(d['pricing'], lang: lang),
    );
  }
}

/// Kafolat yoki bajariladigan ish: nom, izoh va (ishda) majburiyligi.
class TermsItem {
  const TermsItem({required this.title, this.text = '', this.required = false});

  final String title;
  final String text;
  final bool required;
}

/// Bajarish muddati (web `normDuration`).
class TermsDuration {
  const TermsDuration({required this.value, required this.unit, required this.business, required this.start});

  final num value;

  /// `minute` | `hour` | `day` | `week` | `month` | boshqa.
  final String unit;

  /// Faqat ish kunlari hisoblanadi.
  final bool business;

  /// Muddat qachondan hisoblanadi: `accept` (ish boshlangandan) yoki
  /// `payment` (to'lovdan); noma'lum — bo'sh.
  final String start;

  static String unitOf(Object? v) {
    final s = str(v).trim().toLowerCase();
    if (s.isEmpty) return '';
    if (s.startsWith('min')) return 'minute';
    if (RegExp(r'^(h|hour|soat)').hasMatch(s)) return 'hour';
    if (RegExp(r'^(d|day|kun)').hasMatch(s)) return 'day';
    if (s.startsWith('w')) return 'week';
    if (s.startsWith('mon')) return 'month';
    return s;
  }

  /// Muddat yo'q yoki 0 — null.
  static TermsDuration? fromJson(Object? raw) {
    final d = dict(raw);
    final value = (numOf(firstNonNull([d['value'], d['amount'], d['duration_value']])) * 10).round() / 10;
    final unit = unitOf(firstNonNull([d['unit'], d['duration_unit']]));
    if (value <= 0 || unit.isEmpty) return null;
    final calendar = str(firstNonNull([d['calendar'], d['calendar_type'], d['duration_calendar']]))
        .trim()
        .toLowerCase();
    final starts = str(firstNonNull([d['starts_on'], d['start_on']])).trim().toLowerCase();
    return TermsDuration(
      value: value == value.roundToDouble() ? value.round() : value,
      unit: unit,
      business: RegExp(r'^(business|work|working)([_\s-]?days?)?$').hasMatch(calendar),
      start: starts.isEmpty || RegExp('accept|start|seller|work').hasMatch(starts)
          ? 'accept'
          : (starts.contains('pay') ? 'payment' : ''),
    );
  }
}

/// Narx qoidalari (web `normPricing`).
class TermsPricing {
  const TermsPricing({
    required this.recommended,
    required this.maximum,
    required this.minimumListing,
    required this.discountPercent,
    required this.negotiationMinimum,
    required this.belowAllowed,
    required this.modifiers,
  });

  static const none = TermsPricing(
    recommended: 0,
    maximum: 0,
    minimumListing: 0,
    discountPercent: null,
    negotiationMinimum: 0,
    belowAllowed: true,
    modifiers: [],
  );

  final int recommended;
  final int maximum;
  final int minimumListing;
  final num? discountPercent;
  final int negotiationMinimum;
  final bool belowAllowed;
  final List<PriceModifier> modifiers;

  factory TermsPricing.fromJson(Object? raw, {String lang = 'uz'}) {
    final d = dict(raw);
    if (d.isEmpty) return none;
    final pct = numOrNull(d['maximum_listing_discount_percent']);
    final below = d['seller_can_price_below_recommended'];
    int nonNeg(int v) => v < 0 ? 0 : v;
    return TermsPricing(
      recommended: uzs(d, const ['recommended_price', 'base_price']),
      maximum: uzs(d, const ['maximum_price', 'max_price']),
      minimumListing: nonNeg(uzs(d, const ['minimum_listing_price'])),
      discountPercent: pct != null && pct >= 0 && pct <= 100 ? pct : null,
      negotiationMinimum: nonNeg(uzs(d, const ['negotiation_minimum_price'])),
      belowAllowed: below is bool ? below : true,
      modifiers: PriceModifier.listOf(d['modifiers'], lang: lang),
    );
  }
}

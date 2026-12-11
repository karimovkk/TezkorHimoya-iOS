import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// Narx tarkibi qatori (`pricing_snapshot.components[]`) — backend tartibida.
class PriceComponent {
  const PriceComponent({required this.code, required this.amount, required this.percent, required this.labels});

  /// `base_price`, `selected_option`, `discount` yoki boshqa.
  final String code;
  final num amount;
  final num? percent;

  /// Backend izohi tillar bo'yicha (`explanation`: matn — `uz`, obyekt — kalitlar).
  final Map<String, String> labels;

  /// [lang] dagi izoh: tilning o'zi, keyin `uz` ('' — yo'q, ilova nomi ishlatiladi).
  String labelFor(String lang) {
    final key = lang == 'uz' ? 'uz_latn' : lang;
    for (final k in [lang, key, 'uz', 'uz_latn']) {
      final v = labels[k]?.trim() ?? '';
      if (v.isNotEmpty) return v;
    }
    return '';
  }

  factory PriceComponent.fromJson(Map<String, dynamic> c) {
    final ex = c['explanation'];
    final labels = ex is String ? {'uz': ex.trim()} : {for (final e in dict(ex).entries) e.key: str(e.value).trim()};
    return PriceComponent(
      code: trimmed(c['code']).toLowerCase(),
      amount: uzs(c, const ['amount']),
      percent: _pct(c['percent']),
      labels: labels..removeWhere((_, v) => v.isEmpty),
    );
  }
}

/// Narx chegarasini belgilagan omil (`pricing_snapshot.modifiers`): hudud,
/// tajriba, yuqori natijalar, reyting, chegirma va boshqalar.
///
/// Web: `readPriceModifiers`, `modifierEffect` (`marketplacePricing.ts`).
class PriceModifier {
  const PriceModifier({
    required this.code,
    required this.key,
    required this.label,
    required this.percent,
    required this.multiplier,
    required this.amount,
    required this.minYears,
    required this.maxYears,
    required this.years,
  });

  /// Ma'lum kodlar: `region`, `experience`, `seller_premium`,
  /// `client_rating_premium`, `sector_experience_premium`, `referral`, `discount`.
  static const codes = {
    'region',
    'experience',
    'seller_premium',
    'client_rating_premium',
    'sector_experience_premium',
    'referral',
    'discount',
  };

  static const _aliases = {
    'region_multiplier': 'region',
    'region_coefficient': 'region',
    'hudud': 'region',
    'experience_multiplier': 'experience',
    'experience_premium': 'experience',
    'tajriba': 'experience',
    'lawyer_experience': 'experience',
    'seller': 'seller_premium',
    'super_seller': 'seller_premium',
    'premium': 'seller_premium',
    'super_lawyer': 'seller_premium',
    'super_lawyer_coefficient': 'seller_premium',
    'client_rating': 'client_rating_premium',
    'rating_premium': 'client_rating_premium',
    'rating': 'client_rating_premium',
    'sector': 'sector_experience_premium',
    'sector_experience': 'sector_experience_premium',
    'domain_premium': 'sector_experience_premium',
    'referral_discount': 'referral',
  };

  final String code;

  /// Hudud kaliti (`tashkent`) yoki tajriba pog'onasi.
  final String key;

  /// Backend nomi ('' — ilova nomi ishlatiladi).
  final String label;
  final num? percent;
  final num? multiplier;
  final num? amount;
  final num? minYears;
  final num? maxYears;
  final num? years;

  static String codeOf(String s) {
    final c = s.trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');
    return _aliases[c] ?? c;
  }

  /// Ta'sir: `+15%` / `−5%` / `×1.20` va yo'nalishi (1 — oshiradi, -1 —
  /// kamaytiradi, 0 — o'zgartirmaydi); aytilmagan — null.
  ({String text, int tone})? get effect {
    final p = percent;
    if (p != null && (code != 'region' || multiplier == null)) {
      final abs = _trim(p.abs());
      return (text: p > 0 ? '+$abs%' : (p < 0 ? '−$abs%' : '0%'), tone: p > 0 ? 1 : (p < 0 ? -1 : 0));
    }
    final x = multiplier;
    if (x != null) return (text: '×${x.toStringAsFixed(2)}', tone: x > 1 ? 1 : (x < 1 ? -1 : 0));
    return null;
  }

  /// Narxni o'zgartiradimi (×1.00 va summasiz omil ko'rsatilmaydi).
  bool get matters => (amount ?? 0) != 0 || (effect?.tone ?? 0) != 0;

  static String _trim(num n) {
    final r = (n * 10).round() / 10;
    return r == r.roundToDouble() ? r.round().toString() : r.toString();
  }

  static String _label(Object? v, String lang) {
    if (v is String) return v.trim();
    final d = dict(v);
    return str(d[lang] ?? d['uz'] ?? d['ru'] ?? d['en']).trim();
  }

  static PriceModifier? _of(Object? v, String lang, String hint) {
    if (v is String) {
      return v.trim().isEmpty
          ? null
          : PriceModifier(
              code: codeOf(v),
              key: '',
              label: '',
              percent: null,
              multiplier: null,
              amount: null,
              minYears: null,
              maxYears: null,
              years: null,
            );
    }
    if (v is num && hint.isNotEmpty) {
      final code = codeOf(hint);
      final mult = code == 'region' || (v > 0 && v < 3 && v != v.roundToDouble());
      return PriceModifier(
        code: code,
        key: '',
        label: '',
        percent: mult ? null : v,
        multiplier: mult ? v : null,
        amount: null,
        minYears: null,
        maxYears: null,
        years: null,
      );
    }
    if (v is! Map) return null;
    final d = dict(v);
    final typeRaw = str(pick(d, const ['type', 'code', 'kind', 'modifier'])).trim();
    final keyRaw = str(pick(d, const ['key', 'region', 'region_key', 'tier'])).trim();
    var code = codeOf(
      typeRaw.isNotEmpty ? typeRaw : (hint.isNotEmpty ? hint : (keyRaw.isNotEmpty ? keyRaw : str(d['name']))),
    );
    var key = typeRaw.isNotEmpty || hint.isNotEmpty ? keyRaw : '';
    final multiplier0 = numOrNull(pick(d, const ['multiplier', 'coefficient', 'coef', 'factor']));
    if (typeRaw.isEmpty && hint.isEmpty && keyRaw.isNotEmpty && !codes.contains(code) && multiplier0 != null) {
      code = 'region';
      key = keyRaw;
    }
    if (code.isEmpty) return null;
    var percent = numOrNull(pick(d, const ['percent', 'percentage', 'pct', 'premium_percent']));
    var multiplier = multiplier0;
    final value = numOrNull(d['value']);
    if (percent == null && multiplier == null && value != null) {
      final unit = str(pick(d, const ['unit', 'value_type', 'mode'])).trim().toLowerCase();
      if (unit == 'percent' || unit == '%' || unit == 'pct') {
        percent = value;
      } else if (const ['multiplier', 'x', 'coefficient', 'coef', 'factor'].contains(unit) || code == 'region') {
        multiplier = value;
      } else if (value > 0 && value < 3 && value != value.roundToDouble()) {
        multiplier = value;
      } else {
        percent = value;
      }
    }
    return PriceModifier(
      code: code,
      key: key,
      label: _label(pick(d, ['label_$lang', 'label', 'title', 'display_name']), lang),
      percent: percent,
      multiplier: multiplier,
      amount: numOrNull(pick(d, const ['amount', 'delta', 'amount_delta'])),
      minYears: numOrNull(d['min_years']),
      maxYears: numOrNull(d['max_years']),
      years: numOrNull(pick(d, const ['years', 'experience_years'])),
    );
  }

  /// Ro'yxat yoki `{kod: qiymat}` ko'rinishidagi omillar ([lang] — nomlar tili).
  static List<PriceModifier> readAll(Object? v, {String lang = 'uz'}) {
    if (v is List) return [for (final x in v) _of(x, lang, '')].whereType<PriceModifier>().toList();
    if (v is Map) {
      return [for (final e in dict(v).entries) _of(e.value, lang, e.key)].whereType<PriceModifier>().toList();
    }
    return const [];
  }
}

/// Mijoz tanlagan qo'shimcha (`option_quote.breakdown[]`).
typedef PriceOptionLine = ({String label, num? percent, num amount});

/// Tezkor Himoya komissiyasi va advokatga tushadigan summa
/// (`financial_snapshot.commission`) — faqat advokat ko'radi.
typedef PriceCommission = ({num? percent, num platform, num net});

/// Buyurtma berilganda backend qayd etgan narx (`details.pricing_snapshot`,
/// `details.financial_snapshot`, `details.option_quote`). Hamma summa va
/// foiz — backendniki, ilova hech narsani qo'shmaydi va hisoblamaydi.
///
/// Web: `orderPricingOf` (`law/lib/services/marketplace.ts`).
class OrderPricing {
  const OrderPricing({
    required this.modifiersRaw,
    required this.selected,
    required this.finalPrice,
    required this.min,
    required this.max,
    required this.base,
    required this.capped,
    required this.commission,
    required this.options,
    required this.components,
    required this.historical,
  });

  /// Omillar — xom ko'rinishda ([PriceModifier.readAll] tilga qarab o'qiydi).
  final Object? modifiersRaw;

  /// Advokat belgilagan narx (`selected_price`).
  final num selected;

  /// Yakuniy narx (`final_price`, bo'lmasa `financial_snapshot.gross_amount`).
  final num finalPrice;
  final num min;
  final num max;
  final num base;

  /// Narx ruxsat etilgan yuqori chegaraga tushirilgan.
  final bool capped;
  final PriceCommission? commission;
  final List<PriceOptionLine> options;
  final List<PriceComponent> components;

  /// Eski buyurtma (o'qishda moslashtirilgan; o'sha paytdagi qoidalar saqlanmagan).
  final bool historical;

  List<PriceModifier> modifiers(String lang) =>
      PriceModifier.readAll(modifiersRaw, lang: lang).where((m) => m.matters).toList();

  /// Ko'rsatadigan narsa bormi.
  bool get shows =>
      finalPrice > 0 || components.isNotEmpty || commission != null || PriceModifier.readAll(modifiersRaw).isNotEmpty;

  /// Buyurtma qatoridan (`details` ichida yoki tepada); snapshot yo'q — null.
  static OrderPricing? of(Map<String, dynamic> d, Map<String, dynamic> details) {
    final p = dict(details['pricing_snapshot'] ?? d['pricing_snapshot']);
    final f = dict(details['financial_snapshot'] ?? d['financial_snapshot']);
    if (p.isEmpty && f.isEmpty) return null;
    final com = dict(f['commission']);
    final platform = uzs(com, const ['platform_amount']);
    final quote = dict(details['option_quote'] ?? d['option_quote']);
    final options = <PriceOptionLine>[
      for (final x in listOf(quote['breakdown']))
        (
          label: str(dict(x)['label'] ?? dict(x)['title']).trim(),
          percent: trimmed(dict(x)['adjustment_type']) == 'percent' ? _pct(dict(x)['value']) : null,
          amount: uzs(dict(x), const ['amount']),
        ),
    ].where((o) => o.label.isNotEmpty && o.amount != 0).toList();
    final finalOwn = uzs(p, const ['final_price']);
    final hasPercent = com['effective_percent'] != null && str(com['effective_percent']).trim().isNotEmpty;
    return OrderPricing(
      modifiersRaw: p['modifiers'],
      selected: uzs(p, const ['selected_price']),
      finalPrice: finalOwn != 0 ? finalOwn : uzs(f, const ['gross_amount']),
      min: uzs(p, const ['min_allowed']),
      max: uzs(p, const ['max_allowed']),
      base: uzs(p, const ['base_price', 'base']),
      capped: p['price_capped'] == true,
      commission: platform > 0 || hasPercent
          ? (percent: _pct(com['effective_percent']), platform: platform, net: uzs(com, const ['seller_net_amount']))
          : null,
      options: options,
      components: mapList(p['components'], PriceComponent.fromJson),
      historical: p['historical_policy_exact'] == false,
    );
  }
}

num? _pct(Object? v) {
  if (v == null || v is bool || (v is String && v.trim().isEmpty)) return null;
  return numOrNull(v);
}

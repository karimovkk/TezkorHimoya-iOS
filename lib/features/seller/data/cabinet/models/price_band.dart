import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_coefficient.dart';

/// Xizmat narxi chegarasi (`pricing_limits`, web `normLimits`). Butun so'm.
///
/// 2026-11-21 (MOBILE §9, FRONTEND §3): chegaralar faqat `min_allowed` va
/// `max_allowed` (hisoblangan narx; tavsiya ham shu). `max_price` /
/// `min_price` endi yo'q — o'qilmaydi va hech qachon yuborilmaydi.
///
/// 2026-11-23 (SERVICE_PRICING): narxni tizim hisoblaydi — [max] "Tizim
/// narxi" (`max_allowed` = `maximum_price` = `recommended_price`, shift),
/// [min] "Eng past narx (50%)" (`min_allowed` = `minimum_listing_price`).
/// Narxni oshirish yo'li: [potentialMax] (`potential_max_price` — hamma
/// koeffitsient bajarilsa), [coefficients] (`coefficients[]`, bo'lmasa
/// `growth_path[]`), [currentIncreasePercent] / [maxIncreasePercent].
/// Bular faqat sotuvchiga ko'rsatiladi.
class PriceBand {
  const PriceBand({
    required this.recommended,
    required this.min,
    required this.max,
    required this.base,
    required this.currency,
    this.modifiers = const [],
    this.potentialMax = 0,
    this.currentIncreasePercent,
    this.maxIncreasePercent,
    this.coefficients = const [],
  });

  final int recommended;
  final int min;
  final int max;
  final int? base;
  final String currency;

  /// Narxga ta'sir qilgan omillar (`pricing_limits.modifiers`, zaxirasi —
  /// `price_explanation[]`; web `readPriceModifiers`): hudud, tajriba va h.k.
  /// Bo'lmasa — bo'sh.
  final List<PriceModifier> modifiers;

  /// Hamma koeffitsient bajarilsa tizim narxi (`potential_max_price`; 0 —
  /// aytilmagan).
  final int potentialMax;

  /// Bajarilgan koeffitsientlar narxni necha foizga oshirgan (null — aytilmagan).
  final num? currentIncreasePercent;

  /// Hammasi bajarilsa necha foizga oshadi (null — aytilmagan).
  final num? maxIncreasePercent;

  /// Narxni oshiruvchi koeffitsientlar (`coefficients[]`, bo'lmasa `growth_path[]`).
  final List<PriceCoefficient> coefficients;

  /// Katalogda narx yo'q (eng yuqori narx 0).
  bool get isZero => max <= 0;

  /// Narxni oshirish mumkin: yuqoriroq tizim narxi yoki bajarilmagan
  /// koeffitsient bor.
  bool get canGrow => potentialMax > max || coefficients.any((c) => c.met == false);

  static const _maxKeys = ['max_allowed', 'maximum_price', 'recommended_price'];

  /// Chegara aniqlanmasa null.
  static PriceBand? fromJson(Object? raw) {
    final d = dict(raw);
    final max = uzs(d, _maxKeys);
    final min = uzs(d, const ['min_allowed', 'minimum_listing_price']);
    final currency = strOrNull(d['currency']) ?? 'UZS';
    if (max == 0 && _maxKeys.any(d.containsKey)) {
      return PriceBand(recommended: 0, min: 0, max: 0, base: 0, currency: currency);
    }
    if (max == 0 || min > max) return null;
    num? pct(String key) {
      final v = numOrNull(d[key]);
      return v != null && v >= 0 ? v : null;
    }

    final coefficients = PriceCoefficient.parseList(d['coefficients']);
    final explanation = d['price_explanation'];
    return PriceBand(
      recommended: uzs(d, const ['recommended_price', 'recommended', 'max_allowed', 'maximum_price']),
      min: min < 0 ? 0 : min,
      max: max,
      base: uzsOpt(d, const ['base_price', 'base_amount']),
      currency: currency,
      modifiers: PriceModifier.listOf(d['modifiers'] ?? (explanation is List ? explanation : null)),
      potentialMax: uzs(d, const ['potential_max_price']),
      currentIncreasePercent: pct('current_increase_percent'),
      maxIncreasePercent: pct('maximum_increase_percent'),
      coefficients: coefficients.isNotEmpty ? coefficients : PriceCoefficient.parseList(d['growth_path']),
    );
  }
}

/// Narxga ta'sir qiluvchi bitta omil (web `PriceModifier`, `modifierOf`):
/// kod (`region`, `experience`, …), backend nomi (bo'lsa), foiz yoki koeffitsient.
class PriceModifier {
  const PriceModifier({required this.code, required this.label, this.percent, this.multiplier, this.met});

  /// Taniqli kod (taxalluslar birlashtirilgan): `region`, `experience`,
  /// `seller_premium`, `client_rating_premium`, `sector_experience_premium`,
  /// `referral`, `discount` yoki boshqasi.
  final String code;

  /// Backend nomi (til bo'yicha) — bo'sh bo'lsa ilova o'z nomini qo'yadi.
  final String label;
  final num? percent;
  final num? multiplier;

  /// 2026-11-23 (`price_explanation[]` — `{code, label, percent, amount,
  /// met}`): omil hozir bajarilganmi; `false` — narxga qo'shilmagan.
  final bool? met;

  static const known = {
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
    'seller': 'seller_premium',
    'super_seller': 'seller_premium',
    'premium': 'seller_premium',
    'client_rating': 'client_rating_premium',
    'rating_premium': 'client_rating_premium',
    'rating': 'client_rating_premium',
    'sector': 'sector_experience_premium',
    'sector_experience': 'sector_experience_premium',
    'domain_premium': 'sector_experience_premium',
    'referral_discount': 'referral',
    'lawyer_experience': 'experience',
    'super_lawyer': 'seller_premium',
    'super_lawyer_coefficient': 'seller_premium',
  };

  static String codeOf(String raw) {
    final c = raw.trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');
    return _aliases[c] ?? c;
  }

  /// Hech narsani o'zgartirmaydi (×1, 0%) yoki bajarilmagan — "Narxga
  /// ta'sir" qatorida ko'rsatilmaydi.
  bool get neutral {
    if (met == false) return true;
    final p = percent;
    final m = multiplier;
    if (p != null && (code != 'region' || m == null)) return p == 0;
    if (m != null) return (m - 1).abs() < 0.0005;
    return true;
  }

  /// Ta'sir yozuvi: `+10%`, `−5%`, `×1.20` (web `modifierEffect`).
  String get effect {
    final p = percent;
    final m = multiplier;
    String trim(num n) {
      final r = (n * 10).round() / 10;
      return r == r.roundToDouble() ? '${r.round()}' : '$r';
    }

    if (p != null && (code != 'region' || m == null)) {
      return p > 0 ? '+${trim(p)}%' : (p < 0 ? '−${trim(-p)}%' : '0%');
    }
    if (m != null) return '×${m.toStringAsFixed(2)}';
    return '';
  }

  static PriceModifier? _of(Object? v, String hint, String lang) {
    if (v is String) return v.trim().isEmpty ? null : PriceModifier(code: codeOf(v), label: '');
    if (v is num && hint.isNotEmpty) {
      final code = codeOf(hint);
      final asMultiplier = code == 'region' || (v > 0 && v < 3 && v != v.roundToDouble());
      return PriceModifier(
        code: code,
        label: '',
        percent: asMultiplier ? null : v,
        multiplier: asMultiplier ? v : null,
      );
    }
    if (v is! Map) return null;
    final d = dict(v);
    final typeRaw = str(pick(d, const ['type', 'code', 'kind', 'modifier'])).trim();
    final keyRaw = str(pick(d, const ['key', 'region', 'region_key', 'tier'])).trim();
    var code = codeOf(
      typeRaw.isNotEmpty ? typeRaw : (hint.isNotEmpty ? hint : (keyRaw.isNotEmpty ? keyRaw : str(d['name']))),
    );
    final multiplier0 = numOrNull(pick(d, const ['multiplier', 'coefficient', 'coef', 'factor']));
    if (typeRaw.isEmpty && hint.isEmpty && keyRaw.isNotEmpty && !known.contains(code) && multiplier0 != null) {
      code = 'region';
    }
    if (code.isEmpty) return null;
    final rawLabel = pick(d, ['label_$lang', 'label', 'title', 'display_name']);
    final label = rawLabel is Map
        ? str(firstNonNull([dict(rawLabel)[lang], dict(rawLabel)['uz'], dict(rawLabel)['ru'], dict(rawLabel)['en']]))
              .trim()
        : str(rawLabel).trim();
    var percent = numOrNull(pick(d, const ['percent', 'percentage', 'pct', 'premium_percent']));
    var multiplier = multiplier0;
    final value = numOrNull(d['value']);
    if (percent == null && multiplier == null && value != null) {
      final unit = str(pick(d, const ['unit', 'value_type', 'mode'])).trim().toLowerCase();
      if (unit == 'percent' || unit == '%' || unit == 'pct') {
        percent = value;
      } else if (const {'multiplier', 'x', 'coefficient', 'coef', 'factor'}.contains(unit) || code == 'region') {
        multiplier = value;
      } else if (value > 0 && value < 3 && value != value.roundToDouble()) {
        multiplier = value;
      } else {
        percent = value;
      }
    }
    final met = d['met'];
    return PriceModifier(
      code: code,
      label: label,
      percent: percent,
      multiplier: multiplier,
      met: met is bool ? met : null,
    );
  }

  /// Ro'yxat yoki `{kod: qiymat}` lug'ati ([lang] — backend nomi uchun til).
  static List<PriceModifier> listOf(Object? raw, {String lang = 'uz'}) {
    if (raw is List) return raw.map((x) => _of(x, '', lang)).whereType<PriceModifier>().toList();
    if (raw is Map) {
      return dict(raw).entries.map((e) => _of(e.value, e.key, lang)).whereType<PriceModifier>().toList();
    }
    return const [];
  }
}

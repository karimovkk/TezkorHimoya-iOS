import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_band.dart';

/// Xizmatlar API xatosining turi (web `serviceErrorOf`).
enum ServiceErrorKind {
  range,
  belowMin,
  aboveMax,
  noPrice,
  advocateOnly,
  pendingAccount,
  forbidden,
  notFound,
  contact,
  rulesRequired,

  /// Tanlangan ixtiyoriy qoida bu xizmatga qo'shilmaydi (`rule_not_selectable`):
  /// sozlama qayta o'qiladi, tanlov tozalanadi.
  ruleNotSelectable,
  other,
}

final _belowMin = RegExp(r'^(seller_)?price_(below_min(imum)?|too_low|under_min(imum)?)$');
final _aboveMax = RegExp(r'^(seller_)?price_(above_max(imum)?|too_high|over_max(imum)?|exceeds_max(imum)?)$');

/// Xizmat saqlash xatosi: tur va (bo'lsa) narx chegarasi.
///
/// 2026-11-21 (MOBILE §9, FRONTEND §3): `PATCH …/configuration` narx
/// chegaradan chiqsa — `422 price_above_maximum` (`maximum_price` va
/// `pricing_limits`) yoki `422 price_below_minimum` (`minimum_listing_price`
/// va `pricing_limits`). Chegaralar avval o'sha summalardan (`detail`, tepada
/// yoki `context` da), keyin `pricing_limits` dan ([PriceBand]: `min_allowed`
/// / `max_allowed`) — ikkinchi chegara ham shundan to'ldiriladi (forma
/// "Ruxsat etilgan oraliq" ni ko'rsatsin). `max_price` o'qilmaydi.
class ServiceError {
  const ServiceError(
    this.kind, {
    this.min = 0,
    this.max = 0,
    this.error,
    this.missingRuleIds = const [],
    this.invalidRuleIds = const [],
    this.selectableRuleIds = const [],
    this.limits,
  });

  final ServiceErrorKind kind;
  final int min;
  final int max;

  /// Xatodagi to'liq `pricing_limits` (2026-11-23, SERVICE_PRICING §6: 422
  /// da chegaralar xato tanasidan yangilanadi — koeffitsientlar ham). Narx
  /// xatosi bo'lmasa yoki chegara kelmasa — null.
  final PriceBand? limits;

  /// Asl xato (umumiy matn uchun).
  final Object? error;

  /// [ServiceErrorKind.rulesRequired]: qabul qilinmagan qoidalar id lari
  /// (web `marketErrorInfo.missingRuleIds`: `missing_rule_ids`, `rule_ids`
  /// yoki `missing_rules` — `detail` ichida yoki tepada). Bo'lmasa — bo'sh.
  final List<String> missingRuleIds;

  /// [ServiceErrorKind.ruleNotSelectable]: qo'shib bo'lmaydigan qoidalar.
  final List<String> invalidRuleIds;

  /// [ServiceErrorKind.ruleNotSelectable]: hozir tanlash mumkin bo'lganlari
  /// (bo'sh — aytilmagan).
  final List<String> selectableRuleIds;

  static List<String> _idsOf(Object? v) {
    final out = <String>[];
    for (final x in listOf(v)) {
      final id = (x is String || x is num ? '$x' : str(firstNonNull([dict(x)['id'], dict(x)['rule_id']]))).trim();
      if (id.isNotEmpty && !out.contains(id)) out.add(id);
    }
    return out;
  }

  static List<String> _ruleIdsOf(ApiError e) {
    final detail = dict(e.data['detail']);
    for (final k in const ['missing_rule_ids', 'rule_ids', 'missing_rules']) {
      final v = detail[k] ?? e.data[k];
      if (v is! List) continue;
      return v
          .map((x) => x is String || x is num ? '$x' : str(firstNonNull([dict(x)['id'], dict(x)['rule_id']])))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return const [];
  }

  factory ServiceError.of(Object? e) {
    if (e is! ApiError) return ServiceError(ServiceErrorKind.other, error: e);
    final detail = dict(e.data['detail']);
    final code = (e.errorCode.isNotEmpty ? e.errorCode : str(firstNonNull([detail['code'], e.data['code']])))
        .trim()
        .toLowerCase();
    final ctx = {...dict(e.data['context']), ...dict(detail['context'])};
    // Xatodagi chegaralar (`pricing_limits`): `detail` da, tepada yoki `context` da.
    final band = PriceBand.fromJson(
      firstNonNull([detail['pricing_limits'], e.data['pricing_limits'], ctx['pricing_limits']]),
    );
    final bandMin = band == null || band.isZero ? 0 : band.min;
    final bandMax = band == null || band.isZero ? 0 : band.max;
    int amount(List<String> keys) {
      for (final src in [detail, e.data, ctx]) {
        final v = uzs(src, keys);
        if (v != 0) return v;
      }
      return 0;
    }

    // 2026-11-23: ikkala xatoda ham ikkala summa keladi (`minimum_listing_price`
    // va `maximum_price` — "same fields"); bo'lmasa `pricing_limits` dan.
    final errorBand = band == null || band.isZero ? null : band;
    if (_belowMin.hasMatch(code)) {
      final min = amount(const ['minimum_listing_price', 'minimum_price', 'minimum_allowed_price', 'min_allowed']);
      final max = amount(const ['maximum_price', 'max_allowed']);
      return ServiceError(
        ServiceErrorKind.belowMin,
        min: min != 0 ? min : bandMin,
        max: max != 0 ? max : bandMax,
        error: e,
        limits: errorBand,
      );
    }
    if (code == 'rule_not_selectable') {
      return ServiceError(
        ServiceErrorKind.ruleNotSelectable,
        error: e,
        invalidRuleIds: _idsOf(
          firstNonNull([detail['invalid_rule_ids'], ctx['invalid_rule_ids'], e.data['invalid_rule_ids']]),
        ),
        selectableRuleIds: _idsOf(
          firstNonNull([detail['selectable_rule_ids'], ctx['selectable_rule_ids'], e.data['selectable_rule_ids']]),
        ),
      );
    }
    if (_aboveMax.hasMatch(code)) {
      final max = amount(const ['maximum_price', 'max_allowed']);
      final min = amount(const ['minimum_listing_price', 'min_allowed']);
      return ServiceError(
        ServiceErrorKind.aboveMax,
        max: max != 0 ? max : bandMax,
        min: min != 0 ? min : bandMin,
        error: e,
        limits: errorBand,
      );
    }
    if (code == 'service_rules_acceptance_required') {
      return ServiceError(ServiceErrorKind.rulesRequired, error: e, missingRuleIds: _ruleIdsOf(e));
    }
    if (code == 'platform_contact_blocked' || code.contains('contact')) {
      return ServiceError(ServiceErrorKind.contact, error: e);
    }
    if (e.status == 422) {
      final limits = PriceBand.fromJson(
        firstNonNull([detail['pricing_limits'], detail['limits'], e.data['pricing_limits']]) ?? detail,
      );
      if (limits != null) {
        return ServiceError(
          limits.isZero ? ServiceErrorKind.noPrice : ServiceErrorKind.range,
          min: limits.min,
          max: limits.max,
          error: e,
        );
      }
      return ServiceError(ServiceErrorKind.other, error: e);
    }
    if (e.status == 400 && detail['advokat_only_services'] is List) {
      return ServiceError(ServiceErrorKind.advocateOnly, error: e);
    }
    if (e.status == 403) {
      return ServiceError(
        detail['account_status'] != null ? ServiceErrorKind.pendingAccount : ServiceErrorKind.forbidden,
        error: e,
      );
    }
    if (e.status == 404) return ServiceError(ServiceErrorKind.notFound, error: e);
    return ServiceError(ServiceErrorKind.other, error: e);
  }

  /// ESKI tanlovchi (`PUT /lawyers/me/services`) 422 javobidagi narx oralig'i:
  /// maydon xatolarida `min_allowed` va `max_allowed` (web `priceRangeOf`).
  /// Bo'lmasa null.
  static ({int min, int max})? legacyRangeOf(Object? e) {
    if (e is! ApiError || e.status != 422) return null;
    final f = e.fieldErrors;
    if (f['min_allowed'] == null || f['max_allowed'] == null) return null;
    return (min: numOf(f['min_allowed']).round(), max: numOf(f['max_allowed']).round());
  }
}

import '../network/api_error.dart';
import '../network/json_read.dart';

/// Shoshilinch yordam (SOS) daqiqalari — backend hisoblaydi, ilova faqat
/// o'qiydi (MOBILE 2026-11-21 §2, PART2 "Subscriptions and SOS").
///
/// Manba: `GET /clients/me` → `subscription.sos_usage`
/// `{"active": true, "limit_seconds": 1800, "used_seconds": 420,
/// "remaining_seconds": 1380, "reset_at": "…"}`. Qoida: tarif boshlangan
/// kundan har 30 kunda 30 daqiqa; faqat ilovadagi SOS qo'ng'irog'i sanaladi
/// (chat emas).
///
/// `core` da, chunki tariflar (`payments`) ham, SOS (`sos`) ham o'qiydi —
/// bo'limlar bir-birini import qilmaydi. Qolgan daqiqalar SOS sahifasida
/// ko'rsatilmaydi (egasi qarori); faqat tugaganda — yangilanish sanasi.
class SosUsage {
  const SosUsage({required this.active, this.limitSeconds, this.usedSeconds, this.remainingSeconds, this.resetAt});

  /// SOS shu obuna bilan ishlaydi (faol "Shaxsiy advokat" tarifi).
  final bool active;
  final int? limitSeconds;
  final int? usedSeconds;

  /// null — backend aytmagan (tugagan deb hisoblanmaydi).
  final int? remainingSeconds;

  /// Daqiqalar keyingi yangilanadigan vaqt.
  final DateTime? resetAt;

  /// Tarif faol, lekin daqiqalar tugagan: SOS sahifasida "daqiqalar tugadi"
  /// (tarif taklifi emas).
  bool get exhausted => active && remainingSeconds != null && remainingSeconds! <= 0;

  /// `subscription.sos_usage` obyekti. Bo'sh yoki obyekt emas — null (eski javob).
  static SosUsage? fromJson(Object? v) {
    if (v is! Map) return null;
    final d = dict(v);
    if (d.isEmpty) return null;
    return SosUsage(
      active: boolOf(d['active']),
      limitSeconds: numOrNull(d['limit_seconds'])?.round(),
      usedSeconds: numOrNull(d['used_seconds'])?.round(),
      remainingSeconds: numOrNull(d['remaining_seconds'])?.round(),
      resetAt: dateOf(pick(d, const ['reset_at', 'resets_at', 'next_reset_at'])),
    );
  }

  /// `GET /clients/me` javobidan (`subscription.sos_usage`).
  static SosUsage? ofProfile(Object? body) => fromJson(dict(dict(body)['subscription'])['sos_usage']);

  /// SOS daqiqalari tugagani haqidagi 402 (`POST /sos` yoki SOS qo'ng'irog'i):
  /// `{"code": "feature_limit_exhausted", "feature_key": "sos_call_minutes",
  /// "reset_at", "remaining_seconds"}` — `detail` ichida yoki javob tepasida
  /// (FRONTEND §9; qaysi biri — backend savoli). Boshqa xato (yoki boshqa
  /// imkoniyat limiti) — null.
  static SosUsage? fromLimitError(Object? error) {
    if (error is! ApiError || error.status != 402 || error.errorCode != limitExhaustedCode) return null;
    final detail = dict(error.data['detail']);
    Object? read(List<String> keys) => pick(detail, keys) ?? pick(error.data, keys);
    final feature = str(read(const ['feature_key'])).trim();
    if (feature.isNotEmpty && feature != featureKey) return null;
    return SosUsage(
      active: true,
      limitSeconds: numOrNull(read(const ['limit_seconds']))?.round(),
      usedSeconds: numOrNull(read(const ['used_seconds']))?.round(),
      remainingSeconds: numOrNull(read(const ['remaining_seconds']))?.round() ?? 0,
      resetAt: dateOf(read(const ['reset_at', 'resets_at', 'next_reset_at'])),
    );
  }

  /// `GET /subscriptions/me/features` dagi SOS imkoniyati kaliti.
  static const featureKey = 'sos_call_minutes';

  /// Limit tugaganda keladigan kod.
  static const limitExhaustedCode = 'feature_limit_exhausted';
}

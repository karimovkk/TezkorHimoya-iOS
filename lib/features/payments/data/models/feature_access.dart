import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Joriy obunadagi bitta imkoniyat va undan foydalanish
/// (`GET /subscriptions/me/features` `items[]`).
///
/// Cheklangan imkoniyat obuna boshlanganidan har 30 kunda yangilanadi;
/// `reset_at` (eski nomlari `resets_at`, `next_reset_at`) — backend aytgan
/// keyingi yangilanish. Ilova hech narsani o'zi sanamaydi. Web manbasi:
/// `law/lib/services/subscriptionContract.ts`.
///
/// SOS daqiqalari (`sos_call_minutes`, 2026-11-21): `limit`/`used`/`remaining`
/// daqiqada, `remaining_seconds` soniyada, `metered_by: sos_calls` — faqat
/// SOS qo'ng'iroqlari sanaladi. `/consume` hech qachon chaqirilmaydi (409).
class FeatureAccess {
  const FeatureAccess({
    required this.key,
    required this.titles,
    required this.mode,
    required this.allowed,
    this.limit,
    this.used,
    this.remaining,
    this.resetsAt,
    this.remainingSeconds,
    this.meteredBy = '',
  });

  final String key;

  /// Til → nom (`any` — tilsiz matn).
  final Map<String, String> titles;

  /// `unavailable` | `limited` | `unlimited`.
  final String mode;
  final bool allowed;
  final int? limit;
  final int? used;
  final int? remaining;
  final DateTime? resetsAt;

  /// Qolgan vaqt soniyada (SOS daqiqalari); null — backend bermagan.
  final int? remainingSeconds;

  /// Nimadan sanaladi (`sos_calls`); '' — oddiy hisob.
  final String meteredBy;

  bool get isUnlimited => mode == 'unlimited';
  bool get isLimited => mode == 'limited';

  /// Limit daqiqada (SOS qo'ng'irog'i vaqti).
  bool get isMinutes => key == 'sos_call_minutes' || meteredBy == 'sos_calls';

  /// Backend nomi joriy tilda ('' — yo'q).
  String titleFor(String lang) => titles[lang] ?? titles['any'] ?? titles['uz'] ?? '';

  factory FeatureAccess.fromJson(Object? v) {
    final f = dict(v);
    final mode = str(f['mode']);
    return FeatureAccess(
      key: str(f['feature_key']),
      titles: _titles(f['title'] ?? f['name']),
      mode: mode,
      allowed: f['allowed'] != false && mode != 'unavailable',
      limit: numOrNull(f['limit'])?.round(),
      used: numOrNull(f['used'])?.round(),
      remaining: numOrNull(f['remaining'])?.round(),
      resetsAt: dateOf(pickDefined(f, const ['reset_at', 'resets_at', 'next_reset_at'])),
      remainingSeconds: numOrNull(f['remaining_seconds'])?.round(),
      meteredBy: str(f['metered_by']).trim(),
    );
  }

  static Map<String, String> _titles(Object? v) {
    if (v is String) return v.isEmpty ? const {} : {'any': v};
    final out = <String, String>{};
    dict(v).forEach((k, x) {
      if (x is String && x.isNotEmpty) out[k] = x;
    });
    return out;
  }
}

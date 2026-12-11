import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Tarif funksiyasi: `GET /subscription-plans` → `functions[]` elementi.
///
/// `key` — `entitlements` dagi kalit bilan bir xil (`ai_requests`,
/// `manual_document_templates`, ...); nom `{uz, ru, en}` obyekt yoki oddiy
/// matn bo'lib keladi; `limit` — son (`unit`: `count`, `days`) yoki null
/// (`boolean` — cheklovsiz). Tarif kartasida imkoniyatlar ro'yxati
/// (`features`, `benefits`) bo'lmasa, yoqilgan funksiyalar nomi ko'rsatiladi.
class PlanFunction {
  const PlanFunction({required this.key, required this.titles, required this.enabled, this.limit, this.unit = ''});

  final String key;

  /// Til → nom (`''` — tilsiz matn).
  final Map<String, String> titles;

  /// `enabled` yo'q bo'lsa true.
  final bool enabled;
  final num? limit;
  final String unit;

  /// Joriy tildagi nom: til, keyin `uz`, keyin tilsiz matn ('' — nomsiz).
  String titleFor(String lang) => titles[lang] ?? titles['uz'] ?? titles[''] ?? '';

  factory PlanFunction.fromJson(Object? v) {
    final d = dict(v);
    return PlanFunction(
      key: str(d['key']),
      titles: _titles(d['title'] ?? d['name']),
      enabled: d['enabled'] != false,
      limit: numOrNull(d['limit']),
      unit: str(d['unit']),
    );
  }

  static Map<String, String> _titles(Object? v) {
    if (v is Map) {
      final out = <String, String>{};
      dict(v).forEach((k, x) {
        final s = strOrNull(x);
        if (s != null) out[k] = s;
      });
      return out;
    }
    final s = strOrNull(v);
    return s == null ? const {} : {'': s};
  }
}

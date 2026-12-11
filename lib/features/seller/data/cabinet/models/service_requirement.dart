import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Yuqori narxni ochish mezoni (web `PriceRequirement`,
/// `marketRuntime.ts requirementOf`) — backend o'lchagan holat bilan.
///
/// [current] va [required] — son, `bool`, matn yoki nomlangan qiymatlar
/// lug'ati (aralash mezon). [anyOf] — muqobil variantlar (bittasi bajarilsa
/// yetadi). [met] va [progress] (0–100) — backendning o'z hukmi: ilova ularni
/// hisoblamaydi.
class PriceRequirement {
  const PriceRequirement({
    required this.key,
    required this.label,
    required this.current,
    required this.required,
    required this.anyOf,
    required this.unit,
    required this.met,
    required this.progress,
    required this.note,
  });

  final String key;

  /// Backend nomi; bo'sh bo'lsa ilova [key] bo'yicha o'z nomini qo'yadi.
  final String label;
  final Object? current;
  final Object? required;
  final List<Map<String, dynamic>>? anyOf;
  final String unit;

  /// Bajarilgan (true), bajarilmagan (false) yoki hisoblanmagan (null).
  final bool? met;

  /// Backend foizi (o'zgartirilmaydi); chiziq uchun 0–100 oralig'ida qisiladi.
  final num? progress;
  final String note;

  /// Chiziq uchun 0..1 (yo'q — null).
  double? get bar => progress == null ? null : (progress!.clamp(0, 100) / 100).toDouble();

  static Object? _value(Object? x) {
    if (x is bool) return x;
    if (x is Map) return dict(x);
    if (x is String && x.trim().isNotEmpty && num.tryParse(x.trim()) == null) return x.trim();
    return numOrNull(x);
  }

  /// Kalit ham, nom ham bo'lmasa — null.
  static PriceRequirement? fromJson(Object? v) {
    final d = dict(v);
    final key = str(pick(d, const ['key', 'code', 'criterion', 'type'])).trim();
    final label = str(pick(d, const ['label', 'title', 'name'])).trim();
    if (key.isEmpty && label.isEmpty) return null;
    final required = _value(pick(d, const ['required', 'required_value', 'target', 'minimum']));
    final alts = required is Map ? dict(required)['any_of'] : null;
    final met = firstBool(d, const ['met', 'satisfied', 'passed', 'is_met']);
    return PriceRequirement(
      key: key,
      label: label,
      current: _value(pick(d, const ['current', 'current_value', 'actual', 'value'])),
      required: required,
      anyOf: alts is List ? alts.map(dict).where((a) => a.isNotEmpty).toList() : null,
      unit: str(d['unit']).trim(),
      met: met,
      progress: numOrNull(pick(d, const ['progress_percent', 'progress', 'percent'])),
      note: str(pick(d, const ['text', 'message', 'hint', 'description'])).trim(),
    );
  }

  /// Birinchi `bool` qiymat (web `boolOrNull(a ?? b ?? …)`: birinchi
  /// null bo'lmagani bool bo'lsagina).
  static bool? firstBool(Map<String, dynamic> d, List<String> keys) {
    for (final k in keys) {
      final v = d[k];
      if (v != null) return v is bool ? v : null;
    }
    return null;
  }

  /// Birinchi bo'sh bo'lmagan ro'yxat (yoki `{items: [...]}`) — mezonlar.
  static List<PriceRequirement> listOf(List<Object?> sources) {
    for (final s in sources) {
      final list = s is List ? s : (dict(s)['items'] is List ? dict(s)['items'] as List : null);
      if (list == null || list.isEmpty) continue;
      final out = list.map(fromJson).whereType<PriceRequirement>().toList();
      if (out.isNotEmpty) return out;
    }
    return const [];
  }
}

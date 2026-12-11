import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Narxni oshiruvchi bitta koeffitsient (2026-11-23, SERVICE_PRICING §2):
/// `pricing_limits.coefficients[]` — `{id, title, criterion_type, operator,
/// current, threshold, increase_percent, met}`. `growth_path[]` ham shu
/// shaklda o'qiladi (bo'lagi matn bo'lsa — faqat nomi).
///
/// Hukm ([met]) va foiz ([increasePercent]) backenddan keladi: ilova ularni
/// hisoblamaydi, faqat ko'rsatadi. Faqat sotuvchiga ko'rsatiladi (mijoz
/// sahifalarida hech qachon).
class PriceCoefficient {
  const PriceCoefficient({
    required this.id,
    required this.title,
    required this.criterionType,
    required this.operator,
    required this.current,
    required this.threshold,
    required this.increasePercent,
    required this.met,
  });

  final String id;

  /// Backend nomi (bo'sh bo'lsa ilova [criterionType] bo'yicha nom qo'yadi).
  final String title;
  final String criterionType;
  final String operator;

  /// Hozirgi qiymat: son, `bool`, matn yoki null.
  final Object? current;

  /// Kerakli qiymat: son, `bool`, matn yoki null.
  final Object? threshold;

  /// Bajarilsa narx necha foizga oshadi (null — aytilmagan).
  final num? increasePercent;

  /// Bajarilgan (true), bajarilmagan (false) yoki hisoblanmagan (null).
  final bool? met;

  static Object? _value(Object? x) {
    if (x is bool) return x;
    if (x is String && x.trim().isNotEmpty && num.tryParse(x.trim()) == null) return x.trim();
    return numOrNull(x);
  }

  /// Nomi ham, mezoni ham bo'lmasa — null.
  static PriceCoefficient? fromJson(Object? v) {
    if (v is String) {
      final t = v.trim();
      return t.isEmpty
          ? null
          : PriceCoefficient(
              id: '',
              title: t,
              criterionType: '',
              operator: '',
              current: null,
              threshold: null,
              increasePercent: null,
              met: null,
            );
    }
    final d = dict(v);
    final title = str(pick(d, const ['title', 'label', 'name'])).trim();
    final criterion = str(pick(d, const ['criterion_type', 'criterion', 'type', 'key', 'code'])).trim();
    if (title.isEmpty && criterion.isEmpty) return null;
    final met = d['met'];
    return PriceCoefficient(
      id: str(pick(d, const ['id', 'coefficient_id'])).trim(),
      title: title,
      criterionType: criterion,
      operator: str(d['operator']).trim(),
      current: _value(pick(d, const ['current', 'current_value', 'value'])),
      threshold: _value(pick(d, const ['threshold', 'required', 'target'])),
      increasePercent: numOrNull(pick(d, const ['increase_percent', 'percent'])),
      met: met is bool ? met : null,
    );
  }

  /// Ro'yxat (`coefficients`, `growth_path`); bo'lmasa — bo'sh.
  static List<PriceCoefficient> parseList(Object? raw) =>
      listOf(raw).map(fromJson).whereType<PriceCoefficient>().toList();
}

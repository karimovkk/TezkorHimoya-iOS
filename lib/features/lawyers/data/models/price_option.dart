import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Xizmatning qo'shimcha narx opsiyasi.
///
/// Web: `law/lib/services/priceOptions.ts` → `normOption`.
class PriceOption {
  const PriceOption({
    required this.id,
    required this.label,
    required this.description,
    required this.adjustmentType,
    required this.value,
    required this.sortOrder,
  });

  final String id;
  final String label;
  final String description;

  /// `fixed` (standart) yoki `percent`.
  final String adjustmentType;

  /// `fixed` — so'm, `percent` — foiz.
  final num value;
  final num sortOrder;

  bool get isPercent => adjustmentType == 'percent';

  /// [index] — ro'yxatdagi o'rni (`sort_order` bo'lmasa `index + 1`).
  factory PriceOption.fromJson(Map<String, dynamic> j, int index) => PriceOption(
        id: str(j['id'] ?? j['option_id'] ?? j['key']),
        label: str(j['label'] ?? j['title'] ?? j['name']),
        description: str(j['description']),
        adjustmentType: str(j['adjustment_type'] ?? j['type'], 'fixed').toLowerCase(),
        value: numOf(j['value'] ?? j['amount']),
        sortOrder: numOf(j['sort_order'], index + 1),
      );
}

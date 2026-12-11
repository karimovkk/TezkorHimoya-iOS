import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Xizmat yoki paketning qo'shimcha narx opsiyasi.
///
/// Web: `normOption` (`law/lib/services/priceOptions.ts`).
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

  /// `fixed` (so'm) yoki `percent`.
  final String adjustmentType;
  final num value;
  final num sortOrder;

  factory PriceOption.fromJson(Map<String, dynamic> d, [int index = 0]) {
    final type = str(d['adjustment_type'] ?? d['type']).toLowerCase();
    return PriceOption(
      id: str(d['id'] ?? d['option_id'] ?? d['key']),
      label: str(d['label'] ?? d['title'] ?? d['name']),
      description: str(d['description']),
      adjustmentType: type.isNotEmpty ? type : 'fixed',
      value: numOf(d['value'] ?? d['amount']),
      sortOrder: numOf(d['sort_order'], index + 1),
    );
  }
}

import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_json.dart';

/// Narx hisobining bir qatori (tanlangan opsiya qo'shimchasi).
///
/// Web: `priceOptions.ts` → `normLine`.
class QuoteLine {
  const QuoteLine({
    required this.id,
    required this.label,
    required this.adjustmentType,
    required this.value,
    required this.amount,
  });

  final String id;
  final String label;
  final String adjustmentType;
  final num value;

  /// Qo'shimcha summa (so'm).
  final num amount;

  factory QuoteLine.fromJson(Map<String, dynamic> j) => QuoteLine(
        id: str(j['option_id'] ?? j['id'] ?? j['key']),
        label: str(j['label'] ?? j['title'] ?? j['name'] ?? j['description']),
        adjustmentType: str(j['adjustment_type'] ?? j['type']).toLowerCase(),
        value: numOf(j['value']),
        amount: uzs(j, const ['amount', 'price', 'delta']),
      );
}

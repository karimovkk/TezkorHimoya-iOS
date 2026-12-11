import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// Narx hisobining bir qatori (tanlangan opsiya va uning summasi).
///
/// Web: `normLine` (`priceOptions.ts`).
class QuoteLine {
  const QuoteLine({required this.id, required this.label, required this.amount});

  final String id;
  final String label;

  /// So'm.
  final num amount;

  factory QuoteLine.fromJson(Map<String, dynamic> d) => QuoteLine(
    id: str(d['option_id'] ?? d['id'] ?? d['key']),
    label: str(d['label'] ?? d['title'] ?? d['name'] ?? d['description']),
    amount: uzs(d, const ['amount', 'price', 'delta']),
  );
}

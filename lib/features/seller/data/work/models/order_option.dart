import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// Buyurtmada tanlangan qo'shimcha opsiya.
///
/// Web: `normOrderOption` (`law/lib/services/marketplace.ts`).
class OrderOption {
  const OrderOption({required this.id, required this.label, required this.amount});

  final String id;
  final String label;

  /// So'm.
  final num amount;

  factory OrderOption.fromJson(Map<String, dynamic> d) => OrderOption(
    id: str(d['id'] ?? d['option_id']),
    label: str(d['label'] ?? d['title'] ?? d['name']),
    amount: uzs(d, const ['amount', 'price', 'value']),
  );
}

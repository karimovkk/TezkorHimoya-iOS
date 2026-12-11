import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/orders/data/order_text.dart';

/// Buyurtmada tanlangan qo'shimcha opsiya.
///
/// Web: `normOrderOption` (`law/lib/services/marketplace.ts`).
class OrderOption {
  const OrderOption({required this.id, required this.label, required this.amount});

  final String id;
  final String label;

  /// Butun so'm.
  final num amount;

  factory OrderOption.fromJson(Map<String, dynamic> j) => OrderOption(
        id: str(j['id'] ?? j['option_id']),
        label: str(j['label'] ?? j['title'] ?? j['name']),
        amount: uzs(j, const ['amount', 'price', 'value']),
      );

  /// Id yoki nomi bor opsiyalar.
  static List<OrderOption> listFromJson(Object? v) =>
      mapList(v, OrderOption.fromJson).where((o) => o.id.isNotEmpty || o.label.isNotEmpty).toList();
}

import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_json.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/price_option.dart';

/// Narx opsiyalari bo'limi.
///
/// Web: `priceOptions.ts` → `normSection`.
class PriceOptionSection {
  const PriceOptionSection({
    required this.id,
    required this.title,
    required this.description,
    required this.sortOrder,
    required this.options,
  });

  final String id;
  final String title;
  final String description;
  final num sortOrder;

  /// `id` si bor opsiyalar, `sort_order` bo'yicha.
  final List<PriceOption> options;

  factory PriceOptionSection.fromJson(Map<String, dynamic> j, int index) {
    final raw = listOf(j['options']);
    final options = [
      for (var i = 0; i < raw.length; i++)
        if (raw[i] is Map) PriceOption.fromJson(dict(raw[i]), i),
    ].where((o) => o.id.isNotEmpty);
    final id = str(j['id'] ?? j['key']);
    return PriceOptionSection(
      id: id.isNotEmpty ? id : 's$index',
      title: str(j['title'] ?? j['label']),
      description: str(j['description']),
      sortOrder: numOf(j['sort_order'], index + 1),
      options: stableSorted(options, (a, b) => a.sortOrder.compareTo(b.sortOrder)),
    );
  }
}

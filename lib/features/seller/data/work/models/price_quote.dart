import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/quote_line.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// Tanlangan opsiyalar bilan narx (`POST …/quote`).
///
/// Web: `normQuote` (`priceOptions.ts`).
class PriceQuote {
  const PriceQuote({required this.basePrice, required this.totalPrice, required this.breakdown});

  final num basePrice;
  final num totalPrice;
  final List<QuoteLine> breakdown;

  factory PriceQuote.fromJson(Map<String, dynamic> root) {
    final q = dict(root['quote']).isNotEmpty ? dict(root['quote']) : root;
    final base = uzs(q, const ['base_price', 'price']);
    final total = uzs(q, const ['total_price', 'total', 'amount']);
    return PriceQuote(
      basePrice: base,
      totalPrice: total != 0 ? total : base,
      breakdown: mapList(
        q['breakdown'] ?? q['lines'] ?? q['items'],
        QuoteLine.fromJson,
      ).where((l) => l.label.isNotEmpty || l.amount != 0).toList(),
    );
  }
}

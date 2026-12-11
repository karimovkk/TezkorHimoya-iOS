import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_json.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/quote_line.dart';

/// `POST /marketplace/services/{serviceId}/quote` javobi (`quote{...}` yoki ildiz).
///
/// Web: `priceOptions.ts` → `normQuote`.
class PriceQuote {
  const PriceQuote({
    required this.basePrice,
    required this.totalPrice,
    required this.currency,
    required this.breakdown,
    required this.selectedOptionIds,
  });

  final num basePrice;

  /// Yakuniy narx (bo'lmasa asosiy narx).
  final num totalPrice;
  final String currency;
  final List<QuoteLine> breakdown;
  final List<String> selectedOptionIds;

  /// [ids] — so'ralgan opsiyalar (javobda `selected_option_ids` bo'lmasa).
  factory PriceQuote.fromJson(Object? body, {required List<String> ids}) {
    final root = dict(body);
    final q = dict(root['quote']).isNotEmpty ? dict(root['quote']) : root;
    final base = uzs(q, const ['base_price', 'price']);
    final echoed = listOf(q['selected_option_ids']).map((x) => str(x)).where((s) => s.isNotEmpty).toList();
    return PriceQuote(
      basePrice: base,
      totalPrice: orNum(uzs(q, const ['total_price', 'total', 'amount']), base),
      currency: strOrNull(q['currency']) ?? 'UZS',
      breakdown: mapList(q['breakdown'] ?? q['lines'] ?? q['items'], QuoteLine.fromJson)
          .where((l) => l.label.isNotEmpty || l.amount != 0)
          .toList(),
      selectedOptionIds: echoed.isNotEmpty ? echoed : ids,
    );
  }
}

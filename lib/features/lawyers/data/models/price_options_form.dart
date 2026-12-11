import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_json.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/price_option_section.dart';

/// `GET /marketplace/services/{serviceId}/price-options`.
///
/// 404 — opsiyalar yo'q (repository `null` qaytaradi).
/// Web: `priceOptions.ts` → `normPriceOptions`.
class PriceOptionsForm {
  const PriceOptionsForm({
    required this.targetType,
    required this.targetId,
    required this.basePrice,
    required this.currency,
    required this.allOptional,
    required this.sections,
  });

  final String targetType;
  final String targetId;
  final num basePrice;
  final String currency;
  final bool allOptional;

  /// Opsiyasi bor bo'limlar, `sort_order` bo'yicha.
  final List<PriceOptionSection> sections;

  /// Hamma opsiya ID'lari (eskirgan tanlovni tozalash uchun).
  Set<String> get optionIds => {for (final s in sections) for (final o in s.options) o.id};

  factory PriceOptionsForm.fromJson(Object? body, {required String targetId}) {
    final j = dict(body);
    final raw = listOf(j['sections']);
    final sections = [
      for (var i = 0; i < raw.length; i++)
        if (raw[i] is Map) PriceOptionSection.fromJson(dict(raw[i]), i),
    ].where((s) => s.options.isNotEmpty);
    return PriceOptionsForm(
      targetType: strOrNull(j['target_type']) ?? 'service',
      targetId: strOrNull(j['target_id']) ?? targetId,
      basePrice: uzs(j, const ['base_price', 'price']),
      currency: strOrNull(j['currency']) ?? 'UZS',
      allOptional: j['all_optional'] != false,
      sections: stableSorted(sections, (a, b) => a.sortOrder.compareTo(b.sortOrder)),
    );
  }
}

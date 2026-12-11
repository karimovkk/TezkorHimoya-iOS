import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/price_option.dart';

/// Opsiyalar bo'limi (`GET /marketplace/services/{id}/price-options`
/// yoki paket uchun).
///
/// Web: `normSection`, `normPriceOptions` (`priceOptions.ts`).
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
  final List<PriceOption> options;

  factory PriceOptionSection.fromJson(Map<String, dynamic> d, [int index = 0]) {
    final raw = listOf(d['options']);
    final options = [
      for (var i = 0; i < raw.length; i++)
        if (raw[i] is Map) PriceOption.fromJson(dict(raw[i]), i),
    ].where((o) => o.id.isNotEmpty).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final id = str(d['id'] ?? d['key']);
    return PriceOptionSection(
      id: id.isNotEmpty ? id : 's$index',
      title: str(d['title'] ?? d['label']),
      description: str(d['description']),
      sortOrder: numOf(d['sort_order'], index + 1),
      options: options,
    );
  }

  /// Javobdagi bo'limlar (opsiyasizlari tashlanadi, tartiblanadi).
  static List<PriceOptionSection> listOfBody(Object? body) {
    final raw = listOf(dict(body)['sections']);
    return [
      for (var i = 0; i < raw.length; i++)
        if (raw[i] is Map) PriceOptionSection.fromJson(dict(raw[i]), i),
    ].where((s) => s.options.isNotEmpty).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }
}

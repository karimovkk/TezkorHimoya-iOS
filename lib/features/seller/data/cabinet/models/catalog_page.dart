import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_item.dart';

/// Katalogning bir sahifasi (web `getSellerCatalogPage`).
class CatalogPage {
  const CatalogPage({required this.items, required this.total, required this.hasMore, required this.offset});

  final List<CatalogItem> items;

  /// Jami (server bermasa null).
  final int? total;
  final bool hasMore;
  final int offset;

  factory CatalogPage.fromJson(Object? body, {required int offset, required int limit}) {
    final d = dict(body);
    final rows = listFrom(body, const ['items', 'services', 'data']);
    final items = mapList(rows, CatalogItem.fromJson).where((x) => x.service.id.isNotEmpty).toList();
    final totalRaw = d['total'] ?? d['total_count'];
    final total = totalRaw is num || (totalRaw is String && totalRaw.trim().isNotEmpty) ? intOf(totalRaw) : null;
    final count = d['count'] == null ? -1 : intOf(d['count'], -1);
    final bool hasMore;
    if (d['has_more'] is bool) {
      hasMore = d['has_more'] as bool;
    } else if (total != null) {
      hasMore = offset + rows.length < total;
    } else {
      hasMore = count > offset + rows.length || rows.length >= limit;
    }
    return CatalogPage(
      items: items,
      total: total ?? (count > rows.length ? count : null),
      hasMore: hasMore,
      offset: offset,
    );
  }
}

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_item.dart';

/// Katalogdan xizmat tanlash holati: qidiruv, toifa va sahifalar.
class CatalogState {
  const CatalogState({
    this.query = '',
    this.categoryId = '',
    this.items = const [],
    this.hasMore = false,
    this.total,
    this.loadingMore = false,
  });

  final String query;

  /// '' — barcha toifalar.
  final String categoryId;
  final List<CatalogItem> items;
  final bool hasMore;
  final int? total;
  final bool loadingMore;

  CatalogState copyWith({List<CatalogItem>? items, bool? hasMore, int? total, bool? loadingMore}) => CatalogState(
        query: query,
        categoryId: categoryId,
        items: items ?? this.items,
        hasMore: hasMore ?? this.hasMore,
        total: total ?? this.total,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}

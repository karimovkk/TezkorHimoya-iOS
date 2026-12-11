import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';

/// Xizmat katalogi toifasi (`/lawyers/me/services/catalog/categories`,
/// web `normCatalogCategory`).
class CatalogCategory {
  const CatalogCategory({
    required this.id,
    required this.title,
    required this.parentId,
    required this.count,
    required this.selected,
    required this.children,
    this.slug = '',
  });

  final String id;
  final String title;

  /// Belgi kaliti shundan ([ServiceGlyphKeys]); '' — nomdan.
  final String slug;
  final String parentId;

  /// Xizmatlar soni (ichki bo'limlar bilan).
  final int count;

  /// Sotuvchi qo'shgan xizmatlar soni.
  final int selected;
  final List<CatalogCategory> children;

  factory CatalogCategory.fromJson(Map<String, dynamic> j) {
    String text(Object? v) => v is String || v is num ? '$v'.trim() : '';
    final direct = intOf(j['direct_services_count']);
    final directSelected = intOf(j['direct_selected_count']);
    final title = text(firstNonNull([j['title'], j['label'], j['name']]));
    return CatalogCategory(
      id: text(firstNonNull([j['id'], j['value']])),
      title: title.isNotEmpty ? title : text(j['slug']),
      parentId: text(j['parent_id']),
      count: j['services_count'] == null ? direct : intOf(j['services_count'], direct),
      selected: j['selected_count'] == null ? directSelected : intOf(j['selected_count'], directSelected),
      children: mapList(j['children'], CatalogCategory.fromJson).where((c) => c.id.isNotEmpty).toList(),
      slug: text(j['slug']),
    );
  }

  /// Daraxtni tekis ro'yxatga aylantiradi (chuqurlik bilan).
  static List<(CatalogCategory, int)> flatten(List<CatalogCategory> roots, [int depth = 0]) => [
    for (final c in roots) ...[(c, depth), ...flatten(c.children, depth + 1)],
  ];
}

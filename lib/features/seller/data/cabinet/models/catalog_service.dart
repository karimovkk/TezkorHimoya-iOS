import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';

/// Katalogdagi xizmat (web `backend.ts` `normService`).
class CatalogService {
  const CatalogService({
    required this.id,
    required this.titleUz,
    required this.titleRu,
    this.titleCyrl = '',
    required this.title,
    required this.name,
    required this.slug,
    required this.categoryId,
    required this.categoryTitle,
    required this.price,
    required this.isActive,
    required this.catalogCode,
    required this.advokatRequired,
    required this.documentTemplateId,
    this.description = '',
  });

  final String id;
  final String titleUz;
  final String titleRu;

  /// Backend bergan kirill nomi (`title_uz_cyrl`) — kirill interfeysda
  /// avtomatik o'girilgan nomdan ustun ('' — yo'q).
  final String titleCyrl;
  final String title;
  final String name;
  final String slug;
  final String categoryId;
  final String categoryTitle;

  /// Katalog narxi, butun so'm (`standard_price` yoki `base_price`); yo'q — null.
  final int? price;
  final bool isActive;
  final String catalogCode;
  final bool advokatRequired;

  /// Hujjat shabloni (bunday xizmat sotuvchi taklif qiladigan xizmat emas).
  final String documentTemplateId;

  /// Katalog tavsifi (backend matni); '' — yo'q.
  final String description;

  factory CatalogService.fromJson(Map<String, dynamic> j) => CatalogService(
    id: str(j['id']).trim(),
    titleUz: str(j['title_uz_latn']).trim(),
    titleRu: str(j['title_ru']).trim(),
    titleCyrl: str(j['title_uz_cyrl']).trim(),
    title: str(j['title']).trim(),
    name: str(j['name']).trim(),
    slug: str(j['slug']).trim(),
    categoryId: str(firstNonNull([j['category_id'], j['categoryId']])).trim(),
    categoryTitle: str(j['category_title']).trim(),
    price: uzsOpt(j, const ['standard_price', 'base_price']),
    isActive: j['is_active'] != false,
    catalogCode: str(j['catalog_code']).trim(),
    advokatRequired: boolOf(j['advokat_required']),
    documentTemplateId: str(j['document_template_id']).trim(),
    description: str(firstNonNull([j['description'], j['description_uz_latn']])).trim(),
  );

  /// Joriy til bo'yicha nom (ru → `title_ru`, aks holda `title_uz_latn`).
  String nameFor(String lang) {
    final byLocale = lang == 'ru' ? titleRu : titleUz;
    final raw = byLocale.isNotEmpty ? byLocale : (title.isNotEmpty ? title : name);
    final clean = cleanDocTitle(raw);
    return clean.isNotEmpty ? clean : raw;
  }

  /// Faqat advokat ko'rsata oladigan xizmat: `advokat_required` yoki slug /
  /// katalog kodi `criminal-` / `administrative-` bilan boshlanadi.
  bool get advocateOnly {
    if (advokatRequired) return true;
    for (final k in [slug.toLowerCase(), catalogCode.toLowerCase()]) {
      if (k.startsWith('criminal-') || k.startsWith('administrative-')) return true;
    }
    return false;
  }
}

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_service.dart';

/// Eski xizmat tanlovchi holati: katalog va saqlangan tanlov.
class LegacyServicesState {
  const LegacyServicesState({required this.catalog, required this.selected});

  /// Hujjat shablonlarisiz katalog.
  final List<CatalogService> catalog;

  /// Serverdagi tanlangan xizmatlar.
  final List<String> selected;

  /// Katalog narxi bo'yicha ruxsat etilgan oraliq: tavsiyaning 70–100 %.
  /// Katalogda narx bo'lmasa null.
  ({int min, int max})? bandOf(String serviceId) {
    for (final s in catalog) {
      if (s.id == serviceId) {
        final base = s.price ?? 0;
        return base > 0 ? (min: (base * 0.7).round(), max: base) : null;
      }
    }
    return null;
  }
}

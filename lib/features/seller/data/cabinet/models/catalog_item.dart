import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_pricing.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_service.dart';

/// `GET /lawyers/me/services/catalog` elementi (web `normCatalogItem`).
/// Xizmat maydonlari tekis yoki `service` ichida keladi.
class CatalogItem {
  const CatalogItem({
    required this.service,
    required this.selected,
    required this.status,
    required this.selectedPrice,
    required this.selectable,
    required this.lockReason,
    required this.pricing,
  });

  final CatalogService service;

  /// Allaqachon sotuvchi ro'yxatida.
  final bool selected;
  final String status;
  final int selectedPrice;
  final bool selectable;

  /// Tanlab bo'lmasa — sabab (server matni).
  final String lockReason;
  final CatalogPricing? pricing;

  factory CatalogItem.fromJson(Map<String, dynamic> j) {
    final inner = dict(j['service']);
    final nested = inner.isNotEmpty;
    final base = CatalogService.fromJson(nested ? {...j, ...inner} : j);
    final id = (nested ? strOrNull(inner['id']) : null) ?? strOrNull(j['service_id']) ?? base.id;
    final lock = j['lock_reason'];
    final lockText = lock is String
        ? lock.trim()
        : str(firstNonNull([dict(lock)['message'], dict(lock)['text'], dict(lock)['title']])).trim();
    return CatalogItem(
      service: CatalogService.fromJson({
        ...(nested ? {...j, ...inner} : j),
        'id': id,
      }),
      selected: j['selected'] == true,
      status: str(j['selection_status']).trim().toLowerCase(),
      selectedPrice: uzs(j, const ['selected_price']),
      selectable: j['selectable'] != false,
      lockReason: lockText,
      pricing: CatalogPricing.fromJson(j['pricing_limits']),
    );
  }
}

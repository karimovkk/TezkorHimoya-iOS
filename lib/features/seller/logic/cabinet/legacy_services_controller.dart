import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_service.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/cabinet_providers.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/legacy_services_state.dart';

/// ESKI xizmat tanlovchi (`GET/PUT /lawyers/me/services`) — faqat
/// tasdiqlanmagan yurist uchun. Katalog `GET /services` dan.
final legacyServicesProvider = AsyncNotifierProvider.autoDispose<LegacyServicesController, LegacyServicesState>(
  LegacyServicesController.new,
);

class LegacyServicesController extends AsyncNotifier<LegacyServicesState> {
  @override
  Future<LegacyServicesState> build() async {
    final repo = ref.read(sellerServicesRepositoryProvider);
    // Future.wait asl xatoni (ApiError) qaytaradi — ekranda to'g'ri matn chiqadi.
    final results = await Future.wait<Object>([repo.allServices(), repo.legacySelected()]);
    return LegacyServicesState(catalog: results[0] as List<CatalogService>, selected: results[1] as List<String>);
  }

  /// Tanlovni saqlaydi. [prices] — faqat kiritilgan narxlar (so'm).
  Future<void> save(List<String> serviceIds, Map<String, int> prices) async {
    await ref.read(sellerServicesRepositoryProvider).legacySave(serviceIds, prices);
    final current = state.value;
    if (ref.mounted && current != null) {
      state = AsyncData(LegacyServicesState(catalog: current.catalog, selected: serviceIds));
    }
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_category.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_passport.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_services.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/cabinet_providers.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/catalog_state.dart';

/// Xizmat katalogi toifalari (`GET /lawyers/me/services/catalog/categories`).
final catalogCategoriesProvider = FutureProvider.autoDispose<List<CatalogCategory>>(
  (ref) => ref.read(sellerServicesRepositoryProvider).catalogCategories(),
);

/// Katalogdan xizmat tanlash: qidiruv (`q`), toifa va "yana yuklash".
final catalogProvider = AsyncNotifierProvider.autoDispose<CatalogController, CatalogState>(CatalogController.new);

/// Tashkilot egasi rejimida a'zo uchun katalog (`target_user_id`, `organization_id`).
final memberCatalogProvider = AsyncNotifierProvider.autoDispose.family<CatalogController, CatalogState, ServiceScope>(
  CatalogController.new,
);

/// [scope] bo'yicha katalog: o'zimniki — [catalogProvider], a'zoniki — [memberCatalogProvider].
AsyncNotifierProvider<CatalogController, CatalogState> catalogProviderFor(ServiceScope scope) =>
    scope.isMe ? catalogProvider : memberCatalogProvider(scope);

/// Egasi rejimida a'zo uchun katalog toifalari.
final memberCatalogCategoriesProvider = FutureProvider.autoDispose.family<List<CatalogCategory>, ServiceScope>(
  (ref, scope) => ref.read(sellerServicesRepositoryProvider).catalogCategories(scope: scope),
);

/// [scope] bo'yicha katalog toifalari.
FutureProvider<List<CatalogCategory>> catalogCategoriesProviderFor(ServiceScope scope) =>
    scope.isMe ? catalogCategoriesProvider : memberCatalogCategoriesProvider(scope);

/// Katalog kategoriyasi sahifasi: shu kategoriya (ichki toifalari bilan) xizmatlari; ichki toifa tanlansa —
/// [CatalogController.setCategory]. Kalit — (kimning katalogi, kategoriya id).
final catalogCategoryProvider = AsyncNotifierProvider.autoDispose
    .family<CatalogController, CatalogState, (ServiceScope, String)>((arg) => CatalogController(arg.$1, arg.$2));

/// Butun katalogdan qidiruv (bo'sh — butun katalog). Kalit — (kimning katalogi, so'rov matni): matn o'zgarsa —
/// yangi ro'yxat; sahifa tinglab turgani uchun `autoDispose` holatni yo'qotmaydi.
final catalogSearchProvider = AsyncNotifierProvider.autoDispose
    .family<CatalogController, CatalogState, (ServiceScope, String)>((arg) => CatalogController(arg.$1, '', arg.$2));

/// Xizmat pasporti (tavsif, muddat, kerakli hujjatlar); o'qilmasa yoki bo'sh — null (sahifa usiz chiziladi).
final catalogPassportProvider = FutureProvider.autoDispose.family<CatalogPassport?, String>((ref, serviceId) async {
  try {
    return await ref.read(sellerServicesRepositoryProvider).servicePassport(serviceId);
  } catch (_) {
    return null;
  }
});

class CatalogController extends AsyncNotifier<CatalogState> {
  CatalogController([this.scope = ServiceScope.me, String categoryId = '', String query = ''])
    : _categoryId = categoryId,
      _query = query.trim();

  /// Kimning katalogi (egasi rejimida — a'zoniki).
  final ServiceScope scope;

  String _query;
  String _categoryId;

  /// Natijalar avlodi: qidiruv yoki toifa o'zgarsa oshadi. Eski so'rovning
  /// keyingi sahifasi yangi natijalar ustiga yozilmaydi (notifier qayta
  /// qurilganda ham `ref.mounted` true qoladi).
  int _generation = 0;

  @override
  Future<CatalogState> build() async {
    _generation++;
    final page = await ref
        .read(sellerServicesRepositoryProvider)
        .catalog(categoryId: _categoryId.isEmpty ? null : _categoryId, q: _query, scope: scope);
    return CatalogState(
      query: _query,
      categoryId: _categoryId,
      items: page.items,
      hasMore: page.hasMore,
      total: page.total,
    );
  }

  void search(String query) {
    final q = query.trim();
    if (q == _query) return;
    _query = q;
    _generation++;
    ref.invalidateSelf();
  }

  void setCategory(String categoryId) {
    if (categoryId == _categoryId) return;
    _categoryId = categoryId;
    _generation++;
    ref.invalidateSelf();
  }

  /// Keyingi sahifa. Xato bo'lsa chaqiruvchiga tashlanadi; so'rov paytida
  /// qidiruv yoki toifa o'zgarsa, javob (va xatosi) tashlanadi.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore || state.isLoading) return;
    final generation = _generation;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final page = await ref
          .read(sellerServicesRepositoryProvider)
          .catalog(
            categoryId: current.categoryId.isEmpty ? null : current.categoryId,
            q: current.query,
            offset: current.items.length,
            scope: scope,
          );
      if (!ref.mounted || generation != _generation) return;
      final seen = current.items.map((x) => x.service.id).toSet();
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...page.items.where((x) => !seen.contains(x.service.id))],
          hasMore: page.hasMore,
          total: page.total,
          loadingMore: false,
        ),
      );
    } catch (_) {
      if (!ref.mounted || generation != _generation) return;
      state = AsyncData(current.copyWith(loadingMore: false));
      rethrow;
    }
  }
}

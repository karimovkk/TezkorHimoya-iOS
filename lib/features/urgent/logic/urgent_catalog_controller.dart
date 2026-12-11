import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_catalog.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_direction_tree.dart';
import 'package:tezkor_himoya_app/features/urgent/data/urgent_repository.dart';

/// Tezkor advokat katalogi (`GET /urgent-advokat/catalog`). Xizmatlar ekrani
/// va buyurtma formasi birgalikda ishlatadi.
final urgentCatalogProvider = AsyncNotifierProvider.autoDispose<UrgentCatalogController, UrgentCatalog>(
  UrgentCatalogController.new,
);

class UrgentCatalogController extends AsyncNotifier<UrgentCatalog> {
  @override
  Future<UrgentCatalog> build() => ref.read(urgentRepositoryProvider).catalog();
}

/// Yo'nalishlar daraxti (`GET /urgent-advokat/directions`): forma ochiq turganda bir marta o'qiladi (admin
/// o'zgartirsa — keyingi ochilishda yangisi). 422 `direction_invalid` dan keyin qayta o'qiladi.
final urgentDirectionTreeProvider = FutureProvider.autoDispose<UrgentDirectionTree>(
  (ref) => ref.read(urgentRepositoryProvider).directions(),
);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/lawyers_repository.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/catalog_service.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_review.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_seller.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_service.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/category_catalog_provider.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/lawyers_controller.dart';

/// Xizmat sahifasi va xarid ekrani uchun sotuvchi va tanlangan xizmat.
class PurchaseSetup {
  const PurchaseSetup({required this.seller, required this.service, this.reviews = const []});

  /// null — mutaxassis tanlanmagan xarid: uni backend tanlaydi (`POST /orders`).
  final MarketSeller? seller;

  bool get auto => seller == null;

  /// null — sotuvchi bu xizmatni endi ko'rsatmaydi.
  final MarketService? service;

  /// Mutaxassis sharhlari (profil javobidagi `reviews[]`; xizmat sahifasi
  /// uchun — qo'shimcha so'rovsiz). Mutaxassis tanlanmagan xaridda — bo'sh.
  final List<MarketReview> reviews;
}

/// Xarid ekrani argumenti: (sotuvchi user ID, xizmat ID). Bo'sh `lawyerId` —
/// mutaxassis tanlanmagan xarid ("Xizmatlar"dagi yo'nalish xizmati).
typedef PurchaseKey = ({String lawyerId, String serviceId});

/// `GET /marketplace/lawyers/{id}` + `GET .../services` (parallel).
/// Xizmatlar so'rovi xato bo'lsa profil javobidagi `services[]` ishlatiladi.
/// Xizmat sahifasi va uning ustidagi xarid formasi bitta kalit bilan o'qiydi —
/// forma ochilganda qayta so'ralmaydi.
final purchaseSetupProvider = AsyncNotifierProvider.autoDispose
    .family<PurchaseSetupController, PurchaseSetup, PurchaseKey>(PurchaseSetupController.new);

class PurchaseSetupController extends AsyncNotifier<PurchaseSetup> {
  PurchaseSetupController(this.key);

  final PurchaseKey key;

  @override
  Future<PurchaseSetup> build() async {
    if (key.lawyerId.isEmpty) return _auto();
    final repo = ref.read(lawyersRepositoryProvider);
    final servicesF = repo.sellerServices(key.lawyerId).then<List<MarketService>?>((v) => v, onError: (_) => null);
    final detail = await repo.seller(key.lawyerId);
    final services = await servicesF;
    MarketService? find(List<MarketService> list) {
      for (final s in list) {
        if (s.id == key.serviceId) return s;
      }
      return null;
    }

    return PurchaseSetup(
      seller: detail.seller,
      service: find(services ?? const []) ?? find(detail.seller.services),
      reviews: detail.reviews,
    );
  }

  /// Mutaxassis tanlanmagan xarid: xizmat — yuklangan ro'yxatdagi eng arzon
  /// taklifi, narxi esa katalog narxi (bo'lsa) — yakuniy narxni backend
  /// hisoblaydi (web: `MarketDirectory` → `serviceById` + `basePrice`).
  ///
  /// Yuklangan mutaxassislarda topilmasa (2026-11-21, MOBILE §10) — o'qilgan
  /// katalogdagi xizmat ([catalogServicesIndexProvider]), narxi katalogdan:
  /// buyurtma mavjud `POST /orders` (mutaxassisni backend tanlaydi; HAQIQIY
  /// PUL — sahifa o'zi hech narsa yubormaydi). Hech kim taklif qilmagan
  /// xizmatda backend nima qilishi — backend savoli 16.
  Future<PurchaseSetup> _auto() async {
    final list = await ref.read(lawyersListProvider.future);
    MarketService? best;
    for (final seller in list.items) {
      for (final x in seller.services) {
        if (x.id == key.serviceId && (best == null || (x.price > 0 && x.price < best.price))) best = x;
      }
    }
    final b = best;
    if (b == null) {
      final c = ref.read(catalogServicesIndexProvider)[key.serviceId];
      return PurchaseSetup(seller: null, service: c == null ? null : _fromCatalog(c));
    }
    if (b.basePrice <= 0) return PurchaseSetup(seller: null, service: b);
    return PurchaseSetup(
      seller: null,
      service: MarketService(
        id: b.id,
        title: b.title,
        categoryId: b.categoryId,
        categoryTitle: b.categoryTitle,
        basePrice: b.basePrice,
        selectedPrice: b.basePrice,
        price: b.basePrice,
        priceCapped: false,
        currency: b.currency,
        deliveryMinutes: b.deliveryMinutes,
        experienceNote: '',
        advokatRequired: b.advokatRequired,
        isSponsored: false,
      ),
    );
  }

  /// Katalog xizmati → xarid xizmati (narx — katalog narxi; 0 — "narx kelishiladi").
  static MarketService _fromCatalog(CatalogService c) => MarketService(
    id: c.id,
    title: c.title,
    categoryId: c.categoryId,
    categoryTitle: c.categoryTitle,
    basePrice: c.price,
    selectedPrice: c.price,
    price: c.price,
    priceCapped: false,
    currency: 'UZS',
    deliveryMinutes: c.deliveryMinutes,
    experienceNote: '',
    advokatRequired: c.advokatRequired,
    isSponsored: false,
  );
}

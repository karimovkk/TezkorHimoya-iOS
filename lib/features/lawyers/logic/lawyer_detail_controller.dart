import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/lawyers_repository.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/client_order_ref.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_seller_detail.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_service.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/seller_rating.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/market_order_events.dart';

/// Profil: `GET /marketplace/lawyers/{userId}` (sharhlar bilan). 404 — topilmadi.
final lawyerDetailProvider =
    AsyncNotifierProvider.autoDispose.family<LawyerDetailController, MarketSellerDetail, String>(
  LawyerDetailController.new,
);

class LawyerDetailController extends AsyncNotifier<MarketSellerDetail> {
  LawyerDetailController(this.userId);

  final String userId;

  @override
  Future<MarketSellerDetail> build() => ref.read(lawyersRepositoryProvider).seller(userId);
}

/// Sotuvchi xizmatlari (`/services`); profil javobidagi `services[]` ni almashtiradi.
final lawyerServicesProvider = FutureProvider.autoDispose.family<List<MarketService>, String>(
  (ref, userId) => ref.read(lawyersRepositoryProvider).sellerServices(userId),
);

/// Reyting tarkibi. Xato bo'lsa bo'lim ko'rsatilmaydi.
final lawyerRatingProvider = FutureProvider.autoDispose.family<SellerRating, String>(
  (ref, userId) => ref.read(lawyersRepositoryProvider).rating(userId),
);

/// Mijozning ochiq buyurtmalari xizmat bo'yicha ("allaqachon sotib olingan").
/// Faqat mijoz akkaunti va xarid yopiq bo'lmaganda o'qiladi. Buyurtma
/// yaratilsa, to'lansa, yakunlansa yoki bekor qilinsa (socket hodisasi)
/// qayta o'qiladi (web `useBoughtServices`).
final openOrdersByServiceProvider = FutureProvider.autoDispose<Map<String, ClientOrderRef>>((ref) {
  refreshOnMarketOrderEvents(ref);
  return ref.read(lawyersRepositoryProvider).openOrdersByService();
});

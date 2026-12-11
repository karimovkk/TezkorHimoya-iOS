import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_json.dart';

/// Sotuvchining buyurtma qilinadigan xizmati (profil, ro'yxat kartasi,
/// `GET /marketplace/lawyers/{id}/services`).
///
/// To'lanadigan narx: `effective_price || selected_price || base_price`
/// (backend chegarasi bilan). Web: `marketplace.ts` → `normMarketService`.
class MarketService {
  const MarketService({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.categoryTitle,
    required this.basePrice,
    required this.selectedPrice,
    required this.price,
    required this.priceCapped,
    required this.currency,
    required this.deliveryMinutes,
    required this.experienceNote,
    required this.advokatRequired,
    required this.isSponsored,
  });

  final String id;
  final String title;
  final String categoryId;
  final String categoryTitle;
  final num basePrice;
  final num selectedPrice;

  /// To'lanadigan narx (so'm). 0 — "narx kelishiladi", sotib olib bo'lmaydi.
  final num price;

  /// Backend sotuvchi narxini bugungi eng yuqori chegaragacha tushirgan.
  final bool priceCapped;
  final String currency;
  final num deliveryMinutes;
  final String experienceNote;
  final bool advokatRequired;
  final bool isSponsored;

  factory MarketService.fromJson(Map<String, dynamic> j) {
    final base = uzs(j, const ['base_price']);
    final selected = uzs(j, const ['selected_price']);
    final promo = dict(j['promotion']);
    return MarketService(
      id: str(j['id'] ?? j['service_id']),
      title: cleanDocTitle(str(j['title'] ?? j['name'])),
      categoryId: str(j['category_id']),
      categoryTitle: str(j['category_title']),
      basePrice: base,
      selectedPrice: selected,
      price: orNum(orNum(uzs(j, const ['effective_price']), selected), base),
      priceCapped: j['price_capped'] == true,
      currency: strOrNull(j['currency']) ?? 'UZS',
      deliveryMinutes: numOf(j['delivery_minutes']),
      experienceNote: str(j['experience_note']),
      advokatRequired: j['advokat_required'] == true,
      isSponsored: j['is_sponsored'] == true || promo['is_sponsored'] == true || promo['active'] == true,
    );
  }
}

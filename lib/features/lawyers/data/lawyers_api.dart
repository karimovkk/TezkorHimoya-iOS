import 'package:dio/dio.dart' show CancelToken;
import 'package:tezkor_himoya_app/core/network/api_client.dart';

/// Advokatlar marketplace'i HTTP chaqiruvlari (faqat [ApiClient] orqali).
///
/// Web manbalari: `law/lib/services/marketplace.ts`, `priceOptions.ts`,
/// `categoryTree.ts`, `achievements.ts`, `sellerRating.ts`, `checkout.ts`,
/// `backend.ts` (`getLawyerPrivateChat`, `createPayment`).
class LawyersApi {
  const LawyersApi(this._api);

  final ApiClient _api;

  static String _e(String s) => Uri.encodeComponent(s);

  /// Ro'yxat: `limit=100`, `offset`, `sort`, `include_meta` (faqat birinchi sahifada).
  Future<dynamic> sellers({required int offset, required String sort, required bool includeMeta}) => _api.get(
    '/marketplace/lawyers',
    query: {'limit': 100, 'offset': offset, 'sort': sort, if (includeMeta) 'include_meta': true},
  );

  /// AI qidiruv: `{query, limit (1..20), region?, seller_type? (advokat|yurist)}`.
  /// Javob 1 daqiqadan oshishi mumkin; eskirgan so'rov [cancelToken] bilan to'xtatiladi.
  Future<dynamic> aiSearch({
    required String query,
    int limit = 20,
    String region = '',
    String sellerType = '',
    CancelToken? cancelToken,
  }) => _api.post(
    '/marketplace/ai-search',
    body: {
      'query': query,
      'limit': limit.clamp(1, 20),
      if (region.isNotEmpty) 'region': region,
      if (sellerType == 'advokat' || sellerType == 'yurist') 'seller_type': sellerType,
    },
    receiveTimeout: ApiClient.longReceiveTimeout,
    cancelToken: cancelToken,
  );

  Future<dynamic> categoryTree() => _api.get('/marketplace/service-category-tree');

  /// Xizmat kategoriyalari ("Xizmatlar" sahifasidagi kartalar): ommaviy, tekis
  /// ro'yxat, `services_count` va `services_url` bilan (2026-11-21 dan
  /// katalogning hamma kategoriyasi, MOBILE §10). Web: `backend.ts` →
  /// `getMarketplaceServiceCategories`. Advokat tomonidagi `/service-categories`
  /// (`reference_data.dart`) — boshqa so'rov, o'zgarmagan.
  Future<dynamic> serviceCategories() => _api.get('/marketplace/service-categories');

  /// Kategoriya xizmatlari (katalog): [path] — `/services`, [query] —
  /// `services_url` dagi parametrlar (yoki `category_id`, `catalog_only`,
  /// `summary`). Web: `backend.ts` → `getMarketplaceCategoryServices`.
  Future<dynamic> catalogServices(String path, Map<String, dynamic> query) => _api.get(path, query: query);

  /// Tezkor navbatchi advokat katalogi (Xizmatlar sahifasidagi uning xizmat
  /// kartalari uchun — faqat qaysi turlar borligi o'qiladi).
  Future<dynamic> dutyCatalog() => _api.get('/urgent-advokat/catalog');

  Future<dynamic> seller(String userId) => _api.get('/marketplace/lawyers/${_e(userId)}');

  Future<dynamic> sellerServices(String userId) => _api.get('/marketplace/lawyers/${_e(userId)}/services');

  Future<dynamic> achievements(String userId, {int limit = 20, int offset = 0}) =>
      _api.get('/marketplace/lawyers/${_e(userId)}/achievements', query: {'limit': limit, 'offset': offset});

  Future<dynamic> rating(String userId) => _api.get('/marketplace/lawyers/${_e(userId)}/rating');

  /// Mijozning marketplace buyurtmalari ("allaqachon sotib olingan" belgilari uchun).
  Future<dynamic> clientOrders() => _api.get('/marketplace/me/orders', query: {'role_view': 'client'});

  /// Mavjud pullik xususiy chat xonasi.
  Future<dynamic> privateChat(String sellerUserId) => _api.get('/lawyers/${_e(sellerUserId)}/private-chat');

  /// Xususiy chatni sotib olish: `target_type=private_chat`, `target_id` — sotuvchining user ID si.
  Future<dynamic> createPrivateChatPayment({
    required String provider,
    required int amount,
    required String sellerUserId,
  }) => _api.post(
    '/payments',
    body: {
      'provider': provider,
      'amount': amount,
      'currency': 'UZS',
      'target_type': 'private_chat',
      'target_id': sellerUserId,
      'provider_payload': {'title': 'Private consultation chat'},
    },
  );

  Future<dynamic> priceOptions(String serviceId) => _api.get('/marketplace/services/${_e(serviceId)}/price-options');

  /// Xizmat pasporti (katalog): tavsif, muddatlar, format, ijrochi, kerakli
  /// hujjatlar. Web: `backend.ts` → `getServicePassport`.
  Future<dynamic> servicePassport(String serviceId) => _api.get('/services/${_e(serviceId)}/passport');

  Future<dynamic> quote(String serviceId, {required List<String> optionIds, required String lawyerUserId}) => _api.post(
    '/marketplace/services/${_e(serviceId)}/quote',
    body: {'selected_option_ids': optionIds, if (lawyerUserId.isNotEmpty) 'lawyer_user_id': lawyerUserId},
  );

  Future<dynamic> purchaseRequest(String sellerUserId, String serviceId, Map<String, dynamic> body) =>
      _api.post('/marketplace/lawyers/${_e(sellerUserId)}/services/${_e(serviceId)}/purchase-request', body: body);

  /// Mutaxassis tanlanmagan xarid: `POST /orders` (backend mos mutaxassisni tanlaydi).
  Future<dynamic> requestMatch(Map<String, dynamic> body) => _api.post('/orders', body: body);
}

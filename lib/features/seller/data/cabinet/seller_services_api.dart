import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_services.dart';

/// Sotuvchi xizmatlari (web `sellerServices.ts`, `marketRuntime.ts`,
/// `sellerPackages.ts`, `backend.ts`).
///
/// [ServiceScope] — kimning xizmatlari: o'zimniki (`/lawyers/me/services`)
/// yoki tashkilot egasi rejimida a'zoniki
/// (`/organizations/{org}/members/{member}/services`, web `scopeBase`).
class SellerServicesApi {
  const SellerServicesApi(this._api);

  final ApiClient _api;

  static const _base = '/lawyers/me/services';
  static String _id(String id) => Uri.encodeComponent(id);

  /// Xizmatlar yo'li (web `scopeBase`).
  static String baseOf(ServiceScope scope) =>
      scope.isMe ? _base : '/organizations/${_id(scope.orgId)}/members/${_id(scope.memberId)}/services';

  /// Egasi rejimidagi katalog so'rovi: `target_user_id` va `organization_id`
  /// (web `catalogQs`).
  static Map<String, dynamic> scopeQuery(ServiceScope scope) =>
      scope.isMe ? const {} : {'target_user_id': scope.memberId, 'organization_id': scope.orgId};

  /// Tasdiqlangan sotuvchining xizmatlari (nofaollari bilan).
  Future<dynamic> listManaged({ServiceScope scope = ServiceScope.me}) =>
      _api.get('${baseOf(scope)}/manage', query: {'include_inactive': true});

  Future<dynamic> addManaged(Map<String, dynamic> body, {ServiceScope scope = ServiceScope.me}) =>
      _api.post('${baseOf(scope)}/manage', body: body);

  Future<dynamic> updateManaged(String serviceId, Map<String, dynamic> body, {ServiceScope scope = ServiceScope.me}) =>
      _api.patch('${baseOf(scope)}/${_id(serviceId)}', body: body);

  Future<dynamic> setStatus(String serviceId, String status, {ServiceScope scope = ServiceScope.me}) =>
      _api.patch('${baseOf(scope)}/${_id(serviceId)}/status', body: {'status': status});

  Future<dynamic> removeManaged(String serviceId, {ServiceScope scope = ServiceScope.me}) =>
      _api.delete('${baseOf(scope)}/${_id(serviceId)}');

  /// Xizmatning sotuvchi sozlamasi (web `getSellerServiceConfig`): narx
  /// chegaralari, mezonlar, narx kelishuvi va ixtiyoriy qoidalar.
  Future<dynamic> getConfig(String serviceId) => _api.get('/marketplace/me/services/${_id(serviceId)}/configuration');

  /// Xizmatning marketplace sozlamasi (web `updateSellerServiceConfig`):
  /// `{enabled?, selected_price?, negotiation_allowed?, selected_rule_ids?}`.
  Future<dynamic> updateConfig(String serviceId, Map<String, dynamic> body) =>
      _api.patch('/marketplace/me/services/${_id(serviceId)}/configuration', body: body);

  /// Xizmat shartlari — mijozga va'da (web `getRuntimeConfig`):
  /// `GET /marketplace/services/{id}/runtime-configuration?placement=`.
  Future<dynamic> runtimeConfig(String serviceId, {String placement = 'service_detail'}) =>
      _api.get('/marketplace/services/${_id(serviceId)}/runtime-configuration', query: {'placement': placement});

  /// Katalog: `category_id` + `include_descendants`, `q` (≤120), `limit`,
  /// `offset`; egasi rejimida — `target_user_id` va `organization_id`.
  Future<dynamic> catalog({
    String? categoryId,
    String? q,
    required int limit,
    required int offset,
    ServiceScope scope = ServiceScope.me,
  }) => _api.get(
    '$_base/catalog',
    query: {
      if (categoryId != null && categoryId.isNotEmpty) 'category_id': categoryId,
      if (categoryId != null && categoryId.isNotEmpty) 'include_descendants': true,
      'q': q,
      'limit': limit,
      'offset': offset,
      ...scopeQuery(scope),
    },
  );

  /// Xizmat pasporti — tavsif, muddat, kerakli hujjatlar (`GET /services/{id}/passport`, mijoz ham shuni o'qiydi).
  Future<dynamic> servicePassport(String serviceId) => _api.get('/services/${_id(serviceId)}/passport');

  Future<dynamic> catalogCategories({ServiceScope scope = ServiceScope.me}) => scope.isMe
      ? _api.get('$_base/catalog/categories')
      : _api.get('$_base/catalog/categories', query: scopeQuery(scope));

  /// Xizmat qoidalari — sotuvchi (ijrochi) qabul qiladiganlari (web
  /// `marketRuntime.ts` `listServiceRules`): [serviceId] berilsa — shu
  /// xizmatniki (`?service_id=`), aks holda — umumiy darvoza ro'yxati.
  Future<dynamic> serviceRules({String? serviceId}) => _api.get(
    '/marketplace/service-rules',
    query: {if (serviceId != null && serviceId.isNotEmpty) 'service_id': serviceId},
  );

  /// Qoidani qabul qilish (web `acceptServiceRule`): `{device}` — qabul
  /// qilingan qurilma nomi (web: brauzer va tizim, bo'lmasa "web").
  Future<dynamic> acceptServiceRule(String ruleId, {required String device}) =>
      _api.post('/marketplace/service-rules/${_id(ruleId)}/accept', body: {'device': device});

  /// Buyurtma qabul qilish (2026-11-23, BACKEND_FIXES_LIVE "Accepting
  /// orders"): `GET /lawyers/me/accepting-orders` → `{enabled}`.
  Future<dynamic> acceptingOrders() => _api.get('/lawyers/me/accepting-orders');

  /// `PUT /lawyers/me/accepting-orders {enabled}` — pauzada sotuvchiga yangi
  /// avto-biriktirilgan buyurtma va Tezkor so'rov kelmaydi.
  Future<dynamic> setAcceptingOrders(bool enabled) =>
      _api.put('/lawyers/me/accepting-orders', body: {'enabled': enabled});

  /// Xizmat paketlari (web `listMyPackages`).
  Future<dynamic> listPackages() => _api.get('/lawyers/me/packages/manage');

  /// Paketni yoqish (web `enableMyPackage`).
  Future<dynamic> enablePackage(String packageId) => _api.post('/lawyers/me/packages/${_id(packageId)}/enable');

  /// Paket holati: `active` | `disabled` (web `setMyPackageStatus`).
  Future<dynamic> setPackageStatus(String packageId, String status) =>
      _api.patch('/lawyers/me/packages/${_id(packageId)}/status', body: {'status': status});

  /// ESKI: tanlangan xizmatlar (faqat tasdiqlanmagan yurist).
  Future<dynamic> legacySelected() => _api.get(_base);

  /// ESKI: `{service_ids, selected_prices}` (narx — butun so'm).
  Future<dynamic> legacySave(List<String> serviceIds, Map<String, int> selectedPrices) =>
      _api.put(_base, body: {'service_ids': serviceIds, 'selected_prices': selectedPrices});

  /// Umumiy xizmatlar katalogi (eski tanlovchi uchun), sahifalab.
  Future<dynamic> services({required int limit, required int offset}) =>
      _api.get('/services', query: {'limit': limit, 'offset': offset});
}

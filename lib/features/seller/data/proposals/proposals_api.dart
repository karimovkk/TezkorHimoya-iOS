import 'package:tezkor_himoya_app/core/network/api_client.dart';

/// Advokat va yuristning xizmat takliflari (2026-12-03, `TEZKOR_HIMOYA_DEVICES_SECURITY_LOG_SERVICE_PROPOSALS_2026_12_03.md`
/// §3.1). Faqat tashqi sotuvchi (mijozga — 403 `service_proposal_seller_required`). PATCH, yuborish, qaytarib olish
/// va yangilash — oxirgi javobdagi `lock_version` bilan (mos kelmasa 409 `service_proposal_version_conflict`).
class ProposalsApi {
  const ProposalsApi(this._api);

  final ApiClient _api;

  static const _base = '/marketplace/me/service-proposals';
  static String _id(String id) => '$_base/${Uri.encodeComponent(id)}';

  Future<dynamic> eligibility(String kind) => _api.get('$_base/eligibility', query: {'kind': kind});

  Future<dynamic> list({int limit = 100, int offset = 0}) => _api.get(_base, query: {'limit': limit, 'offset': offset});

  Future<dynamic> create(Map<String, dynamic> body) => _api.post(_base, body: body);

  Future<dynamic> detail(String id) => _api.get(_id(id));

  Future<dynamic> update(String id, Map<String, dynamic> body) => _api.patch(_id(id), body: body);

  Future<dynamic> submit(String id, int lockVersion) =>
      _api.post('${_id(id)}/submit', body: {'lock_version': lockVersion});

  Future<dynamic> withdraw(String id, int lockVersion) =>
      _api.post('${_id(id)}/withdraw', body: {'lock_version': lockVersion});

  /// Ommaviy xizmat pasporti (joriy tavsif va kerakli hujjatlar — yaxshilash formasini to'ldirish uchun).
  /// Muallif ulushi jarayoni (2026-12-03 MD §6).
  Future<dynamic> contributions() => _api.get('/marketplace/me/service-contributions');

  Future<dynamic> passport(String serviceId) => _api.get('/services/${Uri.encodeComponent(serviceId)}/passport');

  Future<dynamic> rebase(String id, int lockVersion) =>
      _api.post('${_id(id)}/rebase', body: {'lock_version': lockVersion});
}

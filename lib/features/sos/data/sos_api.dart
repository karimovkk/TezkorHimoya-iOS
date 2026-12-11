import 'package:tezkor_himoya_app/core/network/api_client.dart';

/// Shoshilinch yuridik yordam HTTP chaqiruvlari — faqat [ApiClient] orqali.
///
/// Web: `law/lib/services/backend.ts` (`createSosRequest`, `getClientProfile`,
/// `getSubscriptionPlans`).
class SosApi {
  SosApi(this._api);

  final ApiClient _api;

  /// `POST /sos {category, description}` — navbatchi advokatga so'rov.
  Future<dynamic> create(Map<String, dynamic> body) => _api.post('/sos', body: body);

  /// `GET /clients/me` — joriy obuna shu javob ichida (`subscription`; alohida GET yo'q).
  Future<dynamic> clientMe() => _api.get('/clients/me');

  /// `GET /subscription-plans` (ochiq) — obunaning tarif slug'ini topish uchun.
  Future<dynamic> plans() => _api.get('/subscription-plans');

  /// `GET /sos/me` (2026-11-23) — mijozning murojaatlari, yangisi birinchi:
  /// `{items, total, limit, offset, has_more}`.
  Future<dynamic> mine({int limit = 20, int offset = 0}) =>
      _api.get('/sos/me', query: {'limit': limit, 'offset': offset});

  /// `GET /sos/{id}` — holat, tur, operator, `chat_room_id`, `operator_call_id`,
  /// to'lov, jarayon va vaqtlar.
  Future<dynamic> detail(String id) => _api.get('/sos/${Uri.encodeComponent(id)}');

  /// `PATCH /sos/{id} {status: cancelled}` — egasi faqat bekor qila oladi
  /// (boshqa holat — 403 `sos_status_forbidden`, yakunlangan — 409
  /// `sos_not_cancellable`).
  Future<dynamic> cancel(String id) => _api.patch('/sos/${Uri.encodeComponent(id)}', body: {'status': 'cancelled'});
}

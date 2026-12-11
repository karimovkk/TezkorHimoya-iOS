import 'api_client.dart';
import 'ws_client.dart';

/// Socket tokeni — hamma socket uchun bitta qoida (`/ws/users/me`, chat xonasi, qo'ng'iroq):
///
/// - ulanishdan oldin ([read]) muddati 30 soniyada tugaydigan token yangilanadi;
/// - server ulanishni 1008 bilan yopsa ([renew] → [WsClient.onRejected], backend 2026-12-02: access token
///   muddati — 30 daqiqa — tugadi yoki sessiya bekor qilindi) aynan shu ulanishdagi token yangilanadi (REST
///   allaqachon yangilagan bo'lsa — tarmoqqa chiqilmaydi). Yangilash rad etilsa (parol tiklangan, boshqa joydan
///   chiqilgan, hisob bloklangan) [ApiClient] [SessionExpiredEvent] yuboradi va ilova hisobdan chiqadi.
///
/// Token hech qayerga yozilmaydi va log qilinmaydi (faqat xotirada).
class SocketToken {
  SocketToken(this._api);

  final ApiClient _api;

  /// Oxirgi ulanishdagi token.
  String? _used;

  /// Ulanish uchun token; null — kirilmagan. [minLife] — token kamida shuncha amal qilsin, aks holda oldindan
  /// yangilanadi (uzoq seans token muddati tugashi bilan uzilmasin).
  Future<String?> read({Duration minLife = const Duration(seconds: 30)}) async {
    var token = await _api.tokens.readAccess();
    if (token == null) return null;
    final exp = ApiClient.tokenExpiry(token);
    if (exp != null && exp.isBefore(DateTime.now().toUtc().add(minLife))) {
      token = await _api.refreshAccessToken(token) ?? token;
    }
    _used = token;
    return token;
  }

  /// 1008: shu ulanishdagi token yangilanadi — yangi token bor bo'lsa darhol bir marta qayta ulanish, yangilab
  /// bo'lmasa (tarmoq) — odatdagi kechikish bilan (sessiya tugagan bo'lsa ilova o'zi chiqadi va socketni yopadi).
  Future<WsRejection> renew() async {
    final used = _used ?? await _api.tokens.readAccess();
    if (used == null) return WsRejection.stop;
    return await _api.refreshAccessToken(used) == null ? WsRejection.later : WsRejection.retry;
  }
}

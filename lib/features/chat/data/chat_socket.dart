import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/config/env.dart';
import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/socket_token.dart';
import 'package:tezkor_himoya_app/core/network/ws_client.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

final chatSocketFactoryProvider = Provider<ChatSocketFactory>((ref) => ChatSocketFactory(ref.watch(apiClientProvider)));

/// Xona socketi: `/ws/secure-chats/{roomId}?token=<access token>`.
///
/// - Har ulanishda token qayta o'qiladi (muddati tugayotgan bo'lsa oldin
///   yangilanadi). Token hech qayerga yozilmaydi va log qilinmaydi.
/// - Qayta ulanish — eksponensial (2^n s, 30 s gacha).
/// - Tiriklik (backend 2026-11-21, MOBILE §7.1): xona socketi endi `ping` ga
///   `{"event":"pong","room_id","created_at"}` qaytaradi — har 25 s da ping,
///   10 s ichida kadr kelmasa qayta ulanadi ([WsClient.pongTimeout]). `pong`
///   kadri xabar sifatida berilmaydi ([WsClient] uni yutadi).
class ChatSocketFactory {
  ChatSocketFactory(this._api);

  final ApiClient _api;

  /// Backend 2026-12-02: 1008 (token muddati tugadi yoki sessiya bekor qilindi) — token yangilanib bir marta
  /// qayta ulanadi; token yangilanganda ochiq xona socketi yangi token bilan qayta ochiladi (ochiq chat jim
  /// qolib ketmasin). Qayta ulanganda tarix REST orqali qayta o'qiladi (`reconnected`).
  WsClient room(String roomId) {
    final token = SocketToken(_api);
    return WsClient(() => _url(roomId, token), backoff: WsBackoff.exponential, pingInterval: WsClient.keepAliveEvery)
      ..onRejected = token.renew
      ..renewOn(_api.tokenRefreshes);
  }

  Future<Uri?> _url(String roomId, SocketToken token) async {
    final value = await token.read();
    if (value == null) return null;
    return Uri.parse('${Env.wsBase}/ws/secure-chats/${Uri.encodeComponent(roomId)}')
        .replace(queryParameters: {'token': value});
  }

  /// Socket `{event:"error", status_code:401}` yubordi: access tokenni
  /// yangilaydi. null — yangilab bo'lmadi (sessiya tugagan yoki server javob bermadi).
  Future<String?> refreshToken() async {
    final token = await _api.tokens.readAccess();
    if (token == null) return null;
    return _api.refreshAccessToken(token);
  }
}

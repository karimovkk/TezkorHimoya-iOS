import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'stt_preferences.dart';

/// Gapirib yozish (kd3.md, backend `voice_stt/routes.py`): sozlama va pilot tekshiruvi.
class LiveSttApi {
  LiveSttApi(this._api);

  final ApiClient _api;

  /// Bayroq o'chiq — 404 `live_stt_disabled`.
  static const disabled = 'live_stt_disabled';

  /// Pilot ro'yxatida yo'q (`AgentPilotMiddleware`, `/ws/stt` ham shu ro'yxatda).
  static const notInPilot = 'agent_not_in_pilot';

  Future<SttPreferences> preferences() async => SttPreferences.fromJson(dict(await _api.get('/me/stt-preferences')));

  Future<SttPreferences> save(SttVariant v) async =>
      SttPreferences.fromJson(dict(await _api.put('/me/stt-preferences', body: {'variant': v.key})));

  /// Hisob socketga kira oladimi. `GET /me/stt-preferences` pilotni bilmaydi (faqat bayroq), socket esa pilotdan
  /// tashqaridagini qo'l berishdayoq rad etadi. Pilot qatlami `/ws/stt` ning oddiy HTTP so'roviga ham javob beradi:
  /// pilotda yo'q — 404 `agent_not_in_pilot`, pilotda — ilovaning o'zi (`/ws/stt/stream` da HTTP yo'li yo'q — 404).
  /// Socket ochilmaydi, seans va urinishlar chegarasi sarflanmaydi. Tarmoq yoki 5xx — xato (keyin qayta so'raladi).
  Future<bool> inPilot() async {
    try {
      await _api.get('/ws/stt/stream');
      return true;
    } on ApiError catch (e) {
      if (e.code == notInPilot) return false;
      if (e.status == 404 || e.status == 405) return true;
      rethrow;
    }
  }
}

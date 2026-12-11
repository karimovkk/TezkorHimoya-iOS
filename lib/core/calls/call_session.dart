import '../config/env.dart';
import '../network/json_read.dart';

/// Qo'ng'iroqqa ulanish ma'lumoti (LiveKit). Bo'limlar uni API javobidan
/// yasaydi va `openCall(ref, session)` (`active_call.dart`) bilan qo'ng'iroq
/// ekranini ochadi. Ekranning o'zi `features/calls` da.
///
/// JSON emas (LiveKit tokeni ichida) — go_router `extra` siga BERILMAYDI:
/// router yangilanganda `extra` yo'qoladi va qo'ng'iroq uzilardi.
class CallSession {
  const CallSession({
    required this.sessionId,
    required this.url,
    required this.token,
    required this.room,
    required this.callType,
    this.title = '',
    this.roomId,
    this.isCaller = false,
    this.raw = const {},
    this.autoEnd = true,
    this.cameraOnAnswer = false,
  });

  /// Qo'ng'iroq sessiyasi ID (`call_session.id` / `call_id`).
  final String sessionId;

  /// LiveKit server manzili (`wss://...`).
  final String url;

  /// LiveKit kirish tokeni.
  final String token;

  /// LiveKit xona nomi.
  final String room;

  /// `audio` | `video`.
  final String callType;

  /// Ekranda ko'rsatiladigan nom (advokat yoki mijoz ismi, xizmat nomi).
  final String title;

  /// Bog'liq secure-chat xonasi (bo'lsa).
  final String? roomId;
  final bool isCaller;
  final Map<String, dynamic> raw;

  /// Chaqiruvchi: 60 s hech kim javob bermasa yoki ikki kishilik qo'ng'iroqda
  /// suhbatdosh rad etsa — qo'ng'iroq hamma uchun tugatiladi (telefon kabi).
  /// false — Tezkor navbatchi advokat qo'ng'irog'i (express/YTH): backend uni
  /// boshqa advokatga o'tkazishi yoki kutishi mumkin — mijoz telefoni pullik
  /// so'rovni yopmaydi, faqat "Javob bermadi" ko'rsatiladi (tugatish — mijozning
  /// o'zi, "Tugatish" bilan).
  final bool autoEnd;

  /// Ovozli ochilgan qo'ng'iroqda mijoz videoni tanlagan (Tezkor navbatchi
  /// advokat: "Video qo'ng'iroq", 2026-12-04): suhbatdosh javob berishi bilan
  /// kamera o'zi yoqiladi — "Kamera" tugmasi bosilgandek (`camera_enabled` →
  /// backend qo'ng'iroqni videoga o'tkazadi). Backend sessiyasi audio
  /// (`video_enabled: false`) bo'lgani uchun kamera javobgacha yoqilmaydi.
  final bool cameraOnAnswer;

  bool get isVideo => callType == 'video';
  bool get canJoin => url.isNotEmpty && token.isNotEmpty;

  /// Yozib olishga hali rozilik bermagan mijozlar (`consent_required_user_ids`; 2026-12-05 xavfsizlik relizi):
  /// yozuv ketayotgan uchrashuvga kech qo'shilgan mijozning tokeni rozilik berilguncha ovoz va video
  /// chiqarmaydi — rozilikdan keyin yangi join-token olinadi.
  List<String> get consentRequiredUserIds {
    final ids = <String>[];
    for (final v in listOf(pick(raw, const ['consent_required_user_ids', 'recording_consent_required_user_ids']))) {
      final id = str(v).trim();
      if (id.isNotEmpty && !ids.contains(id)) ids.add(id);
    }
    return ids;
  }

  /// Yozuv turi (`recording_mode`: `server` yoki `local_audio`); noma'lum — ''.
  String get recordingMode => str(raw['recording_mode']).trim();

  /// O'sha qo'ng'iroq, boshqa sozlama bilan ("Kamerasiz" qabul, Tezkor
  /// navbatchi advokat qo'ng'irog'i).
  CallSession copyWith({String? callType, Map<String, dynamic>? raw, bool? autoEnd, bool? cameraOnAnswer}) =>
      CallSession(
        sessionId: sessionId,
        url: url,
        token: token,
        room: room,
        callType: callType ?? this.callType,
        title: title,
        roomId: roomId,
        isCaller: isCaller,
        raw: raw ?? this.raw,
        autoEnd: autoEnd ?? this.autoEnd,
        cameraOnAnswer: cameraOnAnswer ?? this.cameraOnAnswer,
      );

  /// `call_session` / join-token javobidan. LiveKit maydonlari top-level yoki
  /// `livekit` ichida bo'lishi mumkin.
  factory CallSession.fromJson(Map<String, dynamic> j, {String title = '', bool isCaller = false}) {
    final lk = dict(j['livekit']);
    final src = lk.isNotEmpty ? lk : j;
    return CallSession(
      sessionId: str(pick(j, const ['id', 'call_id', 'session_id', 'call_session_id'])),
      url: trustedLivekitUrl(str(pick(src, const ['url', 'livekit_url', 'server_url', 'ws_url']) ?? Env.livekitUrl)),
      token: str(pick(src, const ['token', 'access_token', 'livekit_token', 'participant_token'])),
      room: str(pick(src, const ['room', 'room_name', 'livekit_room'])),
      callType: (strOrNull(pick(j, const ['call_type', 'type', 'media'])) ?? 'audio').toLowerCase(),
      title: title,
      roomId: strOrNull(pick(j, const ['room_id', 'secure_chat_room_id', 'chat_room_id'])),
      isCaller: isCaller,
      raw: j,
    );
  }
}

/// LiveKit manzili `ws(s)://` bo'lishi kerak: web `livekitUrl()` kabi
/// `http(s)://` ni `ws(s)://` ga aylantiradi.
String livekitWsUrl(String url) =>
    url.trim().replaceFirstMapped(RegExp('^http(s?)://', caseSensitive: false), (m) => 'ws${m[1]!.toLowerCase()}://');

/// Javobdagi LiveKit manzili faqat shifrlangan bo'lsa (xavfsizlik tekshiruvi, 2026-12-07): `wss://` (yoki
/// `https://` → `wss://`). Shifrlanmagan `ws://`/`http://` yoki buzilgan manzil — [fallback] ([Env.livekitUrl]):
/// qo'ng'iroq tokeni ochiq tarmoqdan ketmaydi. Host cheklanmaydi — backend LiveKit'ni boshqa hostga ko'chirsa,
/// qo'ng'iroqlar ilovani yangilamasdan ishlaydi. Ishlab chiqishda ([fallback] o'zi `ws://`) — `ws://` ham.
String trustedLivekitUrl(String raw, {String fallback = Env.livekitUrl}) {
  final url = livekitWsUrl(raw);
  final u = Uri.tryParse(url);
  final f = Uri.tryParse(livekitWsUrl(fallback));
  if (u == null || u.host.isEmpty) return livekitWsUrl(fallback);
  final scheme = u.scheme.toLowerCase();
  final secure = scheme == 'wss' || (scheme == 'ws' && f?.scheme == 'ws');
  return secure ? url : livekitWsUrl(fallback);
}

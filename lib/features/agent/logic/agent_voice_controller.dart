import 'dart:async';
import 'dart:convert';
import 'dart:io' show WebSocketException;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show ValueNotifier, immutable, visibleForTesting;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'package:tezkor_himoya_app/core/agent/agent_api.dart';
import 'package:tezkor_himoya_app/core/agent/agent_gate.dart';
import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/agent/agent_voice_info.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_providers.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_runtime.dart';
import 'package:tezkor_himoya_app/core/agent/voice/agent_audio.dart';
import 'package:tezkor_himoya_app/core/calls/active_call.dart';
import 'package:tezkor_himoya_app/core/config/env.dart';
import 'package:tezkor_himoya_app/core/live_stt/live_dictation.dart' show pcmLevel, pcmSafeFirst;
import 'package:tezkor_himoya_app/core/live_stt/live_stt_providers.dart';
import 'package:tezkor_himoya_app/core/live_stt/stt_preferences.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/network/socket_token.dart';
import 'package:tezkor_himoya_app/core/platform/call_device.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/security/app_lock_controller.dart';
import 'package:tezkor_himoya_app/core/voice_note/voice_note_platform.dart';

import 'agent_chat_controller.dart';
import 'agent_conversation.dart';
import 'agent_local_nav.dart';
import 'agent_ui_executor.dart';

/// Seans holati.
enum AgentVoicePhase { connecting, live, reconnecting, closed, micDenied, failed }

/// Yordamchi nima qilyapti (`state` xabari).
enum AgentVoiceTalk { listening, thinking, speaking, awaiting }

/// Seans tugash sababi (ekrandagi matn uchun).
enum AgentVoiceEnd {
  none,

  /// Odatdagi tugash (foydalanuvchi yoki server `closed`).
  ended,

  /// Tizim to'xtatdi: telefon qo'ng'irog'i, ilova fonga ketdi yoki qulflandi.
  interrupted,

  /// Qo'ng'iroq audioni band qilgan (ilovadagi qo'ng'iroq, telefon qo'ng'irog'i).
  inCall,

  /// Server band yoki chegara (`server_busy`, `rate_limited`).
  busy,

  /// Yordamchi vaqtincha o'chirilgan (`kill_switch`, `agent_kill_switch`).
  off,

  /// Bugungi so'rovlar chegarasi tugadi (`agent_daily_token_limit`).
  limit,

  /// Shu hisobda ovozli suhbat allaqachon ochiq.
  already,

  /// Aloqa uzildi va [AgentVoiceController.reconnectWindow] ichida tiklanmadi.
  lost,

  /// Mikrofon yoki karnay ishlamadi.
  micFailed,

  /// Ulanib bo'lmadi (boshqa sabab).
  failed,

  /// Yordamchi bu hisobga yopiq (pilotda emas yoki o'chirildi, kd2.md §1): ekran hech narsa demay yopiladi
  /// (7-qoida — yo'q imkoniyat haqida xato yozilmaydi).
  unavailable,
}

/// Suhbat qatori: foydalanuvchi so'zi yoki agent javobi.
@immutable
class AgentVoiceLine {
  const AgentVoiceLine({required this.mine, required this.text, this.kind = ''});

  final bool mine;
  final String text;

  /// Agent javobi turi (`reply`, `briefing`, `callout`, `call_summary`, `error`, …).
  final String kind;
}

/// Ilovada tasdiqlash kerak bo'lgan amal (`app_confirmation_required` yoki ovozda ruxsat etilmagan `approval_request`).
@immutable
class AgentVoiceApproval {
  const AgentVoiceApproval({required this.id, this.summary = '', this.actionType = '', this.external = false});

  final String id;
  final String summary;

  /// Amal turi (`agent.client_message.send` …): xulosa o'zbekcha bo'lgani uchun nomi ilova tilida shundan.
  final String actionType;
  final bool external;
}

@immutable
class AgentVoiceState {
  const AgentVoiceState({
    this.phase = AgentVoicePhase.connecting,
    this.talk = AgentVoiceTalk.listening,
    this.lines = const [],
    this.partial = '',
    this.missed = false,
    this.muted = false,
    this.language = 'uz',
    this.approval,
    this.morePending = 0,
    this.orderToConfirm = '',
    this.callGone = false,
    this.end = AgentVoiceEnd.none,
    this.retryAfter,
    this.ui,
    this.holding = false,
    this.short = false,
  });

  final AgentVoicePhase phase;
  final AgentVoiceTalk talk;
  final List<AgentVoiceLine> lines;

  /// Gapirilayotgan so'z (jonli matn).
  final String partial;

  /// Oxirgi gap tanilmadi (`stt_unavailable`): "yana bir bor ayting".
  final bool missed;
  final bool muted;

  /// `uz` / `ru`.
  final String language;
  final AgentVoiceApproval? approval;

  /// Shu navbatda yaratilgan, ovozda ko'rilmagan boshqa tasdiqlashlar (`approvals_pending`).
  final int morePending;

  /// Agent qo'ng'irog'ida buyurtma — ovozda qabul qilinmaydi, ilovada ochiladi.
  final String orderToConfirm;

  /// Javob berilgan qo'ng'iroq endi faol emas (`callout_rejected`).
  final bool callGone;
  final AgentVoiceEnd end;
  final int? retryAfter;

  /// Oxirgi navbatning ekran qismi (`ui_action`): kartalar, natijalar ro'yxati va takliflar — oynada ko'rinadi.
  final AgentUi? ui;

  final bool holding;

  final bool short;

  /// Seans ochiq (ulanmoqda, jonli yoki qayta ulanmoqda).
  bool get open =>
      phase == AgentVoicePhase.connecting || phase == AgentVoicePhase.live || phase == AgentVoicePhase.reconnecting;

  AgentVoiceState copyWith({
    AgentVoicePhase? phase,
    AgentVoiceTalk? talk,
    List<AgentVoiceLine>? lines,
    String? partial,
    bool? missed,
    bool? muted,
    String? language,
    AgentVoiceApproval? approval,
    bool clearApproval = false,
    int? morePending,
    String? orderToConfirm,
    bool? callGone,
    AgentVoiceEnd? end,
    int? retryAfter,
    AgentUi? ui,
    bool clearUi = false,
    bool? holding,
    bool? short,
  }) => AgentVoiceState(
    phase: phase ?? this.phase,
    talk: talk ?? this.talk,
    lines: lines ?? this.lines,
    partial: partial ?? this.partial,
    missed: missed ?? this.missed,
    muted: muted ?? this.muted,
    language: language ?? this.language,
    approval: clearApproval ? null : (approval ?? this.approval),
    morePending: morePending ?? this.morePending,
    orderToConfirm: orderToConfirm ?? this.orderToConfirm,
    callGone: callGone ?? this.callGone,
    end: end ?? this.end,
    retryAfter: retryAfter ?? this.retryAfter,
    ui: clearUi ? null : (ui ?? this.ui),
    holding: holding ?? this.holding,
    short: short ?? this.short,
  );
}

/// Seans parametrlari (`?call=`, `?order=`, `?briefing=1`).
@immutable
class AgentVoiceArgs {
  const AgentVoiceArgs({
    this.callId = '',
    this.orderId = '',
    this.briefing = false,
    this.drive = false,
    this.hold = false,
  });

  /// Agent oynasidagi ovozli suhbat: yordamchi ekranni boshqaradi (`ui`, `ui_context`, `ui_action`).
  static const window = AgentVoiceArgs(drive: true);

  static const talk = AgentVoiceArgs(drive: true, hold: true);

  final String callId;
  final String orderId;
  final bool briefing;

  /// Ekranni boshqarish yoqilgan (faqat oynadagi seans).
  final bool drive;

  final bool hold;

  @override
  bool operator ==(Object other) =>
      other is AgentVoiceArgs &&
      other.callId == callId &&
      other.orderId == orderId &&
      other.briefing == briefing &&
      other.drive == drive &&
      other.hold == hold;

  @override
  int get hashCode => Object.hash(callId, orderId, briefing, drive, hold);
}

/// Socket ochuvchi: token sarlavhada (`Authorization: Bearer`) — URL'ga (va jurnallarga) tushmaydi. Testlarda soxta
/// kanal.
typedef AgentVoiceConnector = WebSocketChannel Function(Uri uri, Map<String, String> headers);

final agentVoiceConnectorProvider = Provider<AgentVoiceConnector>(
  (ref) =>
      (uri, headers) => IOWebSocketChannel.connect(
        uri,
        headers: headers,
        connectTimeout: const Duration(seconds: 10),
        // WebSocket protokoli ping'i: unga server (uvicorn) o'zi javob beradi, agent band bo'lsa ham. Javob
        // kelmasa socket yopiladi — o'lik ulanish 30 s ichida seziladi.
        pingInterval: AgentVoiceController.pingEvery,
      ),
);

/// Ilovadagi qo'ng'iroq audioni band qilgan (testlarda almashtiriladi).
final agentVoiceInCallProvider = Provider<bool>((ref) => ref.watch(activeCallProvider.select((c) => c != null)));

/// Ilova qulfi mazmunni yopib turibdi (testlarda almashtiriladi).
final agentVoiceLockedProvider = Provider<bool>((ref) => ref.watch(appLockProvider.select((s) => s.blocksContent)));

/// Vaqt manbai: jimlik, qayta ulanish oynasi va gap oxiri shundan (testlarda soxta vaqt).
final agentVoiceClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final agentVoiceStallProvider = Provider<Duration>((ref) => AgentVoiceController.workStall);

/// Server yopgan suhbatning oxirgi gapi ([AgentVoiceController.closeTail]): audio biroz keyin yopiladi. Audio
/// bitta — kutish ham bitta: yangi suhbat (boshqa ekranda ham) yoki qo'ng'iroq uni darhol yopadi, eski suhbat
/// ekrani yopilgan bo'lsa ham.
class AgentVoiceTail {
  AgentVoiceTail(this._audio);

  final AgentAudio _audio;
  Timer? _timer;

  bool get pending => _timer != null;

  /// [after] dan keyin audio yopiladi (oldingi kutish o'rniga).
  void schedule(Duration after) {
    _timer?.cancel();
    _timer = Timer(after, () {
      _timer = null;
      unawaited(_audio.stop());
    });
  }

  /// Kutayotgan bo'lsa — hozir yopadi.
  Future<void> stopNow() async {
    final timer = _timer;
    if (timer == null) return;
    timer.cancel();
    _timer = null;
    await _audio.stop();
  }
}

final agentVoiceTailProvider = Provider<AgentVoiceTail>((ref) {
  final tail = AgentVoiceTail(ref.watch(agentAudioProvider));
  // Qo'ng'iroq audioni oladi: tugayotgan gap ham shu zahoti to'xtaydi.
  ref.listen(agentVoiceInCallProvider, (_, inCall) {
    if (inCall) unawaited(tail.stopNow());
  });
  ref.onDispose(() => unawaited(tail.stopNow()));
  return tail;
});

/// Ochiq ovozli seanslar soni: agent qo'ng'irog'i oynasi shu paytda kutadi (ikkinchi seans ochilmasin — server
/// bittadan ortig'ini rad etadi).
final agentVoiceOpenProvider = NotifierProvider<AgentVoiceOpen, int>(AgentVoiceOpen.new);

class AgentVoiceOpen extends Notifier<int> {
  @override
  int build() => 0;

  void add() => state = state + 1;

  void remove() => state = math.max(0, state - 1);
}

final agentVoiceProvider = NotifierProvider.autoDispose.family<AgentVoiceController, AgentVoiceState, AgentVoiceArgs>(
  AgentVoiceController.new,
);

/// Ovozli yordamchi seansi (`WS /ws/agent/voice`, MD §8, kdoc §1/§11).
///
/// - Ulanish: token `Authorization` sarlavhasida va kamida [tokenLife] amal qiladigan (aks holda oldindan
///   yangilanadi — 30 daqiqalik seans token muddati bilan uzilmasin). Birinchi xabar — `start` (16 kHz mono PCM16,
///   til va yozuv ilova tilidan; qo'ng'iroqqa javobda `call_attempt_id`, bir marta; brifing — bir marta).
/// - Mikrofon doim oqadi (agent gapirayotganda ham — ovoz bilan to'xtatish uchun); ovozsiz rejimda — yuborilmaydi.
/// - Javob ovozi `tts_start` … `tts_end` orasidagi baytlar: avval [preroll] yig'iladi (tarmoq notekisligida
///   uzilmasin), keyin darhol. `tts_end.interrupted` — navbat tashlanadi.
/// - Har 15 s `ping` (server `pong` qaytaradi) va protokol ping'i; [silentFor] davomida (jonli seansda —
///   [liveSilentFor]) hech narsa kelmasa, protokol ping'iga javob kelmasa yoki kutilmagan uzilishda — 1, 2, 5, 10 s kechikish bilan qayta ulanish, [reconnectWindow]
///   gacha ("Aloqa tiklanmoqda"). Bu paytda server eski seansni hali qo'yib yubormagan (`session_already_active`) —
///   [activeRetry] dan keyin, band (`server_busy`) — kutib yana; ulanishlar chegarasi (`rate_limited`) — darhol
///   "band". Qo'ng'iroq qayta da'vo qilinmaydi.
/// - Server suhbatni yopsa (`closed`) mikrofon va socket darhol, navbatdagi gap esa oxirigacha ([closeTail] gacha);
///   `call_summary` o'zi kelsa ham ko'rsatiladi (keyingi bir xil `agent_text` — takror emas).
/// - Til almashtirish — yangi seans (`stop`, keyin boshqa tildagi `start`): `language` xabari serverda alohida
///   bayroq ortida va ilova uni bilmaydi. Qo'ng'iroqqa javob seansida til almashtirilmaydi (qo'ng'iroq tugab qoladi).
/// - Qo'ng'iroq boshlansa yoki ilova qulflansa seans tugaydi (ilova fonga ketganini ekran aytadi — [halt]); audio
///   faqat shu seans ochgan bo'lsa yopiladi. Tasdiqlash ilovada — hech narsa o'zi tasdiqlanmaydi.
/// - Qayta boshlash ([restart]) — o'sha obyekt, toza holat: Riverpod qayta qurishda notifier'ni saqlaydi, shuning
///   uchun [build] hamma seans maydonini tozalaydi, eski asinxron ishlar [_gen] bilan tashlanadi.
class AgentVoiceController extends Notifier<AgentVoiceState> {
  AgentVoiceController(this.args);

  final AgentVoiceArgs args;

  /// `ping` xabari va WebSocket protokoli ping'i oralig'i.
  static const pingEvery = Duration(seconds: 15);

  /// `ready` kelmaguncha serverdan (pong ham) shuncha vaqt hech narsa kelmasa — ulanish o'lik.
  static const silentFor = Duration(seconds: 35);

  /// Jonli seansda dastur darajasidagi jimlik chegarasi. Uzoq navbatda (LLM) server `ping` xabariga javob bermasligi
  /// mumkin: navbat seans qulfini ushlab turadi, 60 s lik tekshiruv o'sha qulfni kutadi — holat `listening` ga
  /// qaytgan bo'lsa ham (foydalanuvchi navbat paytida gapirsa). O'lik ulanishni protokol ping'i sezadi ([pingEvery]).
  static const liveSilentFor = Duration(seconds: 150);

  /// Server shuncha vaqt jim bo'lsa mikrofon kadrlari yuborilmay turadi. Sog'lom seansda `pong` har [pingEvery] da
  /// keladi. Jimlik — server o'qimayapti (uzoq navbat seans qulfini ushlab turibdi): 100 ms lik kadrlar uning
  /// navbatini (512 ta) to'ldirib, WebSocket o'qishni to'xtatardi — protokol ping'iga ham javob kelmay, ishlayotgan
  /// seans uzilardi. Server yana yozishi bilan kadrlar davom etadi.
  static const micHoldAfter = Duration(seconds: 25);

  /// Qayta ulanishda server eski seansni hali qo'yib yubormagan (`session_already_active`): u o'lik ulanishni
  /// sezguncha (ko'pi bilan 90 s). Har urinish backend chegarasidan yeydi (10 daqiqada 20 ta) — siyrakroq.
  static const activeRetry = Duration(seconds: 15);

  /// Server suhbatni yopganda navbatdagi ovoz (xayrlashuv, xulosa) ko'pi bilan shuncha oxirigacha eshitiladi.
  static const closeTail = Duration(seconds: 2);

  /// Uzilgandan keyin shuncha vaqt qayta ulanishga uriniladi (server seans qulfi 90 s).
  static const reconnectWindow = Duration(seconds: 100);

  /// Javob ovozi shuncha yig'ilgach ijro boshlanadi.
  static const preroll = Duration(milliseconds: 150);

  /// Jonli matn shuncha vaqt yangilanmasa — o'chadi (gap tanilmagan).
  static const partialFade = Duration(seconds: 4);

  /// Ulanishdagi token kamida shuncha amal qilsin (seans 30 daqiqagacha).
  static const tokenLife = Duration(minutes: 29);

  static const holdTail = Duration(milliseconds: 280);
  static const holdMin = Duration(milliseconds: 80);
  static const holdMax = Duration(seconds: 45);
  static const holdIdle = Duration(seconds: 20);
  static const heardWithin = Duration(seconds: 4);
  static const readyWithin = Duration(seconds: 15);
  static const workStall = Duration(seconds: 75);
  static const holdSpeechTail = Duration(seconds: 90);
  static const turnWithin = Duration(seconds: 90);
  static const maxQueuedChunks = 160;
  static const rateFactor = 1.2;
  static const burstMs = 4000.0;
  static const bytesPerMs = 32;
  static const drainEvery = Duration(milliseconds: 100);

  static const _backoff = [1, 2, 5, 10];
  static const _screenOwner = 'agent-voice';

  final level = ValueNotifier<double>(0);
  final _micQueue = <Uint8List>[];
  bool _holding = false;
  bool _pendingHold = false;
  bool _endPending = false;
  bool _awaitTurn = false;
  bool _firstFrame = true;
  double _sentMs = 0;
  double _heldMs = 0;
  int _turn = -1;
  int _carry = -1;
  DateTime? _readyAt;
  Timer? _holdTimer;
  Timer? _holdMaxTimer;
  Timer? _idleTimer;
  Timer? _heardTimer;
  Timer? _turnTimer;
  Timer? _drainTimer;
  Timer? _stallTimer;
  Timer? _speakTimer;
  AgentVoiceTalk _serverTalk = AgentVoiceTalk.listening;
  bool _workSeen = false;
  bool _drove = false;
  Duration _stall = workStall;
  AgentChatController? _chat;

  WebSocketChannel? _ws;
  StreamSubscription<Object?>? _wsSub;
  StreamSubscription<Uint8List>? _micSub;
  Timer? _ping;
  Timer? _retry;
  Timer? _switchTimer;
  Timer? _partialTimer;
  SocketToken? _token;
  bool _ready = false;
  bool _speaking = false;
  int _ttsRate = 16000;
  int _attempt = 0;
  bool _stopped = false;
  bool _renewed = false;

  /// Qayta ulanish boshlangan payt (null — birinchi ulanish yoki jonli).
  DateTime? _lostAt;

  /// Til almashtirilmoqda: eski seans yopilgach shu til bilan yangisi.
  String? _switchTo;

  /// Brifing so'raldi (bir marta) va shu ulanishning `start` ida bor.
  bool _briefingDone = false;
  bool _startHadBriefing = false;

  /// Qo'ng'iroq da'vo qilingan (qayta boshlashda ham qayta yuborilmaydi).
  bool _claimed = false;

  /// Audio shu seans ochgan (`start` → ok): faqat shunda yopiladi.
  bool _ownsAudio = false;

  /// [agentVoiceOpenProvider] ga qo'shilgan.
  bool _counted = false;

  /// Ekran o'chmasin (seans ochiq).
  bool _screenOn = false;

  /// Seans avlodi: qayta boshlashda oshadi, eski kutishlar tashlanadi.
  int _gen = 0;
  DateTime _heard = DateTime(0);

  /// Javob ovozi boshidagi bufer (null — to'g'ridan-to'g'ri).
  BytesBuilder? _pre;

  /// Navbatdagi javob ovozi taxminan qachon tugaydi (ijroga berilgan baytlar uzunligidan).
  DateTime _playEnd = DateTime(0);

  /// Server yopgandan keyin audio kechiktirib yopiladi ([closeTail]; umumiy — [agentVoiceTailProvider]).
  late AgentVoiceTail _tail;

  /// Ko'rsatilgan qo'ng'iroq xulosasi: `end_call` da u `agent_text` bo'lib yana keladi — bir marta.
  String? _summaryShown;

  /// Til almashtirish uchun eski seans yopilgan payt (server uni o'zi, bir zumda bo'shatadi).
  DateTime? _switchedAt;
  String _calloutOrder = '';

  /// `approval_request` xulosalari va amal turlari: `app_confirmation_required` da ular kelmaydi.
  final Map<String, ({String summary, String actionType})> _summaries = {};

  /// Ilova imkoniyatlari (`ui`): faqat oynadagi seansda va shartnoma o'qilgan bo'lsa.
  Map<String, Object>? _uiCaps;

  /// Server ekran boshqaruvini qabul qildi (`ready.ui.enabled`).
  bool _uiOn = false;
  Timer? _ctxTimer;

  /// Oxirgi yuborilgan `ui_context` (bir xilini qayta yubormaslik uchun).
  String _ctxSent = '';
  late String _script;

  /// Seans boshida olinadi (yopilishda `ref` ishlatib bo'lmaydi).
  late AgentAudio _audio;
  late AgentApi _api;
  late CallDevice _device;
  late AgentVoiceOpen _sessions;
  late AgentConversation _conversation;
  DateTime Function() _now = DateTime.now;

  @override
  AgentVoiceState build() {
    _gen++;
    _now = ref.read(agentVoiceClockProvider);
    _stall = ref.read(agentVoiceStallProvider);
    _resetSession();
    _audio = ref.read(agentAudioProvider);
    _tail = ref.read(agentVoiceTailProvider);
    _api = ref.read(agentApiProvider);
    _device = ref.read(callDeviceProvider);
    _sessions = ref.read(agentVoiceOpenProvider.notifier);
    _conversation = ref.read(agentConversationProvider.notifier);
    ref.onDispose(_dispose);
    ref.listen(agentConversationProvider.select((c) => c.epoch), (prev, next) {
      if (args.callId.isEmpty && prev != null && prev != next) halt(AgentVoiceEnd.ended);
    });
    // Qo'ng'iroq boshlansa audio uniki: suhbat to'xtaydi. Qulf ortida mikrofon va ovoz ishlamasin.
    ref.listen(agentVoiceInCallProvider, (_, inCall) {
      if (inCall) halt(AgentVoiceEnd.inCall);
    });
    ref.listen(agentVoiceLockedProvider, (_, locked) {
      if (locked) halt(AgentVoiceEnd.interrupted);
    });
    if (args.drive) {
      // Ko'rinib turgan sahifa yoki tanlov o'zgardi — agent bilsin ("shu buyurtma", "bu nima?").
      ref.listen(agentUiLocationProvider, (_, _) => _contextChanged());
      ref.listen(agentScreenReportProvider, (_, _) => _contextChanged());
    }
    _chat = ref.read(agentChatProvider.notifier);
    final variant = _variantNow();
    _script = switch (variant) {
      SttVariant.uzCyrl => 'cyrl',
      SttVariant.uzLatnNew => 'latn_new',
      SttVariant.uzLatnOld => 'latn_old',
      SttVariant.ru => switch (ref.read(localeProvider).toString()) {
        'uz_Cyrl' => 'cyrl',
        'uz_Latn' => 'latn_new',
        _ => 'latn_old',
      },
    };
    if (_pendingHold) {
      _pendingHold = false;
      _holding = true;
      _heldMs = 0;
      _holdMaxTimer = Timer(holdMax, release);
    }
    final gen = _gen;
    scheduleMicrotask(() => _open(gen));
    return AgentVoiceState(language: variant == SttVariant.ru ? 'ru' : 'uz', holding: _holding);
  }

  SttVariant _variantNow() {
    final lang = AppLanguage.fromLocale(ref.read(localeProvider));
    final prefs = ref.read(liveSttAvailableProvider);
    return prefs?.effective(lang) ?? SttVariant.forApp(lang) ?? SttVariant.uzLatnOld;
  }

  /// Yangi seans uchun toza maydonlar (`_claimed` qoladi).
  void _resetSession() {
    final stale = _turn;
    _turn = -1;
    if (stale >= 0) scheduleMicrotask(() => _abandon(stale));
    _holdTimer?.cancel();
    _holdTimer = null;
    _holdMaxTimer?.cancel();
    _holdMaxTimer = null;
    _idleTimer?.cancel();
    _idleTimer = null;
    _heardTimer?.cancel();
    _heardTimer = null;
    _turnTimer?.cancel();
    _turnTimer = null;
    _drainTimer?.cancel();
    _drainTimer = null;
    _stallTimer?.cancel();
    _stallTimer = null;
    _speakTimer?.cancel();
    _speakTimer = null;
    _workSeen = false;
    _drove = false;
    _serverTalk = AgentVoiceTalk.listening;
    _micQueue.clear();
    _holding = false;
    _endPending = false;
    _awaitTurn = false;
    _firstFrame = true;
    _sentMs = 0;
    _heldMs = 0;
    _carry = -1;
    _readyAt = null;
    level.value = 0;
    _retry?.cancel();
    _retry = null;
    _ping?.cancel();
    _ping = null;
    _switchTimer?.cancel();
    _switchTimer = null;
    _partialTimer?.cancel();
    _partialTimer = null;
    _ready = false;
    _speaking = false;
    _ttsRate = 16000;
    _attempt = 0;
    _stopped = false;
    _renewed = false;
    _lostAt = null;
    _switchTo = null;
    _briefingDone = false;
    _startHadBriefing = false;
    _pre = null;
    _playEnd = DateTime(0);
    _summaryShown = null;
    _switchedAt = null;
    _calloutOrder = '';
    _summaries.clear();
    _uiOn = false;
    _ctxTimer?.cancel();
    _ctxTimer = null;
    _ctxSent = '';
  }

  bool _alive(int gen) => ref.mounted && !_stopped && gen == _gen;

  Future<void> _open(int gen) async {
    if (!_alive(gen)) return;
    if (ref.read(agentVoiceInCallProvider)) return _fail(AgentVoiceEnd.inCall);
    final perm = await ref.read(voiceNotePlatformProvider).requestMicPermission();
    if (!_alive(gen)) return;
    if (perm == VoiceMicPermission.denied) {
      state = state.copyWith(phase: AgentVoicePhase.micDenied);
      return;
    }
    // Ruxsat oynasi paytida qo'ng'iroq boshlangan bo'lishi mumkin.
    if (ref.read(agentVoiceInCallProvider)) return _fail(AgentVoiceEnd.inCall);
    // Bir vaqtda bitta suhbat (masalan, «Yana N ta» → hub → yana «Ovoz bilan gaplashish»): audio bitta, ikkinchisi
    // birinchisining mikrofon va ovozini yopib qo'yardi.
    if (ref.read(agentVoiceOpenProvider) > 0) return _fail(AgentVoiceEnd.already);
    if (_tail.pending) {
      // Oldingi suhbatning oxirgi gapi hali yangrayapti — yangi suhbat audioni ochishidan oldin yopiladi.
      await _tail.stopNow();
      if (!_alive(gen)) return;
    }
    final started = await _audio.start();
    if (started == AgentAudioStart.ok && !_alive(gen)) {
      // Kutish paytida seans yopildi — ochilgan audio darhol yopiladi.
      unawaited(_audio.stop());
      return;
    }
    if (!_alive(gen)) return;
    switch (started) {
      case AgentAudioStart.ok:
        break;
      case AgentAudioStart.denied:
        state = state.copyWith(phase: AgentVoicePhase.micDenied);
        return;
      case AgentAudioStart.busy:
        return _fail(AgentVoiceEnd.inCall);
      case AgentAudioStart.failed:
        return _fail(AgentVoiceEnd.micFailed);
    }
    _ownsAudio = true;
    if (args.hold) unawaited(_audio.setMuted(!_holding));
    _sessions.add();
    _counted = true;
    _screenOn = true;
    unawaited(_device.keepScreenOn(_screenOwner, true));
    _micSub = _audio.mic.listen(_onMic, onError: _onAudioError);
    if (args.drive) {
      final ui = await agentUiPayloadOf(ref);
      if (!_alive(gen)) return;
      _uiCaps = ui?.ui;
    }
    await _connect(gen);
  }

  Future<void> _connect(int gen) async {
    _token ??= SocketToken(ref.read(apiClientProvider));
    final token = await _token!.read(minLife: tokenLife);
    if (!_alive(gen)) return;
    if (token == null) return _fail(AgentVoiceEnd.failed);
    final uri = Uri.parse('${Env.wsBase}/ws/agent/voice');
    final WebSocketChannel ws;
    try {
      ws = ref.read(agentVoiceConnectorProvider)(uri, {'Authorization': 'Bearer $token'});
    } catch (_) {
      _scheduleRetry(gen);
      return;
    }
    _ws = ws;
    _ready = false;
    _speaking = false;
    _pre = null;
    _firstFrame = true;
    _heard = _now();
    // Qo'l berish xatosi `stream` da ham keladi (qayta ulanish o'sha yerda); `ready` xatosi jim yutiladi —
    // aks holda u "Unhandled Exception" bo'lib manzil bilan jurnalga tushardi.
    unawaited(ws.ready.then<void>((_) {}, onError: (Object _) {}));
    _wsSub = ws.stream.listen(
      _onFrame,
      onDone: () => _onClosed(gen),
      onError: (Object e) => _onClosed(gen, e),
      cancelOnError: true,
    );
    _startHadBriefing = args.briefing && !_briefingDone;
    final convId = args.callId.isEmpty ? _conversation.current() : '';
    final ctx = _uiCaps == null ? null : _contextNow();
    _ctxSent = ctx == null ? '' : jsonEncode(ctx);
    _send({
      'type': 'start',
      'language': state.language,
      'script': state.language == 'ru' ? 'native' : _script,
      'format': 'pcm_s16le',
      'sample_rate': 16000,
      'channels': 1,
      'tts': true,
      if (args.hold) 'push_to_talk': true,
      if (convId.isNotEmpty) 'conversation_id': convId,
      if (args.orderId.isNotEmpty) 'order_id': args.orderId,
      if (args.callId.isNotEmpty && !_claimed) 'call_attempt_id': args.callId,
      if (_startHadBriefing) 'briefing': true,
      if (ctx != null) ...{'ui': _uiCaps, 'ui_context': ctx},
    });
    _ping?.cancel();
    _ping = Timer.periodic(pingEvery, (_) {
      if (!_alive(gen) || _ws != ws) return;
      // Jonli seansda — uzoq navbat uchun [liveSilentFor]; qayta ulanishda (`ready` hali kelmagan) — [silentFor].
      final limit = _ready ? liveSilentFor : silentFor;
      if (_now().difference(_heard) > limit) {
        // Yo'l jim uzilgan (NAT, tarmoq almashdi): socket o'lik — qayta ulanish.
        _closeSocket();
        _scheduleRetry(gen);
        return;
      }
      _send({'type': 'ping'});
    });
  }

  void _send(Map<String, Object?> m) {
    try {
      _ws?.sink.add(jsonEncode(m));
    } catch (_) {
      // Uzilgan — onDone qayta ulaydi.
    }
  }

  void _onMic(Uint8List chunk) {
    if (_stopped || state.muted) return;
    if (args.hold) return _onHoldMic(chunk);
    if (!_ready) return;
    if (_now().difference(_heard) > micHoldAfter) return;
    try {
      _ws?.sink.add(_firstFrame ? pcmSafeFirst(chunk) : chunk);
      _firstFrame = false;
    } catch (_) {}
  }

  void _onHoldMic(Uint8List chunk) {
    if (!_holding) return;
    if (_holdTimer == null) _heldMs += chunk.length / bytesPerMs;
    level.value = pcmLevel(chunk);
    _micQueue.add(chunk);
    if (_micQueue.length > maxQueuedChunks) _micQueue.removeAt(0);
    _drainMic();
  }

  void _drainMic() {
    final ws = _ws;
    final at = _readyAt;
    if (!_ready || ws == null || at == null || _stopped) return;
    while (_micQueue.isNotEmpty) {
      final chunk = _micQueue.first;
      final budget = _now().difference(at).inMilliseconds * rateFactor + burstMs;
      if (_sentMs + chunk.length / bytesPerMs > budget) {
        _drainTimer ??= Timer(drainEvery, () {
          _drainTimer = null;
          _drainMic();
        });
        return;
      }
      _micQueue.removeAt(0);
      try {
        ws.sink.add(_firstFrame ? pcmSafeFirst(chunk) : chunk);
        _firstFrame = false;
      } catch (_) {}
      _sentMs += chunk.length / bytesPerMs;
    }
    if (_endPending && !_holding) {
      _endPending = false;
      _send({'type': 'end_turn'});
      _heardTimer?.cancel();
      final gen = _gen;
      _heardTimer = Timer(heardWithin, () {
        if (!_alive(gen) || !_awaitTurn) return;
        _awaitTurn = false;
        state = state.copyWith(missed: true);
        _armIdle();
      });
    }
  }

  bool get finishing => args.hold && (_awaitTurn || _endPending);

  void press() {
    if (!args.hold || !ref.mounted) return;
    if (!state.open) {
      _pendingHold = true;
      ref.invalidateSelf();
      return;
    }
    _beginHold();
  }

  void release() {
    if (!args.hold || !ref.mounted) return;
    if (_pendingHold) {
      _pendingHold = false;
      return;
    }
    if (!_holding || _holdTimer != null) return;
    _holdTimer = Timer(holdTail, _endHold);
  }

  void _beginHold() {
    _holdTimer?.cancel();
    _holdTimer = null;
    _idleTimer?.cancel();
    _heardTimer?.cancel();
    _holdMaxTimer?.cancel();
    final playing = _speaking || state.talk == AgentVoiceTalk.speaking || _playEnd.isAfter(_now());
    if (playing) {
      if (_ready) {
        interrupt();
      } else {
        _flushAudio();
      }
    }
    _speakTimer?.cancel();
    _stallTimer?.cancel();
    _stallTimer = null;
    _settleTurn();
    _holding = true;
    _endPending = false;
    _awaitTurn = false;
    _micQueue.clear();
    _heldMs = 0;
    _holdMaxTimer = Timer(holdMax, release);
    unawaited(_audio.setMuted(false));
    state = state.copyWith(holding: true, partial: '', missed: false, short: false);
  }

  void _endHold() {
    _holdTimer = null;
    _holdMaxTimer?.cancel();
    _holdMaxTimer = null;
    _holding = false;
    level.value = 0;
    unawaited(_audio.setMuted(true));
    if (_heldMs < holdMin.inMilliseconds) {
      _micQueue.clear();
      _endPending = false;
      if (ref.mounted) state = state.copyWith(holding: false, short: true);
      _armIdle();
      return;
    }
    _endPending = true;
    _awaitTurn = true;
    final gen = _gen;
    _heardTimer?.cancel();
    _heardTimer = Timer(readyWithin, () {
      if (!_alive(gen) || !_awaitTurn) return;
      _awaitTurn = false;
      _endPending = false;
      _micQueue.clear();
      state = state.copyWith(missed: true);
      _armIdle();
    });
    if (ref.mounted) state = state.copyWith(holding: false);
    _drainMic();
  }

  void _armIdle() {
    if (!args.hold) return;
    _idleTimer?.cancel();
    final gen = _gen;
    final left = _playEnd.difference(_now());
    final after = left.isNegative ? holdIdle : holdIdle + left;
    _idleTimer = Timer(after, () {
      if (!_alive(gen) || _holding || !state.open) return;
      if (_playEnd.isAfter(_now())) return _armIdle();
      halt(AgentVoiceEnd.ended);
    });
  }

  void _abandon(int id) {
    try {
      _chat?.voiceAbandoned(id);
    } catch (_) {}
  }

  void _settleTurn() {
    final id = _turn;
    if (id < 0) return;
    _turnTimer?.cancel();
    _turnTimer = null;
    _chat?.voiceFinished(id, drove: _drove);
    _turn = -1;
  }

  void _onHeard(String text) {
    _awaitTurn = false;
    _heardTimer?.cancel();
    _workSeen = false;
    _drove = false;
    if (!args.drive) return;
    final gen = _gen;
    if (args.hold) {
      _turn = _chat?.voiceAsked(text) ?? -1;
      _turnTimer?.cancel();
      final id = _turn;
      _turnTimer = Timer(turnWithin, () => _abandon(id));
    }
    unawaited(
      agentOpenLocally(
        ref,
        text,
        key: 'voice-$gen-${state.lines.length}',
        voice: true,
        stale: () => !_alive(gen),
      ).then((route) {
        if (route.isNotEmpty) _drove = true;
      }),
    );
  }

  void _onAnswer(Map<String, dynamic> m, String text) {
    _awaitTurn = false;
    _heardTimer?.cancel();
    _turnTimer?.cancel();
    if (text.isEmpty || _turn < 0) return;
    _chat?.voiceAnswered(
      _turn,
      text: text,
      runId: str(m['run_id']).trim(),
      ui: state.ui,
      openItems: strList(m['open_items']),
    );
  }

  void _onHoldState(String name) {
    if (name == 'thinking' || name == 'speaking') {
      _awaitTurn = false;
      _workSeen = true;
      _heardTimer?.cancel();
      _idleTimer?.cancel();
    } else if (name == 'listening' && !_holding) {
      if (_workSeen) {
        _workSeen = false;
        _settleTurn();
      }
      _armIdle();
    }
  }

  void _watch() {
    if (!args.hold) return;
    final busy =
        _ready &&
        !_holding &&
        (_awaitTurn ||
            _speaking ||
            _serverTalk == AgentVoiceTalk.thinking ||
            _serverTalk == AgentVoiceTalk.speaking);
    _stallTimer?.cancel();
    _stallTimer = null;
    if (!busy) return;
    final gen = _gen;
    final left = _playEnd.difference(_now());
    _stallTimer = Timer(left.isNegative ? _stall : _stall + left, () => _unstick(gen));
  }

  void _unstick(int gen) {
    _stallTimer = null;
    if (!_alive(gen) || !state.open || _holding || !_ready) return;
    _awaitTurn = false;
    _endPending = false;
    _workSeen = false;
    _heardTimer?.cancel();
    _idleTimer?.cancel();
    _micQueue.clear();
    _speaking = false;
    _serverTalk = AgentVoiceTalk.listening;
    _pre = null;
    _flushAudio();
    final id = _turn;
    _turn = -1;
    _turnTimer?.cancel();
    if (id >= 0) _abandon(id);
    _closeSocket();
    _attempt = 0;
    state = state.copyWith(talk: AgentVoiceTalk.listening, partial: '', missed: false);
    _scheduleRetry(gen);
  }

  AgentVoiceTalk _localTalk(AgentVoiceTalk t) {
    _speakTimer?.cancel();
    _speakTimer = null;
    if (!args.hold || t != AgentVoiceTalk.listening) return t;
    final left = _playEnd.difference(_now());
    if (left <= Duration.zero) return t;
    final gen = _gen;
    _speakTimer = Timer(left, () {
      _speakTimer = null;
      if (!_alive(gen) || state.talk != AgentVoiceTalk.speaking || _speaking) return;
      state = state.copyWith(talk: AgentVoiceTalk.listening);
      if (!_holding) _armIdle();
      _watch();
    });
    return AgentVoiceTalk.speaking;
  }

  /// Native audio to'xtadi (`interrupted` — tizim oldi, `audio_lost` — tiklanmadi). Native o'zi yopilgan.
  void _onAudioError(Object e) {
    if (_stopped || !ref.mounted) return;
    _ownsAudio = false;
    final code = e is PlatformException ? e.code : '';
    _send({'type': 'stop'});
    if (code == 'interrupted') {
      _finish(AgentVoiceEnd.interrupted);
    } else {
      _fail(AgentVoiceEnd.micFailed);
    }
  }

  void _onFrame(Object? frame) {
    if (!ref.mounted || _stopped) return;
    _heard = _now();
    if (frame is List<int>) {
      if (_speaking) _playChunk(frame is Uint8List ? frame : Uint8List.fromList(frame));
      _watch();
      return;
    }
    if (frame is! String) return;
    final Map<String, dynamic> m;
    try {
      m = dict(jsonDecode(frame));
    } catch (_) {
      return;
    }
    handle(m);
    if (str(pick(m, const ['type', 'event'])) != 'pong') _watch();
  }

  /// Javob ovozi: boshida [preroll] yig'iladi, keyin to'g'ridan-to'g'ri.
  void _playChunk(Uint8List chunk) {
    var bytes = chunk;
    if (_carry >= 0) {
      bytes = Uint8List(chunk.length + 1)
        ..[0] = _carry
        ..setRange(1, chunk.length + 1, chunk);
      _carry = -1;
    }
    if (bytes.length.isOdd) {
      _carry = bytes[bytes.length - 1];
      bytes = Uint8List.sublistView(bytes, 0, bytes.length - 1);
    }
    if (bytes.isEmpty) return;
    final pre = _pre;
    if (pre == null) {
      _play(bytes);
      return;
    }
    pre.add(bytes);
    if (pre.length >= _ttsRate * 2 * preroll.inMilliseconds ~/ 1000) _releasePre();
  }

  void _releasePre() {
    final pre = _pre;
    _pre = null;
    if (pre != null && pre.length > 0) _play(pre.takeBytes());
  }

  /// Ijroga (navbat oxiriga); [_playEnd] — navbat taxminan qachon tugaydi (16 bit mono).
  void _play(Uint8List bytes) {
    final now = _now();
    final from = _playEnd.isAfter(now) ? _playEnd : now;
    _playEnd = from.add(Duration(microseconds: bytes.length * 1000000 ~/ (_ttsRate * 2)));
    unawaited(_audio.play(bytes, _ttsRate));
  }

  /// Navbatdagi ovoz tashlanadi (bo'lindi, til almashdi).
  void _flushAudio() {
    _carry = -1;
    _playEnd = DateTime(0);
    unawaited(_audio.flush());
  }

  /// Navbatda qolgan ovoz ([closeTail] gacha).
  Duration _speechLeft() {
    final left = _playEnd.difference(_now());
    if (left.isNegative) return Duration.zero;
    final cap = args.hold ? holdSpeechTail : closeTail;
    return left > cap ? cap : left;
  }

  /// Bitta JSON xabar (testlar ham chaqiradi).
  @visibleForTesting
  void handle(Map<String, dynamic> m) {
    if (args.callId.isEmpty) {
      final cid = str(m['conversation_id']).trim();
      if (cid.isNotEmpty) _conversation.adopt(cid);
    }
    switch (str(pick(m, const ['type', 'event']))) {
      case 'ready':
        _ready = true;
        _serverTalk = AgentVoiceTalk.listening;
        _attempt = 0;
        _lostAt = null;
        _switchedAt = null;
        _renewed = false;
        if (_startHadBriefing) _briefingDone = true;
        if (args.callId.isNotEmpty) _claimed = true;
        _readyAt = _now();
        _sentMs = 0;
        final tts = dict(m['tts']);
        final rate = intOf(tts['sample_rate']);
        if (rate > 0) _ttsRate = rate;
        final lang = str(m['language']).trim();
        _uiOn = _uiCaps != null && boolOf(dict(m['ui'])['enabled']);
        state = state.copyWith(
          phase: AgentVoicePhase.live,
          talk: AgentVoiceTalk.listening,
          language: lang == 'uz' || lang == 'ru' ? lang : null,
        );
        if (args.hold) {
          _armIdle();
          _drainMic();
        }
      case 'state':
        _serverTalk = switch (str(m['state'])) {
          'thinking' => AgentVoiceTalk.thinking,
          'speaking' => AgentVoiceTalk.speaking,
          'awaiting_confirmation' => AgentVoiceTalk.awaiting,
          _ => AgentVoiceTalk.listening,
        };
        state = state.copyWith(talk: _localTalk(_serverTalk));
        if (args.hold) _onHoldState(str(m['state']));
      case 'no_speech':
        if (_holding) break;
        _partialTimer?.cancel();
        _partialTimer = null;
        _heardTimer?.cancel();
        _heardTimer = null;
        _awaitTurn = false;
        _endPending = false;
        state = state.copyWith(talk: AgentVoiceTalk.listening, partial: '', missed: true);
        if (args.hold) _armIdle();
      case 'partial':
        final text = str(m['text']).trim();
        state = state.copyWith(partial: text, missed: false);
        _partialTimer?.cancel();
        // Gap tanilmay qolsa (juda qisqa, tanib bo'lmadi) `transcript` kelmaydi — eski matn osilib qolmasin.
        _partialTimer = Timer(partialFade, () {
          if (ref.mounted && state.partial == text) state = state.copyWith(partial: '');
        });
      case 'transcript':
        _partialTimer?.cancel();
        final text = str(m['text']).trim();
        state = state.copyWith(
          partial: '',
          missed: false,
          short: false,
          clearUi: args.hold,
          lines: text.isEmpty ? state.lines : [...state.lines, AgentVoiceLine(mine: true, text: text)],
        );
        if (text.isNotEmpty) _onHeard(text);
      case 'agent_text':
        final kind = str(m['kind'], 'reply');
        final text = str(m['text']).trim();
        // `end_call` xulosani `call_summary` dan keyin shu matn bilan aytadi — ikki marta yozilmaydi.
        if (kind == 'call_summary' && text.isNotEmpty && text == _summaryShown) {
          _summaryShown = null;
          return;
        }
        _agentLine(text, kind);
        _workSeen = true;
        if (args.hold) _onAnswer(m, text);
      case 'call_summary':
        // Ba'zi yakunlarda (90 s jimlik, seans muddati, brifing qo'ng'irog'i keyinga qoldirildi) xulosa faqat shu
        // hodisada keladi — darhol ko'rsatiladi. Til almashtirish uchun yuborilgan `stop` — suhbat oxiri emas: server
        // xayrlashuv xulosasini yuborsa ham, u suhbat o'rtasida chiqmaydi.
        final text = str(m['text']).trim();
        if (text.isNotEmpty && _switchTo == null) {
          _agentLine(text, 'call_summary');
          _summaryShown = text;
        }
      case 'briefing':
        // Matni keyingi `agent_text` (kind: briefing) bilan keladi — ikki marta yozilmaydi.
        break;
      case 'tts_start':
        final rate = intOf(m['sample_rate']);
        if (rate > 0) _ttsRate = rate;
        _speaking = true;
        _carry = -1;
        _pre = BytesBuilder(copy: false);
      case 'tts_end':
        _speaking = false;
        if (boolOf(m['interrupted'])) {
          _pre = null;
          _flushAudio();
        } else {
          _releasePre();
        }
      case 'tts_degraded':
        _speaking = false;
        _releasePre();
      case 'approval_request':
        final id = str(m['approval_id']).trim();
        final summary = str(m['summary']).trim();
        final type = str(m['action_type']).trim();
        if (id.isNotEmpty && (summary.isNotEmpty || type.isNotEmpty)) {
          _summaries[id] = (summary: summary, actionType: type);
        }
        if (args.hold && id.isNotEmpty) _chat?.voiceApproval(_turn, id);
        if (id.isNotEmpty && !boolOf(m['voice_allowed'], true)) {
          state = state.copyWith(
            approval: AgentVoiceApproval(id: id, summary: summary, actionType: type, external: true),
          );
        }
      case 'app_confirmation_required':
        final id = str(m['approval_id']).trim();
        if (id.isNotEmpty) {
          final prev = state.approval?.id == id ? state.approval : null;
          final known = _summaries[id];
          String first(List<String?> values) =>
              values.map((v) => (v ?? '').trim()).firstWhere((v) => v.isNotEmpty, orElse: () => '');
          state = state.copyWith(
            approval: AgentVoiceApproval(
              id: id,
              summary: first([prev?.summary, known?.summary, str(m['summary'])]),
              actionType: first([prev?.actionType, known?.actionType, str(m['action_type'])]),
              external: str(m['risk']) != 'medium',
            ),
          );
        }
      case 'approvals_pending':
        var count = intOf(m['count']);
        if (count <= 0) count = listOf(m['approval_ids']).length;
        state = state.copyWith(morePending: math.max(0, count));
      case 'approval_result':
        final id = str(m['approval_id']).trim();
        if (state.approval?.id != id) break;
        // Faqat yakuniy natija kartani olib tashlaydi. `denied` (ovozda mumkin emas), `deferred` (keyinroq) —
        // tasdiqlash hali kutilmoqda, karta qoladi; boshqasida qayta o'qiladi.
        switch (str(m['status'])) {
          case 'executed' || 'rejected' || 'closed':
            state = state.copyWith(clearApproval: true);
          case 'denied' || 'deferred':
            break;
          default:
            unawaited(refreshApproval());
        }
      case 'callout':
        if (str(m['kind']) == 'order_accept' && str(m['subject_type']).contains('order')) {
          _calloutOrder = str(m['subject_id']).trim();
        }
      case 'callout_result':
        if (str(m['next']) == 'confirm_in_app' && _calloutOrder.isNotEmpty) {
          state = state.copyWith(orderToConfirm: _calloutOrder);
        }
      case 'callout_rejected':
        _claimed = true;
        state = state.copyWith(callGone: true);
      case 'language_changed':
        final lang = str(m['language']).trim();
        if (lang.isNotEmpty) state = state.copyWith(language: lang);
      case 'ui_action':
        _onUiAction(m);
      case 'closed':
        if (_switchTo != null) return _switchNow(_gen);
        // Server yopdi (xayrlashuv yoki xulosa aytilgach): mikrofon va socket darhol, navbatdagi gap oxirigacha.
        _settleTurn();
        _finish(AgentVoiceEnd.ended, audioTail: _speechLeft());
      case 'error':
        _onError(m);
    }
  }

  /// Ekran amallari (javob ovozidan oldin keladi): darhol bajariladi — ekran o'zgarayotganda yordamchi gapira
  /// boshlaydi. Kartalar va takliflar oynada ko'rinadi.
  void _onUiAction(Map<String, dynamic> m) {
    if (!args.drive) return;
    final ui = AgentUi.fromVoiceEvent(m);
    final run = str(m['run_id']).trim();
    state = state.copyWith(ui: ui);
    _workSeen = true;
    if (!ui.drives || run.isEmpty) return;
    _drove = true;
    final gen = _gen;
    ref
        .read(agentDriveProvider.notifier)
        .submit(
          runId: run,
          ui: ui,
          voice: true,
          // Bajarilmagani aytiladi — yordamchi izohni o'zi gapiradi.
          report: (actionId, code) {
            if (_alive(gen) && _ready) {
              _send({'type': 'ui_result', 'action_id': actionId, 'status': 'failed', 'code': code});
            }
          },
        );
  }

  Map<String, Object> _contextNow() => agentUiContextNow(ref);

  /// Sahifa almashdi: bir zumdan keyin (ketma-ket o'zgarishlar bitta bo'lib) yangi `ui_context`.
  void _contextChanged() {
    if (!_uiOn) return;
    _ctxTimer?.cancel();
    final gen = _gen;
    _ctxTimer = Timer(const Duration(milliseconds: 350), () {
      if (!_alive(gen) || !_ready || !_uiOn) return;
      final ctx = _contextNow();
      final json = jsonEncode(ctx);
      if (json == _ctxSent) return;
      _ctxSent = json;
      _send({'type': 'ui_context', ...ctx});
    });
  }

  void _agentLine(String text, String kind) {
    final t = text.trim();
    if (t.isEmpty) return;
    state = state.copyWith(
      missed: false,
      lines: [
        ...state.lines,
        AgentVoiceLine(mine: false, text: t, kind: kind),
      ],
    );
  }

  void _onError(Map<String, dynamic> m) {
    final code = str(m['code']);
    if (!boolOf(m['fatal'])) {
      // Navbat xatolari socketni yopmaydi; server odatiy "keyinroq urinib ko'ring" ni ham aytadi.
      switch (code) {
        case 'agent_kill_switch':
          halt(AgentVoiceEnd.off);
        case 'agent_daily_token_limit':
          halt(AgentVoiceEnd.limit);
        case 'stt_unavailable' || 'stt_failed':
          _partialTimer?.cancel();
          _awaitTurn = false;
          _heardTimer?.cancel();
          state = state.copyWith(partial: '', missed: true);
        case 'internal_error' || 'agent_busy':
          if (_turn >= 0) _abandon(_turn);
      }
      return;
    }
    final gen = _gen;
    switch (code) {
      case 'unauthorized':
        // Token muddati seans ichida tugadi: bir marta yangilab qayta ulanadi.
        if (_renewed) return _fail(AgentVoiceEnd.failed);
        _renewed = true;
        _closeSocket();
        _lostAt ??= _now();
        state = state.copyWith(phase: AgentVoicePhase.reconnecting, partial: '');
        unawaited(
          _token?.renew().then((_) {
            if (_alive(gen)) unawaited(_connect(gen));
          }),
        );
      case 'rate_limited':
        // Ulanishlar chegarasi (har urinish hisoblanadi, qayta ulanishdagilar ham): yana urinish behuda — darhol
        // "band" (internet uzildi deyilmaydi).
        state = state.copyWith(retryAfter: intOrNull(m['retry_after']));
        _fail(AgentVoiceEnd.busy);
      case 'session_already_active' when _lostAt != null:
        // Server eski seansni hali qo'yib yubormagan. Til almashtirishda u o'zi tugayapti (bir zumda bo'shaydi) —
        // odatdagi kechikish; uzilgan ulanishda server uni sezguncha (90 s gacha) — siyrakroq ([activeRetry]).
        _closeSocket();
        final switching = _switchedAt != null && _now().difference(_switchedAt!) < activeRetry;
        _scheduleRetry(gen, atLeast: switching ? 0 : activeRetry.inSeconds);
      case 'server_busy' when _lostAt != null:
        // Server to'la (chegaraga kirmaydi) — kutib yana.
        _closeSocket();
        _scheduleRetry(gen, atLeast: intOf(m['retry_after']));
      case 'server_busy':
        state = state.copyWith(retryAfter: intOrNull(m['retry_after']));
        _fail(AgentVoiceEnd.busy);
      case 'kill_switch' || 'agent_kill_switch':
        _fail(AgentVoiceEnd.off);
      case 'session_already_active':
        _fail(AgentVoiceEnd.already);
      case 'agent_voice_disabled' ||
          'agent_core_required' ||
          'agent_orchestrator_disabled' ||
          'agent_lawyer_required' ||
          'agent_not_in_pilot':
        // Imkoniyat o'chirildi yoki hisob pilotda emas: kirish joylari ham yashirinsin, seans jim tugaydi.
        if (code == agentNotInPilot) ref.read(agentPilotGateProvider).close();
        invalidateAgentProbes(ref.invalidate);
        _fail(AgentVoiceEnd.unavailable);
      default:
        _fail(AgentVoiceEnd.failed);
    }
  }

  void _onClosed(int gen, [Object? error]) {
    if (!_alive(gen)) return;
    if (_switchTo != null) return _switchNow(gen);
    if (!state.open) return;
    _closeSocket();
    final status = handshakeStatus(error);
    if (status != null && status >= 400 && status < 500 && status != 408 && status != 429) {
      // Server ulanishni qabul qilmadi (pilot ro'yxatida yo'q — kd2.md, yoki imkoniyat o'chirildi).
      unawaited(_recheck(gen));
      return;
    }
    _scheduleRetry(gen);
  }

  /// Qo'l berishda server rad etgan HTTP holati (dart:io `WebSocketException.httpStatusCode`): pilot ro'yxatida yo'q
  /// foydalanuvchining `/ws/agent/*` ulanishi qabuldan oldin yopiladi, mijozga u 403 bo'lib keladi.
  @visibleForTesting
  static int? handshakeStatus(Object? error) {
    final inner = error is WebSocketChannelException ? error.inner : error;
    return inner is WebSocketException ? inner.httpStatusCode : null;
  }

  /// Rad etilgan ulanishdan keyin mavjudlik qayta so'raladi (`GET /agent/voice/info`): yopiq — qayta urinish behuda,
  /// seans tugaydi va kirish joylari yashirinadi; ochiq yoki tekshirib bo'lmadi — odatdagi qayta ulanish.
  Future<void> _recheck(int gen) async {
    ref.invalidate(agentVoiceInfoProvider);
    final AgentVoiceInfo? info;
    try {
      info = await ref.read(agentVoiceInfoProvider.future);
    } catch (_) {
      if (_alive(gen) && state.open) _scheduleRetry(gen);
      return;
    }
    if (!_alive(gen) || !state.open) return;
    if (info == null) {
      // Yopiq (pilotda emas — darvoza endi yopiq, qolgan tekshiruvlar tarmoqsiz): hub ham yashirinsin.
      invalidateAgentProbes(ref.invalidate);
      return _fail(AgentVoiceEnd.unavailable);
    }
    _scheduleRetry(gen);
  }

  void _scheduleRetry(int gen, {int atLeast = 0}) {
    if (!_alive(gen)) return;
    final now = _now();
    final lost = _lostAt ??= now;
    if (now.difference(lost) > reconnectWindow) return _fail(AgentVoiceEnd.lost);
    final step = _backoff[math.min(_attempt, _backoff.length - 1)];
    final wait = Duration(seconds: math.max(step, math.min(atLeast, 30)));
    _attempt++;
    state = state.copyWith(phase: AgentVoicePhase.reconnecting, partial: '');
    _retry?.cancel();
    _retry = Timer(wait, () {
      if (_alive(gen)) unawaited(_connect(gen));
    });
  }

  void _fail(AgentVoiceEnd end) {
    _stopAll();
    if (ref.mounted) state = state.copyWith(phase: AgentVoicePhase.failed, end: end, partial: '', holding: false);
  }

  void _finish(AgentVoiceEnd end, {Duration audioTail = Duration.zero}) {
    _stopAll(audioTail: audioTail);
    if (ref.mounted) state = state.copyWith(phase: AgentVoicePhase.closed, end: end, partial: '', holding: false);
  }

  // — Foydalanuvchi va ilova amallari —

  Future<void> toggleMute() async {
    final next = !state.muted;
    state = state.copyWith(muted: next);
    await _audio.setMuted(next);
  }

  /// Agent gapini bo'lish: ovoz darhol to'xtaydi.
  void interrupt() {
    if (!_ready) return;
    _speaking = false;
    _pre = null;
    _flushAudio();
    _send({'type': 'barge_in'});
  }

  void briefing() {
    if (_ready) _send({'type': 'briefing'});
  }

  /// Til almashtirish mumkinmi (qo'ng'iroqqa javob seansida — yo'q).
  bool get canSwitchLanguage => args.callId.isEmpty;

  /// Boshqa tilda yangi seans: eski seans `stop` bilan yopiladi (javobi yoki 3 s), keyin yangi `start`.
  void switchLanguage(String lang) {
    if (!_ready || lang == state.language || !canSwitchLanguage || _switchTo != null) return;
    final gen = _gen;
    _switchTo = lang;
    _ready = false;
    _speaking = false;
    _pre = null;
    _flushAudio();
    _partialTimer?.cancel();
    state = state.copyWith(
      language: lang,
      phase: AgentVoicePhase.connecting,
      talk: AgentVoiceTalk.listening,
      partial: '',
      missed: false,
    );
    _send({'type': 'stop'});
    _switchTimer?.cancel();
    _switchTimer = Timer(const Duration(seconds: 3), () => _switchNow(gen));
  }

  void _switchNow(int gen) {
    if (!_alive(gen) || _switchTo == null) return;
    _switchTo = null;
    _switchTimer?.cancel();
    _switchTimer = null;
    _closeSocket();
    _attempt = 0;
    // Server eski seansni bir zum ushlab turishi mumkin: `session_already_active` — kutib yana.
    _lostAt = _now();
    _switchedAt = _lostAt;
    unawaited(_connect(gen));
  }

  void clearOrder() => state = state.copyWith(orderToConfirm: '');

  void clearPending() => state = state.copyWith(morePending: 0);

  /// Tasdiqlash kartasidagi amal qayta o'qiladi: endi kutilmayotgan bo'lsa karta olib tashlanadi (o'qib bo'lmasa —
  /// qoladi).
  Future<void> refreshApproval() async {
    final id = state.approval?.id;
    if (id == null) return;
    try {
      final a = await _api.approval(id);
      if (!ref.mounted || state.approval?.id != id) return;
      if (!a.pending || a.expiredAt(_now())) state = state.copyWith(clearApproval: true);
    } catch (_) {
      // Tarmoq — karta qoladi.
    }
  }

  /// Tugatish: server `closed` bilan yopadi; ilova kutmaydi.
  void end() => halt(AgentVoiceEnd.ended);

  /// Seansni to'xtatish (foydalanuvchi, qo'ng'iroq, qulf yoki ilova fonga ketdi). Ochiq seans bo'lmasa — jim.
  void halt(AgentVoiceEnd reason) {
    if (_stopped || !ref.mounted || !state.open) return;
    _send({'type': 'stop'});
    _finish(reason);
  }

  /// Qaytadan (tugagan, xato yoki mikrofon ruxsati berilgach): toza seans.
  void restart() => ref.invalidateSelf();

  void _closeSocket() {
    _stallTimer?.cancel();
    _stallTimer = null;
    _ready = false;
    _speaking = false;
    _pre = null;
    _ping?.cancel();
    _ping = null;
    unawaited(_wsSub?.cancel());
    _wsSub = null;
    try {
      unawaited(_ws?.sink.close());
    } catch (_) {}
    _ws = null;
  }

  /// [audioTail] — server yopgan suhbatda navbatdagi gap shuncha vaqt oxirigacha yangraydi, keyin audio yopiladi.
  void _stopAll({Duration audioTail = Duration.zero}) {
    _stopped = true;
    final stale = _turn;
    _turn = -1;
    if (stale >= 0) scheduleMicrotask(() => _abandon(stale));
    _holdTimer?.cancel();
    _holdTimer = null;
    _holdMaxTimer?.cancel();
    _holdMaxTimer = null;
    _idleTimer?.cancel();
    _idleTimer = null;
    _heardTimer?.cancel();
    _heardTimer = null;
    _turnTimer?.cancel();
    _turnTimer = null;
    _drainTimer?.cancel();
    _drainTimer = null;
    _stallTimer?.cancel();
    _stallTimer = null;
    _speakTimer?.cancel();
    _speakTimer = null;
    _micQueue.clear();
    _holding = false;
    _endPending = false;
    _awaitTurn = false;
    level.value = 0;
    _retry?.cancel();
    _retry = null;
    _switchTimer?.cancel();
    _switchTimer = null;
    _partialTimer?.cancel();
    _partialTimer = null;
    _ctxTimer?.cancel();
    _ctxTimer = null;
    _switchTo = null;
    _closeSocket();
    unawaited(_micSub?.cancel());
    _micSub = null;
    if (_ownsAudio) {
      _ownsAudio = false;
      if (audioTail > Duration.zero) {
        _tail.schedule(audioTail);
      } else {
        unawaited(_audio.stop());
      }
    }
    if (_screenOn) {
      _screenOn = false;
      unawaited(_device.keepScreenOn(_screenOwner, false));
    }
    if (_counted) {
      _counted = false;
      final sessions = _sessions;
      // Boshqa provayder yopilish paytida o'zgartirilmaydi — keyingi mikrovazifada.
      scheduleMicrotask(() {
        try {
          sessions.remove();
        } catch (_) {
          // Konteyner yopilgan.
        }
      });
    }
  }

  void _dispose() {
    if (!_stopped) {
      _send({'type': 'stop'});
      _stopAll();
    }
  }
}

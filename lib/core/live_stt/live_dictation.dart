import 'dart:async';
import 'dart:convert';
import 'dart:io' show WebSocketException;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'package:tezkor_himoya_app/core/agent/voice/agent_audio.dart';
import 'package:tezkor_himoya_app/core/config/env.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/network/socket_token.dart';
import 'package:tezkor_himoya_app/core/network/ws_client.dart' show WsRejection;
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/voice_note/voice_note_platform.dart';

import 'live_stt_providers.dart';
import 'stt_preferences.dart';

enum DictationPhase {
  idle,

  /// Ruxsat va mikrofon so'ralmoqda.
  starting,

  /// Mikrofon ochiq, ovoz yig'ilmoqda (socket ulanayotgan bo'lsa — navbatda).
  live,

  /// Tugma qo'yib yuborildi: qolgan ovoz yuborildi, yakuniy matn kutilmoqda.
  finishing,
}

/// Seans qanday tugadi (UI bir marta ko'rsatadi — [DictationState.ends]).
enum DictationEndKind {
  /// Yakuniy matn keldi.
  done,

  /// Yakuniy matn bo'sh — gap eshitilmadi.
  empty,

  /// Tugma juda qisqa bosildi (ovoz yo'q) — yo'riqnoma.
  short,
  cancelled,

  /// Bu hisobda yo'q (pilotda emas, bayroq o'chiq) — tugma yashirinadi, hech narsa aytilmaydi.
  unavailable,

  /// Ulanib bo'lmadi (internet yo'q).
  offline,

  /// Seans o'rtasida aloqa uzildi — shu paytgacha yozilgani maydonda qoladi.
  lost,

  /// Hozir band (`server_busy`, `stt_busy`).
  busy,

  /// Urinishlar chegarasi (`rate_limited`) — [DictationEnd.retryAfter].
  rateLimited,

  /// Boshqa qurilmada ochiq seans (`session_already_active`).
  duplicate,
  micDenied,

  /// Ilovadagi qo'ng'iroq audioni band qilgan.
  inCall,

  /// Audio boshqa egada (telefon qo'ng'irog'i, Siri, boshqa ilova).
  micBusy,

  /// Mikrofonni yoqib bo'lmadi.
  micFailed,

  /// Ovozni matnga aylantirib bo'lmadi (`stt_*`, `internal_error` va boshqalar).
  failed,
}

@immutable
class DictationEnd {
  const DictationEnd(this.kind, {this.retryAfter, this.complete = true, this.maxDuration = false, this.maxSeconds});

  final DictationEndKind kind;

  /// [DictationEndKind.rateLimited]: necha soniyadan keyin.
  final int? retryAfter;

  /// Yakuniy matnda tushib qolgan bo'lak bor (`final.complete: false`).
  final bool complete;

  /// Server eng uzun seans chegarasida o'zi to'xtatdi (`reason: max_duration`) — matn baribir keldi.
  final bool maxDuration;

  /// Seans chegarasi (`ready.limits.max_session_seconds`).
  final int? maxSeconds;

  /// Yozilgan matn maydondan olib tashlanadi (bekor qilindi, juda qisqa).
  bool get dropsText => kind == DictationEndKind.cancelled || kind == DictationEndKind.short;
}

@immutable
class DictationState {
  const DictationState({
    this.phase = DictationPhase.idle,
    this.locked = false,
    this.text = '',
    this.stable = '',
    this.startedAt,
    this.levels = const [],
    this.variant,
    this.end,
    this.session = 0,
    this.ends = 0,
  });

  final DictationPhase phase;

  /// Qo'l bilan ushlab turilmaydi (qisqa bosildi yoki tepaga surildi): «Tayyor» bilan tugaydi.
  final bool locked;

  /// Seans matni: jonli (`partial.text`) yoki yakuniy (`final.text`).
  final String text;

  /// [text] ning endi o'zgarmaydigan boshi (`partial.stable_text`).
  final String stable;

  /// Mikrofon ochilgan payt (taymer).
  final DateTime? startedAt;

  /// So'nggi ovoz balandliklari (0..1), eng yangisi oxirida.
  final List<double> levels;
  final SttVariant? variant;

  /// Oxirgi seans yakuni.
  final DictationEnd? end;

  /// Seans raqami (har boshlanishda yangi).
  final int session;

  /// Yakunlar soni — UI har yakunni bir marta qayta ishlaydi.
  final int ends;

  bool get active => phase != DictationPhase.idle;

  DictationState copyWith({
    DictationPhase? phase,
    bool? locked,
    String? text,
    String? stable,
    DateTime? startedAt,
    List<double>? levels,
    SttVariant? variant,
  }) => DictationState(
    phase: phase ?? this.phase,
    locked: locked ?? this.locked,
    text: text ?? this.text,
    stable: stable ?? this.stable,
    startedAt: startedAt ?? this.startedAt,
    levels: levels ?? this.levels,
    variant: variant ?? this.variant,
    end: end,
    session: session,
    ends: ends,
  );
}

/// 16-bit PCM bo'lagining balandligi 0..1 (−50 dBFS → 0, 0 dBFS → 1).
double pcmLevel(Uint8List pcm) {
  final n = pcm.length ~/ 2;
  if (n == 0) return 0;
  final data = ByteData.sublistView(pcm);
  var sum = 0.0;
  for (var i = 0; i < n; i++) {
    final s = data.getInt16(i * 2, Endian.little);
    sum += s * s;
  }
  final rms = math.sqrt(sum / n);
  if (rms < 1) return 0;
  final db = 20 * math.log(rms / 32768) / math.ln10;
  return ((db + 50) / 50).clamp(0.0, 1.0);
}

/// Backend birinchi ovoz kadrini fayl imzolari bilan solishtiradi (`routes.py` `looks_like_container`: `RIFF`, `OggS`,
/// `fLaC`, `ID3`, EBML, MP3 belgilari `FF FB`/`FF F3`/`FF F1`, 4-baytdan `ftyp`/`moov`) va mos kelsa seansni
/// `unsupported_audio_format` bilan yopadi. PCM tasodifan shunday boshlanishi mumkin (birinchi namuna −1025 …): o'sha
/// bayt 1 ga o'zgartiriladi — eshitilmaydi.
Uint8List pcmSafeFirst(Uint8List chunk) {
  bool starts(List<int> sig, [int at = 0]) {
    if (chunk.length < at + sig.length) return false;
    for (var i = 0; i < sig.length; i++) {
      if (chunk[at + i] != sig[i]) return false;
    }
    return true;
  }

  const heads = [
    [0x52, 0x49, 0x46, 0x46], // RIFF
    [0x4F, 0x67, 0x67, 0x53], // OggS
    [0x66, 0x4C, 0x61, 0x43], // fLaC
    [0x49, 0x44, 0x33], // ID3
    [0x1A, 0x45, 0xDF, 0xA3], // EBML (WebM)
    [0xFF, 0xFB],
    [0xFF, 0xF3],
    [0xFF, 0xF1],
  ];
  const boxes = [
    [0x66, 0x74, 0x79, 0x70], // ftyp
    [0x6D, 0x6F, 0x6F, 0x76], // moov
  ];
  Uint8List? out;
  if (heads.any(starts)) (out ??= Uint8List.fromList(chunk))[0] ^= 1;
  if (boxes.any((b) => starts(b, 4))) (out ??= Uint8List.fromList(chunk))[4] ^= 1;
  return out ?? chunk;
}

/// Gapirib yozish seansi (kd3.md; backend `voice_stt/routes.py`, `2cf9fa7`).
///
/// - Bosilishi bilan mikrofon ochiladi (`tezkor/agent_voice` — 16 kHz mono PCM16, 100 ms bo'laklar) va socket fonda
///   ulanadi: shu paytdagi ovoz navbatda yig'iladi, birinchi so'zlar yo'qolmaydi.
/// - `WS /ws/stt/stream`, token `Authorization: Bearer` sarlavhasida (URL'da emas) va seans chegarasidan (5 daqiqa)
///   uzoqroq amal qiladigan ([tokenLife]; server tokenni har 60 s tekshiradi). `start {format, sample_rate, channels,
///   variant}` → `ready` → ovoz → `partial {seq, text, stable_text}` … → `stop` (kd3'dagi `end` emas — backend
///   uni `bad_message` deb biladi) → `final {text, complete, reason}` → `closed`. `cancel` — bekor.
/// - Navbatdagi ovoz server tezlik chegarasidan oshmay yuboriladi ([rateFactor], [burstMs]; server: o'tgan vaqt ×
///   1,25 + 5 s): ulanish sekin bo'lsa ham `audio_rate_exceeded` bo'lmaydi.
/// - Bir hisobga bitta seans (server). `session_already_active` ulanishda — oldingi seansimiz hali bo'shamagan
///   bo'lishi mumkin: [duplicateRetries] marta kutib qayta ulanadi (ovoz yig'ilib turadi).
/// - Qo'l berishda 403 (pilotda yo'q) yoki `live_stt_disabled` — [liveSttClosedProvider], tugma yashirinadi.
/// - Matn hech qachon o'zi yuborilmaydi — faqat maydonga yoziladi (yozish maydoni — `ChatComposer`).
class LiveDictation extends Notifier<DictationState> {
  static const tokenLife = Duration(minutes: 6);
  static const readyWithin = Duration(seconds: 10);
  static const finalWithin = Duration(seconds: 35);
  static const rateFactor = 1.2;
  static const burstMs = 4000.0;
  static const minAudio = Duration(milliseconds: 400);
  static const liveLevels = 48;
  static const duplicateRetries = 2;
  static const duplicateGap = Duration(seconds: 1);
  static const drainEvery = Duration(milliseconds: 100);
  static const bytesPerMs = 32;

  int _gen = 0;
  bool _ended = true;
  WebSocketChannel? _ws;
  StreamSubscription<Object?>? _wsSub;
  StreamSubscription<Uint8List>? _micSub;

  /// Seans ochgan audio (yopishda `ref` siz — `onDispose` ichida ham).
  AgentAudio? _audioInUse;
  bool _ownsAudio = false;
  bool _ready = false;
  DateTime? _readyAt;
  bool _stopRequested = false;
  bool _stopSent = false;
  bool _renewed = false;
  final _queue = <Uint8List>[];

  /// Shu socketdagi birinchi ovoz kadri hali yuborilmagan ([pcmSafeFirst]).
  bool _firstFrame = true;
  double _sentMs = 0;
  int _captured = 0;
  int _seq = 0;
  int _duplicates = 0;
  int? _maxSeconds;
  Timer? _readyTimer;
  Timer? _finalTimer;
  Timer? _drainTimer;
  Timer? _retryTimer;
  SttVariant? _restartWith;
  SocketToken? _token;

  DateTime _now() => ref.read(liveSttClockProvider)();

  @override
  DictationState build() {
    // Hisob almashsa — ochiq seans yopiladi.
    ref.watch(liveSttAccountProvider);
    // Ilovada qo'ng'iroq boshlandi — mikrofon darhol bo'shaydi, shu paytgacha aytilgani yakunlanadi.
    ref.listen<bool>(liveSttInCallProvider, (_, inCall) {
      if (!inCall || !state.active) return;
      if (state.phase == DictationPhase.starting) return _end(_gen, DictationEndKind.inCall);
      finish();
    });
    ref.onDispose(_teardown);
    return const DictationState();
  }

  bool _alive(int gen) => ref.mounted && gen == _gen && !_ended;

  /// Seansni boshlaydi. true — mikrofon ochildi (socket fonda ulanadi); false — boshlanmadi, sababi
  /// [DictationState.end] da.
  Future<bool> start(SttVariant variant, {bool locked = false}) async {
    if (state.active) return false;
    final gen = ++_gen;
    _reset();
    _ended = false;
    state = DictationState(
      phase: DictationPhase.starting,
      locked: locked,
      variant: variant,
      session: gen,
      end: state.end,
      ends: state.ends,
    );
    if (ref.read(liveSttInCallProvider)) return _fail(gen, DictationEndKind.inCall);
    final perm = await ref.read(voiceNotePlatformProvider).requestMicPermission();
    if (!_alive(gen)) return false;
    if (perm == VoiceMicPermission.denied) return _fail(gen, DictationEndKind.micDenied);
    // Ruxsat oynasi paytida qo'ng'iroq boshlangan bo'lishi mumkin.
    if (ref.read(liveSttInCallProvider)) return _fail(gen, DictationEndKind.inCall);
    final audio = ref.read(agentAudioProvider);
    final started = await audio.start();
    if (started == AgentAudioStart.ok && !_alive(gen)) {
      // Kutish paytida bekor qilindi — ochilgan audio darhol yopiladi.
      unawaited(audio.stop());
      return false;
    }
    if (!_alive(gen)) return false;
    switch (started) {
      case AgentAudioStart.ok:
        break;
      case AgentAudioStart.denied:
        return _fail(gen, DictationEndKind.micDenied);
      case AgentAudioStart.busy:
        return _fail(gen, DictationEndKind.micBusy);
      case AgentAudioStart.failed:
        return _fail(gen, DictationEndKind.micFailed);
    }
    _audioInUse = audio;
    _ownsAudio = true;
    _micSub = audio.mic.listen((c) => _onMic(gen, c), onError: (Object _) => _onMicError(gen));
    state = state.copyWith(phase: DictationPhase.live, startedAt: _now());
    unawaited(_connect(gen));
    return true;
  }

  bool _fail(int gen, DictationEndKind kind) {
    _end(gen, kind);
    return false;
  }

  /// Qo'l bilan ushlab turish tugadi, seans davom etadi (tepaga surildi / ruxsat oynasida qo'yib yuborildi).
  void lock() {
    if (state.active && !state.locked) state = state.copyWith(locked: true);
  }

  /// Tugma qo'yib yuborildi yoki «Tayyor»: yig'ilgan ovoz yuboriladi, keyin `stop` va yakuniy matn kutiladi.
  void finish() {
    if (!state.active || _stopRequested) return;
    final gen = _gen;
    if (_captured < minAudio.inMilliseconds * bytesPerMs && state.text.isEmpty) {
      // Deyarli ovoz yo'q (bosib qo'yib yuborildi) — seans bekor.
      _sendCancel();
      _end(gen, DictationEndKind.short);
      return;
    }
    _stopRequested = true;
    _stopMic();
    state = state.copyWith(phase: DictationPhase.finishing);
    // Tayyor bo'lsa — navbatdagi ovoz va `stop`; bo'lmasa — `ready` kelgach.
    _drain(gen);
  }

  /// Bekor (chapga surildi, «×»): seans tashlanadi, maydon avvalgi holiga qaytadi.
  void cancel() {
    if (!state.active) return;
    _sendCancel();
    _end(_gen, DictationEndKind.cancelled);
  }

  /// Yozish maydoni yopildi (sahifadan chiqildi): o'sha boshlagan seans bo'lsa — bekor.
  void cancelSession(int session) {
    if (!ref.mounted || state.session != session || !state.active) return;
    cancel();
  }

  /// Seans davomida til almashtirildi: shu paytgacha aytilgani yakunlanadi, keyin yangi tilda davom etadi. Mikrofon
  /// hali ochilmagan bo'lsa (`start` yuborilmagan) — shu tilda boshlanadi.
  void switchVariant(SttVariant v) {
    if (!state.active || v == state.variant) return;
    if (state.phase == DictationPhase.starting) {
      state = state.copyWith(variant: v);
      return;
    }
    _restartWith = v;
    finish();
  }

  // ── Socket ─────────────────────────────────────────────────────────

  Future<void> _connect(int gen) async {
    _token ??= SocketToken(ref.read(apiClientProvider));
    String? token;
    try {
      token = await _token!.read(minLife: tokenLife);
    } catch (_) {
      token = null;
      if (_alive(gen)) _end(gen, DictationEndKind.offline);
      return;
    }
    if (!_alive(gen)) return;
    if (token == null) return _end(gen, DictationEndKind.failed);
    final WebSocketChannel ws;
    try {
      ws = ref.read(liveSttConnectorProvider)(Uri.parse('${Env.wsBase}/ws/stt/stream'), {
        'Authorization': 'Bearer $token',
      });
    } catch (_) {
      return _end(gen, DictationEndKind.offline);
    }
    _ws = ws;
    _ready = false;
    // Yangi socket — server uchun yangi seans (ovoz `ready` dan keyin, boshidan).
    _firstFrame = true;
    _sentMs = 0;
    // Qo'l berish xatosi `stream` da ham keladi; `ready` xatosi jim yutiladi (manzil jurnalga tushmasin).
    unawaited(ws.ready.then<void>((_) {}, onError: (Object _) {}));
    _wsSub = ws.stream.listen(
      (f) => _onFrame(gen, ws, f),
      onDone: () => _onClosed(gen, ws),
      onError: (Object e) => _onClosed(gen, ws, e),
      cancelOnError: true,
    );
    _send(ws, {
      'type': 'start',
      'format': 'pcm_s16le',
      'sample_rate': 16000,
      'channels': 1,
      if (state.variant case final v?) 'variant': v.key,
    });
    _readyTimer?.cancel();
    _readyTimer = Timer(readyWithin, () {
      if (_alive(gen) && !_ready) _end(gen, state.text.isEmpty ? DictationEndKind.offline : DictationEndKind.lost);
    });
  }

  void _send(WebSocketChannel ws, Map<String, Object?> m) {
    try {
      ws.sink.add(jsonEncode(m));
    } catch (_) {
      // Uzilgan — onDone hal qiladi.
    }
  }

  void _sendCancel() {
    final ws = _ws;
    if (ws != null) _send(ws, {'type': 'cancel'});
  }

  void _onFrame(int gen, WebSocketChannel ws, Object? frame) {
    if (!_alive(gen) || !identical(ws, _ws) || frame is! String) return;
    final Map<String, dynamic> m;
    try {
      m = dict(jsonDecode(frame));
    } catch (_) {
      return;
    }
    switch (str(m['type'])) {
      case 'ready':
        _onReady(gen, m);
      case 'partial':
        final seq = intOrNull(m['seq']) ?? _seq + 1;
        if (seq <= _seq) return;
        _seq = seq;
        state = state.copyWith(text: str(m['text']), stable: str(m['stable_text']));
      case 'final':
        _onFinal(gen, m);
      case 'closed':
        // `final` siz yopilish: bekor qilingan yoki kutilmagan.
        _end(gen, str(m['reason']) == 'cancel' ? DictationEndKind.cancelled : DictationEndKind.lost);
      case 'error':
        _onError(gen, ws, m);
      default:
        // `pong` va yangi hodisalar.
        break;
    }
  }

  void _onReady(int gen, Map<String, dynamic> m) {
    _ready = true;
    _readyAt = _now();
    _readyTimer?.cancel();
    _duplicates = 0;
    _maxSeconds = intOrNull(dict(m['limits'])['max_session_seconds']) ?? _maxSeconds;
    final v = SttVariant.of(str(m['variant']));
    if (v != null && v != state.variant) state = state.copyWith(variant: v);
    _drain(gen);
  }

  void _onFinal(int gen, Map<String, dynamic> m) {
    var text = str(m['text']).trim();
    final complete = m['complete'] != false;
    // Yakuniy matn bo'sh, lekin bir qismi yozilmagan (`complete: false`) — ekranda ko'rilgan so'zlar yo'qolmasin.
    if (text.isEmpty && !complete) text = state.text.trim();
    state = state.copyWith(text: text, stable: text);
    _end(
      gen,
      text.isEmpty ? DictationEndKind.empty : DictationEndKind.done,
      complete: complete,
      maxDuration: str(m['reason']) == 'max_duration',
    );
  }

  void _onError(int gen, WebSocketChannel ws, Map<String, dynamic> m) {
    // `start_required`, `bad_message` — seans davom etadi.
    if (m['fatal'] == false) return;
    switch (str(m['code'])) {
      case 'live_stt_disabled' || 'origin_not_allowed':
        _end(gen, DictationEndKind.unavailable);
      case 'session_already_active':
        if (!_ready && _duplicates < duplicateRetries) {
          _duplicates++;
          _reconnect(gen, duplicateGap * _duplicates);
        } else {
          _end(gen, DictationEndKind.duplicate);
        }
      case 'unauthorized':
        unawaited(_renew(gen));
      case 'server_busy' || 'stt_busy':
        _end(gen, DictationEndKind.busy);
      case 'rate_limited':
        _end(gen, DictationEndKind.rateLimited, retryAfter: intOrNull(m['retry_after']));
      case 'start_timeout' || 'idle_timeout':
        _end(gen, state.text.isEmpty ? DictationEndKind.failed : DictationEndKind.lost);
      default:
        _end(gen, DictationEndKind.failed);
    }
  }

  /// Token rad etildi: ovoz hali yuborilmagan bo'lsa — yangi token bilan bir marta qayta ulanish.
  Future<void> _renew(int gen) async {
    if (_ready || _renewed) return _end(gen, DictationEndKind.failed);
    _renewed = true;
    _dropSocket();
    final r = await _token!.renew();
    if (!_alive(gen)) return;
    if (r != WsRejection.retry) return _end(gen, DictationEndKind.failed);
    await _connect(gen);
  }

  void _reconnect(int gen, Duration after) {
    _dropSocket();
    _retryTimer?.cancel();
    _retryTimer = Timer(after, () {
      if (_alive(gen)) unawaited(_connect(gen));
    });
  }

  void _onClosed(int gen, WebSocketChannel ws, [Object? error]) {
    if (!identical(ws, _ws) || !_alive(gen)) return;
    final status = handshakeStatus(error);
    if (status == 403 || status == 404) {
      // Qo'l berishda rad etildi: pilotda yo'q (403) yoki yo'l yo'q (eski backend).
      return _end(gen, DictationEndKind.unavailable);
    }
    if (status == 401) {
      unawaited(_renew(gen));
      return;
    }
    _end(gen, !_ready && state.text.isEmpty ? DictationEndKind.offline : DictationEndKind.lost);
  }

  /// Qo'l berishda server rad etgan HTTP holati (dart:io `WebSocketException.httpStatusCode`).
  static int? handshakeStatus(Object? error) {
    final inner = error is WebSocketChannelException ? error.inner : error;
    return inner is WebSocketException ? inner.httpStatusCode : null;
  }

  // ── Ovoz ───────────────────────────────────────────────────────────

  void _onMic(int gen, Uint8List chunk) {
    if (!_alive(gen) || _stopRequested) return;
    final levels = [...state.levels, pcmLevel(chunk)];
    state = state.copyWith(levels: levels.length > liveLevels ? levels.sublist(levels.length - liveLevels) : levels);
    _captured += chunk.length;
    _queue.add(chunk);
    _drain(gen);
  }

  /// Native audio to'xtadi (telefon qo'ng'irog'i, audio yo'qoldi; native o'zi yopilgan): shu paytgacha aytilgani
  /// yakunlanadi.
  void _onMicError(int gen) {
    if (!_alive(gen)) return;
    // Native o'zi yopilgan — faqat obuna bekor qilinadi.
    _ownsAudio = false;
    unawaited(_micSub?.cancel());
    _micSub = null;
    if (_captured == 0 && state.text.isEmpty) return _end(gen, DictationEndKind.micFailed);
    if (_stopRequested) return;
    _stopRequested = true;
    state = state.copyWith(phase: DictationPhase.finishing);
    _drain(gen);
  }

  /// Navbatdagi ovozni tezlik chegarasi ichida yuboradi; tugma qo'yib yuborilgan bo'lsa — oxirida `stop`.
  void _drain(int gen) {
    final ws = _ws;
    final at = _readyAt;
    if (!_alive(gen) || !_ready || ws == null || at == null) return;
    while (_queue.isNotEmpty) {
      final chunk = _queue.first;
      final budget = _now().difference(at).inMilliseconds * rateFactor + burstMs;
      if (_sentMs + chunk.length / bytesPerMs > budget) {
        if (!(_drainTimer?.isActive ?? false)) _drainTimer = Timer(drainEvery, () => _drain(gen));
        return;
      }
      _queue.removeAt(0);
      try {
        ws.sink.add(_firstFrame ? pcmSafeFirst(chunk) : chunk);
      } catch (_) {}
      _firstFrame = false;
      _sentMs += chunk.length / bytesPerMs;
    }
    if (_stopRequested && !_stopSent) {
      _stopSent = true;
      _send(ws, {'type': 'stop'});
      _finalTimer?.cancel();
      _finalTimer = Timer(finalWithin, () {
        if (_alive(gen)) _end(gen, state.text.isEmpty ? DictationEndKind.failed : DictationEndKind.lost);
      });
    }
  }

  // ── Yakun ──────────────────────────────────────────────────────────

  void _end(int gen, DictationEndKind kind, {int? retryAfter, bool complete = true, bool maxDuration = false}) {
    if (gen != _gen || _ended || !ref.mounted) return;
    _ended = true;
    _cancelTimers();
    _stopMic();
    _dropSocket();
    _queue.clear();
    if (kind == DictationEndKind.unavailable) ref.read(liveSttClosedProvider.notifier).close();
    state = DictationState(
      variant: state.variant,
      text: state.text,
      stable: state.stable,
      session: state.session,
      end: DictationEnd(
        kind,
        retryAfter: retryAfter,
        complete: complete,
        maxDuration: maxDuration,
        maxSeconds: _maxSeconds,
      ),
      ends: state.ends + 1,
    );
    final next = _restartWith;
    _restartWith = null;
    if (next != null &&
        (kind == DictationEndKind.done || kind == DictationEndKind.empty || kind == DictationEndKind.short)) {
      // Til almashtirildi — yangi tilda davom (UI avval shu yakunni qayta ishlaydi).
      Timer.run(() {
        if (ref.mounted && !state.active) unawaited(start(next, locked: true));
      });
    }
  }

  void _cancelTimers() {
    _readyTimer?.cancel();
    _finalTimer?.cancel();
    _drainTimer?.cancel();
    _retryTimer?.cancel();
  }

  void _stopMic() {
    unawaited(_micSub?.cancel());
    _micSub = null;
    final audio = _audioInUse;
    if (_ownsAudio && audio != null) {
      _ownsAudio = false;
      unawaited(audio.stop());
    }
  }

  void _dropSocket() {
    unawaited(_wsSub?.cancel());
    _wsSub = null;
    final ws = _ws;
    _ws = null;
    _ready = false;
    if (ws != null) {
      try {
        unawaited(ws.sink.close().then<void>((_) {}, onError: (Object _) {}));
      } catch (_) {}
    }
  }

  void _reset() {
    _cancelTimers();
    _ready = false;
    _readyAt = null;
    _stopRequested = false;
    _stopSent = false;
    _renewed = false;
    _queue.clear();
    _sentMs = 0;
    _captured = 0;
    _seq = 0;
    _duplicates = 0;
    _maxSeconds = null;
  }

  void _teardown() {
    _gen++;
    _ended = true;
    _restartWith = null;
    _cancelTimers();
    _stopMic();
    _dropSocket();
    _queue.clear();
  }
}

final liveDictationProvider = NotifierProvider<LiveDictation, DictationState>(LiveDictation.new);

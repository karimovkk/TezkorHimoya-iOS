import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'json_read.dart';

/// Qayta ulanish strategiyasi.
enum WsBackoff {
  /// `/ws/users/me`: 1s, 2s, 5s, 10s, keyin har safar 30s (+0–0.5s).
  ladder,

  /// Chat va qo'ng'iroq socketlari: 2^n soniya (30s gacha), "equal jitter".
  exponential,
}

enum WsStatus { idle, connecting, open, closed }

/// Server 1008 bilan yopgandan keyin nima qilinadi ([WsClient.onRejected]).
enum WsRejection {
  /// Token yangilandi — darhol bir marta qayta ulanish.
  retry,

  /// Yangilab bo'lmadi (tarmoq, 5xx) — odatdagi kechikish bilan yana urinish.
  later,

  /// Sessiya tugagan yoki ruxsat yo'q — to'xtash.
  stop,
}

/// WebSocket kanalini ochuvchi (standart — [WebSocketChannel.connect];
/// testlarda soxta kanal beriladi).
typedef WsConnector = WebSocketChannel Function(Uri uri);

/// WebSocket mijozi: avtomatik qayta ulanish, ping, JSON hodisalar.
///
/// Qoidalar:
/// - Token URL query'da (`?token=`); har ulanishda [urlBuilder] yangi URL beradi.
/// - Qayta ulanganda [reconnected] keladi — o'tkazib yuborilganini REST orqali
///   qayta yuklang. [close] dan keyingi birinchi ulanish (masalan qayta kirish)
///   "qayta" hisoblanmaydi.
/// - Bir hodisa ikki marta kelishi mumkin: entity `id` bo'yicha takrorni tashlang.
/// - Ulanish [connectTimeout] ichida ochilmasa — tashlanadi va qayta urinadi.
/// - Tiriklik (backend 2026-11-21, MOBILE §7.1): har [pingInterval] da
///   `{"event":"ping"}` yuboriladi (hamma socket — `/ws/users/me`, chat
///   xonasi, qo'ng'iroq signali — [keepAliveEvery] = 25 s). Server `pong`
///   qaytarishi bir marta ko'rilgach, har ping'dan keyin [pongTimeout] (10 s)
///   ichida hech qanday kadr kelmasa ulanish "yarim uzilgan" deb uziladi va
///   darhol qayta ulanadi: mobil tarmoqda NAT yoki radio jim uzilganda TCP
///   xatosi daqiqalab kelmaydi, shu orada hodisalar yo'qoladi. [staleAfter]
///   (oxirgi kadrdan 60 s) — ikkilamchi qo'riqchi. Server `pong` qaytarmasa
///   ikkalasi ham ishlamaydi (har daqiqada qayta ulanib, REST'ni ko'mib
///   yubormaslik uchun).
/// - Server ulanishni 1008 (siyosat buzilishi: token muddati tugagan — 30
///   daqiqa, sessiya bekor qilingan yoki qatnashchi emas) bilan yopsa:
///   [onRejected] berilgan bo'lsa — token yangilanadi va darhol BIR marta
///   qayta ulanadi; orada hech qanday kadr kelmay yana 1008 bo'lsa — to'xtaydi
///   (rad etilgan so'rov aylanib qolmasin). [onRejected] yo'q — avtomatik qayta
///   ulanmaydi. Token yangilangach [reconnectNow] odatdagidek ishlaydi.
/// - Backend 2026-12-02 (javoblar): server avval qabul qiladi, bitta xato kadrini
///   (`{"event":"error","status_code":401|403}`) yuboradi, keyin 1008 bilan
///   yopadi. Bu kadr "qabul qilindi" hisoblanmaydi. 403 — ruxsat yo'q: token
///   yangilanmaydi va qayta ulanmaydi ("do not retry"); 401 — yuqoridagidek.
/// - Backend 2026-12-02: server ochiq socketdagi token muddatini har `ping` va
///   har xabardan oldin tekshiradi — token yangilanganda ([renewOn]) ochiq
///   ulanish yangi token bilan qayta ochiladi. 1013 (mijoz hodisalarni sekin
///   o'qiydi — bufer to'ldi) — odatdagidek qayta ulanadi, [reconnected] dan
///   keyin holat REST orqali qayta o'qiladi.
class WsClient {
  WsClient(
    this.urlBuilder, {
    this.backoff = WsBackoff.exponential,
    this.pingInterval,
    Duration? pongTimeout,
    this.connectTimeout = defaultConnectTimeout,
    WsConnector? connector,
  }) : pongTimeout = pongTimeout ?? (pingInterval == null ? null : defaultPongTimeout),
       _connector = connector ?? WebSocketChannel.connect;

  /// Har ulanishda yangi URL (yangi token bilan). null — hozircha ulanmaymiz.
  final Future<Uri?> Function() urlBuilder;
  final WsBackoff backoff;

  /// `{"event":"ping"}` yuborish oralig'i (javob `pong` hodisa sifatida
  /// berilmaydi, lekin ulanish tirikligini bildiradi).
  final Duration? pingInterval;

  /// Har ping'dan keyin shu vaqtda hech qanday kadr kelmasa — qayta ulanish
  /// (faqat server `pong` qaytarishi ko'rilgan bo'lsa). Ping bor bo'lsa
  /// standarti [defaultPongTimeout]; ping yo'q — null.
  final Duration? pongTimeout;

  /// Ulanish (TCP + TLS + WebSocket qo'l berishi) shu vaqtda ochilmasa — tashlanadi.
  final Duration connectTimeout;
  final WsConnector _connector;

  static const defaultConnectTimeout = Duration(seconds: 12);

  /// Backend tavsiyasi (MOBILE §7.1): har 25 s da ping.
  static const keepAliveEvery = Duration(seconds: 25);

  /// Backend tavsiyasi (MOBILE §7.1): 10 s ichida pong kelmasa — qayta ulanish.
  static const defaultPongTimeout = Duration(seconds: 10);

  /// Siyosat buzilishi (RFC 6455): token muddati tugagan, sessiya bekor qilingan yoki ruxsat yo'q ([onRejected]).
  static const policyViolation = 1008;

  /// "Keyinroq urining" (RFC 6455): mijoz hodisalarni sekin o'qiydi, server buferi to'ldi — qayta ulanib,
  /// holat REST orqali qayta o'qiladi ([reconnected]).
  static const tryAgainLater = 1013;

  /// 1008 dan keyin (backend 2026-12-02): tokenni yangilab, nima qilishni aytadi ([WsRejection]). null —
  /// 1008 da o'zi qayta ulanmaydi.
  Future<WsRejection> Function()? onRejected;

  /// [checkAlive]: ping'ga shu vaqtda hech qanday kadr kelmasa — qayta ulanish.
  static const aliveTimeout = Duration(seconds: 5);

  /// Qo'l berish muvaffaqiyati hali "qabul qilindi" emas (backend 2026-12-02: server avval qabul qiladi, keyin xato
  /// kadri va 1008): qayta ulanish kechikishi boshidan boshlanadi faqat haqiqiy kadr kelganda yoki ulanish shuncha
  /// ochiq tursa. Aks holda tokenni yangilash vaqtincha o'tmasa (429, 5xx) socket har soniyada qayta ulanardi.
  static const stableAfter = Duration(seconds: 10);

  /// Token yangilanishi ([renewOn]) bilan bitta socketning qayta ulanishlari orasidagi eng kam vaqt. Odatda token
  /// ~29,5 daqiqada bir yangilanadi; telefon soati ≥ 30 daqiqa oldinda bo'lsa esa har so'rovda — qayta ulanish →
  /// REST → yangilash → qayta ulanish aylanmasin. O'tkazib yuborilgan yangilanish zarar qilmaydi: eski token
  /// muddati tugaganda server 1008 bilan yopadi va [onRejected] yangi token bilan ulaydi.
  static const renewGap = Duration(minutes: 5);

  /// Oxirgi kadrdan keyin shuncha jimlik — ulanish o'lik (2 × ping + 10 s;
  /// 25 s ping uchun 60 s). Ping o'chiq bo'lsa null (qo'riqchi yo'q).
  Duration? get staleAfter {
    final every = pingInterval;
    return every == null ? null : every * 2 + const Duration(seconds: 10);
  }

  final _events = StreamController<Map<String, dynamic>>.broadcast();
  final _reconnected = StreamController<void>.broadcast();
  final _statusCtrl = StreamController<WsStatus>.broadcast();

  Stream<Map<String, dynamic>> get events => _events.stream;
  Stream<void> get reconnected => _reconnected.stream;
  Stream<WsStatus> get statusChanges => _statusCtrl.stream;

  WsStatus _status = WsStatus.idle;
  WsStatus get status => _status;
  bool get isOpen => _status == WsStatus.open;

  /// Server oxirgi ulanishni qaysi kod bilan yopdi (null — noma'lum, ulanish
  /// ochiq yoki [close] bilan o'zimiz yopdik).
  int? get lastCloseCode => _lastCloseCode;

  /// Oxirgi ulanishda server yopishdan oldin yuborgan xato kadrining `status_code` i: 401 (token) yoki 403 (ruxsat
  /// yo'q); null — bunday kadr kelmagan.
  int? get lastRejectStatus => _rejectStatus;

  WebSocketChannel? _ch;

  /// Ochilayotgan (hali `ready` bo'lmagan) kanal — bekor qilinsa darhol yopiladi.
  WebSocketChannel? _pending;
  StreamSubscription<dynamic>? _sub;
  Timer? _retry;
  Timer? _ping;

  /// Oxirgi kadrdan beri [staleAfter] o'tdi — ulanish o'lik.
  Timer? _watchdog;

  /// Ping'ga ([checkAlive] yoki davriy) javob kutilmoqda.
  Timer? _probe;

  /// Oxirgi yopilishdagi kod (masalan 1008); null — hali yopilmagan yoki kodsiz.
  int? _lastCloseCode;
  int _attempt = 0;

  /// Ulanish (yoki ulanish urinishi) raqami: yangi urinishda va bekor qilinganda
  /// oshadi — eski urinish va taymerlar o'zini tanib, hech narsaga tegmaydi.
  int _gen = 0;
  bool _stopped = true;
  bool _connecting = false;
  bool _everConnected = false;

  /// Server ping'ga `pong` qaytarishi ko'rilgan — qo'riqchi ishonchli.
  bool _pongSeen = false;

  /// 1008 dan keyin token yangilanib bir marta qayta ulanildi — server hali biror kadr yubormadi.
  bool _rejectRetried = false;

  /// Server yopishdan oldin yuborgan xato kadrining `status_code` i (401 yoki 403; null — bunday kadr kelmadi).
  int? _rejectStatus;

  /// Token yangilanishlari ([renewOn]).
  StreamSubscription<void>? _renewals;

  /// Token yangilanishi bilan oxirgi qayta ulanishdan beri [renewGap] o'tmagan.
  Timer? _renewCooldown;

  /// Ulanish [stableAfter] ochiq tursa — kechikish boshidan ([_attempt] = 0).
  Timer? _stable;

  /// Yurak urishi to'xtatilgan (ilova fonda — MD 2026-11-26 §9): ping ham, jimlik qo'riqchisi ham yo'q,
  /// ulanish ochiq qoladi.
  bool _quiet = false;
  bool get quiet => _quiet;

  /// [on] false — davriy ping va qo'riqchi to'xtaydi (server 45 s da "onlayn"ni o'chiradi); true —
  /// darhol ping va odatdagi ritm.
  void setHeartbeat(bool on) {
    if (on == !_quiet) return;
    _quiet = !on;
    if (_quiet) {
      _stopPing();
      _stopWatch();
      return;
    }
    if (!isOpen) return;
    _startPing();
    _armWatchdog();
    _pingNow();
  }

  bool _disposed = false;
  final _rnd = Random();

  /// Token yangilanganda (REST yoki boshqa socket yangiladi) ochiq ulanish yangi token bilan qayta ochiladi
  /// (backend 2026-12-02: eski tokenli socketni server muddati tugashi bilan 1008 bilan yopadi). Ilova fonda
  /// ([quiet]) yoki ulanish ochiq bo'lmasa — hech narsa (keyingi ulanish baribir yangi tokenni oladi).
  void renewOn(Stream<void> refreshes) {
    _renewals?.cancel().ignore();
    _renewals = refreshes.listen((_) {
      if (_disposed || _stopped || _quiet || !isOpen) return;
      if (_renewCooldown?.isActive ?? false) return;
      _renewCooldown = Timer(renewGap, () {});
      unawaited(reconnectNow());
    });
  }

  /// Ulanadi (allaqachon ulangan yoki ulanayotgan bo'lsa hech narsa qilmaydi).
  Future<void> connect() async {
    if (_disposed) return;
    _stopped = false;
    if (_connecting || isOpen) return;
    _connecting = true;
    final gen = ++_gen;
    _setStatus(WsStatus.connecting);
    WebSocketChannel? ch;
    try {
      final uri = await urlBuilder();
      // Shu orada reconnectNow/close bu urinishni bekor qilgan.
      if (gen != _gen) return;
      if (uri == null || _stopped) {
        _connecting = false;
        _setStatus(WsStatus.closed);
        return;
      }
      ch = _connector(uri);
      _pending = ch;
      await ch.ready.timeout(connectTimeout);
      if (identical(_pending, ch)) _pending = null;
      if (gen != _gen || _stopped || _disposed) {
        _closeQuietly(ch);
        if (gen == _gen) {
          _connecting = false;
          _setStatus(WsStatus.closed);
        }
        return;
      }
      _ch = ch;
      _connecting = false;
      // Kechikish hali boshidan emas: server qabul qilib, darhol rad etishi mumkin ([stableAfter]).
      _stable?.cancel();
      _stable = Timer(stableAfter, () => _attempt = 0);
      _lastCloseCode = null;
      _rejectStatus = null;
      _setStatus(WsStatus.open);
      _sub = ch.stream.listen(
        _onData,
        onDone: () => _onClosed(gen),
        onError: (_) => _onClosed(gen),
        cancelOnError: true,
      );
      _startPing();
      _armWatchdog();
      if (_everConnected && !_reconnected.isClosed) _reconnected.add(null);
      _everConnected = true;
    } catch (_) {
      if (ch != null) {
        if (identical(_pending, ch)) _pending = null;
        _closeQuietly(ch);
      }
      if (gen != _gen) return;
      _connecting = false;
      _setStatus(WsStatus.closed);
      _scheduleReconnect();
    }
  }

  /// Darhol qayta ulanish: ilova qayta ochilganda, internet qaytganda yoki
  /// token yangilanganda. Ochilayotgan (qotib qolgan bo'lishi mumkin) urinish
  /// bekor qilinib, yangisi boshlanadi.
  Future<void> reconnectNow() async {
    if (_disposed) return;
    _retry?.cancel();
    _attempt = 0;
    _abortPending();
    _drop();
    await connect();
  }

  /// Tarmoq almashdi (Wi-Fi ↔ mobil) yoki qaytdi: ishlab turgan socket darhol
  /// qayta ulanadi ([reconnectNow]). [close] qilingan socketga tegmaydi.
  Future<void> reconnectIfActive() async {
    if (_disposed || _stopped) return;
    await reconnectNow();
  }

  /// Tezkor tiriklik tekshiruvi (ilova fondan qaytganda): ping yuboriladi,
  /// [timeout] ichida hech qanday kadr kelmasa — qayta ulanadi. Socket ochiq
  /// emas, ping o'chiq yoki server hali `pong` qaytarmagan bo'lsa — hech narsa.
  void checkAlive({Duration timeout = aliveTimeout}) {
    if (_disposed || _stopped || !isOpen || pingInterval == null || !_pongSeen) return;
    if (_probe != null) return;
    final gen = _gen;
    if (!send({'event': 'ping'})) return;
    _probe = Timer(timeout, () {
      _probe = null;
      _stale(gen);
    });
  }

  /// Xabar yuboradi. Socket ochiq bo'lmasa false (REST zaxira yo'liga o'ting).
  bool send(Map<String, dynamic> message) {
    final ch = _ch;
    if (ch == null || !isOpen) return false;
    try {
      ch.sink.add(jsonEncode(message));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// To'xtatadi (qayta ulanmaydi). Keyin yana [connect] qilish mumkin — u
  /// birinchi ulanish hisoblanadi ([reconnected] kelmaydi).
  Future<void> close() async {
    _stopped = true;
    _everConnected = false;
    _attempt = 0;
    _lastCloseCode = null;
    _rejectRetried = false;
    _rejectStatus = null;
    _retry?.cancel();
    _abortPending();
    _drop();
    _setStatus(WsStatus.closed);
  }

  Future<void> dispose() async {
    _disposed = true;
    _renewals?.cancel().ignore();
    _renewals = null;
    _renewCooldown?.cancel();
    await close();
    await _events.close();
    await _reconnected.close();
    await _statusCtrl.close();
  }

  void _onData(dynamic raw) {
    Map<String, dynamic>? map;
    if (raw is String) {
      try {
        final m = jsonDecode(raw);
        if (m is Map) map = dict(m);
      } catch (_) {
        // JSON bo'lmagan xabar — e'tiborsiz (lekin ulanish tirik).
      }
    }
    final pong = map != null && map['event'] == 'pong';
    if (pong) _pongSeen = true;
    // Rad etish kadri (backend 2026-12-02: `{"event":"error","status_code":401|403}`, keyin 1008) — server bizni
    // qabul qilmadi; boshqa har qanday kadr — qabul qildi: keyingi 1008 yana bir marta tokenni yangilashga arziydi.
    final rejection = map != null && map['event'] == 'error' ? intOf(map['status_code']) : 0;
    if (rejection == 401 || rejection == 403) {
      _rejectStatus = rejection;
    } else {
      _rejectRetried = false;
      _rejectStatus = null;
      _attempt = 0;
    }
    // Har qanday kadr (pong ham) — ulanish tirik.
    _probe?.cancel();
    _probe = null;
    _armWatchdog();
    if (map == null || pong) return;
    if (!_events.isClosed) _events.add(map);
  }

  void _onClosed(int gen) {
    if (gen != _gen) return;
    _stable?.cancel();
    _stable = null;
    _lastCloseCode = _closeCodeOf(_ch);
    _stopPing();
    _stopWatch();
    _sub?.cancel().ignore();
    _sub = null;
    _ch = null;
    if (_lastCloseCode == policyViolation) {
      final renew = onRejected;
      // Token yangilanib bir marta qayta ulanamiz (backend 2026-12-02); [onRejected] yo'q yoki shu zanjirda
      // urinib bo'lingan — to'xtaymiz. [reconnectNow] (token yangilangach) baribir ulaydi. 403 — ruxsat yo'q:
      // token yangilash yordam bermaydi, qayta urinilmaydi.
      if (renew == null || _rejectStatus == 403 || _rejectRetried || _stopped || _disposed) {
        _stopped = true;
        _setStatus(WsStatus.closed);
        return;
      }
      _setStatus(WsStatus.closed);
      unawaited(_afterRejection(renew, gen));
      return;
    }
    _setStatus(WsStatus.closed);
    if (!_stopped) _scheduleReconnect();
  }

  /// 1008: token yangilanadi; [WsRejection.retry] — darhol bir marta qayta ulanish, [WsRejection.later] —
  /// odatdagi kechikish bilan, [WsRejection.stop] — to'xtash. Shu orada [close]/[reconnectNow] bo'lsa — tegmaymiz.
  Future<void> _afterRejection(Future<WsRejection> Function() renew, int gen) async {
    WsRejection next;
    try {
      next = await renew();
    } catch (_) {
      next = WsRejection.later;
    }
    if (_disposed || _stopped || gen != _gen || _connecting || isOpen) return;
    switch (next) {
      case WsRejection.retry:
        _rejectRetried = true;
        _attempt = 0;
        unawaited(connect());
      case WsRejection.later:
        _scheduleReconnect();
      case WsRejection.stop:
        _stopped = true;
    }
  }

  /// Ochilayotgan urinishni bekor qiladi: u tugaganda o'z kanalini yopadi va
  /// holatga tegmaydi.
  void _abortPending() {
    if (!_connecting) return;
    _gen++;
    _connecting = false;
    final pending = _pending;
    _pending = null;
    if (pending != null) _closeQuietly(pending);
  }

  /// Joriy kanalni tashlaydi. Kutilmaydi: obuna `cancel()` chaqirilishi bilan
  /// to'xtaydi, o'lik ulanishni yopish esa yangi ulanishni ushlab turmasin.
  void _drop() {
    _stopPing();
    _stopWatch();
    _stable?.cancel();
    _stable = null;
    final sub = _sub;
    final ch = _ch;
    _sub = null;
    _ch = null;
    // Kanal yo'q — holat ham "yopiq". Aks holda reconnectNow() dagi connect()
    // isOpen ni ko'rib qaytib ketadi va socket o'lik holda "ochiq" qoladi.
    if (_status == WsStatus.open) _setStatus(WsStatus.closed);
    sub?.cancel().ignore();
    if (ch != null) _closeQuietly(ch);
  }

  /// Javob yo'q (yarim uzilgan ulanish) — uzib, darhol qayta ulanamiz.
  void _stale(int gen) {
    if (gen != _gen || !isOpen || _stopped || _disposed) return;
    unawaited(reconnectNow());
  }

  void _scheduleReconnect() {
    if (_stopped || _disposed || (_retry?.isActive ?? false)) return;
    final delay = _delay(_attempt++);
    _retry = Timer(delay, connect);
  }

  Duration _delay(int attempt) {
    switch (backoff) {
      case WsBackoff.ladder:
        const ladder = [1, 2, 5, 10, 30];
        final sec = ladder[min(attempt, ladder.length - 1)];
        return Duration(milliseconds: sec * 1000 + _rnd.nextInt(500));
      case WsBackoff.exponential:
        final exp = min(30000, 1000 * pow(2, min(attempt, 16)).toInt());
        return Duration(milliseconds: (exp / 2 + _rnd.nextDouble() * exp / 2).round());
    }
  }

  void _startPing() {
    _stopPing();
    final every = pingInterval;
    if (every == null || _quiet) return;
    _ping = Timer.periodic(every, (_) => _pingNow());
  }

  /// Davriy ping: [pongTimeout] ichida kadr kelmasa — qayta ulanish (server
  /// `pong` qaytarishi ko'rilgan bo'lsa; [checkAlive] tekshiruvi ketayotgan
  /// bo'lsa — o'sha kutadi).
  void _pingNow() {
    if (!send({'event': 'ping'})) return;
    final wait = pongTimeout;
    if (wait == null || !_pongSeen || _probe != null) return;
    final gen = _gen;
    _probe = Timer(wait, () {
      _probe = null;
      _stale(gen);
    });
  }

  void _stopPing() {
    _ping?.cancel();
    _ping = null;
  }

  /// Qo'riqchini qaytadan boshlaydi: oxirgi kadrdan [staleAfter] keyin ulanish
  /// o'lik deb uziladi (har kadr uni yangilaydi).
  void _armWatchdog() {
    _watchdog?.cancel();
    _watchdog = null;
    final after = staleAfter;
    if (after == null || !_pongSeen || !isOpen || _quiet) return;
    final gen = _gen;
    _watchdog = Timer(after, () {
      _watchdog = null;
      _stale(gen);
    });
  }

  void _stopWatch() {
    _watchdog?.cancel();
    _watchdog = null;
    _probe?.cancel();
    _probe = null;
  }

  /// Yopilish kodi (kanal bermasa yoki o'qib bo'lmasa — null).
  static int? _closeCodeOf(WebSocketChannel? ch) {
    try {
      return ch?.closeCode;
    } catch (_) {
      return null;
    }
  }

  static void _closeQuietly(WebSocketChannel ch) {
    try {
      ch.sink.close().ignore();
    } catch (_) {}
  }

  void _setStatus(WsStatus s) {
    if (_status == s) return;
    _status = s;
    if (!_statusCtrl.isClosed) _statusCtrl.add(s);
  }
}

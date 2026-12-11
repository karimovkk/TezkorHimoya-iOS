import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../network/api_client.dart';
import '../network/api_error.dart';
import '../network/json_read.dart';
import '../providers.dart';
import '../realtime/user_socket.dart';
import '../security/app_lock_trip.dart';
import '../storage/secure_storage.dart';
import '../utils/file_opener.dart';
import '../utils/links.dart';
import 'click_payment.dart';
import 'payment_return.dart';
import 'payments_providers.dart';

/// Xizmat buyurtmasi domeni: holat buyurtmaning o'zidan o'qiladi.
const clickDomainOrder = 'marketplace_order';

/// Advokat so'ragan qo'shimcha to'lov (buyurtma ichida). Holat
/// `GET /payments/{id}` dan: asosiy buyurtma allaqachon `paid`, uni o'qish
/// qo'shimcha to'lovni yolg'on "to'landi" qilib qo'yardi.
const clickDomainAdditional = 'marketplace_additional';

/// Tarif (`POST /subscription-plans/{id}/purchase`).
const clickDomainSubscription = 'subscription';

/// Hujjat so'rovi to'lovi (advokat tekshiruvi, o'zim to'ldiraman).
const clickDomainDocument = 'document_request';

/// Advokat bilan xususiy chat.
const clickDomainPrivateChat = 'private_chat';

/// Shoshilinch yordam (SOS) to'lovi — bildirishnomadan.
const clickDomainSos = 'sos';

/// Qo'ng'iroqni pullik uzaytirish (mijoz tomoni).
const clickDomainCallExtension = 'call_extension';

/// Joriy vaqt — testlar 20 daqiqalik qoidalarni tekshirishi uchun almashtiriladi.
final clickClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Boshlang'ich havolasi ishlatilgan to'lovlar (ilova sessiyasi davomida; faqat
/// id lar): bir martalik havola qayta ochilmaydi (2026-11-17 §5) — karta qayta
/// qurilsa (telefon burilishi, ro'yxat surilishi) o'zi ochilmaydi, bosilganda
/// esa yangi havola so'raladi.
final _usedLinkProvider = Provider<Set<String>>((ref) => <String>{});

/// Muddati o'tgan to'lovni backend qayta ochmadi (409 `payment_not_payable`, backend 2026-12-02 javobi: buyurtma
/// yopilgan) — sessiya davomida shu to'lovga «Yangi to'lov» taklif qilinmaydi (karta qayta qurilsa ham).
final _reopenRefusedProvider = Provider<Set<String>>((ref) => <String>{});

/// Ekrandagi Click to'lovi: domen endpointi qaytargan [payment] va u nimaga
/// tegishli ([domainType] — `clickDomain*` konstantalari: [clickDomainOrder],
/// [clickDomainAdditional], [clickDomainSubscription], [clickDomainDocument],
/// [clickDomainPrivateChat], [clickDomainSos], [clickDomainCallExtension];
/// [domainId]). [issuedAt] —
/// havola qachon berilgan (bildirishnomadagi havola eski bo'lishi mumkin;
/// null — hozir).
///
/// Tenglik faqat to'lov id si bo'yicha — havola yangilansa ham o'sha kuzatuvchi.
class ClickPayArgs {
  const ClickPayArgs({required this.payment, this.domainType = '', this.domainId = '', this.issuedAt});

  final ClickPayment payment;
  final String domainType;
  final String domainId;
  final DateTime? issuedAt;

  @override
  bool operator ==(Object other) => other is ClickPayArgs && other.payment.id == payment.id;

  @override
  int get hashCode => payment.id.hashCode;
}

/// UI holatlari (§17): hisob tayyor → Click kutilmoqda (tekshiruv bilan) →
/// to'landi / bekor / qaytarildi / xato / havola eskirgan.
/// [lapsed] — kutilayotgan to'lov 48 soat to'lanmay backendda bekor qilindi (backend 2026-12-02): yangi to'lov
/// taklif qilinadi ([ClickPayController.retry]).
enum ClickPhase { ready, waiting, paid, cancelled, refunded, failed, expired, lapsed }

class ClickPayState {
  const ClickPayState({
    required this.phase,
    this.status = PayStatus.pending,
    this.busy = false,
    this.checking = false,
    this.error,
    this.linkFailed = false,
    this.receiptUrl = '',
    this.stale = false,
    this.reopenRefused = false,
  });

  final ClickPhase phase;
  final PayStatus status;

  /// Havola ochilmoqda yoki yangilanmoqda (takroriy bosish yopiq).
  final bool busy;

  /// Holat o'qilmoqda.
  final bool checking;
  final ClickErrorKey? error;

  /// Brauzer ochilmadi.
  final bool linkFailed;
  final String receiptUrl;

  /// To'lov yoki uning holati eskirgan (404, 409 `payment_not_payable`):
  /// bo'lim o'z yozuvini (buyurtmani) qayta o'qishi kerak.
  final bool stale;

  /// Muddati o'tgan ([ClickPhase.lapsed]) to'lovni backend qayta ochmadi (409): buyurtma yopilgan — «Yangi to'lov»
  /// yo'q (backend 2026-12-02 javobi: "show order closed and offer no new payment").
  final bool reopenRefused;

  bool get isPaid => phase == ClickPhase.paid;
  bool get isDone =>
      phase == ClickPhase.paid ||
      phase == ClickPhase.cancelled ||
      phase == ClickPhase.refunded ||
      phase == ClickPhase.failed ||
      phase == ClickPhase.lapsed;

  ClickPayState copyWith({
    ClickPhase? phase,
    PayStatus? status,
    bool? busy,
    bool? checking,
    ClickErrorKey? error,
    bool clearError = false,
    bool? linkFailed,
    String? receiptUrl,
    bool? stale,
    bool? reopenRefused,
  }) => ClickPayState(
    phase: phase ?? this.phase,
    status: status ?? this.status,
    busy: busy ?? this.busy,
    checking: checking ?? this.checking,
    error: clearError ? null : (error ?? this.error),
    linkFailed: linkFailed ?? this.linkFailed,
    receiptUrl: receiptUrl ?? this.receiptUrl,
    stale: stale ?? this.stale,
    reopenRefused: reopenRefused ?? this.reopenRefused,
  );
}

/// Bitta Click to'lovini kuzatadi (Click shartnomalari 2026-11-16 va 2026-11-17):
/// - [open]: havolani tizim brauzer oynasida **o'zgartirmay** ochadi; havola
///   eskirgan bo'lsa (18 daqiqa) avval yangisini so'raydi
///   (`POST /payments/{id}/click/checkout`); ochishdan OLDIN faqat ID'lar
///   himoyalangan xotiraga yoziladi (havola emas). Har ochilish — yangi
///   20 daqiqalik kuzatuv (web `usePaymentWatch.restart`);
/// - holat: xizmat buyurtmasida `GET /marketplace/me/orders/{order_id}`,
///   boshqalarida (qo'shimcha to'lov ham) `GET /payments/{id}` — birinchi
///   daqiqa har 3 s, keyin har 5 s (MOBILE 2026-11-21 §1.2), 20 daqiqada
///   to'xtaydi; ilova fonga o'tsa to'xtaydi, qaytsa darhol
///   o'qiladi (karta Click'ni o'zi ochmagan bo'lsa ham);
/// - ilova yopilib qolgan bo'lsa: saqlangan yozuv shu to'lovniki bo'lsa, karta
///   "kutilmoqda" holatida ochiladi va kuzatuv davom etadi (test 7);
/// - `/ws/users/me` dagi shu to'lov yoki shu buyurtma hodisasi
///   (`marketplace.full_payment_paid`) — faqat qayta o'qish signali; o'qish
///   ketayotgan bo'lsa, tugagach yana bir marta o'qiladi;
/// - 404 (`payment_not_found`) — kuzatuv to'xtaydi, yozuv o'chiriladi, bo'lim
///   o'zini yangilaydi ([ClickPayState.stale]);
/// - faqat `paid` — muvaffaqiyat; to'lov oldindan "tasdiqlandi" deyilmaydi.
final clickPayProvider = NotifierProvider.autoDispose.family<ClickPayController, ClickPayState, ClickPayArgs>(
  ClickPayController.new,
);

class ClickPayController extends Notifier<ClickPayState> {
  ClickPayController(this.args);

  final ClickPayArgs args;

  String get _id => args.payment.id;

  /// Holat buyurtmadan o'qiladimi — faqat xizmat buyurtmasining o'z to'lovi
  /// (11-17 shartnomasi: buyurtma haqiqat manbai). Qo'shimcha to'lov va
  /// boshqa domenlar — `GET /payments/{id}`.
  bool get _viaOrder => args.domainType == clickDomainOrder && args.domainId.isNotEmpty;

  DateTime _now() => ref.read(clickClockProvider)();

  Future<PaymentStatusInfo> _fetch() {
    final api = ref.read(apiClientProvider);
    return _viaOrder ? fetchOrderPaymentStatus(api, args.domainId, paymentId: _id) : fetchPaymentStatus(api, _id);
  }

  /// Faqat xotirada.
  String? _url;
  late DateTime _urlAt;
  DateTime? _openedAt;
  Timer? _timer;
  AppLifecycleListener? _life;
  StreamSubscription<Map<String, dynamic>>? _events;
  StreamSubscription<void>? _returns;
  bool _foreground = true;

  /// 404 — kuzatuv to'xtadi (qayta ochilguncha).
  bool _stopped = false;

  /// O'qish ketayotganda yana so'ralgan (socket, qaytish) — tugagach yana o'qiladi.
  bool _again = false;

  /// Muddati o'tgan to'lov uchun yangi havola so'ralmoqda ([retry] → [open]).
  bool _reopening = false;

  /// Hozir ekranda kuzatilayotgan to'lovlar ([checkPendingPayment] ularga tegmaydi).
  static final _onScreen = <String>{};

  @override
  ClickPayState build() {
    _onScreen.add(_id);
    _url = ref.read(_usedLinkProvider).contains(_id) ? null : args.payment.url;
    _urlAt = args.issuedAt ?? _now();
    _life = AppLifecycleListener(onResume: _onResume, onHide: _onHide);
    _events = ref.read(userSocketProvider).events.listen(_onEvent);
    // Provayder ilovaga qaytardi (`return_url`, 2026-11-23) — faqat signal.
    _returns = PaymentReturns.stream.listen((_) => _onResume());
    ref.onDispose(() {
      _onScreen.remove(_id);
      _timer?.cancel();
      _life?.dispose();
      unawaited(_events?.cancel());
      unawaited(_returns?.cancel());
    });
    unawaited(Future<void>.microtask(_restore));
    return ClickPayState(
      phase: _phaseOf(args.payment.status),
      status: args.payment.status,
      reopenRefused: ref.read(_reopenRefusedProvider).contains(_id),
    );
  }

  static ClickPhase _phaseOf(PayStatus s) => switch (s) {
    PayStatus.paid => ClickPhase.paid,
    PayStatus.cancelled => ClickPhase.cancelled,
    PayStatus.refunded || PayStatus.partiallyRefunded => ClickPhase.refunded,
    PayStatus.lapsed => ClickPhase.lapsed,
    PayStatus.failed => ClickPhase.failed,
    PayStatus.pending || PayStatus.prepared => ClickPhase.ready,
  };

  /// Ilova yopilib, qayta ochilgan: shu to'lov uchun saqlangan yozuv bo'lsa —
  /// "kutilmoqda" va o'sha vaqtdan boshlab kuzatuv (shartnoma §4, test 7).
  Future<void> _restore() async {
    if (!ref.mounted || state.isDone || _openedAt != null || state.busy) return;
    final saved = await ref.read(secureStoreProvider).readPendingPayment();
    // Shu orada Click ochilayotgan bo'lsa — bu o'sha ochilishning yangi yozuvi, tiklash emas.
    if (!ref.mounted || saved == null || _openedAt != null || state.busy) return;
    Map<String, dynamic> d;
    try {
      d = dict(jsonDecode(saved));
    } catch (_) {
      return;
    }
    if (str(d['payment_id']) != _id) return;
    final opened = DateTime.tryParse(str(d['opened_at']));
    final now = _now();
    if (opened == null || now.difference(opened) >= ClickPolling.giveUpAfter) return;
    // Qurilma soati orqaga surilgan bo'lsa (yozuv "kelajakda") — hozirdan, 20 daqiqadan oshmaydi.
    _openedAt = opened.isAfter(now) ? now : opened;
    if (state.phase == ClickPhase.ready) state = state.copyWith(phase: ClickPhase.waiting);
    await check(silent: true);
    if (ref.mounted) _schedule();
  }

  /// Xarid yuborilgach kartaning o'zi ochishi — shu to'lov uchun bir marta
  /// (karta qayta qurilsa ochilmaydi; qayta ochish — foydalanuvchi bosganda,
  /// yangi havola bilan).
  ///
  /// Ilova qulfi turganda (xarid javobi qulf ostida kelsa) ochilmaydi — brauzer
  /// oynasi qulf ustida chiqardi; qulf ochilgach kartadagi tugma bilan.
  Future<void> autoOpen() async {
    if (AppLockTrip.blocking) return;
    if (state.phase != ClickPhase.ready || !ref.read(_usedLinkProvider).add(_id)) return;
    await open();
  }

  /// Click sahifasini ochadi (eskirgan bo'lsa — yangi havola bilan).
  Future<void> open() async {
    final s = state;
    if (s.busy || s.isDone) return;
    state = s.copyWith(busy: true, clearError: true, linkFailed: false);
    try {
      var url = _url;
      var rejected = false;
      if (url == null || _now().difference(_urlAt) >= ClickPolling.checkoutTtl) {
        final renewed = await renewCheckout(ref.read(apiClientProvider), _id, provider: args.payment.provider);
        if (!ref.mounted) return;
        // To'langan (idempotent javobda havola yo'q) — Click/ATMOS qayta ochilmaydi.
        if (renewed.status == PayStatus.paid || (renewed.idempotent && renewed.url == null && !renewed.rejected)) {
          // To'langan: Click qayta ochilmaydi — holat yangilanadi (§5).
          await check(silent: true);
          if (ref.mounted) state = state.copyWith(busy: false);
          return;
        }
        url = renewed.url;
        rejected = renewed.rejected;
        _url = url;
        _urlAt = _now();
      }
      // Havola so'ralayotganda to'lov yakunlangan bo'lishi mumkin (socket → o'qish):
      // Click endi ochilmaydi (§5).
      if (state.isDone) {
        state = state.copyWith(busy: false);
        return;
      }
      if (url == null) {
        // Begona host — ochilmaydi, yordam (ATMOS: "do not open the URL; support state").
        state = state.copyWith(busy: false, error: rejected ? ClickErrorKey.urlRejected : ClickErrorKey.generic);
        return;
      }
      await _remember();
      if (!ref.mounted) return;
      if (state.isDone) {
        // Yozuv saqlanayotganda yakunlandi: yozuv qolmaydi, Click ochilmaydi.
        await _forget();
        if (ref.mounted) state = state.copyWith(busy: false);
        return;
      }
      final opened = await Links.openPayment(url);
      // Bir martalik havola ishlatildi: keyingi ochish — yangisi bilan.
      ref.read(_usedLinkProvider).add(_id);
      _url = null;
      if (!ref.mounted) return;
      // Har ochilish — yangi 20 daqiqalik kuzatuv; 404 dan keyin ham qaytadan
      // (yangi kuzatuvdagi 404/409 bo'limga yana xabar qilinadi — `stale` qaytadan).
      _openedAt = _now();
      _stopped = false;
      // Ochilayotganda tekshiruv to'lovni yakunlagan bo'lishi mumkin — ustidan yozilmaydi.
      final done = state.isDone;
      state = state.copyWith(busy: false, phase: done ? null : ClickPhase.waiting, linkFailed: !opened, stale: false);
      if (!done) _schedule();
    } on ApiError catch (e) {
      if (!ref.mounted) return;
      final key = ClickErrorKey.of(e);
      final stale = key == ClickErrorKey.notFound || key == ClickErrorKey.notPayable || key == ClickErrorKey.mismatch;
      if (_reopening && key == ClickErrorKey.notPayable) {
        // Muddati o'tgan to'lovni backend qayta ochmadi — buyurtma yopilgan (yoki to'langan: holat qayta o'qiladi).
        // «Yangi to'lov» endi taklif qilinmaydi; karta "hisob tayyor"ga sakramaydi.
        ref.read(_reopenRefusedProvider).add(_id);
        state = state.copyWith(
          busy: false,
          phase: ClickPhase.lapsed,
          status: PayStatus.lapsed,
          reopenRefused: true,
          stale: true,
        );
        unawaited(check(silent: true));
        return;
      }
      state = state.copyWith(
        busy: false,
        // 410: "havola eskirdi" sarlavhaning o'zida — xato qatori takrorlanmaydi.
        error: key == ClickErrorKey.expired ? null : key,
        phase: key == ClickErrorKey.expired ? ClickPhase.expired : null,
        stale: stale ? true : null,
      );
      if (key.staleProviders) ref.invalidate(paymentProvidersProvider);
      if (key == ClickErrorKey.notFound) {
        _stopped = true;
        _timer?.cancel();
        unawaited(_forget());
      }
      if (key == ClickErrorKey.mismatch || key == ClickErrorKey.notPayable) unawaited(check(silent: true));
    }
  }

  /// To'lov amalga oshmadi (masalan, karta muddati o'tgan) yoki 48 soat to'lanmay bekor qilindi ([ClickPhase.lapsed],
  /// backend 2026-12-02: "offer a new checkout"): o'sha to'lov uchun yangi havola so'raladi (web "retry"); to'lab
  /// bo'lmasa backend 409 qaytaradi — bo'lim o'z yozuvini qayta o'qiydi. Muddati o'tgan to'lovda 409 — buyurtma
  /// yopilgan: [ClickPayState.reopenRefused], «Yangi to'lov» boshqa taklif qilinmaydi.
  Future<void> retry() async {
    if (state.busy || (state.phase != ClickPhase.failed && state.phase != ClickPhase.lapsed)) return;
    // Backend qayta ochmagan (buyurtma yopilgan) — yangi to'lov yo'q.
    if (state.phase == ClickPhase.lapsed && state.reopenRefused) return;
    _url = null;
    _stopped = false;
    _reopening = state.phase == ClickPhase.lapsed;
    state = state.copyWith(phase: ClickPhase.ready, status: PayStatus.pending, clearError: true, stale: false);
    try {
      await open();
    } finally {
      _reopening = false;
    }
  }

  /// Eskirgan havola o'rniga yangisini olib, darhol ochadi (buyurtma o'sha).
  Future<void> renew() async {
    _url = null;
    if (state.phase == ClickPhase.expired) state = state.copyWith(phase: ClickPhase.ready, clearError: true);
    await open();
  }

  /// Holatni o'qiydi (buyurtmadan yoki `GET /payments/{id}`). [silent] — xato
  /// bo'lsa jim (fon tekshiruvi); 404 esa jim emas: yozuv eskirgan, kuzatuv to'xtaydi.
  Future<void> check({bool silent = false}) async {
    if (state.checking) {
      _again = true;
      return;
    }
    _again = false;
    state = state.copyWith(checking: true);
    try {
      final info = await _fetch();
      if (!ref.mounted) return;
      _apply(info);
    } on ApiError catch (e) {
      if (!ref.mounted) return;
      final key = ClickErrorKey.of(e);
      if (key == ClickErrorKey.notFound) {
        // Shartnoma §7: 404 — kuzatuv to'xtaydi, yozuv o'chiriladi, bo'lim yangilanadi.
        _stopped = true;
        _again = false;
        _timer?.cancel();
        unawaited(_forget());
        state = state.copyWith(checking: false, error: key, stale: true);
        return;
      }
      state = state.copyWith(checking: false, error: silent ? null : key);
    }
    // O'qish paytida kelgan signal (socket, qaytish) — yana bir marta.
    if (_again && ref.mounted && !state.isDone && !_stopped) {
      _again = false;
      await check(silent: true);
    }
  }

  void _apply(PaymentStatusInfo info) {
    final phase = _phaseOf(info.status);
    final done = info.status.isTerminal;
    state = state.copyWith(
      checking: false,
      status: info.status,
      receiptUrl: info.receiptUrl.isNotEmpty ? info.receiptUrl : null,
      // Kutilayotgan to'lov: "hisob tayyor" ga qaytmaydi (sahifa ochilgan bo'lsa).
      phase: done ? phase : (_openedAt != null ? ClickPhase.waiting : state.phase),
      // Muvaffaqiyatli o'qish — eski xato ("internet yo'q") o'chadi; sozlama/provayder
      // xatosi (yordam) esa qoladi.
      clearError: !(state.error?.sticky ?? false),
    );
    if (done) {
      _timer?.cancel();
      unawaited(_forget());
    }
    // Xizmat buyurtmasi javobida chek havolasi bo'lmasligi mumkin: u
    // `GET /payments/{id}` da keladi (2026-11-16 §16).
    if (info.status == PayStatus.paid && state.receiptUrl.isEmpty && _viaOrder) unawaited(_loadReceipt());
  }

  Future<void> _loadReceipt() async {
    try {
      final info = await fetchPaymentStatus(ref.read(apiClientProvider), _id);
      if (ref.mounted && info.receiptUrl.isNotEmpty) state = state.copyWith(receiptUrl: info.receiptUrl);
    } on ApiError {
      // Chek keyinroq tayyor bo'ladi — tugma ko'rinmaydi.
    }
  }

  /// Ilova ichidagi chek uchun to'lov ma'lumoti (`GET /payments/{id}`); faqat to'langandan keyin.
  /// O'qilmasa — null (chaqiruvchi PDF ni ochishi mumkin).
  Future<PaymentStatusInfo?> receiptInfo() async {
    if (!state.isPaid) return null;
    try {
      final info = await fetchPaymentStatus(ref.read(apiClientProvider), _id);
      return info.status == PayStatus.paid ? info : null;
    } on ApiError {
      return null;
    }
  }

  /// Chekni (PDF) ochadi — faqat to'langandan keyin. Ochilmasa false.
  Future<bool> openReceipt() async {
    if (!state.isPaid) return false;
    try {
      final file = await downloadReceipt(ref.read(apiClientProvider), _id);
      return await FileOpener.open(file, fallbackName: 'receipt.pdf');
    } catch (_) {
      return false;
    }
  }

  void _schedule() {
    _timer?.cancel();
    final opened = _openedAt;
    if (!_foreground || opened == null || state.isDone || _stopped) return;
    var elapsed = _now().difference(opened);
    if (elapsed.isNegative) {
      // Qurilma soati orqaga surildi: oyna hozirdan sanaladi (20 daqiqadan oshmaydi).
      _openedAt = _now();
      elapsed = Duration.zero;
    }
    final delay = ClickPolling.delayAfter(elapsed);
    if (delay == null) {
      // 20 daqiqa o'tdi: havola ham eskirgan — yangisini olish taklif qilinadi.
      state = state.copyWith(phase: ClickPhase.expired);
      return;
    }
    _timer = Timer(delay, () async {
      await check(silent: true);
      if (ref.mounted) _schedule();
    });
  }

  /// Ilova qaytdi (yoki provayder `return_url` bilan qaytardi): darhol o'qiladi
  /// (karta Click'ni o'zi ochmagan bo'lsa ham — to'lov boshqa joyda yakunlangan
  /// bo'lishi mumkin), ochgan bo'lsa kuzatuv davom etadi.
  void _onResume() {
    _foreground = true;
    if (state.isDone || _stopped) return;
    unawaited(() async {
      await check(silent: true);
      if (ref.mounted) _schedule();
    }());
  }

  void _onHide() {
    _foreground = false;
    _timer?.cancel();
  }

  /// Socket hodisasi — faqat signal: REST qayta o'qiladi (to'lov hukmi emas).
  /// Shu to'lov yoki (xizmat buyurtmasida) shu buyurtma haqida bo'lsa.
  void _onEvent(Map<String, dynamic> e) {
    if (state.isDone || _stopped) return;
    final mine = eventPaymentId(e) == _id || (_viaOrder && eventOrderId(e) == args.domainId);
    if (mine) unawaited(check(silent: true));
  }

  /// Ochishdan oldin: faqat ID'lar himoyalangan xotiraga (havola EMAS).
  Future<void> _remember() => ref
      .read(secureStoreProvider)
      .savePendingPayment(
        jsonEncode({
          'payment_id': _id,
          if (_viaOrder) 'order_id': args.domainId,
          'domain_type': args.domainType,
          'domain_id': args.domainId,
          'opened_at': _now().toUtc().toIso8601String(),
        }),
      );

  Future<void> _forget() => _dropRecord(ref.read(secureStoreProvider), _id);
}

/// Yozuvni faqat hali shu to'lovniki (yoki buzilgan) bo'lsa o'chiradi: oraliqda
/// boshqa karta Click'ni ochib, o'z yozuvini saqlagan bo'lsa — unga tegilmaydi
/// (yozuv uchun joy bitta; shartnoma §9 test 7).
Future<void> _dropRecord(SecureStore store, String paymentId) async {
  final saved = await store.readPendingPayment();
  if (saved == null) return;
  String? owner;
  try {
    owner = str(dict(jsonDecode(saved))['payment_id']);
  } catch (_) {
    owner = null;
  }
  if (owner == null || owner.isEmpty || owner == paymentId) await store.savePendingPayment(null);
}

/// Real-time hodisa qaysi to'lov haqida (`payment_id` tepada yoki
/// `notification.data` / `data` ichida). Bo'sh — to'lovga tegishli emas.
String eventPaymentId(Map<String, dynamic> e) => _eventField(e, 'payment_id');

/// Real-time hodisa qaysi buyurtma haqida (`marketplace.full_payment_paid`:
/// `order_id`). Bo'sh — buyurtmaga tegishli emas.
String eventOrderId(Map<String, dynamic> e) => _eventField(e, 'order_id');

String _eventField(Map<String, dynamic> e, String key) {
  final n = dict(e['notification']);
  final data = {...dict(n['data']), ...dict(e['data'])};
  return str(e[key] ?? data[key]).trim();
}

/// Bildirishnomadagi to'lov va u nimaga tegishli ([ClickPayArgs] uchun).
typedef NotificationPayment = ({ClickPayment payment, String domainType, String domainId});

/// Bildirishnoma ([event] — turi, masalan `marketplace.additional_payment_requested`;
/// [data] — uning `data` si) to'lov kartasini ochadimi:
/// - `sos_id` (yoki SOS hodisasi / `target_type`) — [clickDomainSos];
/// - `order_id` va hodisa qo'shimcha to'lov haqida — [clickDomainAdditional]
///   (buyurtma id si bilan, holat `GET /payments/{id}` dan);
/// - qolgani, yoki to'lov o'qilmasa ([ClickPayment.fromNotification]) — null.
NotificationPayment? notificationPaymentOf(String event, Map<String, dynamic> data) {
  final payment = ClickPayment.fromNotification(data);
  if (payment == null) return null;
  final kind = event.trim().toLowerCase();
  final sos = str(data['sos_id']).trim();
  if (sos.isNotEmpty || kind.contains('sos') || str(data['target_type']).toLowerCase().contains('sos')) {
    return (payment: payment, domainType: clickDomainSos, domainId: sos);
  }
  final order = str(data['order_id']).trim();
  if (order.isNotEmpty && kind.contains('additional_payment')) {
    return (payment: payment, domainType: clickDomainAdditional, domainId: order);
  }
  return null;
}

/// Ilova qaytganda yoki qayta ishga tushganda tekshirilgan, ekranda
/// kuzatilmayotgan Click to'lovi.
class PendingPaymentResult {
  const PendingPaymentResult({required this.status, required this.domainType, required this.domainId});

  final PayStatus status;
  final String domainType;
  final String domainId;
}

/// Click sahifasi ochilgan, lekin ekranda kuzatilmayotgan to'lov (ilova
/// yopilib qolgan bo'lishi mumkin — 2026-11-17 shartnomasi, test 7): saqlangan
/// `payment_id`/`order_id` bo'yicha holat bir marta o'qiladi. Yakuniy holatda,
/// 404 da yoki 20 daqiqadan eski bo'lsa yozuv o'chiriladi. Yozuv yo'q, ekranda
/// kuzatilmoqda yoki o'qib bo'lmadi — null.
Future<PendingPaymentResult?> checkPendingPayment(
  SecureStore store,
  ApiClient api, {
  DateTime Function() now = DateTime.now,
}) async {
  final saved = await store.readPendingPayment();
  if (saved == null) return null;
  Map<String, dynamic> d;
  try {
    d = dict(jsonDecode(saved));
  } catch (_) {
    await _dropRecord(store, '');
    return null;
  }
  final id = str(d['payment_id']);
  final domainType = str(d['domain_type']);
  final domainId = str(d['order_id'] ?? d['domain_id']);
  final opened = DateTime.tryParse(str(d['opened_at']));
  if (id.isEmpty || opened == null || now().difference(opened) >= ClickPolling.giveUpAfter) {
    await _dropRecord(store, id);
    return null;
  }
  if (ClickPayController._onScreen.contains(id)) return null;
  try {
    final info = domainType == clickDomainOrder && domainId.isNotEmpty
        ? await fetchOrderPaymentStatus(api, domainId, paymentId: id)
        : await fetchPaymentStatus(api, id);
    if (info.status.isTerminal) await _dropRecord(store, id);
    return PendingPaymentResult(status: info.status, domainType: domainType, domainId: domainId);
  } on ApiError catch (e) {
    if (e.status == 404) await _dropRecord(store, id);
    return null;
  }
}

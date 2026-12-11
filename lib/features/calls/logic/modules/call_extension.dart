import 'dart:async';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/calls/call_session.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart' show PayStatus;
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart' show renewCheckout;
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/utils/links.dart';
import 'package:tezkor_himoya_app/features/calls/data/calls_repository.dart';
import 'package:tezkor_himoya_app/features/calls/data/models/call_extension_request.dart';
import 'package:tezkor_himoya_app/features/calls/logic/call_data_channel.dart';
import 'package:tezkor_himoya_app/features/calls/logic/call_events_bus.dart';
import 'package:tezkor_himoya_app/features/calls/logic/call_meta.dart';
import 'package:tezkor_himoya_app/features/calls/logic/modules/call_clock.dart';

/// Mijozning to'lov sahifasi holati (pullik uzaytirish).
enum CallExtPay {
  /// Hali ochilmagan (javob yo'q, rad etilgan yoki boshqa qurilmadan javob berilgan).
  none,

  /// To'lov sahifasi ochildi — mijoz to'lamoqda.
  opened,

  /// Havola bor, lekin sahifa ochilmadi (masalan, ilova qulfi) — "Qayta ochish".
  notOpened,

  /// To'lov havolasi kelmadi yoki ruxsat etilmagan manzil — "Yordam".
  linkMissing,

  /// To'lov qabul qilindi: `call.payment_extension_approved` yoki `call.extended`
  /// (qurilmada hech qachon taxmin qilinmaydi).
  paid,
}

/// Pullik uzaytirishga javoblar (web `CallRoom.tsx`: `extAns`, `answerExtension`).
///
/// Backend 2026-11-21 (MOBILE §1.3, §7.4): mijoz `PATCH
/// .../extension-payment-request {approved}` bilan javob beradi. Tasdiqlasa —
/// Click yoki ATMOS to'lov sahifasi (`pending_extension_request.payment_url`)
/// ochiladi; to'lov tasdiqlangach server `call.payment_extension_approved` va
/// `call.extended` yuboradi, rad etilsa — `call.payment_extension_rejected`.
/// Muvaffaqiyat faqat shu hodisalardan: qurilmada "to'landi" deyilmaydi.
/// Muvaffaqiyatli javobdan keyin eski LiveKit xabari `{t: 'extans', allowed}`
/// ham yuboriladi (web va eski ilova tezroq bilsin).
@immutable
class CallExtensionState {
  const CallExtensionState({
    this.mineFor = '',
    this.mine,
    this.peerFor = '',
    this.peer,
    this.sending = false,
    this.sendFailed = false,
    this.error,
    this.payFor = '',
    this.pay = CallExtPay.none,
    this.reopening = false,
  });

  /// Mening javobim ([mineFor] — qaysi so'rovga).
  final String mineFor;
  final bool? mine;

  /// Mijozning javobi (advokat tomoni; [peerFor] — qaysi so'rovga).
  final String peerFor;
  final bool? peer;

  /// Javob yuborilmoqda / yuborilmadi.
  final bool sending;
  final bool sendFailed;

  /// Javob yuborilmagandagi xato (matni — `errorText`).
  final Object? error;

  /// To'lov sahifasi holati ([payFor] — qaysi so'rovga).
  final String payFor;
  final CallExtPay pay;

  /// To'lov sahifasi qayta ochilmoqda.
  final bool reopening;

  /// Mijoz "Rad etdi" dedi — tashkilotchiga "Davom ettirish" qaytadi.
  bool get peerSaidNo => peer == false;

  CallExtensionState copyWith({
    String? mineFor,
    bool? mine,
    String? peerFor,
    bool? peer,
    bool? sending,
    bool? sendFailed,
    Object? error,
    bool clearError = false,
    String? payFor,
    CallExtPay? pay,
    bool? reopening,
  }) => CallExtensionState(
    mineFor: mineFor ?? this.mineFor,
    mine: mine ?? this.mine,
    peerFor: peerFor ?? this.peerFor,
    peer: peer ?? this.peer,
    sending: sending ?? this.sending,
    sendFailed: sendFailed ?? this.sendFailed,
    error: clearError ? null : (error ?? this.error),
    payFor: payFor ?? this.payFor,
    pay: pay ?? this.pay,
    reopening: reopening ?? this.reopening,
  );

  @override
  bool operator ==(Object other) =>
      other is CallExtensionState &&
      other.mineFor == mineFor &&
      other.mine == mine &&
      other.peerFor == peerFor &&
      other.peer == peer &&
      other.sending == sending &&
      other.sendFailed == sendFailed &&
      other.error == error &&
      other.payFor == payFor &&
      other.pay == pay &&
      other.reopening == reopening;

  @override
  int get hashCode => Object.hash(mineFor, mine, peerFor, peer, sending, sendFailed, error, payFor, pay, reopening);
}

/// To'lov sahifasini ochuvchi (standart — [Links.openPayment]: ilova ichidagi
/// brauzer oynasi). Testlarda — soxtasi.
final callExtensionOpenerProvider = Provider<Future<bool> Function(String url)>((ref) => Links.openPayment);

/// Javoblar. Argument — faol qo'ng'iroqning [CallSession] obyekti.
final callExtensionProvider = NotifierProvider.autoDispose
    .family<CallExtensionController, CallExtensionState, CallSession>(CallExtensionController.new);

class CallExtensionController extends Notifier<CallExtensionState> {
  CallExtensionController(this.session);

  final CallSession session;

  /// Data kanalidagi turi.
  static const wireType = 'extans';

  StreamSubscription<CallDataMessage>? _sub;
  StreamSubscription<CallEvent>? _events;

  /// Oxirgi ochilgan to'lov ma'lumoti (havola — faqat xotirada): holatda
  /// havola bo'lmasa, "qayta ochish" shundan foydalanadi.
  CallExtensionRequest? _lastPay;

  @override
  CallExtensionState build() {
    // Kanal qo'ng'iroq davomida bitta (boshqaruvchi xonani shunga ulaydi).
    ref.listen(callDataProvider(session), (_, _) {});
    _sub = ref.read(callDataProvider(session)).messages.listen(_onData);
    // Qo'ng'iroq hodisalari faqat kutilayotgan so'rov paydo bo'lgach tinglanadi.
    ref.listen<String>(callMetaProvider(session).select((i) => i?.limits.pendingExtension?.id ?? ''), (_, id) {
      if (id.isNotEmpty) _watchEvents();
    }, fireImmediately: true);
    ref.onDispose(() {
      unawaited(_sub?.cancel());
      unawaited(_events?.cancel());
      _events = null;
    });
    return const CallExtensionState();
  }

  CallExtensionRequest? get _pending => ref.read(callMetaProvider(session))?.limits.pendingExtension;

  String get _pendingId => _pending?.id ?? '';

  CallMetaController get _meta => ref.read(callMetaProvider(session).notifier);

  void _watchEvents() {
    if (_events != null || !ref.mounted) return;
    ref.listen(callEventsProvider(session), (_, _) {});
    _events = ref.read(callEventsProvider(session)).events.listen(_onEvent);
  }

  void _onData(CallDataMessage m) {
    if (!ref.mounted || m.type != wireType || m.from.isEmpty) return;
    final me = ref.read(sessionProvider).user?.id ?? '';
    if (m.from == me) return;
    final ok = m.data['allowed'] == true;
    final id = _pendingId;
    state = state.copyWith(peerFor: id.isNotEmpty ? id : state.peerFor, peer: ok);
  }

  /// `call.payment_extension_*` va `call.extended` (signal socketi yoki
  /// `/ws/users/me`; takrorlar shinada tashlangan).
  void _onEvent(CallEvent e) {
    if (!ref.mounted) return;
    final id = _requestIdOf(e.payload);
    switch (e.name) {
      case 'call.payment_extension_rejected':
        state = state.copyWith(peerFor: id.isNotEmpty ? id : state.peerFor, peer: false);
      case 'call.payment_extension_client_answered':
        // `approved` / `allowed` — faqat hodisada bo'lsa (taxmin qilinmaydi).
        final said = _answerOf(e.payload);
        if (said != null) state = state.copyWith(peerFor: id.isNotEmpty ? id : state.peerFor, peer: said);
        unawaited(_meta.refresh());
      case 'call.payment_extension_approved':
        _markPaid(id);
      case 'call.extended':
        // Uzaytirildi — tasdiqlangan pullik so'rov bo'lsa, demak to'landi
        // (bepul uzaytirish bu yerga tegmaydi).
        final mineYes = state.mine == true && state.mineFor.isNotEmpty;
        final peerYes = state.peer == true && state.peerFor.isNotEmpty;
        if (mineYes || peerYes) _markPaid(id.isNotEmpty ? id : (mineYes ? state.mineFor : state.peerFor));
    }
  }

  void _markPaid(String id) {
    final target = id.isNotEmpty ? id : (state.mineFor.isNotEmpty ? state.mineFor : state.peerFor);
    if (target.isEmpty) return;
    state = state.copyWith(payFor: target, pay: CallExtPay.paid);
  }

  /// Hodisadagi so'rov ID: `call.pending_extension_request.id`, bo'lmasa — joriy so'rov.
  String _requestIdOf(Map<String, dynamic> payload) {
    final inCall = str(dict(dict(payload['call'])['pending_extension_request'])['id']).trim();
    final top = str(dict(payload['pending_extension_request'])['id']).trim();
    if (top.isNotEmpty) return top;
    if (inCall.isNotEmpty) return inCall;
    return _pendingId;
  }

  static bool? _answerOf(Map<String, dynamic> payload) {
    final v = payload['approved'] ?? payload['allowed'];
    return v is bool ? v : null;
  }

  /// HAQIQIY PUL: mijozning javobi (to'lovchi). Avval `PATCH
  /// .../extension-payment-request {approved}`; muvaffaqiyatda — data kanali
  /// xabari, tasdiqlansa — to'lov sahifasi. true — javob qabul qilindi.
  Future<bool> answer(bool ok) async {
    final req = _pending;
    final id = req?.id ?? '';
    final room = session.roomId ?? '';
    if (!ref.mounted || req == null || id.isEmpty || state.sending) return false;
    if (room.isEmpty || session.sessionId.isEmpty) return false;
    state = state.copyWith(sending: true, sendFailed: false, clearError: true);
    final CallExtensionAnswer res;
    try {
      res = await ref.read(callActionsRepositoryProvider).answerExtensionPayment(room, session.sessionId, approved: ok);
    } on ApiError catch (e) {
      if (!ref.mounted) return false;
      if (e.isAborted) {
        state = state.copyWith(sending: false);
        return false;
      }
      state = state.copyWith(sending: false, sendFailed: true, error: e);
      // So'rov yopilgan, bu hisobniki emas yoki holat boshqa — holat qayta o'qiladi.
      if (e.isForbidden || e.isNotFound || e.isConflict) unawaited(_meta.refresh());
      return false;
    }
    if (!ref.mounted) return true;
    state = state.copyWith(sending: false, mineFor: id, mine: ok);
    // Web va eski ilova uchun tezkor yo'l (eng yaxshi urinish).
    final at = ref.read(callRoomNowProvider)().millisecondsSinceEpoch;
    unawaited(
      ref
          .read(callDataProvider(session))
          .send({'t': wireType, 'allowed': ok, 'at': at})
          .then<void>((_) {}, onError: (Object _) {}),
    );
    final info = res.info;
    if (info != null) {
      _meta.apply(info);
    } else {
      unawaited(_meta.refresh());
    }
    if (ok) {
      final fromAnswer = res.request;
      final pay = fromAnswer != null && fromAnswer.hasPaymentLink
          ? fromAnswer
          : (req.hasPaymentLink ? req : fromAnswer);
      await _open(pay ?? req, id);
    }
    return true;
  }

  /// "To'lov sahifasini qayta ochish" (pauza turganda). Click havolasi bir
  /// martalik: `payment_id` bo'lsa — yangi havola olinadi
  /// (`POST /payments/{id}/{provider}/checkout`), bo'lmasa (backend savoli 6)
  /// — o'sha havola qayta ochiladi.
  Future<void> reopenPayment() async {
    final req = _pending;
    if (!ref.mounted || req == null || state.reopening || state.mine != true || state.mineFor != req.id) return;
    if (state.payFor == req.id && state.pay == CallExtPay.paid) return;
    state = state.copyWith(reopening: true);
    try {
      final last = _lastPay;
      var pay = req.hasPaymentLink || last == null || last.id != req.id ? req : last;
      final paymentId = req.paymentId.isNotEmpty ? req.paymentId : pay.paymentId;
      if (paymentId.isNotEmpty) {
        try {
          final via = pay.provider.isEmpty ? 'click' : pay.provider;
          final renewed = await renewCheckout(ref.read(apiClientProvider), paymentId, provider: via);
          if (!ref.mounted) return;
          if (renewed.status == PayStatus.paid) {
            _markPaid(req.id);
            return;
          }
          final url = renewed.url;
          if (url != null) {
            pay = CallExtensionRequest(
              id: req.id,
              minutes: req.minutes,
              amount: req.amount,
              status: req.status,
              expiresAt: req.expiresAt,
              provider: via,
              paymentUrl: url,
              paymentId: paymentId,
            );
          }
        } on ApiError {
          // Eski havola bilan urinib ko'riladi.
        }
      }
      await _open(pay, req.id);
    } finally {
      if (ref.mounted) state = state.copyWith(reopening: false);
    }
  }

  /// To'lov sahifasini ochadi; havola yo'q yoki ruxsat etilmagan — "Yordam" holati.
  Future<void> _open(CallExtensionRequest pay, String id) async {
    final url = pay.paymentUrl;
    if (url == null) {
      state = state.copyWith(payFor: id, pay: CallExtPay.linkMissing);
      return;
    }
    _lastPay = pay;
    final opened = await ref.read(callExtensionOpenerProvider)(url);
    if (!ref.mounted) return;
    // Ochilayotganda to'lov tasdiqlangan bo'lsa — "to'landi" ustidan yozilmaydi.
    if (state.payFor == id && state.pay == CallExtPay.paid) return;
    state = state.copyWith(payFor: id, pay: opened ? CallExtPay.opened : CallExtPay.notOpened);
  }
}

/// Ekrandagi uzaytirish kartasi ma'lumoti (null — kutilayotgan so'rov yo'q).
@immutable
class CallExtensionView {
  const CallExtensionView({
    required this.request,
    required this.payer,
    this.amount = 0,
    this.deadline,
    this.mine,
    this.peer,
    this.sending = false,
    this.sendFailed = false,
    this.error,
    this.pay = CallExtPay.none,
    this.reopening = false,
    this.session,
  });

  final CallExtensionRequest request;

  /// Men to'lovchiman (mijoz, tashkilotchi emas) — "Tasdiqlash / Rad etish".
  final bool payer;

  /// Summa, so'm: backendniki; kelmasa — daqiqalar × daqiqa narxi (faqat
  /// ko'rsatish uchun).
  final int amount;

  /// Javob muddati: so'rovning `expires_at`, bo'lmasa `pause_expires_at`.
  final DateTime? deadline;

  /// Mening javobim (shu so'rovga; null — hali javob bermadim).
  final bool? mine;

  /// Mijozning javobi (shu so'rovga; advokat tomoni).
  final bool? peer;
  final bool sending;
  final bool sendFailed;

  /// Javob yuborilmagandagi xato.
  final Object? error;

  /// To'lov sahifasi holati (shu so'rovga).
  final CallExtPay pay;
  final bool reopening;

  /// Amallar uchun (to'lov sahifasini qayta ochish); null — faqat ko'rinish.
  final CallSession? session;

  /// To'lovchi hali javob bermagan — pastda javob kartasi.
  bool get asking => payer && mine == null;

  /// To'lov qabul qilindi (hodisadan).
  bool get paid => pay == CallExtPay.paid;

  @override
  bool operator ==(Object other) =>
      other is CallExtensionView &&
      other.request == request &&
      other.payer == payer &&
      other.amount == amount &&
      other.deadline == deadline &&
      other.mine == mine &&
      other.peer == peer &&
      other.sending == sending &&
      other.sendFailed == sendFailed &&
      other.error == error &&
      other.pay == pay &&
      other.reopening == reopening &&
      other.session == session;

  @override
  int get hashCode =>
      Object.hash(request, payer, amount, deadline, mine, peer, sending, sendFailed, error, pay, reopening, session);
}

/// Kutilayotgan pullik uzaytirish (faqat pauzada). To'lovchi — tashkilotchi
/// emas va advokat/yurist/xodim emas (web `isPayer`): taklif qilingan ikkinchi
/// advokatga hisob ko'rsatilmaydi.
final callExtensionViewProvider = Provider.autoDispose.family<CallExtensionView?, CallSession>((ref, session) {
  final info = ref.watch(callMetaProvider(session));
  final lim = info?.limits;
  final req = lim?.pendingExtension;
  if (info == null || lim == null || req == null || !lim.paused) return null;
  final client = ref.watch(sessionProvider.select((s) => s.user?.isClient ?? false));
  final ans = ref.watch(callExtensionProvider(session));
  return CallExtensionView(
    request: req,
    payer: !info.permissions.canEnd && client,
    amount: req.amount > 0 ? req.amount : req.minutes * lim.pricePerMinute,
    deadline: lim.extensionDeadline,
    mine: ans.mineFor == req.id ? ans.mine : null,
    peer: ans.peerFor == req.id ? ans.peer : null,
    sending: ans.sending,
    sendFailed: ans.sendFailed,
    error: ans.sendFailed ? ans.error : null,
    pay: ans.payFor == req.id ? ans.pay : CallExtPay.none,
    reopening: ans.reopening,
    session: session,
  );
});

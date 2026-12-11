import 'dart:async';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/calls/ringing_call.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import 'package:tezkor_himoya_app/features/seller/logic/work/answer_queue.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/new_order_alert_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/work_sections.dart';

// Advokat/yurist uchun jonli qisqa xabarlar (web `MarketWatcher`, sotuvchi
// tomoni): buyurtmaga oid pul va qaror hodisalari — tepada kichik karta,
// bosilsa buyurtma ochiladi. Yangi buyurtma, javob eslatmasi, Tezkor va
// hujjat so'rovlari bu yerda emas — ularni `newOrderAlertProvider` (oyna,
// banner) ko'rsatadi; bu xabarlar u bilan takrorlanmaydi.

/// Xabar turi (matn, belgi va muddat shundan).
enum SellerToastKind {
  /// `payout_paid` — bajarilgan ish uchun to'lov advokat hisobiga o'tkazildi.
  payoutPaid,

  /// To'lovi tasdiqlangan buyurtma (`order_paid`, `purchase_approved` —
  /// web `paid`, `sub`siz).
  orderPaid,

  /// `negotiation_created` — mijoz boshqa narx taklif qildi.
  priceOffer,

  /// `complaint_resolved` — `valid_rework`: ish qayta ochildi, qayta bajarish kerak.
  complaintRework,

  /// `complaint_resolved` — mijozga pul qaytarish hal qilindi.
  complaintRefund,

  /// `complaint_resolved` — `invalid` / `resolved`: shikoyat asossiz, to'lov
  /// chiqarishga tayyor.
  complaintClosed,

  /// `complaint_resolved` — boshqa qaror.
  complaintOther,

  /// `cancellation_review_created` — bekor qilish so'rovi operatorda.
  reviewCreated,

  /// `cancellation_review_resolved` — qaror: ish davom etadi.
  reviewContinue,

  /// … yangi narx belgilandi.
  reviewNewPrice,

  /// … buyurtma bekor qilindi.
  reviewCancel,

  /// … boshqa ijrochiga o'tkazildi.
  reviewReassign,

  /// … pul qaytarish boshlandi.
  reviewRefund,

  /// … boshqa qaror.
  reviewOther,

  /// `cancellation_chat_created` — operator alohida muhokama ochdi.
  reviewChatOpened,

  /// `cancellation_chat_closed` — muhokama yopildi (tarixi qoladi).
  reviewChatClosed,

  /// `reassignment_started` — buyurtma qayta biriktirildi (yangi buyurtma
  /// oynasi buni ko'rsatmagan bo'lsagina).
  reassigned,

  /// `additional_payment_approved` — qo'shimcha to'lov tasdiqlandi.
  extraApproved,

  /// `additional_payment_rejected`.
  extraRejected,

  /// `additional_payment_escalated` — operatorga o'tdi.
  extraEscalated,

  /// `additional_payment_expired`.
  extraExpired,

  /// `additional_payment_warning` — muddati tugayapti.
  extraWarning,

  /// `refund_approved` — mijozga pul qaytarish tasdiqlandi.
  refundApproved,

  /// `refund_rejected`.
  refundRejected,

  /// `refund_processing` — qaytarish jarayonda.
  refundProcessing,

  /// `assignment_revoked` (2026-11-21) — call-markaz javob kutayotgan
  /// buyurtmani boshqa advokatga o'tkazdi (yangi buyurtma oynasi uni
  /// ko'rsatayotgan bo'lsa — xabar yo'q, oyna o'zi aytadi).
  revoked;

  /// Shikoyat qarori — uzoqroq turadi (web 30 s).
  bool get long => switch (this) {
    complaintRework || complaintRefund || complaintClosed || complaintOther => true,
    _ => false,
  };

  /// Yangi buyurtma oynasi ham shu buyurtmani ko'rsatishi mumkin — avval
  /// navbat yangilanishi kutiladi ([SellerEventToastsController.settleFor]).
  bool get mayDuplicateAlert => this == reassigned || this == orderPaid;

  /// Bekor qilish so'rovi bo'yicha qaror (natijasi bilan).
  bool get reviewDecision => switch (this) {
    reviewContinue || reviewNewPrice || reviewCancel || reviewReassign || reviewRefund || reviewOther => true,
    _ => false,
  };
}

/// `/ws/users/me` hodisasidan sotuvchi xabari (sof funksiya, kontekstsiz).
/// Hodisa to'g'ridan-to'g'ri (`marketplace.*`) yoki bildirishnoma ichida
/// (`notification.created` → `data.event`, `marketplace_*`) keladi.
/// Web: `marketSignalOf`, `specialKind`, `runtimeKind`, `MarketWatcher`
/// (`role !== client` tarmoqlari). Sotuvchiga tegishli bo'lmasa — null.
@immutable
class SellerEventSignal {
  const SellerEventSignal({
    required this.kind,
    this.orderId = '',
    this.workId = '',
    this.serviceTitle = '',
    this.roomId = '',
    this.groupChat = false,
    this.tag = '',
  });

  final SellerToastKind kind;
  final String orderId;

  /// `MP-…` ish raqami ('' — yo'q).
  final String workId;

  /// Xizmat nomi — katalog matni (ekranda `serverText` bilan).
  final String serviceTitle;

  /// Buyurtma (yoki muhokama) xonasi ('' — yo'q).
  final String roomId;

  /// Bekor qilish qarori bilan operator alohida muhokama chati ochgan.
  final bool groupChat;

  /// Bir buyurtmadagi alohida hodisalarni ajratadi (masalan, to'lov
  /// bosqichi id si) — takrorlarni tashlash kaliti uchun.
  final String tag;

  /// Takrorni tanish kaliti (web: `kind.sub:orderId`).
  String get key => '${kind.name}:${orderId.isNotEmpty ? orderId : (workId.isNotEmpty ? workId : serviceTitle)}:$tag';

  static final _supplementalSub = RegExp(r'(requested|approved|rejected|escalated|expired|warning)$');
  static final _refundSub = RegExp(r'(approved|rejected)$');
  static final _reviewOutcomes = {
    'continue': SellerToastKind.reviewContinue,
    'new_price': SellerToastKind.reviewNewPrice,
    'cancel': SellerToastKind.reviewCancel,
    'reassign': SellerToastKind.reviewReassign,
    'refund': SellerToastKind.reviewRefund,
  };

  static SellerEventSignal? of(Map<String, dynamic> ev) {
    final raw = str(ev['event']).trim();
    if (raw.isEmpty) return null;
    final wrapped = raw == 'notification.created';
    final note = wrapped ? dict(dict(ev['notification'])['data']) : const <String, dynamic>{};
    final inner = wrapped ? str(note['event']).trim() : raw;
    final String tail;
    if (wrapped) {
      if (!inner.startsWith('marketplace_')) return null;
      tail = inner.substring('marketplace_'.length);
    } else {
      if (!raw.startsWith('marketplace.')) return null;
      tail = raw.substring('marketplace.'.length);
    }
    final srcs = _sources(ev, note);
    final kind = _kindOf(tail, srcs, wrapped: wrapped);
    if (kind == null) return null;
    final orderId = _pick(srcs, const ['order_id', 'marketplace_order_id']);
    final group = _pick(srcs, const ['group_chat_room_id', 'group_room_id'], objects: const ['group_chat']);
    return SellerEventSignal(
      kind: kind,
      orderId: orderId.isNotEmpty ? orderId : _pick(srcs, const ['id'], objects: const ['order'], ownKeys: false),
      workId: _pick(srcs, const ['work_id'], objects: const ['purchase_request', 'order']),
      serviceTitle: _pick(srcs, const ['service_title'], objects: const ['order']),
      roomId: _pick(srcs, const ['room_id', 'secure_chat_room_id', 'chat_room_id'], objects: const ['chat', 'order']),
      groupChat: kind.reviewDecision && group.isNotEmpty,
      tag: kind == SellerToastKind.payoutPaid ? _pick(srcs, const ['payout_id', 'stage', 'payout_stage']) : '',
    );
  }

  static SellerToastKind? _kindOf(String tail, List<Map<String, dynamic>> srcs, {required bool wrapped}) {
    // Web `runtimeKind` — avval.
    switch (tail) {
      case 'negotiation_created':
        return SellerToastKind.priceOffer;
      case 'cancellation_review_created':
        return SellerToastKind.reviewCreated;
      case 'cancellation_review_resolved':
        final out = _outcome(srcs);
        return _reviewOutcomes[out] ?? SellerToastKind.reviewOther;
      case 'cancellation_chat_created':
        return SellerToastKind.reviewChatOpened;
      case 'cancellation_chat_closed':
        return SellerToastKind.reviewChatClosed;
    }
    // Boshqa runtime hodisalari (qoida, nazorat ro'yxati, ish boshlandi,
    // yakunlandi, narx javobi) sotuvchiga xabar emas.
    if (tail.contains('cancellation_review') ||
        tail.contains('cancellation_chat') ||
        tail.contains('negotiation') ||
        const {'rule_accepted', 'order_started', 'checklist_updated', 'order_completed'}.contains(tail)) {
      return null;
    }
    // Web `specialKind`.
    if (tail.endsWith('full_payment_paid') || tail.endsWith('order_accepted')) return null;
    if (tail.endsWith('payout_paid')) return SellerToastKind.payoutPaid;
    if (tail.endsWith('payout_created')) return null;
    if (tail.endsWith('assignment_received') || tail.endsWith('assignment_deadline_soon')) return null;
    if (tail == 'assignment_revoked') return SellerToastKind.revoked;
    if (tail == 'service_chat_opened') return null;
    if (tail.endsWith('complaint_resolved')) {
      final out = _outcome(srcs, complaint: true);
      if (out == 'valid_rework') return SellerToastKind.complaintRework;
      if (out.contains('refund')) return SellerToastKind.complaintRefund;
      if (out == 'invalid' || out == 'resolved') return SellerToastKind.complaintClosed;
      return SellerToastKind.complaintOther;
    }
    if (tail.endsWith('complaint_created')) return null;
    if (RegExp(r'contact_(started|sla_breached)$').hasMatch(tail)) return null;
    if (tail.endsWith('reassignment_started')) return SellerToastKind.reassigned;
    if (RegExp(r'reassignment_(accepted|declined|expired)$').hasMatch(tail)) return null;
    if (tail.contains('additional_payment')) {
      return switch (_supplementalSub.firstMatch(tail)?.group(1)) {
        'approved' => SellerToastKind.extraApproved,
        'rejected' => SellerToastKind.extraRejected,
        'escalated' => SellerToastKind.extraEscalated,
        'expired' => SellerToastKind.extraExpired,
        'warning' => SellerToastKind.extraWarning,
        // `requested` — advokatning o'z so'rovi; noma'lum — xabar emas.
        _ => null,
      };
    }
    if (tail.contains('refund')) {
      if (tail.endsWith('refund_processing')) return SellerToastKind.refundProcessing;
      return switch (_refundSub.firstMatch(tail)?.group(1)) {
        'approved' => SellerToastKind.refundApproved,
        'rejected' => SellerToastKind.refundRejected,
        _ => null,
      };
    }
    if (RegExp(r'order_completed|order_complete$|_completed$').hasMatch(tail)) return null;
    // Web: to'g'ridan-to'g'ri hodisada `/paid|approved/`, bildirishnomada —
    // faqat `purchase_approved` va `order_paid`.
    if (wrapped) {
      return tail == 'purchase_approved' || tail == 'order_paid' ? SellerToastKind.orderPaid : null;
    }
    return RegExp('paid|approved').hasMatch(tail) ? SellerToastKind.orderPaid : null;
  }

  /// Qaror (web `runtimeSignal.outcome`, shikoyatda — `resolution`/`action`).
  static String _outcome(List<Map<String, dynamic>> srcs, {bool complaint = false}) {
    final keys = complaint
        ? const ['resolution', 'action', 'decision']
        : const ['action', 'resolution', 'outcome', 'decision'];
    final own = _pick(srcs, keys, objects: complaint ? const ['complaint'] : const ['resolution', 'review']);
    if (own.isNotEmpty) return own.toLowerCase();
    if (complaint) return '';
    return _pick(srcs, const ['status'], objects: const ['resolution', 'review'], ownKeys: false).toLowerCase();
  }

  /// Qiymat qidiriladigan joylar (web `signalSources`): hodisaning o'zi,
  /// `data`, `payload`, `data.payload`, `data.data`, bildirishnoma `data` si,
  /// ularning `review`, `cancellation_review`, `negotiation` va `resolution`
  /// obyektlari.
  static List<Map<String, dynamic>> _sources(Map<String, dynamic> ev, Map<String, dynamic> note) {
    final data = dict(ev['data']);
    final out = <Map<String, dynamic>>[ev];
    void add(Map<String, dynamic> s) {
      if (s.isNotEmpty && !out.any((x) => identical(x, s))) out.add(s);
    }

    for (final s in [data, dict(ev['payload']), dict(data['payload']), dict(data['data']), note]) {
      add(s);
    }
    for (final s in [...out]) {
      for (final k in const ['review', 'cancellation_review', 'negotiation']) {
        add(dict(s[k]));
      }
    }
    for (final s in [...out]) {
      add(dict(s['resolution']));
    }
    return out;
  }

  /// [keys] dan birinchi bo'sh bo'lmagan qiymat: avval manbalarning o'zida
  /// ([ownKeys] = false bo'lsa — o'tkazib yuboriladi), keyin ichki [objects] da.
  static String _pick(
    List<Map<String, dynamic>> srcs,
    List<String> keys, {
    List<String> objects = const [],
    bool ownKeys = true,
  }) {
    String? read(Map<String, dynamic> s) {
      for (final k in keys) {
        final v = s[k];
        if ((v is String && v.trim().isNotEmpty) || (v is num && v.isFinite)) return '$v'.trim();
      }
      return null;
    }

    if (ownKeys) {
      for (final s in srcs) {
        final v = read(s);
        if (v != null) return v;
      }
    }
    for (final s in srcs) {
      for (final o in objects) {
        final v = read(dict(s[o]));
        if (v != null) return v;
      }
    }
    return '';
  }
}

/// Ko'rsatiladigan bitta xabar.
@immutable
class SellerToast {
  const SellerToast({required this.signal, required this.at, required this.serial});

  final SellerEventSignal signal;

  /// Kelgan vaqti (UTC).
  final DateTime at;

  /// Shu ilova ochilgandan beri tartib raqami (bir xil kalitli xabarlar ajralsin).
  final int serial;

  SellerToastKind get kind => signal.kind;
  String get key => '${signal.key}#$serial';

  @override
  bool operator ==(Object other) => other is SellerToast && other.serial == serial && other.at == at;

  @override
  int get hashCode => Object.hash(serial, at);
}

/// Ekranga nima chiqishi kerak (`NewOrderAlertHost` chizadi).
@immutable
class SellerToastState {
  const SellerToastState({this.current, this.queued = 0});

  static const idle = SellerToastState();

  /// Hozir ko'rsatiladigan xabar; null — yo'q (yoki ilova qulfi, kirish
  /// animatsiyasi, kiruvchi qo'ng'iroq kutilmoqda).
  final SellerToast? current;

  /// Navbatda yana nechta xabar bor.
  final int queued;

  @override
  bool operator ==(Object other) => other is SellerToastState && other.current == current && other.queued == queued;

  @override
  int get hashCode => Object.hash(current, queued);
}

/// Sotuvchining jonli qisqa xabarlari: to'lov o'tkazildi, mijoz to'ladi, narx
/// taklifi, shikoyat va bekor qilish qarorlari, muhokama, qayta biriktirish,
/// qo'shimcha to'lov va pul qaytarish holati. Chizadi — `NewOrderAlertHost`
/// ([SellerEventToast]); bosilsa — buyurtma sahifasi.
///
/// - Faqat kirgan, kabineti yuklangan, tasdiqlangan advokat/yurist uchun.
/// - Takrorsiz (web `MarketWatcher`): bir xil hodisa (socket va
///   bildirishnoma birga keladi) [repeatWindow] ichida — yangi xabar emas.
/// - Kutadi: ilova qulfi, tashqi ochishni ushlab turuvchilar va kirish
///   animatsiyasi ([newOrderHeldProvider]) — ochilgach chiqadi; kiruvchi
///   qo'ng'iroq jiringlayotganda ([ringingCallIdProvider]) — tugagach. Bu
///   paytda ko'rsatilayotgan xabar yashiriladi va keyin to'liq muddat bilan
///   qaytadi.
/// - Bittadan: navbat [maxQueue] tagacha (eskisi tushib qoladi); har biri
///   host ko'rsatgandan ([shown]) keyin [shortFor] (shikoyat qarori —
///   [longFor]) turadi.
/// - Qayta biriktirish va to'lov xabari yangi buyurtma oynasi bilan
///   takrorlanmaydi: [settleFor] kutiladi, buyurtma javob kutayotgan bo'lsa
///   (oyna uni ko'rsatadi) — xabar yo'q.
/// - O'sha buyurtma sahifasi ochiq bo'lsa — host [skip] qiladi (sahifaning
///   o'zi yangilanadi; web `isMarketOrderHeld`).
final sellerEventToastsProvider = NotifierProvider<SellerEventToastsController, SellerToastState>(
  SellerEventToastsController.new,
);

typedef _Gate = ({bool active, String uid, bool alerts});

_Gate _gateOf(SessionState s) {
  final active = s.isSignedIn && s.isSeller && s.seller != null && !s.sellerLimited;
  return (active: active, uid: s.user?.id ?? '', alerts: active && canAnswerAssignments(s));
}

class SellerEventToastsController extends Notifier<SellerToastState> {
  SellerEventToastsController({DateTime Function()? now}) : _now = now ?? _utcNow;

  static DateTime _utcNow() => DateTime.now().toUtc();

  final DateTime Function() _now;

  /// Shu kalit bilan shuncha vaqt ichida yangi xabar yo'q (web `DEDUPE_MS`):
  /// socket va bildirishnoma nusxasi ham, qisqa takror ham tashlanadi.
  static const repeatWindow = Duration(seconds: 20);

  /// Oddiy xabar turadi (web 9 s).
  static const shortFor = Duration(seconds: 9);

  /// Shikoyat qarori turadi (web 30 s).
  static const longFor = Duration(seconds: 30);

  /// Yangi buyurtma navbati yangilanishi kutiladi (qayta biriktirish, to'lov).
  static const settleFor = Duration(seconds: 3);

  /// Navbatdagi xabarlar soni chegarasi.
  static const maxQueue = 4;

  _Gate? _gate;
  final _queue = <SellerToast>[];
  final _last = <String, DateTime>{};
  final _settling = <Timer>{};
  Timer? _timer;
  String? _shownKey;
  int _serial = 0;
  bool _held = false;
  bool _ringing = false;
  bool _building = false;

  bool get _waiting => _held || _ringing;

  @override
  SellerToastState build() {
    _building = true;
    try {
      final gate = ref.watch(sessionProvider.select(_gateOf));
      if (_gate?.uid != gate.uid || !gate.active) _reset();
      _gate = gate;
      if (!gate.active) return SellerToastState.idle;
      ref.onDispose(_stopTimers);
      ref.listen(newOrderHeldProvider, (_, held) => _setWaiting(held: held), fireImmediately: true);
      ref.listen(
        ringingCallIdProvider.select((id) => id != null),
        (_, ringing) => _setWaiting(ringing: ringing),
        fireImmediately: true,
      );
      final events = ref.read(userSocketProvider).events.listen(_onEvent);
      ref.onDispose(events.cancel);
      return _compose();
    } finally {
      _building = false;
    }
  }

  // ── Host uchun ─────────────────────────────────────────────────────────

  /// Host xabarni ko'rsatdi — shu paytdan muddat sanaladi (bir marta).
  void shown(String key) {
    final c = _queue.isEmpty ? null : _queue.first;
    if (c == null || c.key != key || _shownKey == key || _waiting) return;
    _shownKey = key;
    _timer?.cancel();
    _timer = Timer(c.kind.long ? longFor : shortFor, () => dismiss(key));
  }

  /// Yopildi ("×", bosildi yoki muddati tugadi) — navbatdagisi chiqadi.
  void dismiss(String key) {
    final i = _queue.indexWhere((t) => t.key == key);
    if (i < 0) return;
    _queue.removeAt(i);
    if (_shownKey == key) {
      _shownKey = null;
      _timer?.cancel();
      _timer = null;
    }
    _emit();
  }

  /// Ko'rsatib bo'lmaydi — o'sha buyurtma sahifasi ochiq (sahifaning o'zi
  /// yangilanadi). Ovozsiz tashlanadi.
  void skip(String key) => dismiss(key);

  // ── Manba ──────────────────────────────────────────────────────────────

  void _onEvent(Map<String, dynamic> ev) {
    if (!ref.mounted) return;
    final sig = SellerEventSignal.of(ev);
    if (sig == null) return;
    final now = _now();
    final key = sig.key;
    final last = _last[key];
    _last[key] = now;
    if (last != null && now.difference(last) < repeatWindow) return;
    // Qaytarib olingan buyurtmani yangi buyurtma oynasi ko'rsatayotgan bo'lsa —
    // oyna sababni o'zi aytadi (xabar takrorlanmaydi).
    if (sig.kind == SellerToastKind.revoked &&
        sig.orderId.isNotEmpty &&
        ref.read(newOrderAlertProvider).current?.id == sig.orderId) {
      return;
    }
    if (sig.kind.mayDuplicateAlert && (_gate?.alerts ?? false) && sig.orderId.isNotEmpty) {
      // Yangi buyurtma oynasi ko'rsatadimi — navbat yangilangach ma'lum bo'ladi.
      late final Timer t;
      t = Timer(settleFor, () {
        _settling.remove(t);
        if (!ref.mounted || _coveredByAlert(sig.orderId)) return;
        _enqueue(sig, now);
      });
      _settling.add(t);
      return;
    }
    _enqueue(sig, now);
  }

  /// Buyurtma yangi buyurtma oynasida (yoki javob kutayotganlar navbatida —
  /// oyna uni o'zi ko'rsatadi).
  bool _coveredByAlert(String orderId) {
    if (ref.read(newOrderAlertProvider).current?.id == orderId) return true;
    final queue = ref.read(answerQueueProvider(AnswerQueueScope.home));
    return queue.pending.any((i) => i.id == orderId);
  }

  void _enqueue(SellerEventSignal sig, DateTime now) {
    _queue.add(SellerToast(signal: sig, at: now, serial: ++_serial));
    // Navbat cho'zilmaydi: eng eskisi (ko'rsatilayotgani emas) tushadi.
    while (_queue.length > maxQueue) {
      _queue.removeAt(_shownKey != null && _queue.length > 1 ? 1 : 0);
    }
    _emit();
  }

  void _setWaiting({bool? held, bool? ringing}) {
    _held = held ?? _held;
    _ringing = ringing ?? _ringing;
    if (_waiting && _shownKey != null) {
      // Ko'rsatilayotgan xabar yashiriladi; keyin to'liq muddat bilan qaytadi.
      _shownKey = null;
      _timer?.cancel();
      _timer = null;
    }
    _emit();
  }

  // ── Holat ──────────────────────────────────────────────────────────────

  void _emit() {
    if (_building || !ref.mounted) return;
    final next = _compose();
    if (next != state) state = next;
  }

  SellerToastState _compose() {
    if (!(_gate?.active ?? false) || _queue.isEmpty) return SellerToastState.idle;
    return SellerToastState(current: _waiting ? null : _queue.first, queued: _queue.length - 1);
  }

  void _stopTimers() {
    _timer?.cancel();
    _timer = null;
    _shownKey = null;
    for (final t in _settling) {
      t.cancel();
    }
    _settling.clear();
  }

  void _reset() {
    _stopTimers();
    _queue.clear();
    _last.clear();
    _serial = 0;
  }
}

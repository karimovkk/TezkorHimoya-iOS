import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/payments/payment_info.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_json.dart';

/// Xarid holati (ekranda qaysi sarlavha va matn ko'rsatilishi).
enum PurchasePhase { accepting, pending, paid, resolution, completed, cancelled }

/// `POST /marketplace/lawyers/{id}/services/{sid}/purchase-request` javobi.
///
/// Javob `{order, payment, purchase_request, work_id, order_id, status,
/// provider, payment_url, acceptance_deadline_at,
/// client_status_message|message}`. Buyurtma avval 100% to'lanadi (Click
/// yoki ATMOS sahifasida — `payment.payment_url`), keyin mutaxassis
/// `acceptance_deadline_at` gacha qabul qiladi. 2026-11-21 dan Telegram
/// orqali tasdiqlash yo'q: `telegram_sent` kelmaydi va o'qilmaydi.
///
/// To'lov FAQAT `payment.id` bo'lsa olinadi; `paid` faqat to'lovning o'z
/// holati shunday bo'lsa. Provayder `payment` ichida bo'lmasa — javob
/// tepasidagi `provider` ([PaymentInfo.fromJson]).
///
/// Javobdagi holat taxmin: "Hozir tekshirish" buyurtmani ro'yxatdan qayta
/// o'qiydi ([withTrack]) va holat faqat oldinga siljiydi.
///
/// Web: `marketplace.ts` → `purchaseOf`, `awaitingSeller`, `phaseOfStatus`;
/// `useMarketOrderTracker.ts` → `mergeSnap`.
class MarketPurchase {
  const MarketPurchase({
    required this.workId,
    required this.orderId,
    required this.status,
    required this.amount,
    required this.currency,
    required this.accepting,
    required this.deadlineAt,
    required this.message,
    required this.payment,
    this.trackedPhase,
    this.orderPaid = false,
  });

  final String workId;
  final String orderId;
  final String status;

  /// Buyurtma narxi (to'liq to'lov ham shu summa).
  final num amount;
  final String currency;

  /// To'langan, mutaxassis qabulini kutmoqda.
  final bool accepting;
  final DateTime? deadlineAt;

  /// Backendning mijozga o'z so'zlari ('' — yo'q).
  final String message;
  final PaymentInfo? payment;

  /// Buyurtma ro'yxatdan qayta o'qilgandagi holat (null — hali o'qilmagan).
  final PurchasePhase? trackedPhase;

  /// Qayta o'qilgan buyurtmada `payment_status == paid` bo'lgan.
  final bool orderPaid;

  static const awaitingStatuses = {'sent_to_seller', 'awaiting_seller', 'assigned', 'seller_assigned'};
  static const doneStatuses = {'completed', 'rated', 'done', 'closed'};
  static const stoppedStatuses = {
    'cancelled',
    'canceled',
    'declined',
    'rejected',
    'lost',
    'refunded',
    'refund_pending',
  };

  /// Holatlar tartibi: avval to'lov, keyin mutaxassis qabuli, keyin ish.
  static const _rank = {
    PurchasePhase.pending: 0,
    PurchasePhase.accepting: 1,
    PurchasePhase.paid: 2,
    PurchasePhase.resolution: 3,
    PurchasePhase.completed: 5,
    PurchasePhase.cancelled: 5,
  };

  /// Ekrandagi holat: qayta o'qilgan buyurtmaniki, bo'lmasa javobdagi taxmin.
  /// To'lov tasdiqlangan-u buyurtma hali yangilanmagan bo'lsa — navbatdagi
  /// qadam, mutaxassis qabuli (avval 100% to'lov, keyin qabul).
  PurchasePhase get phase {
    final p = trackedPhase ?? _responsePhase;
    return p == PurchasePhase.pending && paidSure ? PurchasePhase.accepting : p;
  }

  /// To'lov tasdiqlangan (to'lovning o'zi yoki buyurtma bo'yicha).
  bool get paidSure => orderPaid || (payment?.isPaid ?? false);

  /// Backend matni, agar u hali joriy holat haqida bo'lsa (xarid javobidagi
  /// holat o'zgarmagan); aks holda ''.
  String get currentMessage => phase == _responsePhase ? message : '';

  PurchasePhase get _responsePhase {
    if (accepting) return PurchasePhase.accepting;
    final s = status.trim().toLowerCase();
    if (stoppedStatuses.contains(s)) return PurchasePhase.cancelled;
    if (doneStatuses.contains(s)) return PurchasePhase.completed;
    if (s == 'resolution_required') return PurchasePhase.resolution;
    if (awaitingStatuses.contains(s)) return PurchasePhase.accepting;
    if (s.isEmpty ||
        s == 'pending' ||
        s == 'accepted' ||
        s == 'pending_payment' ||
        s == 'payment_pending' ||
        s == 'waiting_payment' ||
        s == 'full_payment_required') {
      return PurchasePhase.pending;
    }
    return PurchasePhase.paid;
  }

  MarketPurchase _copy({PaymentInfo? payment, PurchasePhase? trackedPhase, bool? orderPaid, DateTime? deadlineAt}) =>
      MarketPurchase(
        workId: workId,
        orderId: orderId,
        status: status,
        amount: amount,
        currency: currency,
        accepting: accepting,
        deadlineAt: deadlineAt ?? this.deadlineAt,
        message: message,
        payment: payment ?? this.payment,
        trackedPhase: trackedPhase ?? this.trackedPhase,
        orderPaid: orderPaid ?? this.orderPaid,
      );

  /// Faqat to'lov holati yangilangan nusxa (`GET /payments/{id}` dan keyin).
  MarketPurchase withPayment(PaymentInfo p) => _copy(payment: p);

  /// Qayta o'qilgan buyurtma (`ClientOrderTrack`) bilan yangilangan nusxa.
  /// Birinchi javob taxminni to'liq almashtiradi; keyingilari holatni faqat
  /// oldinga siljitadi (bekor qilinish har doim qabul qilinadi). Yakuniy holat
  /// o'zgarmaydi.
  MarketPurchase withTrack({required PurchasePhase phase, required bool paid, DateTime? deadlineAt}) {
    final cur = this.phase;
    if (cur == PurchasePhase.completed || cur == PurchasePhase.cancelled) return this;
    final take = trackedPhase == null || phase == PurchasePhase.cancelled || _rank[phase]! > _rank[cur]!;
    return _copy(trackedPhase: take ? phase : cur, orderPaid: orderPaid || paid, deadlineAt: deadlineAt);
  }

  factory MarketPurchase.fromJson(Map<String, dynamic> d) {
    final order = dict(d['order']);
    final payment = dict(d['payment']);
    final req = dict(d['purchase_request']);
    final od = dict(order['details']);
    final orderPayment = payment.isNotEmpty ? payment : dict(order['payment']);

    // assignmentOf: avval details, keyin buyurtmaning o'zi.
    final assignmentStatus = str(od['assignment_status'] ?? order['assignment_status']);
    final assignmentDeadline = str(od['acceptance_deadline_at'] ?? order['acceptance_deadline_at']);
    final hasAssignment = assignmentStatus.isNotEmpty || assignmentDeadline.isNotEmpty;
    final payStage = str(dict(orderPayment['provider_payload'])['stage'] ?? orderPayment['stage']);
    final isAdvance = str(orderPayment['target_type']) == 'marketplace_advance' || payStage == 'advance';
    final advanceStatus = isAdvance ? str(orderPayment['status']) : '';
    final clientMessage = str(od['client_status_message'] ?? order['client_status_message']);

    final status = str(order['status'] ?? d['status']);
    final paymentStatus = str(order['payment_status'] ?? payment['status']);

    bool awaitingSeller() {
      if (hasAssignment &&
          (assignmentStatus == 'waiting_seller_response' || assignmentStatus == 'waiting_seller_acceptance')) {
        return true;
      }
      if (paymentStatus == 'paid') return false;
      return advanceStatus == 'awaiting_seller_acceptance' || awaitingStatuses.contains(status);
    }

    final workId = [
      str(d['work_id']),
      str(req['work_id']),
      str(od['work_id']),
      str(order['work_id']),
    ].firstWhere((s) => s.isNotEmpty, orElse: () => '');
    final deadline = hasAssignment && assignmentDeadline.isNotEmpty
        ? assignmentDeadline
        : str(d['acceptance_deadline_at']);
    final message = clientMessage.isNotEmpty ? clientMessage : str(d['client_status_message'] ?? d['message']);

    return MarketPurchase(
      workId: workId,
      orderId: str(order['id'] ?? d['order_id']),
      status: status,
      accepting: awaitingSeller() || str(payment['status']) == 'awaiting_seller_acceptance',
      deadlineAt: dateOf(deadline),
      message: message,
      amount: orNum(uzs(order, const ['price']), uzs(payment, const ['amount'])),
      currency: strOrNull(payment['currency'] ?? order['currency']) ?? 'UZS',
      payment: str(payment['id']).isNotEmpty ? _paymentOf(d, payment) : null,
    );
  }

  /// To'lov yozuvi: `payment` obyekti; provayder yoki havola unda bo'lmasa —
  /// javob tepasidagi `provider`/`payment_url` (BACKEND 2026-11-21 §1:
  /// "Added fields: provider, payment_url").
  static PaymentInfo _paymentOf(Map<String, dynamic> d, Map<String, dynamic> payment) => PaymentInfo.fromJson({
    'payment': payment,
    if (d['provider'] != null) 'provider': d['provider'],
    if (d['payment_provider'] != null) 'payment_provider': d['payment_provider'],
    if (d['payment_url'] != null) 'payment_url': d['payment_url'],
  });
}

import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_purchase.dart';

/// Xariddan keyingi kuzatuv: mijoz buyurtmalari ro'yxatidagi shu buyurtma
/// qatori (`GET /marketplace/me/orders?role_view=client`).
///
/// Xarid javobidagi holat faqat taxmin: operator to'lovni tasdiqlagach va
/// mutaxassis qabul qilgach holat shu qatordan olinadi.
///
/// Web: `useMarketOrderTracker.ts`, `marketplace.ts` → `findMarketOrder`,
/// `trackPhaseOf`, `awaitingSeller`, `marketStageOf`, `assignmentOf`.
class ClientOrderTrack {
  const ClientOrderTrack({
    required this.id,
    required this.workId,
    required this.status,
    required this.paymentStatus,
    required this.assignmentStatus,
    required this.advanceStatus,
    required this.deadlineAt,
  });

  final String id;
  final String workId;

  /// Kichik harfda.
  final String status;

  /// `payment_status` yoki `payment.status`, kichik harfda.
  final String paymentStatus;

  /// `details.assignment_status` ('' — biriktirish yo'q).
  final String assignmentStatus;

  /// Bo'nak to'lovining holati (`marketplace_advance`), bo'lmasa ''.
  final String advanceStatus;

  /// Mutaxassis qabul qilishi kerak bo'lgan muddat (to'liq to'lovdan keyin qo'yiladi).
  final DateTime? deadlineAt;

  static const _paymentStatuses = {'pending_payment', 'payment_pending', 'waiting_payment', 'full_payment_required'};

  bool get paid => paymentStatus == 'paid';

  /// Mutaxassis javobi kutilmoqda (web `awaitingSeller`).
  bool get awaitingSeller {
    if (assignmentStatus == 'waiting_seller_response' || assignmentStatus == 'waiting_seller_acceptance') return true;
    if (paid) return false;
    return advanceStatus == 'awaiting_seller_acceptance' || MarketPurchase.awaitingStatuses.contains(status);
  }

  /// Ekrandagi holat (web `trackPhaseOf`; chat ochilgani ham [PurchasePhase.paid]).
  PurchasePhase get phase {
    if (status == 'resolution_required') return PurchasePhase.resolution;
    final stopped = MarketPurchase.stoppedStatuses.contains(status);
    if (!stopped && awaitingSeller) return PurchasePhase.accepting;
    if (stopped) return PurchasePhase.cancelled;
    if (MarketPurchase.doneStatuses.contains(status)) return PurchasePhase.completed;
    // Asosiy to'lov qilingan, ish qo'shimcha to'lovni kutmoqda — faol buyurtma.
    if (status == 'waiting_payment' && paid) return PurchasePhase.paid;
    if (_paymentStatuses.contains(status)) return PurchasePhase.pending;
    if ((status.isEmpty || status == 'pending' || status == 'accepted') && !paid) return PurchasePhase.pending;
    return PurchasePhase.paid;
  }

  factory ClientOrderTrack.fromJson(Map<String, dynamic> d) {
    final details = dict(d['details']);
    final pay = dict(d['payment']);
    final stage = str(dict(pay['provider_payload'])['stage'] ?? pay['stage']);
    final isAdvance = str(pay['target_type']) == 'marketplace_advance' || stage == 'advance';
    return ClientOrderTrack(
      id: str(d['id'] ?? d['order_id']),
      workId: str(d['work_id']),
      status: str(d['status']).toLowerCase(),
      paymentStatus: str(d['payment_status'] ?? pay['status']).toLowerCase(),
      assignmentStatus: str(details['assignment_status'] ?? d['assignment_status']),
      advanceStatus: isAdvance ? str(pay['status']) : '',
      deadlineAt: dateOf(details['acceptance_deadline_at'] ?? d['acceptance_deadline_at']),
    );
  }

  /// Ro'yxatdan (massiv yoki `{items}`) buyurtma: avval `id`, keyin `work_id`
  /// bo'yicha. Topilmasa null.
  static ClientOrderTrack? find(Object? body, {required String orderId, required String workId}) {
    final rows = body is List ? body : listOf(dict(body)['items']);
    final orders = mapList(rows, ClientOrderTrack.fromJson).where((o) => o.id.isNotEmpty).toList();
    if (orderId.isNotEmpty) {
      for (final o in orders) {
        if (o.id == orderId) return o;
      }
    }
    if (workId.isNotEmpty) {
      for (final o in orders) {
        if (o.workId == workId) return o;
      }
    }
    return null;
  }
}

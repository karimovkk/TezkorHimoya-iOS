import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order.dart';

/// Buyurtma bosqichi (tafsilot ekrani shunga qarab bo'limlarni ko'rsatadi).
///
/// Web: `MarketPhase`, `marketPhaseOf` (`law/lib/services/marketplace.ts`).
enum MarketPhase { pending, paid, inProgress, review, completed, rated, cancelled }

/// Ro'yxat bosqichi (tablar).
enum MarketStage { pending, active, completed, cancelled }

const _awaitingStatuses = {'sent_to_seller', 'awaiting_seller', 'assigned', 'seller_assigned'};

/// Sotuvchi javobini kutyapti: avval biriktirish holati, keyin to'lov va
/// avans, keyin buyurtma holati (web `awaitingSeller`).
bool awaitingSeller(SellerOrder o) {
  final st = o.assignmentStatus;
  if (st == 'waiting_seller_response' || st == 'waiting_seller_acceptance') return true;
  if (o.paymentStatus == 'paid') return false;
  return o.advanceStatus == 'awaiting_seller_acceptance' || _awaitingStatuses.contains(o.status);
}

/// To'lov yoki javob kutilmoqda (web `isOrderPending`).
bool isOrderPending(SellerOrder o) =>
    o.status == 'pending_payment' ||
    o.status == 'payment_pending' ||
    o.status == 'waiting_payment' ||
    ((o.status == 'pending' || o.status == 'accepted') && o.paymentStatus != 'paid') ||
    awaitingSeller(o);

MarketPhase marketPhaseOf(SellerOrder o) {
  if (SellerOrder.stopped.contains(o.status)) return MarketPhase.cancelled;
  if (o.status == 'rated' || (SellerOrder.done.contains(o.status) && o.ratingValue > 0)) return MarketPhase.rated;
  if (SellerOrder.done.contains(o.status)) return MarketPhase.completed;
  if (o.status == 'cancellation_review') return MarketPhase.review;
  if (o.status == 'in_progress' || o.startedAt != null) return MarketPhase.inProgress;
  if (isOrderPending(o)) return MarketPhase.pending;
  return MarketPhase.paid;
}

MarketStage marketStageOf(SellerOrder o) {
  if (SellerOrder.stopped.contains(o.status)) return MarketStage.cancelled;
  if (SellerOrder.done.contains(o.status)) return MarketStage.completed;
  if (o.workPaused) return MarketStage.active;
  if (isOrderPending(o)) return MarketStage.pending;
  return MarketStage.active;
}

/// Yopiq bosqichlar (amallar yo'q).
const closedPhases = {MarketPhase.completed, MarketPhase.rated, MarketPhase.cancelled};

/// Nazorat ro'yxati yuklanadigan bosqichlar.
const workPhases = {MarketPhase.inProgress, MarketPhase.review, MarketPhase.completed, MarketPhase.rated};

/// Sotuvchi tafsilotida nima ko'rinadi (web `OrderDetailPage` `Sections`
/// va `OrderActions`).
class SellerOrderView {
  SellerOrderView(this.order) : phase = marketPhaseOf(order);

  final SellerOrder order;
  final MarketPhase phase;

  /// Call-markaz qaror qilyapti: boshqa hech narsa ko'rsatilmaydi.
  bool get resolutionRequired => order.status == 'resolution_required';

  /// Qabul qilish yoki rad etish paneli.
  bool get showAssignment => !resolutionRequired && phase == MarketPhase.pending && awaitingSeller(order);

  /// Narx kelishuvi (faqat kutish bosqichida va kelishuv bo'lsa).
  bool get showNegotiation => !resolutionRequired && phase == MarketPhase.pending && !awaitingSeller(order);

  /// Kelishuvni yuklash kerakmi (web `wantsNegotiation`).
  bool get wantsNegotiation =>
      phase == MarketPhase.pending &&
      (order.canNegotiate == true ||
          order.negotiation != null ||
          order.urls.negotiations.isNotEmpty ||
          order.negotiationAvailable == true);

  /// "Ishni boshlash" paneli.
  bool get showStart => !resolutionRequired && order.canStart && phase == MarketPhase.paid;

  /// Nazorat ro'yxati.
  bool get showChecklist => !resolutionRequired && workPhases.contains(phase);

  /// Nazorat ro'yxatini o'zgartirish mumkin.
  bool get checklistEditable => phase == MarketPhase.inProgress;

  /// Qo'shimcha to'lov holati kartasi.
  bool get showSupplementalCard =>
      !resolutionRequired &&
      order.supplemental != null &&
      (phase == MarketPhase.paid || phase == MarketPhase.inProgress);

  /// Natija bloki.
  bool get showResult =>
      (phase == MarketPhase.completed || phase == MarketPhase.rated) &&
      (order.resultText.isNotEmpty || order.resultFiles.isNotEmpty);

  /// Bekor qilishni ko'rib chiqish bo'limi (so'rov, jarayon yoki qaror).
  bool get showCancellationSection => !resolutionRequired && phase != MarketPhase.pending;

  /// So'rov ko'rib chiqilmoqda (web `CancellationRequest.showReview`).
  bool get reviewPending {
    final r = order.cancellationReview;
    return phase == MarketPhase.review || (r != null && !r.resolved);
  }

  /// Operator qarori chiqqan.
  bool get reviewResolved => order.cancellationReview?.resolved == true;

  /// "Bekor qilishni so'rash" tugmasi (bayroq bo'lmasa — to'langan yoki
  /// ish jarayonida).
  bool get canAskCancellation {
    final r = order.cancellationReview;
    final allowed = order.canRequestCancellation ?? (phase == MarketPhase.paid || phase == MarketPhase.inProgress);
    return showCancellationSection && allowed && !(r != null && !r.resolved) && !reviewPending;
  }

  /// Chat: ochiq yoki faqat o'qish uchun ('' — yo'q).
  // 2026-11-26 (egasi: "xizmat ichida chatga o'tish chiqmayapti"; "ish yakunlangandan keyin ham"): xona bo'lsa —
  // kamida "Chatni ko'rish" (yakunlangan buyurtmada backend `can_start_chat` ni o'chiradi, `chat_read_only` ni esa
  // har doim ham bermaydi); yozish mumkinmi — chatning o'zi ko'rsatadi.
  String get chat => order.canStartChat ? 'open' : (order.roomId.isNotEmpty ? 'view' : '');

  /// Qo'shimcha to'lov so'rash.
  bool get canRequestSupplemental =>
      !resolutionRequired &&
      (phase == MarketPhase.paid || phase == MarketPhase.inProgress) &&
      !order.workPaused &&
      (order.serviceId.isNotEmpty || order.packageId.isNotEmpty);

  /// Natija bilan yakunlash.
  bool get canComplete =>
      !resolutionRequired &&
      order.canComplete &&
      (order.explicitComplete
          ? !closedPhases.contains(phase)
          : phase == MarketPhase.inProgress || (phase == MarketPhase.paid && !order.canStart));

  /// Bekor qilish (sotuvchiga faqat server aniq ruxsat bersa).
  bool get canCancel =>
      !resolutionRequired &&
      order.canCancel &&
      order.explicitCancel &&
      !closedPhases.contains(phase) &&
      phase != MarketPhase.review;
}

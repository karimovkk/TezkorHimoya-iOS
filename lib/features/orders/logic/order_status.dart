import 'package:tezkor_himoya_app/core/utils/case_step.dart';

import 'package:tezkor_himoya_app/features/orders/data/models/market_order.dart';

/// Mijozga ko'rinadigan bosqichlar (`law/lib/orderStatus.ts`, `CLIENT_STAGES`).
/// Jadval `core` da — bosh sahifadagi "Jarayondagi ishlar" kartasi bilan
/// bitta (2026-11-20).
typedef OrderStage = CaseStage;

/// Holatning bosqichi (noma'lum — null).
OrderStage? clientStageOf(String status) => caseStageOf(status);

/// Ro'yxat tablari: to'lov kutilmoqda / faol / yakunlangan / bekor qilingan.
enum MarketStage { pending, active, completed, cancelled }

/// Tafsilot fazasi (`marketPhaseOf`).
enum MarketPhase { pending, paid, inProgress, review, completed, rated, cancelled }

const marketDone = caseDoneStatuses;
const marketStopped = caseStoppedStatuses;

/// Mutaxassis javobi kutilmoqda: server biriktirish holati ustun; to'langan
/// bo'lsa — yo'q; aks holda avans yoki holat bo'yicha (qoida `core` da).
bool awaitingSeller(MarketOrder o) => caseAwaitingSeller(
  status: o.status,
  paymentStatus: o.paymentStatus,
  assignmentStatus: o.assignment?.status ?? '',
  advanceStatus: o.advance?.status ?? '',
);

/// To'lov yoki mutaxassis javobi kutilmoqda (`accepted` o'zi to'lovni
/// isbotlamaydi).
bool isOrderPending(MarketOrder o) =>
    casePending(status: o.status, paymentStatus: o.paymentStatus, awaitingSeller: awaitingSeller(o));

MarketPhase marketPhaseOf(MarketOrder o) {
  if (marketStopped.contains(o.status)) return MarketPhase.cancelled;
  if (o.status == 'rated' || (marketDone.contains(o.status) && o.rating.value > 0)) return MarketPhase.rated;
  if (marketDone.contains(o.status)) return MarketPhase.completed;
  if (o.status == 'cancellation_review') return MarketPhase.review;
  if (o.status == 'in_progress' || o.startedAt != null) return MarketPhase.inProgress;
  if (isOrderPending(o)) return MarketPhase.pending;
  return MarketPhase.paid;
}

MarketStage marketStageOf(MarketOrder o) {
  if (marketStopped.contains(o.status)) return MarketStage.cancelled;
  if (marketDone.contains(o.status)) return MarketStage.completed;
  if (o.workPaused) return MarketStage.active;
  if (isOrderPending(o)) return MarketStage.pending;
  return MarketStage.active;
}

/// 4 qadamli yo'ldagi qadam (0..4; 0 — yopilgan) — bosh sahifa kartasi bilan
/// bitta jadval: to'langan, mutaxassis javobi kutilayotgan buyurtma —
/// "Jarayonda" (3), to'lanmagani (2) dan orqada emas.
int orderStepOf(MarketOrder o) =>
    caseStepOf(status: o.status, paymentStatus: o.paymentStatus, awaitingSeller: awaitingSeller(o));

/// Mijoz o'zi bekor qila oladimi (server bayrog'i bo'lsa — yopiq fazalar
/// va ko'rib chiqishdan tashqari; bo'lmasa faqat to'lov kutilayotganda).
bool clientCanCancel(MarketOrder o, MarketPhase phase) {
  if (!o.canCancel) return false;
  const closed = {MarketPhase.completed, MarketPhase.rated, MarketPhase.cancelled};
  return o.explicitCancel ? !closed.contains(phase) && phase != MarketPhase.review : phase == MarketPhase.pending;
}

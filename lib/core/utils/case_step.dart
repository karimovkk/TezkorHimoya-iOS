/// Mijoz buyurtmasining 4 qadamli yo'li — bosh sahifadagi "Jarayondagi ishlar"
/// kartasi va Buyurtmalar uchun BITTA jadval (2026-11-20; avval ikki joyda
/// yozilgan edi).
///
/// Qadamlar: 1 — so'rov (mutaxassis tanlash ham), 2 — to'lov, 3 — jarayonda,
/// 4 — natija; 0 — yopilgan (yo'l chizilmaydi).
///
/// Asos — web `law/lib/orderStatus.ts` (`STAGE_OF`, `ClientHome` → `STEP`) va
/// tuzatish: to'langan buyurtma to'lov qadamidan o'tgan — mutaxassis javobi
/// kutilayotgan yoki mutaxassis tanlanayotgan bo'lsa ham u "Jarayonda" (3).
/// Avval `sent_to_seller` → 1/4, to'lanmagan `pending_payment` esa 2/4 edi:
/// to'lagan mijozga buyurtmasi orqaga ketgandek ko'rinardi (oqim — avval 100%
/// to'lov, keyin mutaxassis qabul qiladi).
library;

/// Mijozga ko'rinadigan bosqich (`CLIENT_STAGES`) va [closed] (yo'ldan tashqarida).
enum CaseStage { request, matching, payment, work, done, closed }

/// `STAGE_OF`: 19 ta asosiy holat + marketplace holatlari. Noma'lum holat — null.
const _stageOf = {
  'new': CaseStage.request,
  'waiting_info': CaseStage.request,
  'waiting_docs': CaseStage.request,
  'seller_selection': CaseStage.matching,
  'sent_to_seller': CaseStage.matching,
  'accepted': CaseStage.matching,
  'waiting_payment': CaseStage.payment,
  'pending_payment': CaseStage.payment,
  'payment_pending': CaseStage.payment,
  'full_payment_required': CaseStage.payment,
  'pending': CaseStage.matching,
  'cancellation_review': CaseStage.work,
  'paid': CaseStage.work,
  'started': CaseStage.work,
  'in_progress': CaseStage.work,
  'result_ready': CaseStage.work,
  'quality_check': CaseStage.work,
  'delivered': CaseStage.done,
  'client_confirmation': CaseStage.done,
  'completed': CaseStage.done,
  'rated': CaseStage.done,
  'lost': CaseStage.closed,
  'cancelled': CaseStage.closed,
  'canceled': CaseStage.closed,
  'declined': CaseStage.closed,
};

/// Holatning bosqichi (noma'lum — null).
CaseStage? caseStageOf(String status) => _stageOf[_norm(status)];

/// Yakunlangan holatlar.
const caseDoneStatuses = {'completed', 'rated', 'done', 'closed'};

/// To'xtatilgan holatlar: bekor qilingan, rad etilgan, qaytarilgan.
const caseStoppedStatuses = {'cancelled', 'canceled', 'declined', 'rejected', 'lost', 'refunded', 'refund_pending'};

/// Mutaxassisga yuborilgan, hali qabul qilinmagan holatlar.
const _awaitingStatuses = {'sent_to_seller', 'awaiting_seller', 'assigned', 'seller_assigned'};

String _norm(String s) => s.trim().toLowerCase();

/// To'lov to'liq qabul qilingan.
bool casePaid(String paymentStatus) => _norm(paymentStatus) == 'paid';

/// Mutaxassis javobi kutilmoqda: biriktirish holati ([assignmentStatus]) ustun;
/// to'langan bo'lsa — faqat u; aks holda avans ([advanceStatus]) yoki holat
/// bo'yicha.
bool caseAwaitingSeller({
  required String status,
  String paymentStatus = '',
  String assignmentStatus = '',
  String advanceStatus = '',
}) {
  final st = _norm(assignmentStatus);
  if (st == 'waiting_seller_response' || st == 'waiting_seller_acceptance') return true;
  if (casePaid(paymentStatus)) return false;
  return _norm(advanceStatus) == 'awaiting_seller_acceptance' || _awaitingStatuses.contains(_norm(status));
}

/// To'lov yoki mutaxassis javobi kutilmoqda (web `isOrderPending`; `accepted`
/// o'zi to'lovni isbotlamaydi).
bool casePending({required String status, String paymentStatus = '', bool awaitingSeller = false}) {
  final s = _norm(status);
  return s == 'pending_payment' ||
      s == 'payment_pending' ||
      s == 'waiting_payment' ||
      ((s == 'pending' || s == 'accepted') && !casePaid(paymentStatus)) ||
      awaitingSeller;
}

/// 4 qadamli yo'ldagi qadam (0..4).
///
/// - yopilgan (bekor, rad, qaytarildi) — 0; yakunlangan (natija ham) — 4;
/// - to'langan — 3 (mutaxassis javobi yoki tanlov kutilsa ham);
/// - to'lanmagan, mutaxassis javobi yoki to'lov kutilmoqda — 2;
/// - qolgani jadval bo'yicha: so'rov va tanlash — 1, ish — 3; noma'lum — 1.
int caseStepOf({required String status, String paymentStatus = '', bool awaitingSeller = false}) {
  final s = _norm(status);
  final stage = _stageOf[s];
  if (stage == CaseStage.closed || caseStoppedStatuses.contains(s)) return 0;
  if (stage == CaseStage.done || caseDoneStatuses.contains(s)) return 4;
  if (casePaid(paymentStatus)) return 3;
  if (awaitingSeller || casePending(status: s, paymentStatus: paymentStatus)) return 2;
  return switch (stage) {
    CaseStage.payment => 2,
    CaseStage.work => 3,
    _ => 1,
  };
}

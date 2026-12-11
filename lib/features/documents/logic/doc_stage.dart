import 'package:tezkor_himoya_app/features/documents/data/models/doc_request.dart';

/// Hujjat so'rovi ekranining bosqichi.
///
/// Web: `stageFor` (`law/components/portal/DocumentRequestPanel.tsx`).
/// Qo'shimcha: `rated` ham tayyor ([done]); `closed/cancelled/canceled/
/// rejected` — yopilgan ([closed]; web ro'yxati ham shunday ko'rsatadi).
enum DocStage {
  /// Javoblarni to'ldirish.
  answers,

  /// To'lov kerak.
  pay,

  /// To'lov tasdiqlangan — fayl yaratilmoqda.
  generating,

  /// Navbatchi advokat kutilmoqda.
  lawyerReview,

  /// Advokat ishni oldi.
  claimed,

  /// To'lov tasdiqlanishi kutilmoqda (umumiy kutish).
  pending,

  /// Advokat tekshiruvi to'lovi (Click yoki ATMOS) kutilmoqda: to'langach
  /// so'rov advokatlarga o'zi boradi (2026-11-21 dan Telegram tasdig'i yo'q).
  payGate,

  /// Darvoza to'lovi bekor qilindi (yakuniy).
  payCancelled,

  /// Fayl tayyor.
  done,

  /// So'rov yopilgan / bekor qilingan.
  closed,
}

/// Darvoza ochiq turgan holatlar.
const docPaymentWait = {'payment_required', 'pending_payment'};

/// Darvoza to'lovi rad etilgan holatlar.
const docPaymentStopped = {'payment_cancelled', 'payment_rejected'};

/// Yopilgan holatlar (web ro'yxati: `closed`).
const docClosedStatuses = {'closed', 'cancelled', 'canceled', 'rejected'};

/// Advokat hozir hujjatni ushlab turibdimi.
const docLawyerHeldStatuses = {'open_pool', 'claimed', 'lawyer_review'};

/// To'lov bosqichi kerak emas: to'langan yoki server avtomatik tasdiqlagan.
bool isDocPaymentSkipped(DocRequest r) =>
    r.paid == true || r.paymentStatus == 'paid' || r.requiresPayment == false || r.autoConfirmPayment == true;

bool isLawyerHeld(DocRequest r) => docLawyerHeldStatuses.contains(r.status);

DocStage stageFor(DocRequest r) {
  final s = r.status;
  if (s == 'file_ready' || s == 'rated') return DocStage.done;
  if (s.isEmpty || s == 'questionnaire' || s == 'draft') return DocStage.answers;
  if (docPaymentWait.contains(s)) return DocStage.payGate;
  if (s == 'awaiting_payment' && (r.paymentRequired || r.gate?.status == 'pending')) return DocStage.payGate;
  if (docPaymentStopped.contains(s)) return DocStage.payCancelled;
  if (docClosedStatuses.contains(s)) return DocStage.closed;
  if (s == 'lawyer_review_requested' || s == 'open_pool') return DocStage.lawyerReview;
  if (s == 'claimed' || s == 'lawyer_review') return DocStage.claimed;
  if (s == 'awaiting_payment' && !isDocPaymentSkipped(r)) return DocStage.pay;
  if (s == 'ready_to_generate' || isDocPaymentSkipped(r)) return DocStage.generating;
  return DocStage.pending;
}

/// Odam kutilayotgan bosqichlar (sekinroq so'rov: 15 s).
bool isHumanWait(DocStage s) => s == DocStage.lawyerReview || s == DocStage.claimed || s == DocStage.payGate;

/// Holat avtomatik tekshiriladigan bosqichlar.
bool isPolledStage(DocStage s) => s == DocStage.pending || s == DocStage.generating || isHumanWait(s);

/// Hujjat ishining holati — ro'yxat kartasi va so'rov sahifasi shu bo'yicha
/// bitta holat qatori va bitta amal ko'rsatadi (2026-11-20, Buyurtmalar
/// kartasi uslubida).
enum DocCaseKind {
  /// Javoblar to'ldirilmoqda (navbat mijozda).
  fill,

  /// To'lov kerak (navbat mijozda).
  pay,

  /// Advokat tekshiruvi to'lovi (Click yoki ATMOS) kutilmoqda: to'langach
  /// so'rov advokatlarga o'zi boradi (2026-11-21 dan Telegram tasdig'i yo'q).
  payGate,

  /// Darvoza to'lovi bekor qilindi.
  payCancelled,

  /// To'lov tasdiqlanmoqda.
  payPending,

  /// Hujjatni yaratish uchun tarif kerak (fondagi tekshiruvda `generate` 402
  /// qaytardi) — navbat mijozda: "Tarifni tanlash".
  planNeeded,

  /// Hujjat yaratilmoqda.
  preparing,

  /// Navbatchi advokat kutilmoqda.
  lawyerWait,

  /// Advokat ishlamoqda.
  lawyerWork,

  /// Fayl tayyor.
  ready,

  /// So'rov yopilgan.
  closed,
}

/// So'rov sahifasidagi bosqichning holati.
DocCaseKind docKindOfStage(DocStage stage) => switch (stage) {
  DocStage.answers => DocCaseKind.fill,
  DocStage.pay => DocCaseKind.pay,
  DocStage.payGate => DocCaseKind.payGate,
  DocStage.payCancelled => DocCaseKind.payCancelled,
  DocStage.pending => DocCaseKind.payPending,
  DocStage.generating => DocCaseKind.preparing,
  DocStage.lawyerReview => DocCaseKind.lawyerWait,
  DocStage.claimed => DocCaseKind.lawyerWork,
  DocStage.done => DocCaseKind.ready,
  DocStage.closed => DocCaseKind.closed,
};

/// "Yuridik hujjatlarim" qatorining holati (`service-flow` qatorida to'liq
/// so'rov yo'q — holat kodi, fayl va to'lov belgilari bo'yicha; so'rov
/// sahifasi [stageFor] bilan aniqroq hisoblaydi). Darvoza — [stageFor] dagidek:
/// `awaiting_payment` faqat to'lov kerakligi aytilgan bo'lsa darvoza.
DocCaseKind docKindOfStatus({
  required String status,
  required bool fileReady,
  bool paymentRequired = false,
  bool lawyerFlow = false,
}) {
  final s = status.trim().toLowerCase();
  if (fileReady || s == 'file_ready' || s == 'rated') return DocCaseKind.ready;
  if (docClosedStatuses.contains(s)) return DocCaseKind.closed;
  if (docPaymentStopped.contains(s)) return DocCaseKind.payCancelled;
  if (docPaymentWait.contains(s)) return DocCaseKind.payGate;
  if (s == 'awaiting_payment') return paymentRequired ? DocCaseKind.payGate : DocCaseKind.pay;
  if (s == 'payment_pending') return DocCaseKind.payPending;
  if (s.isEmpty || s == 'questionnaire' || s == 'draft') return DocCaseKind.fill;
  if (s == 'ready_to_generate') return DocCaseKind.preparing;
  if (s == 'lawyer_review_requested' || s == 'open_pool') return DocCaseKind.lawyerWait;
  if (const {'claimed', 'lawyer_review', 'pending_review', 'in_review', 'review'}.contains(s)) {
    return DocCaseKind.lawyerWork;
  }
  return lawyerFlow ? DocCaseKind.lawyerWait : DocCaseKind.fill;
}

/// 4 qadamli yo'ldagi qadam (`CaseStepTrack`): 1 — javoblar (advokat
/// oqimida — so'rov), 2 — to'lov, 3 — jarayonda (yaratish yoki advokat
/// ishi), 4 — tayyor; 0 — yopilgan (yo'l chizilmaydi).
///
/// To'lov kerak bo'lmagan (bepul yoki tarifga kirgan) hujjatda ham qadamlar
/// 4 ta: to'lovdan o'tilgan bo'ladi — ish orqaga ketgandek ko'rinmasin
/// (Buyurtmalardagi qoida).
int docCaseStep(DocCaseKind kind) => switch (kind) {
  DocCaseKind.fill => 1,
  DocCaseKind.pay ||
  DocCaseKind.payGate ||
  DocCaseKind.payCancelled ||
  DocCaseKind.payPending ||
  DocCaseKind.planNeeded => 2,
  DocCaseKind.preparing || DocCaseKind.lawyerWait || DocCaseKind.lawyerWork => 3,
  DocCaseKind.ready => 4,
  DocCaseKind.closed => 0,
};

/// Navbat mijozda: javoblar, to'lov yoki tarif (ro'yxatda to'liq ko'k tugma).
bool docNeedsClient(DocCaseKind kind) =>
    kind == DocCaseKind.fill || kind == DocCaseKind.pay || kind == DocCaseKind.planNeeded;

/// Yakunlangan ish (ro'yxatda ixcham karta): tayyor yoki yopilgan.
bool docFinished(DocCaseKind kind) => kind == DocCaseKind.ready || kind == DocCaseKind.closed;

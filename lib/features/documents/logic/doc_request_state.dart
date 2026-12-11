import 'package:tezkor_himoya_app/core/payments/payment_info.dart';

import 'package:tezkor_himoya_app/features/documents/data/models/doc_payment_gate.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_preview.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_question.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_realtime_event.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_request.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_stage.dart';

/// So'rov ekranida bajarilayotgan amal (tugma aylanasi uchun).
enum DocBusy { none, saving, paying, refreshing, file, review, chat, startNew }

/// Kirib bo'lmaydigan holat: 403 yoki 404 (so'rov yakuniy holatda to'xtaydi).
enum DocFatal { none, noAccess, notFound }

/// Bir martalik xabarlar (ekran qisqa xabar ko'rsatadi). Tarif cheklovi
/// bu yerda emas — u holat ([DocRequestState.planGate]): fondagi tekshiruv
/// hech qachon o'zi oyna ochmaydi (2026-11-20).
enum DocNotice { ready, stillPending, gatePooled, meetingStarted }

/// Hujjat so'rovi ekranining holati.
class DocRequestState {
  const DocRequestState({
    required this.req,
    required this.fields,
    required this.stage,
    required this.answers,
    this.preview,
    this.gate,
    this.payment,
    this.busy = DocBusy.none,
    this.fatal = DocFatal.none,
    this.pollStopped = false,
    this.reviewSent = false,
    this.reviewRefused,
    this.gateOutcome,
    this.planGate,
    this.notice,
    this.noticeError,
    this.noticeSeq = 0,
  });

  final DocRequest req;

  /// So'rovdagi anketa, bo'sh bo'lsa — shablonning maydonlari.
  final List<DocQuestion> fields;
  final DocStage stage;

  /// Formadagi joriy javoblar (normallashtirilmagan).
  final Map<String, String> answers;

  /// Server ko'rinishi (`POST …/preview`).
  final DocPreview? preview;

  /// Ma'lum to'lov darvozasi (yuborish javobidan yoki hodisadan).
  final DocPaymentGate? gate;

  /// Oxirgi to'lov yozuvi (`POST …/payments` javobi).
  final PaymentInfo? payment;
  final DocBusy busy;
  final DocFatal fatal;

  /// Avtomatik tekshiruv vaqti tugadi ("holatni tekshirish" qoladi).
  final bool pollStopped;

  /// Tayyor hujjat advokat tekshiruviga yuborildi.
  final bool reviewSent;

  /// Takroriy yuborish rad etildi: serverning matni ('' — matn yo'q,
  /// null — rad etilmagan).
  final String? reviewRefused;

  /// Yuborilgandan keyin ochilgan darvozaning natijasi (navbatga tushdi /
  /// bekor qilindi).
  final DocRealtimeKind? gateOutcome;

  /// Hujjatni yaratish tarif talab qiladi (fondagi tekshiruvda `POST
  /// …/generate` 402 tarif cheklovini qaytardi): sahifada joyida karta
  /// ("Tarifni tanlash") ko'rinadi — oyna o'zi ochilmaydi. Qiymat — o'sha
  /// xato (serverning matni uchun); null — cheklov yo'q (yoki o'tdi).
  final Object? planGate;
  final DocNotice? notice;

  /// [notice] bilan bog'liq xato (masalan, tarif cheklovi matni uchun).
  final Object? noticeError;
  final int noticeSeq;

  /// Ko'rsatiladigan darvoza: ma'lum darvoza yoki so'rovdagisi.
  DocPaymentGate? get knownGate => gate ?? req.gate;

  /// Javoblar so'ralgan, lekin hammasi bo'sh (eski, bo'sh yaratilgan fayl).
  bool get isStale =>
      stage == DocStage.done &&
      fields.isNotEmpty &&
      !req.answers.values.any((v) => v != null && '$v'.trim().isNotEmpty);

  DocRequestState copyWith({
    DocRequest? req,
    List<DocQuestion>? fields,
    DocStage? stage,
    Map<String, String>? answers,
    DocPreview? preview,
    DocPaymentGate? gate,
    PaymentInfo? payment,
    DocBusy? busy,
    DocFatal? fatal,
    bool? pollStopped,
    bool? reviewSent,
    String? reviewRefused,
    DocRealtimeKind? gateOutcome,
    Object? planGate,
    bool clearPlanGate = false,
  }) => DocRequestState(
    req: req ?? this.req,
    fields: fields ?? this.fields,
    stage: stage ?? this.stage,
    answers: answers ?? this.answers,
    preview: preview ?? this.preview,
    gate: gate ?? this.gate,
    payment: payment ?? this.payment,
    busy: busy ?? this.busy,
    fatal: fatal ?? this.fatal,
    pollStopped: pollStopped ?? this.pollStopped,
    reviewSent: reviewSent ?? this.reviewSent,
    reviewRefused: reviewRefused ?? this.reviewRefused,
    gateOutcome: gateOutcome ?? this.gateOutcome,
    planGate: clearPlanGate ? null : (planGate ?? this.planGate),
    notice: notice,
    noticeError: noticeError,
    noticeSeq: noticeSeq,
  );

  /// Yangi bir martalik xabar bilan nusxa.
  DocRequestState withNotice(DocNotice n, {Object? error}) => DocRequestState(
    req: req,
    fields: fields,
    stage: stage,
    answers: answers,
    preview: preview,
    gate: gate,
    payment: payment,
    busy: busy,
    fatal: fatal,
    pollStopped: pollStopped,
    reviewSent: reviewSent,
    reviewRefused: reviewRefused,
    gateOutcome: gateOutcome,
    planGate: planGate,
    notice: n,
    noticeError: error,
    noticeSeq: noticeSeq + 1,
  );
}

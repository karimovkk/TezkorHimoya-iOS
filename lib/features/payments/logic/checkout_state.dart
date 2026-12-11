import 'package:tezkor_himoya_app/core/payments/payment_info.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';
import 'package:tezkor_himoya_app/features/payments/logic/payment_outcome.dart';

/// To'lov bosqichi.
enum CheckoutStep {
  /// Shartlarni ko'rib chiqish (davr, summa, yangilanish, to'lov usuli, qoidalar).
  review,

  /// `POST /subscription-plans/{id}/purchase` to'lov qaytardi: Click/ATMOS
  /// kartasi sahifani ochadi va holatni kuzatadi.
  invoice,

  /// Tarif darhol faollashdi (`status: approved` — bepul yoki to'liq
  /// chegirma): to'lov sahifasi yo'q.
  active,
}

/// Bir martalik ogohlantirish.
enum CheckoutNotice {
  /// 422: tarif bu davrni sotmaydi — ruxsat etilgan davrlar qoldirildi.
  periodRefused,

  /// To'lov sahifasini ochib bo'lmadi.
  linkFailed,
}

/// To'lov sahifasi holati.
class CheckoutState {
  const CheckoutState({
    required this.plan,
    required this.periods,
    required this.period,
    required this.autoRenew,
    required this.autoRenewSaved,
    this.subscriptionId,
    this.step = CheckoutStep.review,
    this.busy = false,
    this.checking = false,
    this.invoice,
    this.status,
    this.outcome = PaymentOutcome.waiting,
    this.notice,
    this.provider,
    this.failedProvider,
  });

  final SubscriptionPlan plan;

  /// Tanlash mumkin bo'lgan davrlar (422 dan keyin toraytiriladi).
  final List<BillingPeriod> periods;
  final BillingPeriod period;

  /// "Avtomatik yangilansin" belgisi (joriy obunada yoqilgan bo'lmasa — o'chiq).
  final bool autoRenew;

  /// Joriy obunada saqlangan qiymat.
  final bool autoRenewSaved;

  /// Obuna id si: joriy obunaniki (yangilanish tanlovini saqlash uchun), xarid
  /// darhol faollashgan bo'lsa — javobdagi `subscription_id`.
  final String? subscriptionId;
  final CheckoutStep step;

  /// To'lov yaratilmoqda (ikki marta bosishdan himoya).
  final bool busy;

  /// Holat tekshirilmoqda.
  final bool checking;

  /// `/purchase` javobidagi to'lov.
  final PaymentInfo? invoice;

  /// Oxirgi `GET /payments/{id}` javobi.
  final PaymentInfo? status;
  final PaymentOutcome outcome;
  final CheckoutNotice? notice;

  /// Foydalanuvchi tanlagan provayder (`click` / `atmos`; null — tanlanmagan:
  /// ro'yxatdagi birinchi yoqilgani yuboriladi, u ham bo'lmasa — hech biri).
  final String? provider;

  /// Shu provayder bilan sotib bo'lmadi (503/422/410): ogohlantirish va boshqa
  /// provayder taklifi. '' — backend o'zi tanlagan provayder ishlamadi.
  /// null — xato yo'q.
  final String? failedProvider;

  /// Holati kuzatiladigan to'lov ('' — yo'q). Faqat `/purchase` hisobidan.
  String get watchedPaymentId => invoice?.id ?? '';

  bool get canCheckStatus =>
      step == CheckoutStep.invoice && watchedPaymentId.isNotEmpty && outcome == PaymentOutcome.waiting;

  CheckoutState copyWith({
    List<BillingPeriod>? periods,
    BillingPeriod? period,
    bool? autoRenew,
    bool? autoRenewSaved,
    String? subscriptionId,
    CheckoutStep? step,
    bool? busy,
    bool? checking,
    PaymentInfo? invoice,
    bool clearInvoice = false,
    PaymentInfo? status,
    bool clearStatus = false,
    PaymentOutcome? outcome,
    CheckoutNotice? notice,
    bool clearNotice = false,
    String? provider,
    String? failedProvider,
    bool clearFailedProvider = false,
  }) => CheckoutState(
    plan: plan,
    periods: periods ?? this.periods,
    period: period ?? this.period,
    autoRenew: autoRenew ?? this.autoRenew,
    autoRenewSaved: autoRenewSaved ?? this.autoRenewSaved,
    subscriptionId: subscriptionId ?? this.subscriptionId,
    step: step ?? this.step,
    busy: busy ?? this.busy,
    checking: checking ?? this.checking,
    invoice: clearInvoice ? null : (invoice ?? this.invoice),
    status: clearStatus ? null : (status ?? this.status),
    outcome: outcome ?? this.outcome,
    notice: clearNotice ? null : (notice ?? this.notice),
    provider: provider ?? this.provider,
    failedProvider: clearFailedProvider ? null : (failedProvider ?? this.failedProvider),
  );
}

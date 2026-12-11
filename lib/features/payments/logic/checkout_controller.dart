import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/payments/payment_info.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_subscription.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';
import 'package:tezkor_himoya_app/features/payments/data/payments_repository.dart';
import 'package:tezkor_himoya_app/features/payments/logic/checkout_errors.dart';
import 'package:tezkor_himoya_app/features/payments/logic/checkout_provider.dart';
import 'package:tezkor_himoya_app/features/payments/logic/checkout_state.dart';
import 'package:tezkor_himoya_app/features/payments/logic/my_features_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/my_subscription_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/payment_history_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/payment_outcome.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_section.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plans_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/selected_period_controller.dart';

/// Tarifni sotib olish. Argument — tarif id si.
final checkoutProvider = AsyncNotifierProvider.autoDispose.family<CheckoutController, CheckoutState, String>(
  CheckoutController.new,
);

/// Tarif xaridi — yagona yo'l (MOBILE 2026-11-21 §0.2, §1.3):
/// 1. Shartlar: davr, backend narxi (`quote`), yangilanish, to'lov usuli
///    (yoqilgan Click/ATMOS; ikkalasi bo'lsa — tanlov), qoidalar.
/// 2. `POST /subscription-plans/{id}/purchase {billing_period, provider?,
///    currency: UZS, auto_renew, family_members: [], provider_payload: {}}` —
///    summa yuborilmaydi, narxni backend hisoblaydi. Provayder bo'sh bo'lsa
///    yuborilmaydi (backend o'zi tanlaydi).
///    - `approved` — tarif darhol faol (bepul yoki to'liq chegirma), karta yo'q;
///    - `awaiting_payment` — Click/ATMOS kartasi havolani ochadi va kuzatadi.
/// 3. 422 `allowed_billing_periods` — davrlar toraytiriladi. Provayder xatosi
///    (503/422/410) — ro'yxat qayta o'qiladi, boshqa provayder taklif qilinadi
///    yoki yordam. Telegram orqali tasdiqlash yo'li yo'q.
/// 4. Holat faqat backenddan: karta (`GET /payments/{id}`), ilova qaytganda va
///    `subscription.*` hodisalarida. Qaytib kelish to'landi degani emas.
class CheckoutController extends AsyncNotifier<CheckoutState> {
  CheckoutController(this.planId);

  final String planId;

  PaymentsRepository get _repo => ref.read(paymentsRepositoryProvider);

  @override
  Future<CheckoutState> build() async {
    // Provayderlar ro'yxati to'lov bosilguncha tayyor tursin.
    ref.listen(paymentProvidersProvider, (_, _) {});
    _listenLive();
    final repo = _repo;
    // Tariflar sahifasida shu bo'lim uchun tanlangan muddat.
    final chosen = {for (final s in PlanSection.values) s: ref.read(selectedPeriodProvider(s))};

    final plans = await repo.plans();
    SubscriptionPlan? plan;
    for (final p in plans) {
      if (p.id == planId) plan = p;
    }
    if (plan == null) throw ApiError(404);
    final section = PlanSection.of(plan);
    final wanted = chosen[section]!;

    MySubscription? subscription;
    try {
      subscription = await repo.mySubscription();
    } on ApiError {
      subscription = null;
    }
    final periods = section.periodsOf(plan);
    // Yangilanish belgisi joriy obunada yoqilgan bo'lmasa o'chiq turadi.
    final renew = subscription?.autoRenew ?? false;
    return CheckoutState(
      plan: plan,
      periods: periods,
      period: periods.contains(wanted) ? wanted : periods.first,
      autoRenew: renew,
      autoRenewSaved: renew,
      subscriptionId: subscription != null && subscription.id.isNotEmpty ? subscription.id : null,
    );
  }

  void selectPeriod(BillingPeriod period) {
    final s = state.value;
    if (s == null || s.busy || !s.periods.contains(period)) return;
    state = AsyncData(s.copyWith(period: period, clearNotice: true));
  }

  void setAutoRenew(bool value) {
    final s = state.value;
    if (s == null || s.busy) return;
    state = AsyncData(s.copyWith(autoRenew: value));
  }

  /// To'lov usuli tanlandi (Click yoki ATMOS). Avvalgi provayder xatosi yopiladi.
  void selectProvider(String provider) {
    final s = state.value;
    final p = provider.trim().toLowerCase();
    if (s == null || s.busy || !PaymentProviders.hostedOrder.contains(p)) return;
    state = AsyncData(s.copyWith(provider: p, clearFailedProvider: true));
  }

  /// To'lovni boshlaydi (HAQIQIY PUL — faqat foydalanuvchi bosganda).
  /// Provayder va davr xatolari holatga yoziladi; boshqa xato tashlanadi
  /// (ekran xabar ko'rsatadi).
  Future<void> pay() async {
    final s = state.value;
    if (s == null || s.busy || s.plan.isFree || s.step != CheckoutStep.review) return;
    final repo = _repo;
    state = AsyncData(s.copyWith(busy: true, clearNotice: true, clearFailedProvider: true));
    final provider = await _provider(s);
    try {
      // Web kabi: yangilanish tanlovi o'zgargan bo'lsa joriy obunaga saqlanadi.
      final subscriptionId = s.subscriptionId;
      if (subscriptionId != null && s.autoRenew != s.autoRenewSaved) {
        await repo.setAutoRenew(subscriptionId, s.autoRenew);
        _update((x) => x.copyWith(autoRenewSaved: s.autoRenew));
        _renewalSaved(s.autoRenew);
      }

      final purchase = await repo.purchasePlan(planId, s.period, autoRenew: s.autoRenew, provider: provider);
      if (purchase.isActive) {
        // Bepul yoki to'liq chegirma: tarif allaqachon faol — karta ochilmaydi.
        _update(
          (x) => x.copyWith(
            step: CheckoutStep.active,
            outcome: PaymentOutcome.paid,
            busy: false,
            clearInvoice: true,
            clearStatus: true,
            subscriptionId: purchase.subscriptionId.isNotEmpty ? purchase.subscriptionId : null,
          ),
        );
        _afterPayment(paid: true);
        return;
      }
      var invoice = purchase.payment;
      // Javobda provayder bo'lmasa — yuborilgani; u ham bo'lmasa backend standarti (Click).
      if (invoice != null && invoice.provider.isEmpty) {
        final via = purchase.provider.isNotEmpty ? purchase.provider : provider;
        invoice = invoice.withProvider(via.isNotEmpty ? via : 'click');
      }
      final outcome = invoice == null ? PaymentOutcome.waiting : PaymentOutcome.of(invoice);
      _update(
        (x) => x.copyWith(
          step: CheckoutStep.invoice,
          invoice: invoice,
          clearInvoice: invoice == null,
          clearStatus: true,
          outcome: outcome,
          busy: false,
        ),
      );
      _afterPayment(paid: outcome == PaymentOutcome.paid);
    } on ApiError catch (e) {
      final refused = refusedBillingPeriods(e);
      if (refused.isNotEmpty) {
        _update(
          (x) => x.copyWith(periods: refused, period: refused.first, busy: false, notice: CheckoutNotice.periodRefused),
        );
        return;
      }
      if (isProviderError(e)) {
        // Ro'yxat qayta o'qiladi: o'chgan provayder yo'qoladi, boshqasi taklif qilinadi.
        if (ref.mounted) ref.invalidate(paymentProvidersProvider);
        _update((x) => x.copyWith(busy: false, failedProvider: provider));
        return;
      }
      _update((x) => x.copyWith(busy: false));
      rethrow;
    } catch (_) {
      _update((x) => x.copyWith(busy: false));
      rethrow;
    }
  }

  /// `GET /payments/{id}`. [silent] — xato bo'lsa tashlamaydi (fon tekshiruvi).
  Future<void> checkStatus({bool silent = false}) async {
    final s = state.value;
    if (s == null || s.checking || !s.canCheckStatus) return;
    final repo = _repo;
    state = AsyncData(s.copyWith(checking: true));
    try {
      final info = await repo.payment(s.watchedPaymentId);
      final outcome = PaymentOutcome.of(info);
      _update((x) => x.copyWith(checking: false, status: info, outcome: outcome));
      if (outcome == PaymentOutcome.paid) _afterPayment(paid: true);
    } on ApiError catch (e) {
      if (e.isNotFound || e.errorCode == 'payment_not_found') {
        _update((x) => x.copyWith(checking: false, outcome: PaymentOutcome.gone));
        return;
      }
      _update((x) => x.copyWith(checking: false));
      if (!silent) rethrow;
    }
  }

  /// Muvaffaqiyatsiz to'lovdan keyin shartlarga qaytish.
  void backToReview() {
    _update(
      (x) => x.copyWith(
        step: CheckoutStep.review,
        clearInvoice: true,
        clearStatus: true,
        outcome: PaymentOutcome.waiting,
        clearNotice: true,
      ),
    );
  }

  void dismissNotice() => _update((x) => x.copyWith(clearNotice: true));

  /// So'rovga ketadigan provayder ([checkoutProviderFor]); ro'yxatni o'qib
  /// bo'lmasa — tanlangani yoki '' (backend tanlaydi).
  Future<String> _provider(CheckoutState s) async {
    PaymentProviders? list;
    try {
      list = await ref.read(paymentProvidersProvider.future);
    } catch (_) {
      list = null;
    }
    return checkoutProviderFor(list, s.provider);
  }

  /// "Mening tarifim" kartasi (tariflar sahifasi stekda) saqlangan yangilanishni
  /// to'lov kutilayotgan bo'lsa ham darhol ko'rsatsin. Karta ochiq bo'lmasa —
  /// u keyin profilni o'zi o'qiydi.
  void _renewalSaved(bool autoRenew) {
    if (!ref.mounted || !ref.read(mySubscriptionProvider.exists)) return;
    ref.read(mySubscriptionProvider.notifier).autoRenewSaved(autoRenew);
  }

  void _afterPayment({required bool paid}) {
    if (!ref.mounted) return;
    ref.invalidate(paymentHistoryProvider);
    if (!paid) return;
    ref.invalidate(plansProvider);
    ref.invalidate(mySubscriptionProvider);
    ref.invalidate(myFeaturesProvider);
  }

  /// Tarif hodisasi yoki qayta ulanish — to'lov holati qayta tekshiriladi.
  void _listenLive() {
    final socket = ref.read(userSocketProvider);
    final events = socket.events.where(isSubscriptionEvent).listen((_) => unawaited(checkStatus(silent: true)));
    final resync = socket.reconnected.listen((_) => unawaited(checkStatus(silent: true)));
    ref.onDispose(() {
      events.cancel();
      resync.cancel();
    });
  }

  void _update(CheckoutState Function(CheckoutState s) change) {
    if (!ref.mounted) return;
    final s = state.value;
    if (s != null) state = AsyncData(change(s));
  }
}

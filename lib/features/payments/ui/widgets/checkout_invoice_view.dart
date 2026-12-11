import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/payments/click_pay_controller.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/click_pay_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/process_sheet.dart';
import 'package:tezkor_himoya_app/features/payments/logic/checkout_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/checkout_state.dart';
import 'package:tezkor_himoya_app/features/payments/logic/payment_outcome.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_catalog.dart';
import 'package:tezkor_himoya_app/features/payments/ui/back_to_plans.dart';
import 'package:tezkor_himoya_app/features/payments/ui/payments_text.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/notice_card.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/payment_outcome_view.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/payment_status_chip.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/summary_row.dart';

/// To'lov bosqichi (`POST /subscription-plans/{id}/purchase` javobidan keyin):
/// - to'lov qaytdi (Click yoki ATMOS) — xulosa kartasi (tarif, muddat, holat,
///   summa) va to'lov kartasi ([ClickPayCard]: sahifani o'zi ochadi, holatni
///   `GET /payments/{id}` dan kuzatadi, havolani yangilaydi, chek); natija
///   (to'landi, o'tmadi, topilmadi) — tepada katta belgi bilan;
/// - to'lov id si kelmadi (yoki provayder noma'lum) — sababi, "Qayta urinish"
///   va "Yordam" (tashqi brauzer ishlatilmaydi);
/// - tarif darhol faollashdi ([CheckoutStep.active], bepul yoki to'liq
///   chegirma) — "Tarif faollashdi", to'lov sahifasi yo'q.
class CheckoutInvoiceView extends ConsumerWidget {
  const CheckoutInvoiceView({super.key, required this.planId, required this.state});

  final String planId;
  final CheckoutState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lang = ref.watch(langCodeProvider);
    final notifier = ref.read(checkoutProvider(planId).notifier);
    final s = state;
    final active = s.step == CheckoutStep.active;
    final invoice = s.invoice;
    final latest = s.status ?? invoice;
    final amount = (latest?.amount ?? 0) > 0 ? latest!.amount : (invoice?.amount ?? 0);
    // Click/ATMOS (2026-11-21: boshqa yo'l yo'q) — ochish, kutish, havolani
    // yangilash va chek kartada.
    final hosted = invoice != null && invoice.id.isNotEmpty && hostedCheckoutProviders.contains(invoice.provider);
    final missing = !active && !hosted;
    final done = active || s.outcome == PaymentOutcome.paid;
    final bottom = MediaQuery.paddingOf(context).bottom;

    final items = <Widget>[
      if (active)
        const Padding(padding: EdgeInsets.only(top: 20, bottom: 4), child: _ActivatedHero())
      else if (missing)
        NoticeCard(icon: AppIcons.warning, tone: AppTone.danger, child: Text(l.paymentsInvoiceMissing))
      // Kutish holatini to'lov kartasining o'zi ko'rsatadi — katta belgi faqat natijada.
      else if (s.outcome != PaymentOutcome.waiting)
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 4),
          child: PaymentOutcomeView(outcome: s.outcome),
        ),
      AppCard(
        child: Column(
          children: [
            SummaryRow(label: l.paymentsTermsPlan, value: planNameOf(l, s.plan)),
            SummaryRow(label: l.paymentsTermsPeriod, value: periodLabel(l, s.period)),
            if (latest != null)
              SummaryRow(
                label: l.paymentsInvoiceStatus,
                value: '',
                trailing: PaymentStatusChip(status: latest.status),
              ),
            if (amount > 0) ...[
              const SizedBox(height: 4),
              Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.7)),
              const SizedBox(height: 4),
              SummaryRow(
                label: l.paymentsInvoiceAmount,
                value: keepDigitsTogether(formatSom(amount, lang)),
                emphasize: true,
              ),
            ],
          ],
        ),
      ),
      if (hosted)
        ClickPayCard(
          args: ClickPayArgs(
            payment: ClickPayment.fromInfo(invoice),
            domainType: clickDomainSubscription,
            domainId: planId,
          ),
          autoOpen: true,
          onPaid: () => notifier.checkStatus(silent: true),
          onRefresh: () => notifier.checkStatus(silent: true),
        ),
      if (s.notice == CheckoutNotice.linkFailed)
        NoticeCard(icon: AppIcons.linkOff, tone: AppTone.danger, child: Text(l.commonLinkFailed)),
    ];
    final actions = <Widget>[
      if (s.outcome == PaymentOutcome.failed || missing)
        AppButton(label: l.commonRetry, icon: AppIcons.refresh, wrapLabel: true, onPressed: notifier.backToReview),
      if (missing)
        AppButton(
          label: l.commonSupport,
          icon: AppIcons.support,
          kind: AppButtonKind.text,
          wrapLabel: true,
          onPressed: () => context.push(Routes.support),
        ),
      AppButton(
        label: l.paymentsBackToPlans,
        kind: done ? AppButtonKind.primary : AppButtonKind.text,
        wrapLabel: true,
        onPressed: () => backToPlans(context, personal: isPersonalPlanSlug(s.plan.slug)),
      ),
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + bottom),
      children: [
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 16),
            child: FadeSlideIn(
              delay: Duration(milliseconds: 40 * i),
              child: items[i],
            ),
          ),
        const SizedBox(height: 20),
        for (var i = 0; i < actions.length; i++) ...[if (i > 0) const SizedBox(height: 10), actions[i]],
      ],
    );
  }
}

/// Tarif darhol faollashdi (to'lovsiz): yashil "✓", sarlavha va izoh.
class _ActivatedHero extends StatelessWidget {
  const _ActivatedHero();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      children: [
        const ProcessBadge(size: 96),
        SizedBox(height: IconBadge.gapBelow(84)),
        Semantics(
          liveRegion: true,
          header: true,
          child: Text(
            l.paymentsActivatedTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            l.paymentsActivatedText,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/menu_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/app_switch.dart';
import 'package:tezkor_himoya_app/features/payments/logic/checkout_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/checkout_provider.dart';
import 'package:tezkor_himoya_app/features/payments/logic/checkout_state.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_catalog.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_quote_controller.dart';
import 'package:tezkor_himoya_app/features/payments/ui/payments_text.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/notice_card.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/payment_method_card.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/summary_row.dart';

/// To'lovdan oldingi shartlar, yuqoridan pastga: tarif va muddat tanlovi,
/// to'lov xulosasi (hozir to'lanadigan summa, aksiya, qo'shimcha to'lovsiz),
/// avtomatik yangilanish (o'chiq turadi, agar yoqilmagan bo'lsa), to'lov
/// usuli (Click/ATMOS; provayder ishlamasa — boshqasi yoki yordam), qoidalar
/// havolalari. Pastda doim ko'rinadigan "… to'lash" tugmasi.
class CheckoutReviewView extends ConsumerWidget {
  const CheckoutReviewView({super.key, required this.planId, required this.state});

  final String planId;
  final CheckoutState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4);
    final lang = ref.watch(langCodeProvider);
    final notifier = ref.read(checkoutProvider(planId).notifier);
    final s = state;
    final plan = s.plan;
    final quoteValue = plan.isFree ? null : ref.watch(planQuoteProvider((planId: plan.id, period: s.period)));
    final quote = quoteValue?.value;
    final payNow = quote?.amount ?? plan.priceFor(s.period);
    final listed = quote?.baseAmount ?? payNow;
    final renewAt = listed > payNow ? listed : payNow;
    final months = s.period.months;
    final campaign = quote?.campaign;
    final promoTitle = (campaign?.title ?? '').isNotEmpty ? serverText(context, campaign!.title) : l.paymentsPromoTitle;
    final bottom = MediaQuery.paddingOf(context).bottom;
    // Summa raqamlari bo'linmaydi: tor ekran va katta matnda ham qator "44 | 100" ga uzilmaydi.
    String som(int amount) => keepDigitsTogether(formatSom(amount, lang));
    // Ishlamagan provayder o'rniga taklif qilinadigani ('' — yo'q yoki xato yo'q).
    final failed = s.failedProvider;
    final other = failed == null ? '' : alternativeProvider(ref.watch(paymentProvidersProvider).value, failed);

    final sections = <Widget>[
      // Tarif va muddat.
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                // "Shaxsiy advokat" — advokat belgisi (tariflar sahifasidagi kartadagidek).
                IconTile(
                  icon: isPersonalPlanSlug(plan.slug) ? AppIcons.roleLawyer : AppIcons.premium,
                  size: 48,
                  selected: true,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.paymentsTermsPlan, style: muted),
                      const SizedBox(height: 2),
                      Text(
                        planNameOf(l, plan),
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (s.periods.length > 1) ...[
              const SizedBox(height: 16),
              // Muddat — tanlash qatori (2026-12-03, 6-qoida: formada kapsula tanlov yo'q; bosilsa pastdan ro'yxat).
              FormSelect(
                key: const ValueKey('checkout-period'),
                label: l.paymentsTermsPeriod,
                value: s.period,
                options: [for (final p in s.periods) SelectOption(value: p, label: periodLabel(l, p))],
                onChanged: s.busy ? null : notifier.selectPeriod,
              ),
            ],
          ],
        ),
      ),
      // 422: tarif bu muddatni sotmaydi — muddat tanlovi ostida (o'zgargan tabletkalar yonida).
      if (s.notice == CheckoutNotice.periodRefused)
        NoticeCard(icon: AppIcons.warning, tone: AppTone.info, child: Text(l.paymentsTgPeriodRefused)),
      // To'lov xulosasi.
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (s.periods.length <= 1) SummaryRow(label: l.paymentsTermsPeriod, value: periodLabel(l, s.period)),
            if (quote != null && quote.hasDiscount) ...[
              SummaryRow(label: promoTitle, value: '−${som(quote.discountAmount)}'),
            ],
            const SizedBox(height: 4),
            Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.7)),
            const SizedBox(height: 4),
            SummaryRow(
              label: l.paymentsPayNow,
              value: plan.isFree ? l.paymentsFree : som(payNow),
              emphasize: true,
              trailing: quoteValue != null && quoteValue.isLoading
                  ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : null,
            ),
            if (quote != null && quote.hasDiscount) ...[
              Text(l.paymentsPromoNote(promoTitle, som(quote.amount), som(quote.baseAmount)), style: muted),
              if (campaign?.endsAt != null) Text(l.paymentsPromoUntil(formatDate(campaign!.endsAt)), style: muted),
            ],
            const SizedBox(height: 12),
            if (plan.isFree)
              NoticeCard(icon: AppIcons.info, child: Text(l.paymentsFreePlan))
            else
              NoticeCard(icon: AppIcons.shieldCheck, tone: AppTone.info, child: Text(l.paymentsNoFees)),
          ],
        ),
      ),
      // Avtomatik yangilanish.
      if (!plan.isFree)
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MergeSemantics(
                child: Row(
                  children: [
                    IconTile(icon: AppIcons.sync, size: 40, color: s.autoRenew ? null : cs.onSurfaceVariant),
                    const SizedBox(width: 12),
                    Expanded(
                      // Uzun so'z (ru "автоматически") katta matnda bo'linmaydi — shrift kichrayadi.
                      child: FitText(
                        l.paymentsRenewLabel,
                        style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    AppSwitch(value: s.autoRenew, onChanged: s.busy ? null : (v) => notifier.setAutoRenew(v)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
                child: Text(
                  s.autoRenew
                      ? l.paymentsRenewOnText(l.paymentsEvery(months), som(renewAt))
                      : l.paymentsRenewOffText(months),
                  key: ValueKey(s.autoRenew),
                  style: muted,
                ),
              ),
              if (renewAt != payNow) ...[
                const SizedBox(height: 10),
                NoticeCard(icon: AppIcons.info, tone: AppTone.info, child: Text(l.paymentsPromoRenew(som(renewAt)))),
              ],
            ],
          ),
        ),
      if (!plan.isFree) PaymentMethodCard(selected: s.provider, onSelect: notifier.selectProvider, enabled: !s.busy),
      // Qoidalar.
      MenuGroup(
        // Guruh sarlavhasi bosh harflarda — oxiridagi ":" kerak emas.
        title: l.paymentsReadFirst.replaceFirst(RegExp(r'[:：]\s*$'), ''),
        children: [
          _RuleTile(
            icon: AppIcons.policy,
            title: l.paymentsRefundRules,
            onTap: () => context.push(Routes.legal('payment_refund_warranty')),
          ),
          _RuleTile(
            icon: AppIcons.document,
            title: l.paymentsTermsOfUse,
            onTap: () => context.push(Routes.legal('terms')),
          ),
        ],
      ),
    ];

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              for (var i = 0; i < sections.length; i++)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                  child: FadeSlideIn(
                    delay: Duration(milliseconds: 40 * (i < 6 ? i : 6)),
                    child: sections[i],
                  ),
                ),
            ],
          ),
        ),
        if (!plan.isFree)
          DecoratedBox(
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.dark ? cs.surfaceContainerLow : cs.surface,
              border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7))),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottom),
              // Provayder ishlamadi (503/422/410): sababi shu yerda — mijoz hozirgina bosgan tugma
              // yonida. Boshqa provayder yoqilgan bo'lsa, asosiy tugma o'sha orqali to'laydi.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (s.failedProvider case final failed?) ...[
                    _ProviderFailedNotice(failed: failed, other: other),
                    const SizedBox(height: 10),
                  ],
                  AppButton(
                    // Katta matnda nom o'raladi ("…" yo'q), summa raqamlari bo'linmaydi.
                    label: other.isNotEmpty ? l.paymentsPayVia(providerName(other)) : l.paymentsPay(som(payNow)),
                    icon: other.isNotEmpty ? AppIcons.card : AppIcons.lock,
                    wrapLabel: true,
                    loading: s.busy,
                    onPressed: () {
                      if (other.isNotEmpty) notifier.selectProvider(other);
                      _pay(context, ref);
                    },
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _pay(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(checkoutProvider(planId).notifier).pay();
    } catch (e) {
      if (context.mounted) showErrorSnack(context, e);
    }
  }
}

/// Tanlangan provayder bilan sotib bo'lmadi (503/422/410; ro'yxat qayta
/// o'qiladi): sababi va keyingi qadam. Boshqa provayder yoqilgan bo'lsa —
/// "boshqa usul bilan to'lash mumkin" (asosiy tugma o'sha orqali to'laydi),
/// bo'lmasa — "keyinroq urining" va "Yordam". Telegram yo'li yo'q.
class _ProviderFailedNotice extends StatelessWidget {
  const _ProviderFailedNotice({required this.failed, required this.other});

  /// Ishlamagan provayder ('' — backend tanlagani).
  final String failed;

  /// Taklif qilinadigan boshqasi ('' — yo'q).
  final String other;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = failed.isEmpty ? l.paymentsProviderOffAny : l.paymentsProviderOff(providerName(failed));
    return Semantics(
      liveRegion: true,
      child: NoticeCard(
        icon: AppIcons.warning,
        tone: AppTone.danger,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(other.isNotEmpty ? l.paymentsProviderOffOther : l.paymentsProviderOffHelp),
            if (other.isEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => context.push(Routes.support),
                  icon: const Icon(AppIcons.support, size: 18),
                  label: Text(l.commonSupport),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Qoida havolasi — `MenuTile` ko'rinishida, lekin nomi "…"siz va so'z
/// o'rtasidan bo'linmaydi: tor ekran va katta matnda shrift kichrayadi.
class _RuleTile extends StatelessWidget {
  const _RuleTile({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                IconTile(icon: icon, size: 38),
                const SizedBox(width: 14),
                Expanded(
                  child: FitText(
                    title,
                    style: theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w500, color: cs.onSurface),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

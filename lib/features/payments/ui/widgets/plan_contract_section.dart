import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_contract.dart';
import 'package:tezkor_himoya_app/features/payments/logic/my_subscription_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/subscription_contract_controller.dart';
import 'package:tezkor_himoya_app/features/payments/ui/payments_text.dart';

/// "Mening tarifim" ichidagi shartnoma qismi (web `MyPlanCard`, 2026-11-23):
/// shartlar joriy davr uchun qayd etilgani; tarif o'zgargan bo'lsa — nima
/// o'zgarishi (narx va imkoniyatlar: eski → yangi) va ikki tugma:
/// «Yangi shartlarga roziman» (`renewal-consent`, faqat aniq bosilganda) va
/// «Yangilamaslik» (avtomatik yangilanish o'chadi, joriy davr eski shartlarda);
/// rozilik allaqachon berilgan bo'lsa — sanasi bilan bir qator; oxirida
/// qayd etilgan narxlar. Shartnoma o'qilmasa — hech narsa chizilmaydi.
class PlanContractSection extends ConsumerStatefulWidget {
  const PlanContractSection({super.key, required this.subscriptionId, required this.renewOff, this.onStopped});

  final String subscriptionId;

  /// Avtomatik yangilanish allaqachon o'chirilgan (rozilik so'ralmaydi).
  final bool renewOff;

  /// «Yangilamaslik» muvaffaqiyatli — karta yangilanish holatini o'zgartiradi.
  final VoidCallback? onStopped;

  @override
  ConsumerState<PlanContractSection> createState() => _PlanContractSectionState();
}

class _PlanContractSectionState extends ConsumerState<PlanContractSection> {
  bool _busy = false;
  bool _stopped = false;

  Future<void> _consent() async {
    final l = AppLocalizations.of(context);
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(subscriptionContractProvider(widget.subscriptionId).notifier).consent();
      if (mounted) showSnack(context, l.paymentsContractConsentDone);
    } catch (e) {
      if (mounted) showSnack(context, l.paymentsContractConsentFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stop() async {
    final l = AppLocalizations.of(context);
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(mySubscriptionProvider.notifier).setRenewal(false, fallbackSubscriptionId: widget.subscriptionId);
      if (!mounted) return;
      setState(() => _stopped = true);
      widget.onStopped?.call();
      showSnack(context, l.paymentsContractStopDone);
    } catch (e) {
      if (mounted) showSnack(context, l.paymentsContractStopFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final contract = ref.watch(subscriptionContractProvider(widget.subscriptionId)).value;
    if (contract == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4);
    final needsConsent = contract.termsChanged && !contract.consentGiven && !_stopped && !widget.renewOff;
    final agreed = contract.termsChanged && contract.consentGiven;
    final prices = contract.prices;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        Text(l.paymentsContractFixed, style: muted),
        if (needsConsent) ...[
          const SizedBox(height: 12),
          _ConsentBlock(contract: contract),
          // Tugmalar blok ostida — karta enida (uzun so'z ham sig'adi).
          const SizedBox(height: 12),
          WideButton(label: l.paymentsContractConsent, busy: _busy, onPressed: _busy ? null : _consent),
          const SizedBox(height: 8),
          // Bitta uzun so'z ("Yangilamaslik") tor ekran va katta matnda ham bo'linmasin — shrift kichrayadi.
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            onPressed: _busy ? null : _stop,
            child: FitText(
              l.paymentsContractStop,
              textAlign: TextAlign.center,
              style:
                  (theme.outlinedButtonTheme.style?.textStyle?.resolve(const <WidgetState>{}) ??
                          theme.textTheme.labelLarge!)
                      .copyWith(color: _busy ? null : cs.primary),
            ),
          ),
        ],
        if (agreed) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(AppIcons.sealCheckFill, size: 18, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  contract.consent?.at != null
                      ? l.paymentsContractAgreedOn(formatDate(contract.consent!.at))
                      : l.paymentsContractAgreed,
                  style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurface, height: 1.4),
                ),
              ),
            ],
          ),
        ],
        if (prices.isNotEmpty) ...[
          const SizedBox(height: 10),
          // Har davr narxi alohida bo'lak (sig'masa keyingi qatorga; "·" va raqam yolg'iz qolmaydi).
          Wrap(
            spacing: 14,
            runSpacing: 2,
            children: [
              for (final e in prices.entries)
                Text(
                  keepDigitsTogether('${contractPeriodLabel(l, e.key)}: ${formatSom(e.value, lang)}')
                      .replaceFirstMapped(RegExp(r'^(\d+) '), (m) => '${m[1]}\u00A0'),
                  style: muted,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Tarif shartlari o'zgardi: izoh va o'zgarishlar ro'yxati (tugmalar — blok ostida).
class _ConsentBlock extends StatelessWidget {
  const _ConsentBlock({required this.contract});

  final SubscriptionContract contract;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final prices = contract.priceChanges;
    final terms = contract.termChanges;
    final version = contract.next?.version;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.primary.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                l.paymentsContractChangedTitle,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l.paymentsContractChangedText,
              style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
            ),
            if (prices.isNotEmpty || terms.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                version != null ? l.paymentsContractNextVersion(version) : l.paymentsContractNextTerms,
                style: theme.textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              for (final c in prices)
                _ChangeRow(
                  label: l.paymentsContractPriceOf(contractPeriodLabel(l, c.period)),
                  before: formatSom(c.before, lang),
                  after: formatSom(c.after, lang),
                ),
              for (final c in terms)
                _ChangeRow(
                  label: featureLabel(l, c.key, ''),
                  before: contractTermText(l, c.before),
                  after: contractTermText(l, c.after),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// O'zgarish qatori: nomi, ostida eski (o'chirilgan) → yangi (qalin).
class _ChangeRow extends StatelessWidget {
  const _ChangeRow({required this.label, required this.before, required this.after});

  final String label;
  final String before;
  final String after;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 2,
            children: [
              Text(
                keepDigitsTogether(before),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              Icon(AppIcons.arrowForward, size: 14, color: cs.onSurfaceVariant),
              Text(
                keepDigitsTogether(after),
                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: cs.onSurface),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Davr nomi shartnoma narxi uchun (`monthly` → "Oylik"); noma'lum — "Narx".
String contractPeriodLabel(AppLocalizations l, String period) => switch (period) {
  'monthly' => l.paymentsPeriodMonthly,
  'six_month' => l.paymentsPeriodSixMonth,
  'yearly' => l.paymentsPeriodYearly,
  'prepaid_yearly' => l.paymentsPeriodPrepaidYearly,
  _ => l.paymentsContractPrice,
};

/// Imkoniyat sharti matni (web `term`): yo'q / mavjud emas, cheklovsiz,
/// "oyiga 100 ta", raqamsiz — "Cheklangan".
String contractTermText(AppLocalizations l, ContractEntitlement? e) {
  if (e == null || e.mode == 'unavailable') return l.paymentsContractTermUnavailable;
  if (e.mode == 'unlimited') return l.paymentsContractTermUnlimited;
  final limit = e.limit;
  if (limit == null) return l.paymentsContractTermLimited;
  final per = switch (e.resetPeriod) {
    'day' => l.paymentsContractPerDay,
    'week' => l.paymentsContractPerWeek,
    'month' => l.paymentsContractPerMonth,
    'billing_period' => l.paymentsContractPerBilling,
    'year' => l.paymentsContractPerYear,
    'rolling_30_days' => l.paymentsContractPer30Days,
    _ => l.paymentsContractPerOther,
  };
  return l.paymentsContractTermLimitedN(per, limit);
}

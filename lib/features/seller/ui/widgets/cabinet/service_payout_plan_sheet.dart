import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_payout_plan.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_payout_plan.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/order_money_section.dart';

/// Xizmatning to'lov rejasi oynasi (2026-12-03 MD §1.1): qabulda 40 %, keyin har bo'lim — foizi va qachon
/// o'tkazilishi; backend misol bersa — summalar ham.
Future<void> showServicePayoutPlan(BuildContext context, {required String serviceId}) =>
    showActionSheet<void>(context, builder: (_) => ServicePayoutPlanSheet(serviceId: serviceId));

class ServicePayoutPlanSheet extends ConsumerWidget {
  const ServicePayoutPlanSheet({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final plan = ref.watch(servicePayoutPlanProvider(serviceId));
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: TintedGlyph(icon: AppIcons.coins, size: 56, color: cs.primary),
          ),
          const SizedBox(height: 10),
          Semantics(
            header: true,
            child: FitText(l.orderMoneyPlanTitle, textAlign: TextAlign.center, style: SheetTitle.styleOf(theme)),
          ),
          const SizedBox(height: 4),
          Text(
            l.orderMoneyPlanLead,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: plan.when(
                loading: () =>
                    const Column(children: [Skeleton(height: 56), SizedBox(height: 10), Skeleton(height: 56)]),
                error: (e, _) =>
                    ErrorView(error: e, onRetry: () => ref.invalidate(servicePayoutPlanProvider(serviceId))),
                data: (p) => _Plan(plan: p),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Plan extends StatelessWidget {
  const _Plan({required this.plan});

  final ServicePayoutPlan plan;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    String share(num percent, String key) {
      final pct = moneyPercent(percent);
      final amount = plan.amounts[key];
      return amount == null || amount <= 0
          ? l.orderMoneyShare(pct)
          : l.orderMoneyShareWith(pct, formatSom(amount, lang));
    }

    final price = plan.examplePrice;
    final commission = plan.commissionPercent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Row(
          key: const ValueKey('plan-acceptance'),
          icon: AppIcons.successFill,
          title: '${l.orderMoneyPlanAccept} · ${share(plan.acceptancePercent, ServicePayoutPlan.acceptanceKey)}',
          when: l.orderMoneyPlanAcceptWhen,
        ),
        for (final s in plan.sections)
          _Row(
            // Bo'lim kaliti "acceptance" bo'lsa ham qabul qatori bilan to'qnashmaydi.
            key: ValueKey(s.key == ServicePayoutPlan.acceptanceKey ? 'plan-section-acceptance' : 'plan-${s.key}'),
            icon: s.delayed ? AppIcons.wallet : AppIcons.coins,
            title:
                '${s.title.isNotEmpty ? serverText(context, s.title) : l.orderMoneySectionUntitled} · ${share(s.percent, s.key)}',
            when: s.delayed ? l.orderMoneyPlanDelayedWhen : l.orderMoneyPlanSectionWhen,
          ),
        if (price != null && price > 0 && commission != null)
          MoneyNote(text: l.orderMoneyPlanExample(formatSom(price, lang), moneyPercent(commission))),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({super.key, required this.icon, required this.title, required this.when});

  final IconData icon;
  final String title;
  final String when;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: TintedGlyph(icon: icon, size: 22, color: cs.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.3)),
                const SizedBox(height: 2),
                Text(when, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

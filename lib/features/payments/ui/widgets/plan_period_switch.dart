import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/glass_segments.dart';
import 'package:tezkor_himoya_app/core/widgets/app_switch.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/ui/plans_motion.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_pill.dart';

/// Tarif muddati (tariflar vitrinasi, 2026-11-20): shisha tanlagichda
/// [terms] oylari (AI — 1 oy / 6 oy / 1 yil, "Shaxsiy advokat" va boshqalar —
/// 6 oy / 1 yil); "1 yil" yonida ko'k chegirma ([yearBadge]). 1 yil
/// tanlansa — "Yilni oldindan to'lash" ([upfrontBadge] bilan) almashtirgichi
/// (`prepaid_yearly`).
class PlanPeriodSwitch extends StatelessWidget {
  const PlanPeriodSwitch({
    super.key,
    required this.terms,
    required this.period,
    required this.onChanged,
    this.yearBadge,
    this.upfrontBadge,
  });

  final List<int> terms;
  final BillingPeriod period;
  final ValueChanged<BillingPeriod> onChanged;
  final String? yearBadge;
  final String? upfrontBadge;

  static BillingPeriod _of(int months, {bool upfront = false}) => switch (months) {
    6 => BillingPeriod.sixMonth,
    12 => upfront ? BillingPeriod.prepaidYearly : BillingPeriod.yearly,
    _ => BillingPeriod.monthly,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    final months = period.months;
    final index = terms.indexOf(months).clamp(0, terms.length - 1);
    final reduce = plansStill(context);
    Widget sized(Widget child) => reduce
        ? child
        : AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: child,
          );
    final year = terms.indexOf(12);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: SizedBox(
            width: math.min(width - 32, (terms.length == 2 ? 236.0 : 320.0) * scale),
            child: GlassSegments(
              labels: [
                for (final t in terms)
                  switch (t) {
                    1 => l.paymentsTerm1,
                    6 => l.paymentsTerm6,
                    _ => l.paymentsTerm12,
                  },
              ],
              selected: index,
              badges: {if (year >= 0 && yearBadge != null) year: yearBadge!},
              semanticLabel: l.paymentsTerm,
              onChanged: (i) => onChanged(_of(terms[i])),
            ),
          ),
        ),
        // "Harakatni kamaytirish"da AnimatedSize yo'q (nol davomiylikda u o'z joylashuvi ichida qayta chiziladi).
        sized(
          months == 12
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: _UpfrontRow(
                    on: period == BillingPeriod.prepaidYearly,
                    badge: upfrontBadge,
                    onChanged: (v) => onChanged(_of(12, upfront: v)),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// "Yilni oldindan to'lash" — butun qator bosiladi (almashtirgich ham).
class _UpfrontRow extends StatelessWidget {
  const _UpfrontRow({required this.on, required this.onChanged, this.badge});

  final bool on;
  final String? badge;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final white = cs.onPrimary;
    return MergeSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => onChanged(!on),
          child: Ink(
            decoration: BoxDecoration(
              color: white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: white.withValues(alpha: 0.1)),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: FitText(
                        l.paymentsUpfront,
                        style: TextStyle(fontFamily: AppText.body, fontSize: 14.5, color: white),
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      PlanPill(label: badge!, fill: AppColors.brandBlue, foreground: white),
                    ],
                    const SizedBox(width: 6),
                    AppSwitch(value: on, onChanged: onChanged),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';
import 'package:tezkor_himoya_app/features/payments/ui/payments_text.dart';
import 'package:tezkor_himoya_app/features/payments/ui/plans_motion.dart';

/// "{tarif} tarifiga nimalar kiradi": ko'rinib turgan kartadagi tarifning
/// backend imkoniyatlari to'liq (ilova yozuvida — [planFeaturesOf]). Karta
/// almashsa ro'yxat yumshoq almashadi. Uzun so'z bo'linmaydi — shrift biroz
/// kichrayadi.
class PlanIncludes extends StatelessWidget {
  const PlanIncludes({super.key, required this.plan});

  final SubscriptionPlan plan;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final white = cs.onPrimary;
    final items = planFeaturesOf(l, plan);
    final reduce = plansStill(context);
    final duration = reduce ? Duration.zero : const Duration(milliseconds: 260);
    if (items.isEmpty) return const SizedBox.shrink();
    // "Harakatni kamaytirish"da AnimatedSize yo'q (nol davomiylikda u o'z joylashuvi ichida qayta chiziladi).
    Widget sized(Widget child) => reduce
        ? child
        : AnimatedSize(duration: duration, curve: Curves.easeOutCubic, alignment: Alignment.topCenter, child: child);
    return sized(
      AnimatedSwitcher(
        duration: duration,
        layoutBuilder: (now, before) => Stack(alignment: Alignment.topCenter, children: [...before, ?now]),
        child: Padding(
          key: ValueKey(plan.id),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l.paymentsIncludesTitle(planNameOf(l, plan)),
                  style: TextStyle(
                    fontFamily: AppText.display,
                    fontSize: 19,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: white,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              for (final f in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(top: 1),
                        decoration: const BoxDecoration(color: AppColors.brandBlue, shape: BoxShape.circle),
                        child: Icon(AppIcons.check, size: 13, color: white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FitText(
                          f,
                          style: TextStyle(
                            fontFamily: AppText.body,
                            fontSize: 15,
                            height: 1.4,
                            color: white.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

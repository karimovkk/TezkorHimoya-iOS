import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';

/// "Qanday ishlaydi": uch qadam — raqamli doiralar ingichka chiziq bilan
/// ulangan. [steps] va [sub] berilmasa — mijoz matnlari; [oneTone] — oxirgi
/// qadam ham brend ko'kida (advokat/yurist: bitta ko'k, boshqa rang yo'q).
class ReferralStepsCard extends StatelessWidget {
  const ReferralStepsCard({super.key, this.sub, this.steps, this.oneTone = false});

  final String? sub;
  final List<String>? steps;
  final bool oneTone;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final steps = this.steps ?? [l.profileReferralsStep1, l.profileReferralsStep2, l.profileReferralsStep3];
    final lastFill = oneTone ? cs.primary : cs.tertiary;
    final lastInk = oneTone ? cs.onPrimary : cs.onTertiary;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      // Qadam matnlari IntrinsicHeight ichida (FitText ishlatib bo'lmaydi): eng uzun so'z sig'adigan
      // umumiy shrift o'lchami oldindan hisoblanadi — so'z bo'linmaydi.
      child: LayoutBuilder(
        builder: (context, box) {
          final base = theme.textTheme.bodyMedium!;
          var k = 1.0;
          for (final step in steps) {
            final fit = FitText.fit(
              step,
              base,
              scaler: MediaQuery.textScalerOf(context),
              direction: Directionality.of(context),
              maxWidth: box.maxWidth - 28 - 12,
            );
            if (fit.scale < k) k = fit.scale;
          }
          final stepStyle = FitText.scaled(base, k);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                sub ?? l.profileReferralsHowSub,
                style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              for (final (i, step) in steps.indexed)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == steps.length - 1 ? lastFill : cs.primary.withValues(alpha: 0.1),
                            ),
                            child: Text(
                              '${i + 1}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: i == steps.length - 1 ? lastInk : cs.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (i < steps.length - 1)
                            Expanded(
                              child: Container(
                                width: 2,
                                margin: const EdgeInsets.symmetric(vertical: 3),
                                decoration: BoxDecoration(
                                  color: cs.primary.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 4, bottom: i < steps.length - 1 ? 22 : 4),
                          child: Text(step, style: stepStyle),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

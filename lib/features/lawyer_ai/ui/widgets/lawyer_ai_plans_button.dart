import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/cabinet_trial.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';

/// TH AI sarlavhasidagi tariflar tugmasi (toj). Bepul davr davom etsa (kabinetdagi `trial`, MD 2026-11-26 §6) —
/// tojli kichik shisha kapsula «👑 29 kun» (oxirgi kunda «bugun»): qolgan vaqt o'z joyida — AI'ning o'zida
/// (2026-11-28, egasi: bosh sahifadagi "TH AI bepul davri: 29 kun qoldi" yozuvi g'alati). Bosilsa — TH AI
/// tariflari. Ekran o'quvchida to'liq gap ("TH AI bepul davri: 29 kun qoldi"). Teginish maydoni ≥ 48 pt.
class LawyerAiPlansButton extends ConsumerWidget {
  const LawyerAiPlansButton({super.key, required this.color, this.now});

  final Color color;

  /// Testlar uchun soat.
  final DateTime? now;

  static const pillKey = ValueKey('lawyer-ai-trial-pill');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final trial = ref.watch(sessionProvider.select((s) => CabinetTrial.tryParse(s.seller?.raw['trial'])));
    void open() => context.push(Routes.plansAi);
    final t = now ?? DateTime.now();
    final days = trial != null && trial.runningAt(t) ? trial.daysLeftAt(t) : null;
    if (days == null) {
      return IconButton(
        tooltip: l.lawyerAiPlans,
        icon: Icon(AppIcons.premium, color: color),
        onPressed: open,
      );
    }
    final short = days <= 0 ? l.lawyerAiTrialPillToday : l.lawyerAiTrialPill(days);
    final full = days <= 0 ? l.sellerHomeTrialToday : l.sellerHomeTrialDays(days);
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: full,
      excludeSemantics: true,
      child: Tooltip(
        message: full,
        child: InkWell(
          key: pillKey,
          onTap: open,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Center(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: StadiumBorder(side: BorderSide(color: color.withValues(alpha: 0.28))),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(AppIcons.premium, size: 17, color: color),
                      const SizedBox(width: 6),
                      MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.3,
                        child: Text(
                          short,
                          maxLines: 1,
                          softWrap: false,
                          style: theme.textTheme.labelLarge!.copyWith(
                            color: color,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

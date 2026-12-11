import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/status_chip.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/referral_info.dart';
import 'package:tezkor_himoya_app/features/profile/logic/referral_controller.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/motion.dart';

/// Taklif statistikasi (taklif qilingan, qo'shilgan va — backend bersa —
/// bonus) va chegirma tomon jarayon (bo'laklangan chiziq, yumshoq to'ladi).
/// Chegirmani backend o'zi qo'llaydi — bu yerda faqat ko'rsatiladi. Bonus
/// balansi 2026-11-21 dan kelmaydi — u holda ikki son.
class ReferralStatsCard extends StatelessWidget {
  const ReferralStatsCard({super.key, required this.info});

  final ReferralInfo info;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final g = referralGoal(info);
    final divider = SizedBox(height: 36, child: VerticalDivider(width: 1, thickness: 1, color: cs.outlineVariant));

    Widget stat(String value, String label, Color color) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Row(
            children: [
              stat('${info.invited}', l.profileReferralsInvited, cs.onSurface),
              divider,
              stat('${info.joined}', l.profileReferralsJoined, cs.primary),
              if (info.rewardBalance case final reward?) ...[
                divider,
                stat(formatAmount(reward), l.profileReferralsReward, cs.primary),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconTile(icon: AppIcons.percent, size: 40, color: cs.tertiary, selected: info.discountUnlocked),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.profileReferralsGoalTitle, style: theme.textTheme.titleSmall),
                        if (!info.discountUnlocked) ...[
                          const SizedBox(height: 2),
                          Text(
                            l.profileReferralsGoalMeta(g.joined, g.goal),
                            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (info.discountUnlocked)
                    StatusChip(label: l.profileReferralsGoalOn(g.percent), tone: AppTone.success),
                ],
              ),
              const SizedBox(height: 14),
              _GoalBar(goal: g.goal, done: info.discountUnlocked ? g.goal : g.joined),
              const SizedBox(height: 10),
              Text(
                info.discountUnlocked
                    ? l.profileReferralsDiscountActive(g.percent)
                    : l.profileReferralsDiscountProgress(g.remaining, g.percent),
                style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Maqsad chizig'i: maqsad kichik bo'lsa (≤ 10) — har do'st uchun bitta
/// bo'lak, aks holda yaxlit chiziq. Ochilganda yumshoq to'ladi.
class _GoalBar extends StatelessWidget {
  const _GoalBar({required this.goal, required this.done});

  final int goal;
  final int done;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Bitta brend ko'ki (foydalanuvchi talabi: rang-barang bo'lmasin).
    final track = cs.primary.withValues(alpha: 0.14);
    final fill = cs.primary;
    final ratio = goal <= 0 ? 0.0 : (done / goal).clamp(0.0, 1.0);

    Widget bar(double value) => ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 8,
        child: ColoredBox(
          color: track,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value,
            heightFactor: 1,
            child: ColoredBox(color: fill),
          ),
        ),
      ),
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: ratio),
      duration: motionOf(context, const Duration(milliseconds: 700)),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        if (goal > 10) return bar(t);
        // Har bo'lak o'z ulushida to'ladi (chapdan o'ngga).
        return Row(
          children: [
            for (var i = 0; i < goal; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(child: bar((t * goal - i).clamp(0.0, 1.0))),
            ],
          ],
        );
      },
    );
  }
}

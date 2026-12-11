import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';

import 'package:tezkor_himoya_app/features/profile/logic/referral_controller.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/motion.dart';

/// Advokat/yurist uchun komissiya zinapoyasi (web `ReferralProgress`,
/// 2026-11-23): joriy komissiya, keyingi pog'onagacha qancha hamkasb qoldi
/// (to'lib boradigan chiziq) va to'rt pog'ona — 18% → 16% (5) → 15% (10) →
/// 13% (20). O'tilgan pog'onalar ko'k "✓", hozirgisi qalin. Faqat ko'k va
/// kulrang; raqamli plitkalar yo'q.
class ReferralCommissionCard extends StatelessWidget {
  const ReferralCommissionCard({super.key, required this.joined, required this.invited});

  /// Qo'shilgan (faol) hamkasblar.
  final int joined;
  final int invited;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final c = sellerCommission(joined);
    final next = c.nextPct;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4);
    final steps = <({int? at, int pct})>[
      (at: null, pct: sellerCommissionBase),
      for (final t in sellerCommissionTiers) (at: t.joined, pct: t.pct),
    ];
    final ratio = c.goal <= 0 ? 1.0 : (joined / c.goal).clamp(0.0, 1.0);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconTile(icon: AppIcons.percent, size: 40, selected: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.profileReferralsCommissionTitle, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      l.profileReferralsCommissionNow(c.current),
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: cs.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            next == null
                ? l.profileReferralsCommissionMax(c.current)
                : l.profileReferralsCommissionProgress(joined, c.remaining, next),
            style: muted,
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio),
            duration: motionOf(context, const Duration(milliseconds: 700)),
            curve: Curves.easeOutCubic,
            builder: (context, t, _) => ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: SizedBox(
                height: 8,
                child: ColoredBox(
                  color: cs.primary.withValues(alpha: 0.14),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: t,
                    heightFactor: 1,
                    child: ColoredBox(color: cs.primary),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final s in steps)
            _Step(
              label: s.at == null ? l.profileReferralsCommissionStart : l.profileReferralsCommissionAt(s.at!),
              pct: s.pct,
              reached: s.at == null || joined >= s.at!,
              current: s.pct == c.current,
            ),
          const SizedBox(height: 4),
          Text(l.profileReferralsCommissionNote, style: muted),
        ],
      ),
    );
  }
}

/// Zinapoya pog'onasi: chapda doira (o'tilgan — ko'k "✓"), nomi va foizi.
class _Step extends StatelessWidget {
  const _Step({required this.label, required this.pct, required this.reached, required this.current});

  final String label;
  final int pct;
  final bool reached;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = reached ? cs.primary : cs.onSurfaceVariant;
    return Semantics(
      selected: current,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: reached ? cs.primary : null,
                border: reached ? null : Border.all(color: cs.outlineVariant, width: 1.5),
              ),
              child: reached ? Icon(AppIcons.check, size: 14, color: cs.onPrimary) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FitText(
                label,
                style: theme.textTheme.bodyMedium!.copyWith(
                  fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                  color: reached ? cs.onSurface : cs.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$pct%',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

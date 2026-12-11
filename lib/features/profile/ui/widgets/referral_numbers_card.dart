import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/referral_info.dart';

/// Advokat/yurist uchun taklif natijalari — oddiy qatorlar (raqamli
/// plitkalar emas, seller v3 qoidasi): taklif qilinganlar, qo'shilganlar va
/// mukofot (faqat backend bersa — 2026-11-21 dan kelmaydi). Qiymat qator
/// oxirida, qalin; nom yoniga sig'masa — nom ostida.
class ReferralNumbersCard extends StatelessWidget {
  const ReferralNumbersCard({super.key, required this.info});

  final ReferralInfo info;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).toString();
    final rows = [
      (AppIcons.personAdd, l.profileReferralsInvitedColleagues, '${info.invited}'),
      (AppIcons.people, l.profileReferralsJoinedColleagues, '${info.joined}'),
      if (info.rewardBalance case final reward?) (AppIcons.gift, l.profileReferralsRewardRow, formatSom(reward, lang)),
    ];
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: 68, color: cs.outlineVariant.withValues(alpha: 0.6)),
            _NumberRow(icon: r.$1, title: r.$2, value: r.$3),
          ],
        ],
      ),
    );
  }
}

class _NumberRow extends StatelessWidget {
  const _NumberRow({required this.icon, required this.title, required this.value});

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final titleStyle = theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500, color: cs.onSurface);
    final valueStyle = theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);
    // Raqam guruhlari bo'linmaydi (valyuta oldidan esa o'ralishi mumkin).
    final shown = value.replaceAllMapped(RegExp(r'(\d) (?=\d)'), (m) => '${m[1]}\u00A0');
    return Semantics(
      label: '$title: $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: LayoutBuilder(
          builder: (context, box) {
            final scaler = MediaQuery.textScalerOf(context);
            double widthOf(String s, TextStyle? style) {
              final p = TextPainter(
                text: TextSpan(text: s, style: style),
                textDirection: Directionality.of(context),
                textScaler: scaler,
                maxLines: 1,
              )..layout();
              final w = p.width;
              p.dispose();
              return w;
            }

            final side = box.maxWidth - 38 - 14;
            final inline = widthOf(title, titleStyle) + 12 + widthOf(shown, valueStyle) <= side;
            final texts = inline
                ? Row(
                    children: [
                      Expanded(child: Text(title, style: titleStyle)),
                      const SizedBox(width: 12),
                      Text(shown, style: valueStyle),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FitText(title, style: titleStyle!),
                      const SizedBox(height: 2),
                      Text(shown, style: valueStyle),
                    ],
                  );
            return Row(
              children: [
                IconTile(icon: icon, size: 38),
                const SizedBox(width: 14),
                Expanded(child: texts),
              ],
            );
          },
        ),
      ),
    );
  }
}

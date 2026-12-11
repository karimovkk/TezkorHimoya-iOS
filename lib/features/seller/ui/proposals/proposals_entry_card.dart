import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';

import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';
import 'package:tezkor_himoya_app/features/seller/logic/proposals/proposals_controller.dart';

/// Xizmatlarim ro'yxati oxirida «Xizmat taklif qilish» kartasi (2026-12-03 MD §3.1) → «Xizmat takliflarim». Backend
/// takliflarni bilmasa (eski backend, tasdiqlanmagan hisob) — chizilmaydi.
class ProposalsEntryCard extends ConsumerWidget {
  const ProposalsEntryCard({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(proposalEligibilityProvider(ProposalKind.newService)).value == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: padding,
      child: Semantics(
        button: true,
        child: PressScale(
          child: AppCard(
            key: const ValueKey('proposals-entry'),
            onTap: () => openRoute(context, Routes.sellerProposals),
            // Nomning eng uzun so'zi glif yonida sig'masa (tor ekran, katta matn) — glif matn ustiga o'tadi.
            child: LayoutBuilder(
              builder: (context, c) {
                final titleStyle = theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);
                final texts = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.sellerProposalsEntryTitle, style: titleStyle),
                    const SizedBox(height: 2),
                    Text(
                      l.sellerProposalsEntryText,
                      style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                );
                final chevron = Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant);
                const glyph = IconTile(icon: AppIcons.duoLightbulb, size: 44);
                final side =
                    _longestWord(context, l.sellerProposalsEntryTitle, titleStyle) <= c.maxWidth - 44 - 14 - 26;
                final line = Row(
                  children: [
                    if (side) ...[glyph, const SizedBox(width: 14)],
                    Expanded(child: texts),
                    const SizedBox(width: 8),
                    chevron,
                  ],
                );
                if (side) return line;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [glyph, const SizedBox(height: 8), line],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Matndagi eng uzun so'zning eni (tizim matni kattaligi bilan).
double _longestWord(BuildContext context, String text, TextStyle? style) {
  var widest = 0.0;
  for (final word in text.split(RegExp(r'\s+'))) {
    final p = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    if (p.width > widest) widest = p.width;
    p.dispose();
  }
  return widest;
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

import 'package:tezkor_himoya_app/features/seller/data/proposals/author_share.dart';
import 'package:tezkor_himoya_app/features/seller/logic/proposals/proposals_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/order_money_section.dart' show moneyPercent;

/// «Muallif ulushi» (2026-12-03 MD §6): taklif qilib qabul qilingan har xizmatingiz uchun — nom, ulush foizi,
/// jarayon chizig'i va ikki shart (xizmatni yoqqan advokatlar, sotuvlar). Backend bermasa — chizilmaydi.
class AuthorShareSection extends ConsumerWidget {
  const AuthorShareSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(authorShareProvider).value;
    if (items == null || items.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l.sellerProposalsAuthorTitle,
              style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 10),
          for (final (i, p) in items.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            AuthorShareTile(key: ValueKey('author-share-${p.serviceId}-$i'), progress: p),
          ],
        ],
      ),
    );
  }
}

class AuthorShareTile extends StatelessWidget {
  const AuthorShareTile({super.key, required this.progress});

  final AuthorShareProgress progress;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final p = progress;
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final state = p.activated
        ? l.sellerProposalsAuthorActive(moneyPercent(p.percent))
        : p.thresholdsMet
        ? l.sellerProposalsAuthorReady
        : l.sellerProposalsAuthorWaiting(moneyPercent(p.percent));
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TintedGlyph(icon: p.activated ? AppIcons.sealCheckFill : AppIcons.lightbulb, size: 22, color: cs.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.title.isEmpty ? l.sellerProposalsAuthorService : serverText(context, p.title),
                      style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700, height: 1.3),
                    ),
                    const SizedBox(height: 2),
                    Text(state, style: muted.copyWith(color: p.activated ? cs.primary : cs.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: p.activated ? 1 : p.progress),
            duration: motionDurationOf(context, const Duration(milliseconds: 700)),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 6,
                color: cs.primary,
                backgroundColor: cs.onSurface.withValues(alpha: 0.08),
              ),
            ),
          ),
          if (!p.activated) ...[
            const SizedBox(height: 8),
            FitText(l.sellerProposalsAuthorSellers(p.enabledSellers, p.enabledSellersRequired), style: muted),
            FitText(l.sellerProposalsAuthorSales(p.sales, p.salesRequired), style: muted),
          ],
        ],
      ),
    );
  }
}

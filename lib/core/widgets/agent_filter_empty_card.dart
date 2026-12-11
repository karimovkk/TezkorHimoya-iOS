import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/app_icons.dart';
import 'app_button.dart';
import 'app_card.dart';
import 'fade_slide_in.dart';
import 'icon_badge.dart';

/// Agent (yoki havola) qo'ygan filtrga hech narsa mos kelmadi: glifli karta — qidirayotgan lupa, "Filtrga mos hech
/// narsa topilmadi", izoh va bitta «Hammasini ko'rsatish» ([onShowAll] — filtrlar olinadi). Yolg'iz matn yo'q.
class AgentFilterEmptyCard extends StatelessWidget {
  const AgentFilterEmptyCard({super.key, required this.onShowAll});

  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return FadeSlideIn(
      child: AppCard(
        key: const ValueKey('agent-filter-empty'),
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: IconBadge(icon: AppIcons.duoSearch, size: 64)),
            const SizedBox(height: 12),
            Text(
              l.agentFilterEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              l.agentFilterEmptyText,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.35),
            ),
            const SizedBox(height: 16),
            AppButton(
              key: const ValueKey('agent-filter-show-all'),
              label: l.agentFilterShowAll,
              kind: AppButtonKind.tonal,
              onPressed: onShowAll,
            ),
          ],
        ),
      ),
    );
  }
}

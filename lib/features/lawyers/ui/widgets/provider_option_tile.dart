import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';

import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_style.dart';

/// To'lov usuli varianti (radio karta): belgi, nom, izoh va o'ngda
/// tanlov doirasi. Tanlanganda ko'k chegara va och ko'k fon (silliq).
class ProviderOptionTile extends StatelessWidget {
  const ProviderOptionTile({
    super.key,
    required this.title,
    required this.hint,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String hint;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(16);
    final idle = dark ? cs.surfaceContainer : cs.surfaceContainerLow;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: AnimatedContainer(
        duration: motionOf(context),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? cs.primary.withValues(alpha: dark ? 0.16 : 0.06) : idle,
          borderRadius: radius,
          border: Border.all(color: selected ? cs.primary : cs.outlineVariant, width: 1.5),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
              child: Row(
                children: [
                  IconTile(icon: icon, size: 40, selected: selected),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleSmall),
                        if (hint.isNotEmpty)
                          Text(hint, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedSwitcher(
                    duration: motionOf(context),
                    child: Icon(
                      selected ? AppIcons.radioOn : AppIcons.radioOff,
                      key: ValueKey(selected),
                      size: 22,
                      color: selected ? cs.primary : cs.outline,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/purchase_input.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_labels.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_style.dart';

/// Bog'lanish usuli: chat / audio / video — yonma-yon uchta belgili tugma.
class ChannelSelector extends StatelessWidget {
  const ChannelSelector({super.key, required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  static IconData _icon(String channel) => switch (channel) {
    'audio' => AppIcons.call,
    'video' => AppIcons.video,
    _ => AppIcons.chat,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final idle = dark ? cs.surfaceContainerHigh : cs.surfaceContainer;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final c in PurchaseInput.channels) ...[
          if (c != PurchaseInput.channels.first) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              inMutuallyExclusiveGroup: true,
              checked: selected == c,
              button: true,
              child: AnimatedContainer(
                duration: motionOf(context),
                curve: Curves.easeOut,
                constraints: const BoxConstraints(minHeight: 84),
                decoration: BoxDecoration(
                  color: selected == c ? cs.primary.withValues(alpha: dark ? 0.16 : 0.06) : idle,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: selected == c ? cs.primary : idle, width: 1.5),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onChanged(c),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(6, 14, 6, 12),
                      child: Column(
                        children: [
                          Icon(_icon(c), size: 24, color: selected == c ? cs.primary : cs.onSurfaceVariant),
                          const SizedBox(height: 6),
                          Text(
                            channelLabel(l, c),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: selected == c ? cs.primary : cs.onSurface,
                              height: 1.2,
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
        ],
      ],
    );
  }
}

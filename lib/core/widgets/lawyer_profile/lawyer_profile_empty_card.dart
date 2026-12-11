import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';

/// Bo'lim bo'sh (xizmat yoki sharh yo'q): jonli holat belgisi ([IconBadge]),
/// sarlavha va ixtiyoriy izoh — yolg'iz kulrang matn emas.
class LawyerProfileEmptyCard extends StatelessWidget {
  const LawyerProfileEmptyCard({super.key, required this.icon, required this.title, this.text = ''});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return AppCard(
      child: Row(
        children: [
          IconBadge(icon: icon, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                if (text.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(text, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

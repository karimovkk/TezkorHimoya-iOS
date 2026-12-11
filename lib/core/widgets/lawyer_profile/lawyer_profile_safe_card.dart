import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/balanced_text.dart';

/// "Xavfsiz xarid" eslatmasi (mutaxassis profili): fonsiz qalqon belgisi va
/// uchta kafolat — bitta brend ko'kida.
class LawyerProfileSafeCard extends StatelessWidget {
  const LawyerProfileSafeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconTile(icon: AppIcons.shieldCheck, size: 42),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    l.lawyersSafeTitle,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 4),
                for (final t in [l.lawyersSafe1, l.lawyersSafe2, l.lawyersSafe3])
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(AppIcons.check, size: 15, color: cs.primary),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: BalancedText(
                            t,
                            textAlign: TextAlign.start,
                            minScale: 0.8,
                            style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

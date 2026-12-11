import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';

import '../lawyer_assist_models.dart';
import 'assist_labels.dart';

/// Yozuv qatori: holat belgisi, nom (backend yasagan "sana - mijoz - sarlavha"), sana · davomiylik · manba va
/// holat yozuvi. Matn tayyorlanayotgan bo'lsa belgi o'rnida aylana.
class RecordingTile extends StatelessWidget {
  const RecordingTile({super.key, required this.recording, required this.onTap});

  final LawyerRecording recording;
  final VoidCallback onTap;

  /// "12.03.2026, 14:05 · 12 daq. · Qo'ng'iroq".
  static String metaOf(AppLocalizations l, LawyerRecording r) => [
    if (r.when != null) formatDateTime(r.when),
    if (r.duration case final d?) l.lawyerAssistRecMinutes(d.inSeconds < 60 ? 1 : (d.inSeconds / 60).round()),
    if (r.fromCall) l.lawyerAssistRecFromCall,
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final r = recording;
    final failed = r.status == RecordingStatus.failed;
    final accent = failed ? cs.error : cs.primary;
    final meta = metaOf(l, r);
    return AppCard(
      key: ValueKey('recording-${r.id}'),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox.square(
            dimension: 28,
            child: Center(
              child: r.status.working
                  ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: accent))
                  : Icon(AssistLabels.statusIcon(r.status), size: 24, color: accent),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.name, style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700, height: 1.3)),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(meta, style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant)),
                ],
                const SizedBox(height: 6),
                Text(
                  AssistLabels.status(l, r.status),
                  style: theme.textTheme.labelMedium!.copyWith(color: accent, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

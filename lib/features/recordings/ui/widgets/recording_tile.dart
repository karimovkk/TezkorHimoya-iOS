import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/recording/meeting_recording.dart';
import 'package:tezkor_himoya_app/core/recording/rec_meta_text.dart';
import 'package:tezkor_himoya_app/core/recording/recording_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/status_chip.dart';
import 'package:tezkor_himoya_app/features/recordings/logic/recording_upload_rules.dart';

/// Bitta yozuv: fonsiz to'lqin belgisi, nom (kesilmaydi), "14:05 · 01:23 ·
/// 2.5 MB", kim rozi bo'lgan / ruxsat bergan / xabardor qilingan, qo'ng'iroq
/// yozuvining Tezkor Himoyaga yuborilish holati ([RecUploadRules]), "Tiklangan"
/// (kulrang) va o'ngda 48 pt "Tinglash" tugmasi. Karta bosilsa — amallar.
class RecordingTile extends StatelessWidget {
  const RecordingTile({
    super.key,
    required this.recording,
    required this.onTap,
    required this.onPlay,
    this.uploading = false,
    this.onRetryUpload,
    this.onTranscript,
  });

  final MeetingRecording recording;
  final VoidCallback onTap;
  final VoidCallback onPlay;

  /// Tezkor Himoyaga yuklanmoqda (2026-12-03 MD §3.1).
  final bool uploading;

  /// Yuklanmagan bo'lsa — «Qayta urinish».
  final VoidCallback? onRetryUpload;

  /// Yuklangan qo'ng'iroq yozuvining matni (faqat advokat/yurist) — «Matnini ko'rish».
  final VoidCallback? onTranscript;

  /// Ro'yxatdagi nom ('' — "Uchrashuv").
  static String titleOf(AppLocalizations l, MeetingRecording r) =>
      r.title.trim().isNotEmpty ? r.title.trim() : l.recordingsUntitled;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final text = theme.textTheme;
    final r = recording;
    final muted = text.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final meta = [formatTime(r.createdAt), RecordingText.duration(r.durationMs), RecordingText.size(r.sizeBytes)];
    // Ismi noma'lum ishtirokchi ham ro'yxatda qoladi ("Kimdir"; id yon faylda).
    String join(List<String> list) => list.map((n) => n.trim().isNotEmpty ? n.trim() : l.callsSomeone).join(', ');
    final names = join(r.consentBy);
    final consent = names.isEmpty
        ? null
        : r.role == RecorderRole.client
        ? l.recordingsAllowedBy(names)
        : l.recordingsConsentBy(names);
    final notified = r.notified.isEmpty ? null : l.recordingsNotified(join(r.notified));
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 2),
        Text(titleOf(l, r), style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 3),
        RecMetaText(meta, style: muted?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
        if (consent != null) ...[const SizedBox(height: 2), Text(consent, style: muted)],
        if (notified != null) ...[const SizedBox(height: 2), Text(notified, style: muted)],
        ..._upload(context, l, r, muted),
        if (r.recovered) ...[
          const SizedBox(height: 6),
          StatusChip(label: l.recordingsRecovered, tone: AppTone.neutral, wrap: true),
        ],
      ],
    );
    final play = _PlayButton(label: l.recordingsPlay, onPressed: onPlay);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      child: LayoutBuilder(
        builder: (context, c) {
          // Tor joyda (katta matn): matn butun enida, "Tinglash" ostida o'ngda.
          final textWidth = c.maxWidth - 44 - 8 - 4 - 48;
          final compact = textWidth < 12 * MediaQuery.textScalerOf(context).scale(14);
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: details),
                const SizedBox(height: 6),
                Align(alignment: AlignmentDirectional.centerEnd, child: play),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconTile(icon: AppIcons.waveform, size: 44),
              const SizedBox(width: 8),
              Expanded(child: details),
              const SizedBox(width: 4),
              play,
            ],
          );
        },
      ),
    );
  }
}

extension on RecordingTile {
  /// Yuborish holati: yuborilmoqda / yuborildi (advokatda «Matnini ko'rish»; mijozga matn va'da qilinmaydi — u matnni
  /// ko'rmaydi, MD §3.2) / yuborilmadi («Qayta urinish») / juda katta / juda uzun / qabul qilinmadi (sababi bilan).
  List<Widget> _upload(BuildContext context, AppLocalizations l, MeetingRecording r, TextStyle? muted) {
    if (!RecUploadRules.showsStatus(r, uploading: uploading)) return const [];
    final cs = Theme.of(context).colorScheme;
    Widget line(IconData icon, String text, Color color) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text, style: muted?.copyWith(color: color)),
          ),
        ],
      ),
    );
    Widget link(String label, VoidCallback onPressed, Key key) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        key: key,
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
    if (uploading) return [line(AppIcons.upload, l.recordingsUploading, cs.onSurfaceVariant)];
    Widget refused(String text) => line(AppIcons.warning, text, cs.error);
    return switch (r.upload) {
      RecUpload.uploaded => [
        line(
          AppIcons.successFill,
          r.role == RecorderRole.client ? l.recordingsUploadedClient : l.recordingsUploaded,
          cs.primary,
        ),
        if (onTranscript != null) link(l.recordingsTranscript, onTranscript!, ValueKey('rec-transcript-${r.id}')),
      ],
      RecUpload.failed => [
        line(AppIcons.warning, l.recordingsUploadFailed, cs.error),
        if (onRetryUpload != null) link(l.commonRetry, onRetryUpload!, ValueKey('rec-upload-retry-${r.id}')),
      ],
      RecUpload.tooLarge => [refused(l.recordingsUploadTooLarge)],
      RecUpload.tooLong => [refused(l.recordingsUploadTooLong)],
      RecUpload.rejected => [
        refused(switch (RecUploadRules.rejectReason(r.uploadError)) {
          RecRejectReason.consent => l.recordingsRejectedConsent,
          RecRejectReason.forbidden => l.recordingsRejectedForbidden,
          RecRejectReason.file => l.recordingsRejectedFile,
          RecRejectReason.other => l.recordingsRejected,
        }),
      ],
      RecUpload.none || RecUpload.skipped => const [],
    };
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: 48,
          child: Material(
            color: cs.primary.withValues(alpha: 0.1),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Center(child: Icon(AppIcons.playFill, size: 22, color: cs.primary)),
            ),
          ),
        ),
      ),
    );
  }
}

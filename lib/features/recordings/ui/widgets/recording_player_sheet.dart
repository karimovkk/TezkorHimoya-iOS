import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/recording/meeting_recording.dart';
import 'package:tezkor_himoya_app/core/recording/recording_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';

import '../../logic/recording_player.dart';
import 'recording_tile.dart';

/// Yozuvni ilova ichida tinglash (2026-11-30, "podkastdek"): pastki oyna — to'lqin glifi, nom, sana,
/// surgich va vaqt, ‹15 · ▶ · 15›, tezlik. Telefon qulflansa ham o'ynaydi, boshqaruv qulf ekranida
/// (iPhone). Oyna yopilsa — to'xtaydi.
Future<void> showRecordingPlayer(BuildContext context, MeetingRecording recording, String path) =>
    showActionSheet<void>(
      context,
      builder: (_) => RecordingPlayerSheet(recording: recording, path: path),
    );

class RecordingPlayerSheet extends ConsumerStatefulWidget {
  const RecordingPlayerSheet({super.key, required this.recording, required this.path, this.showLockHint});

  final MeetingRecording recording;
  final String path;

  /// "Qulf ekranida ham eshitiladi" izohi (standart — faqat iPhone).
  final bool? showLockHint;

  @override
  ConsumerState<RecordingPlayerSheet> createState() => _RecordingPlayerSheetState();
}

class _RecordingPlayerSheetState extends ConsumerState<RecordingPlayerSheet> {
  /// Surgich barmoq ostida (o'lchovlar uni sakratmasin).
  double? _drag;

  @override
  void initState() {
    super.initState();
    // Provayder qurilish paytida o'zgartirilmaydi.
    scheduleMicrotask(() {
      if (mounted) unawaited(_open());
    });
  }

  Future<void> _open() {
    final l = AppLocalizations.of(context);
    final r = widget.recording;
    return ref
        .read(recordingPlayerProvider.notifier)
        .open(
          id: r.id,
          path: widget.path,
          title: RecordingTile.titleOf(l, r),
          artist: '${l.recordingsPlayerArtist} · ${formatDate(r.createdAt)}',
        );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final r = widget.recording;
    final st = ref.watch(recordingPlayerProvider);
    final ready = st.id == r.id && !st.loading && !st.failed;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final tabular = muted?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final total = st.duration > Duration.zero ? st.duration : Duration(milliseconds: r.durationMs);
    final fraction = _drag ?? (total > Duration.zero ? st.progress : 0.0);
    final at = total * fraction;
    final lockHint = widget.showLockHint ?? Platform.isIOS;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: IconBadge(icon: AppIcons.duoSupport, size: ActionSheet.iconSize),
          ),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: FitText(RecordingTile.titleOf(l, r), textAlign: TextAlign.center, style: SheetTitle.styleOf(theme)),
          ),
          const SizedBox(height: 6),
          Text(
            '${formatDateTime(r.createdAt)} · ${RecordingText.duration(total.inMilliseconds)}',
            textAlign: TextAlign.center,
            style: tabular,
          ),
          const SizedBox(height: 18),
          if (st.failed && st.id == r.id) ...[
            Text(
              l.recordingsPlayerFailed,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: cs.error),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(onPressed: () => unawaited(_open()), child: Text(l.commonRetry)),
            ),
          ] else ...[
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
                activeTrackColor: cs.primary,
                inactiveTrackColor: cs.primary.withValues(alpha: 0.16),
                thumbColor: cs.primary,
              ),
              child: Slider(
                key: const ValueKey('rec-player-slider'),
                value: fraction.clamp(0, 1).toDouble(),
                onChanged: ready ? (v) => setState(() => _drag = v) : null,
                onChangeEnd: ready
                    ? (v) async {
                        await ref.read(recordingPlayerProvider.notifier).seekFraction(v);
                        if (mounted) setState(() => _drag = null);
                      }
                    : null,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              // Katta matnda ikkalasi sig'masa — kichrayadi (kesilmaydi).
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(RecordingText.duration(at.inMilliseconds), style: tabular),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text('−${RecordingText.duration((total - at).inMilliseconds)}', style: tabular),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SkipButton(
                  key: const ValueKey('rec-player-back'),
                  forward: false,
                  label: l.recordingsPlayerBack,
                  onPressed: ready
                      ? () => unawaited(
                          ref.read(recordingPlayerProvider.notifier).skip(-RecordingPlayerController.skipStep),
                        )
                      : null,
                ),
                const SizedBox(width: 24),
                _PlayButton(
                  playing: st.playing,
                  loading: st.loading || (st.id != r.id && !st.failed),
                  label: st.playing ? l.recordingsPlayerPause : l.recordingsPlay,
                  onPressed: ready ? () => unawaited(_toggle()) : null,
                ),
                const SizedBox(width: 24),
                _SkipButton(
                  key: const ValueKey('rec-player-fwd'),
                  forward: true,
                  label: l.recordingsPlayerForward,
                  onPressed: ready
                      ? () => unawaited(
                          ref.read(recordingPlayerProvider.notifier).skip(RecordingPlayerController.skipStep),
                        )
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                key: const ValueKey('rec-player-rate'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: ready ? () => unawaited(ref.read(recordingPlayerProvider.notifier).cycleRate()) : null,
                child: Text(
                  l.recordingsPlayerRate(_rate(st.rate)),
                  style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
                ),
              ),
            ),
          ],
          if (lockHint) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(AppIcons.lock, size: 16, color: cs.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(child: Text(l.recordingsPlayerLockHint, style: muted)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _toggle() async {
    unawaited(HapticFeedback.selectionClick());
    await ref.read(recordingPlayerProvider.notifier).toggle();
  }

  static String _rate(double v) => v == v.roundToDouble() ? '${v.toInt()}×' : '${v.toString().replaceAll('.', ',')}×';
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.playing, required this.loading, required this.label, required this.onPressed});

  final bool playing;
  final bool loading;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 72,
        child: Material(
          key: const ValueKey('rec-player-play'),
          color: cs.primary,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Center(
              child: loading
                  ? SizedBox.square(
                      dimension: 26,
                      child: CircularProgressIndicator(strokeWidth: 2.6, color: cs.onPrimary),
                    )
                  : Icon(playing ? AppIcons.pauseFill : AppIcons.playFill, size: 32, color: cs.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

/// ↺15 / 15↻: aylana o'q, o'rtasida "15".
class _SkipButton extends StatelessWidget {
  const _SkipButton({super.key, required this.forward, required this.label, required this.onPressed});

  final bool forward;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = onPressed == null ? theme.disabledColor : theme.colorScheme.onSurface;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 56,
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(forward ? AppIcons.arrowClockwise : AppIcons.undo, size: 40, color: color),
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    '15',
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

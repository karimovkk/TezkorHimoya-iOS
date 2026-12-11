import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/live_stt/live_dictation.dart';
import 'package:tezkor_himoya_app/core/live_stt/live_stt_providers.dart';
import 'package:tezkor_himoya_app/core/live_stt/stt_preferences.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/voice_note/voice_note_file.dart';
import 'package:tezkor_himoya_app/core/voice_note/widgets/voice_waveform.dart';

import 'chat_voice_hold.dart';

/// Gapirib yozish paytida yozish qatori ustidagi qator. Bosib turilganda — ovozli xabardagidek: miltillovchi nuqta,
/// vaqt va "‹ Bekor qilish uchun suring" (barmoq bilan chapga siljiydi va so'nadi), o'ngda doiraga joy. Qo'l bilan
/// ushlanmaganda — chapda til yorlig'i ([onLanguage] — tanlov oynasi), vaqt va jonli to'lqin. Yakuniy matn
/// kutilayotganda — aylana va "Matnga aylantirilmoqda…". Matnning o'zi — yozish maydonida.
class ChatDictationStrip extends ConsumerWidget {
  const ChatDictationStrip({super.key, required this.hold, this.onLanguage});

  /// Barmoq siljishi (bosib turilganda).
  final ValueListenable<VoiceHold?> hold;

  /// Til tanlash (faqat qo'l bilan ushlanmaganda).
  final VoidCallback? onLanguage;

  static const height = 48.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final s = ref.watch(liveDictationProvider);
    final now = ref.watch(liveSttClockProvider)();
    final elapsed = s.startedAt == null ? Duration.zero : now.difference(s.startedAt!);
    final time = formatVoiceDuration(elapsed.isNegative ? Duration.zero : elapsed);
    if (s.phase == DictationPhase.finishing) {
      // Aylana — «✓» o'rnida (bitta); bu yerda faqat holat matni.
      return SizedBox(
        height: height,
        child: Row(
          children: [
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                l.liveSttFinishing,
                style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                maxLines: 2,
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),
      );
    }
    final locked = s.locked;
    final timeStyle = theme.textTheme.titleMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    // Ekran o'quvchi bir marta aytadi ("Gapiring…"); vaqt alohida o'qiladi (har soniyada e'lon qilinmaydi).
    return Semantics(
      container: true,
      liveRegion: true,
      label: l.liveSttListening,
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            if (locked) ...[
              const SizedBox(width: 10),
              // Til yorlig'i eng ko'pi bilan ekran enining 45 % ini oladi (uzun nom kichrayadi, so'z bo'linmaydi).
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: math.max(96, MediaQuery.sizeOf(context).width * 0.45)),
                child: _LangChip(variant: s.variant, onTap: onLanguage),
              ),
              const SizedBox(width: 8),
            ] else
              const SizedBox(width: 18),
            Semantics(
              label: time,
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ChatBlinkDot(),
                  const SizedBox(width: 10),
                  Text(time, style: timeStyle),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ExcludeSemantics(
                child: locked
                    ? VoiceWaveform(
                        levels: s.levels,
                        live: true,
                        height: 24,
                        active: cs.primary,
                        inactive: cs.onSurfaceVariant.withValues(alpha: 0.3),
                      )
                    // Bosib turilmoqda (ovozli xabardagidek): yo'riqnoma barmoq bilan chapga siljiydi va so'nadi,
                    // vaqtga minmaydi.
                    : ClipRect(
                        child: ValueListenableBuilder<VoiceHold?>(
                          valueListenable: hold,
                          builder: (context, h, child) {
                            final p = h?.cancelProgress ?? 0;
                            return Opacity(
                              opacity: (1 - p * 1.3).clamp(0.0, 1.0),
                              child: Transform.translate(
                                offset: Offset(math.min(0, h?.dx ?? 0) * 0.6, 0),
                                child: child,
                              ),
                            );
                          },
                          child: ChatSlideHint(label: l.chatVoiceSlideCancel, color: cs.onSurfaceVariant),
                        ),
                      ),
              ),
            ),
            // Bosib turilganda katta doira va qulf shu joy ustida turadi.
            SizedBox(width: locked ? 14 : 72),
          ],
        ),
      ),
    );
  }
}

/// Til yorlig'i: "O'zbekcha · eski". Bosiladigan bo'lsa — "⌄" va 48 pt bosish maydoni.
class _LangChip extends StatelessWidget {
  const _LangChip({required this.variant, this.onTap});

  final SttVariant? variant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final v = variant;
    if (v == null) return const SizedBox.shrink();
    final name = v.label(l);
    final tap = onTap;
    final pill = DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: dark ? cs.surfaceContainerHighest : cs.surfaceContainerHigh,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(10, 5, tap == null ? 10 : 6, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name,
                  maxLines: 1,
                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurface),
                ),
              ),
            ),
            if (tap != null) ...[const SizedBox(width: 2), Icon(AppIcons.expand, size: 14, color: cs.onSurfaceVariant)],
          ],
        ),
      ),
    );
    return Semantics(
      button: tap != null,
      label: l.liveSttLanguageA11y(name),
      onTap: tap,
      child: ExcludeSemantics(
        child: GestureDetector(
          key: const ValueKey('dictation-language'),
          behavior: HitTestBehavior.opaque,
          onTap: tap,
          child: SizedBox(
            height: ChatDictationStrip.height,
            // Eni — yorliqning o'zi (keng joyni egallab, o'rtaga surilmaydi).
            child: Center(widthFactor: 1, child: pill),
          ),
        ),
      ),
    );
  }
}

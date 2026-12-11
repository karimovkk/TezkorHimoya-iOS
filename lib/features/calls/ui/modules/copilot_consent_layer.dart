import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/copilot.dart';
import 'package:tezkor_himoya_app/core/calls/call_session.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';

import '../widgets/recording/rec_prompt_card.dart';

/// Qo'ng'iroqdagi AI yordamchiga rozilik (2026-12-07, MD `kdoc.md` §4, handoff §9.2): advokat (veb-saytdan)
/// yordamchini yoqmoqchi bo'lsa, har ishtirokchi rozilik beradi. Kimdir rozi bo'lgan va men hali javob bermagan
/// bo'lsam ([CopilotStatus.asksMe]) — yozib olish rozilik kartasi uslubida: "Roziman" | "Rozi emasman". Har
/// ishtirokchiga (backend rozilikni hammadan so'raydi). Boshqa karta turganda kutadi ([hidden]). Qo'ng'iroq tugagan
/// yoki uzilgan ([ended]) — karta yo'q va holat so'ralmaydi (pastdagi «Qayta ulanish»/«Tugatish» to'silmaydi).
class CopilotConsentLayer extends ConsumerWidget {
  const CopilotConsentLayer({super.key, required this.session, this.hidden = false, this.ended = false});

  final CallSession session;
  final bool hidden;
  final bool ended;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (session.sessionId.isEmpty || ended) return const SizedBox.shrink();
    final ask = ref.watch(copilotAskProvider(session.sessionId));
    final show = !hidden && ask.show;
    final l = AppLocalizations.of(context);
    final pad = MediaQuery.paddingOf(context);
    final bottom = math.max(8.0, pad.bottom - 18);
    final duration = motionDurationOf(context, const Duration(milliseconds: 220));
    void answer(bool ok) => unawaited(ref.read(copilotAskProvider(session.sessionId).notifier).answer(ok));
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: show ? 1 : 0,
            duration: duration,
            child: ColoredBox(color: AppColors.callShade.withValues(alpha: 0.42)),
          ),
        ),
        if (show)
          LayoutBuilder(
            builder: (context, box) => Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(8, 0, 8, bottom),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 520,
                    maxHeight: math.max(180, box.maxHeight - pad.top - bottom - 12),
                  ),
                  child: FadeSlideIn(
                    key: const ValueKey('copilot-consent'),
                    child: IgnorePointer(
                      ignoring: ask.busy,
                      child: AnimatedOpacity(
                        opacity: ask.busy ? 0.6 : 1,
                        duration: motionDurationOf(context, const Duration(milliseconds: 160)),
                        child: RecCard(
                          // Ovoz yozilmaydi — yozib olish nuqtasi emas, AI belgisi.
                          glyph: const _CopilotGlyph(),
                          title: l.agentCopilotTitle,
                          lead: ask.failed ? l.agentCopilotFailed : l.agentCopilotLead,
                          primary: l.agentCopilotYes,
                          onPrimary: () => answer(true),
                          secondary: l.agentCopilotNo,
                          onSecondary: () => answer(false),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// AI yordamchi belgisi: yozib olish nuqtasi ([RecGlyph]) o'lchamida halqa, ichida ko'k uchqun.
class _CopilotGlyph extends StatelessWidget {
  const _CopilotGlyph();

  static const size = 44.0;

  @override
  Widget build(BuildContext context) {
    final blue = AppColors.dark.primary;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.callOnDark.withValues(alpha: 0.9), width: size * 0.07),
        ),
        child: Icon(
          AppIcons.aiFill,
          size: size * 0.5,
          color: blue,
          shadows: [Shadow(color: blue.withValues(alpha: 0.6), blurRadius: 14)],
        ),
      ),
    );
  }
}

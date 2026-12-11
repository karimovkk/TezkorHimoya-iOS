import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/ui/agent_ui.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/voice_note/voice_note_platform.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/balanced_text.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_voice_controller.dart';
import 'package:tezkor_himoya_app/features/agent/ui/agent_labels.dart';

import 'agent_cards.dart';
import 'agent_orb.dart';

/// Ovozli suhbatdagi shar holati.
AgentOrbMood agentVoiceMood(AgentVoiceState s) => switch (s.phase) {
  AgentVoicePhase.connecting || AgentVoicePhase.reconnecting => AgentOrbMood.thinking,
  AgentVoicePhase.live => switch (s.talk) {
    AgentVoiceTalk.thinking => AgentOrbMood.thinking,
    AgentVoiceTalk.speaking => AgentOrbMood.speaking,
    AgentVoiceTalk.listening || AgentVoiceTalk.awaiting => AgentOrbMood.listening,
  },
  _ => AgentOrbMood.idle,
};

/// Holat matni (ovozli sahifa bilan bir xil).
String agentVoiceStatus(AppLocalizations l, AgentVoiceState s) => switch (s.phase) {
  AgentVoicePhase.connecting => l.agentVoiceConnecting,
  AgentVoicePhase.reconnecting => l.agentVoiceReconnecting,
  AgentVoicePhase.micDenied => l.agentVoiceMicDenied,
  AgentVoicePhase.closed || AgentVoicePhase.failed => switch (s.end) {
    AgentVoiceEnd.interrupted => l.agentVoiceInterrupted,
    AgentVoiceEnd.inCall => l.agentVoiceInCall,
    AgentVoiceEnd.busy => l.agentVoiceBusy,
    AgentVoiceEnd.off => l.agentVoiceOff,
    AgentVoiceEnd.limit => l.agentVoiceLimit,
    AgentVoiceEnd.already => l.agentVoiceAlready,
    AgentVoiceEnd.lost => l.agentVoiceLost,
    AgentVoiceEnd.micFailed => l.agentVoiceMicFailed,
    AgentVoiceEnd.failed => l.agentVoiceFailed,
    AgentVoiceEnd.unavailable => '',
    AgentVoiceEnd.ended || AgentVoiceEnd.none => l.agentVoiceClosed,
  },
  AgentVoicePhase.live => switch (s.talk) {
    AgentVoiceTalk.thinking => l.agentVoiceThinking,
    AgentVoiceTalk.speaking => l.agentVoiceSpeaking,
    AgentVoiceTalk.awaiting => l.agentVoiceAwaiting,
    AgentVoiceTalk.listening => l.agentVoiceListening,
  },
};

/// Agent oynasidagi ovozli suhbat (MD §I.5): shar, holat, jonli matn, oxirgi savol-javob, kartalar va pastda
/// boshqaruv — Ovozsiz · Yozib so'rash · Tugatish. Yordamchi sahifa ochsa oyna yig'iladi, suhbat davom etadi.
class AgentVoicePanel extends ConsumerWidget {
  const AgentVoicePanel({super.key, required this.onCard, this.onKeyboard, this.onAsk});

  final VoidCallback? Function(AgentCard card) onCard;

  /// Matnli suhbatga qaytish (ovozli suhbat tugaydi); null — matnli suhbat bu hisobga yopiq (tugma yo'q).
  final VoidCallback? onKeyboard;

  /// Taklif bosildi: ovozli suhbat tugab, matni yoziladigan suhbatda so'raladi; null — takliflar yo'q.
  final ValueChanged<String>? onAsk;

  static const args = AgentVoiceArgs.window;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final s = ref.watch(agentVoiceProvider(args));
    final c = ref.read(agentVoiceProvider(args).notifier);
    final over = s.phase == AgentVoicePhase.closed || s.phase == AgentVoicePhase.failed;
    final status = agentVoiceStatus(l, s);
    final mine = s.lines.lastWhereOrNull((e) => e.mine);
    final theirs = s.lines.lastWhereOrNull((e) => !e.mine);
    final ui = s.ui;
    final cards = ui?.looseCards ?? const <AgentCard>[];
    final results = ui?.results ?? const <AgentResults>[];
    final ask = onAsk;
    final suggestions = ui != null && ui.ok && ask != null ? ui.suggestions : const <AgentSuggestion>[];
    final approval = s.approval;

    return LayoutBuilder(
      builder: (context, box) {
        final orb = math.min(140.0, math.max(88.0, box.maxHeight * 0.24));
        return Column(
          key: const ValueKey('agent-voice-panel'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: GestureDetector(
                        key: const ValueKey('agent-voice-orb'),
                        onTap: s.talk == AgentVoiceTalk.speaking ? c.interrupt : null,
                        child: AgentOrb(
                          size: orb,
                          mood: agentVoiceMood(s),
                          icon: s.muted ? AppIcons.micOff : AppIcons.micFill,
                          muted: s.muted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (status.isNotEmpty)
                      Semantics(
                        liveRegion: true,
                        child: FitText(
                          status,
                          key: const ValueKey('agent-voice-status'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    if (s.phase == AgentVoicePhase.live && s.lines.isEmpty && s.partial.isEmpty) ...[
                      const SizedBox(height: 6),
                      BalancedText(
                        l.agentWindowVoiceHint,
                        style: theme.textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                    if (s.missed) ...[
                      const SizedBox(height: 6),
                      BalancedText(
                        l.agentVoiceMissed,
                        style: theme.textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                    if (s.partial.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      FitText(
                        s.partial,
                        key: const ValueKey('agent-voice-partial'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge!.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.75),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ] else if (mine != null) ...[
                      const SizedBox(height: 14),
                      FitText(
                        '«${mine.text}»',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge!.copyWith(color: cs.onSurface.withValues(alpha: 0.75)),
                      ),
                    ],
                    if (theirs != null) ...[
                      const SizedBox(height: 12),
                      FadeSlideIn(
                        key: ValueKey('agent-voice-line-${s.lines.length}'),
                        child: FitText(
                          theirs.text,
                          key: const ValueKey('agent-voice-reply'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge!.copyWith(height: 1.4),
                        ),
                      ),
                    ],
                    if (approval != null) ...[
                      const SizedBox(height: 16),
                      _VoiceAction(
                        key: const ValueKey('agent-voice-approval'),
                        icon: AppIcons.shieldCheck,
                        title: AgentLabels.summaryFor(l, approval.actionType, approval.summary),
                        lead: l.agentVoiceAppConfirm,
                        onTap: () => unawaited(
                          GoRouter.of(context).push(Routes.agentApproval(approval.id)).then((_) => c.refreshApproval()),
                        ),
                      ),
                    ],
                    if (s.orderToConfirm.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _VoiceAction(
                        key: const ValueKey('agent-voice-order'),
                        icon: AppIcons.work,
                        title: l.agentVoiceOpenOrder,
                        lead: l.agentVoiceOrderConfirm,
                        onTap: () {
                          final id = s.orderToConfirm;
                          c.clearOrder();
                          final open = onCard(AgentCard(kind: AgentCardKind.order, id: id));
                          open?.call();
                        },
                      ),
                    ],
                    if (cards.isNotEmpty) ...[const SizedBox(height: 16), AgentCardList(cards: cards, openOf: onCard)],
                    for (final r in results) ...[
                      const SizedBox(height: 16),
                      AgentResultsView(results: r, openOf: onCard),
                    ],
                    if (suggestions.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      AgentSuggestionChips(items: suggestions, onTap: (x) => ask!(x.message)),
                    ],
                  ],
                ),
              ),
            ),
            if (s.phase == AgentVoicePhase.micDenied)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: WideButton(
                  key: const ValueKey('agent-voice-settings'),
                  label: l.agentVoiceOpenSettings,
                  onPressed: () => ref.read(voiceNotePlatformProvider).openSettings(),
                ),
              )
            else if (over && s.end != AgentVoiceEnd.unavailable)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: WideButton(
                  key: const ValueKey('agent-voice-restart'),
                  label: l.agentVoiceRestart,
                  onPressed: c.restart,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: _Control(
                      key: const ValueKey('agent-voice-mute'),
                      icon: s.muted ? AppIcons.micOff : AppIcons.mic,
                      label: s.muted ? l.agentVoiceUnmute : l.agentVoiceMute,
                      onTap: s.open ? () => unawaited(c.toggleMute()) : null,
                    ),
                  ),
                  if (onKeyboard case final keyboard?)
                    Expanded(
                      child: _Control(
                        key: const ValueKey('agent-voice-keyboard'),
                        icon: AppIcons.chatText,
                        label: l.agentWindowKeyboard,
                        onTap: keyboard,
                      ),
                    ),
                  Expanded(
                    child: _Control(
                      key: const ValueKey('agent-voice-end'),
                      icon: AppIcons.callEnd,
                      label: l.agentVoiceEnd,
                      danger: true,
                      onTap: s.open ? c.end : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Control extends StatelessWidget {
  const _Control({super.key, required this.icon, required this.label, required this.onTap, this.danger = false});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final on = onTap != null;
    final fill = danger ? cs.error : cs.onSurface.withValues(alpha: 0.12);
    return Semantics(
      button: true,
      enabled: on,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(
          opacity: on ? 1 : 0.4,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
                child: Icon(icon, size: 24, color: danger ? cs.onError : cs.onSurface),
              ),
              const SizedBox(height: 6),
              FitText(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium!.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ovozda tasdiqlab bo'lmaydigan amal yoki ilovada ochiladigan buyurtma: bosiladigan qator.
class _VoiceAction extends StatelessWidget {
  const _VoiceAction({super.key, required this.icon, required this.title, required this.lead, required this.onTap});

  final IconData icon;
  final String title;
  final String lead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Material(
      color: cs.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.primary.withValues(alpha: 0.6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Row(
              children: [
                Icon(icon, size: 24, color: cs.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FitText(lead, style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant)),
                      const SizedBox(height: 2),
                      FitText(title, style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension<T> on List<T> {
  T? lastWhereOrNull(bool Function(T) test) {
    for (var i = length - 1; i >= 0; i--) {
      if (test(this[i])) return this[i];
    }
    return null;
  }
}

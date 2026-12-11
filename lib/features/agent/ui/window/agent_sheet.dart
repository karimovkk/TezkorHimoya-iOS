import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/live_stt/live_stt_providers.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_theme.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_chat_controller.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_voice_controller.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_window.dart';

import 'agent_chat_panel.dart';
import 'agent_orb.dart';
import 'agent_voice_panel.dart';

/// Agent oynasini ochadi (ildiz navigatorida, pastdan). Yopilsa suhbat saqlanadi ([agentChatProvider]).
Future<void> showAgentSheet(
  BuildContext context, {
  required VoidCallback? Function(AgentCard card) onCard,
  required ValueChanged<bool> onVoice,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  // Varaqni o'zi suradi (sarlavha): ichidagi suhbat tasmasi surilganda oyna tushib ketmasin.
  enableDrag: false,
  backgroundColor: Colors.transparent,
  barrierColor: Colors.black.withValues(alpha: 0.35),
  sheetAnimationStyle: sheetMotionOf(context),
  routeSettings: const RouteSettings(name: AgentSheet.routeName),
  builder: (_) => AgentSheet(onCard: onCard, onVoice: onVoice),
);

/// Yagona agent oynasi (MD §I): sarlavha (shar, holat, yangi suhbat, yig'ish), matnli yoki ovozli suhbat. Sarlavhani
/// tepaga surish — oyna kattalashadi, pastga — kichrayadi va yig'iladi.
class AgentSheet extends ConsumerStatefulWidget {
  const AgentSheet({super.key, required this.onCard, required this.onVoice});

  static const routeName = 'agent-sheet';

  /// Odatdagi va kengaytirilgan balandlik (ekran balandligidan ulush).
  static const half = 0.68;
  static const full = 0.94;

  /// Bosib gapirish rejimida odatdagi balandlik (mazmun kam — oyna ixcham).
  static const talkHalf = 0.6;

  final VoidCallback? Function(AgentCard card) onCard;

  /// Ovozli suhbat yoqildi (true) yoki matnga qaytildi (false).
  final ValueChanged<bool> onVoice;

  @override
  ConsumerState<AgentSheet> createState() => _AgentSheetState();
}

class _AgentSheetState extends ConsumerState<AgentSheet> {
  final _panel = GlobalKey<AgentChatPanelState>();
  double? _fraction;
  bool _talk = false;

  double get _base => _talk ? AgentSheet.talkHalf : AgentSheet.half;
  double? _drag;
  ModalRoute<Object?>? _route;
  AgentWindow? _window;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && !identical(route, _route)) {
      _route = route;
      _window = ref.read(agentWindowProvider.notifier);
      // Qurish paytida boshqa provayder o'zgartirilmaydi.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !identical(_route, route)) return;
        _window?.attach(route);
        // Gapirib yozish tekshiruvi oldin xato bilan tugagan bo'lsa (internet yo'q edi) — qaytadan.
        ref.read(liveSttPrefsProvider.notifier).retry();
      });
    }
  }

  @override
  void dispose() {
    final route = _route;
    final window = _window;
    if (route != null && window != null) {
      // Yopilish paytida — keyingi mikrovazifada.
      scheduleMicrotask(() {
        try {
          window.detach(route);
        } catch (_) {}
      });
    }
    super.dispose();
  }

  void _close() => unawaited(Navigator.of(context).maybePop());

  void _onDrag(DragUpdateDetails d, double height) {
    final next = ((_drag ?? _fraction ?? _base) - d.delta.dy / height).clamp(0.2, AgentSheet.full);
    setState(() => _drag = next);
  }

  void _onDragEnd(DragEndDetails d) {
    final now = _drag ?? _fraction ?? _base;
    final v = d.velocity.pixelsPerSecond.dy;
    setState(() {
      _drag = null;
      if (v > 900 || now < _base - 0.16) {
        _close();
      } else if (v < -600 || now > (_base + AgentSheet.full) / 2) {
        _fraction = AgentSheet.full;
      } else {
        _fraction = _base;
      }
    });
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: AppTheme.aiNight(),
    child: Builder(builder: _sheet),
  );

  Widget _sheet(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final media = MediaQuery.of(context);
    final voice = ref.watch(agentWindowProvider.select((w) => w.voice));
    final chat = ref.watch(agentChatProvider);
    final voiceOn = ref.watch(agentVoiceInfoProvider).value != null;
    // Bosib gapirish: gapirib yozish shu hisobda bor (ovozli seans ishlamayotgan bo'lsa).
    _talk = !voice && !chat.closed && ref.watch(agentTalkProvider);
    final keyboard = media.viewInsets.bottom > 0;
    final room = media.size.height - media.padding.top - 8;
    final fraction = keyboard ? AgentSheet.full : (_drag ?? _fraction ?? _base);
    final height = math.max(320.0, math.min(room, media.size.height * fraction));
    final reduce = reduceMotionOf(context);

    final AgentOrbMood mood;
    final String status;
    if (voice) {
      final s = ref.watch(agentVoiceProvider(AgentVoicePanel.args));
      mood = agentVoiceMood(s);
      status = agentVoiceStatus(l, s);
    } else {
      mood = chat.busy ? AgentOrbMood.thinking : AgentOrbMood.idle;
      status = chat.busy ? l.agentChatThinking : l.agentWindowReady;
    }
    final colors = AppColors.aiNight(cs);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: AnimatedContainer(
          duration: _drag != null || reduce ? Duration.zero : const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          height: keyboard ? math.min(height, room - media.viewInsets.bottom) : height,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
            border: Border(top: BorderSide(color: cs.onPrimary.withValues(alpha: 0.10))),
            boxShadow: [
              BoxShadow(color: cs.primary.withValues(alpha: 0.25), blurRadius: 30, offset: const Offset(0, -6)),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Tepada yumshoq ko'k shu'la (harakatsiz).
              Positioned(
                top: -120,
                left: -80,
                right: -80,
                height: 260,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [cs.primary.withValues(alpha: 0.28), cs.primary.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GestureDetector(
                    key: const ValueKey('agent-sheet-handle'),
                    behavior: HitTestBehavior.opaque,
                    onVerticalDragUpdate: keyboard ? null : (d) => _onDrag(d, media.size.height),
                    onVerticalDragEnd: keyboard ? null : _onDragEnd,
                    child: _Header(
                      minimal: _talk,
                      mood: mood,
                      status: status,
                      onNew: !voice && chat.turns.isNotEmpty ? () => _panel.currentState?.newChat() : null,
                      onClose: _close,
                    ),
                  ),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      bottom: !keyboard,
                      child: AnimatedSwitcher(
                        duration: reduce ? Duration.zero : const Duration(milliseconds: 260),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(a),
                            child: child,
                          ),
                        ),
                        child: voice
                            ? AgentVoicePanel(
                                key: const ValueKey('agent-sheet-voice'),
                                onCard: widget.onCard,
                                // Matnli suhbat yopiq — faqat ovoz (yozish tugmasi va takliflar yo'q).
                                onKeyboard: chat.closed ? null : () => widget.onVoice(false),
                                onAsk: chat.closed
                                    ? null
                                    : (q) {
                                        widget.onVoice(false);
                                        unawaited(ref.read(agentChatProvider.notifier).ask(q));
                                      },
                              )
                            : AgentChatPanel(
                                key: _panel,
                                onCard: widget.onCard,
                                onVoice: () => widget.onVoice(true),
                                voiceAvailable: voiceOn,
                                talk: _talk,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.mood,
    required this.status,
    required this.onNew,
    required this.onClose,
    this.minimal = false,
  });

  /// Bosib gapirish: faqat tutqich va yopish (shar va holat — pastdagi mikrofon va nur).
  final bool minimal;

  final AgentOrbMood mood;
  final String status;
  final VoidCallback? onNew;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final blue = Color.lerp(cs.primary, cs.onPrimary, 0.45)!;
    if (minimal) {
      return SizedBox(
        height: 52,
        child: Stack(
          children: [
            Align(
              alignment: const Alignment(0, -0.55),
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: cs.onSurface.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            if (onNew != null)
              Positioned(
                left: 4,
                top: 2,
                child: IconButton(
                  key: const ValueKey('agent-chat-new'),
                  tooltip: l.agentChatNew,
                  icon: Icon(AppIcons.newChat, size: 22, color: cs.onSurface.withValues(alpha: 0.8)),
                  onPressed: onNew,
                ),
              ),
            Positioned(
              right: 4,
              top: 2,
              child: IconButton(
                key: const ValueKey('agent-sheet-close'),
                tooltip: l.agentWindowClose,
                icon: Icon(AppIcons.close, size: 22, color: cs.onSurface.withValues(alpha: 0.8)),
                onPressed: onClose,
              ),
            ),
          ],
        ),
      );
    }
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 6),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: cs.onSurface.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                AgentOrb(size: 40, mood: mood),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FitText(l.agentTitle, style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700)),
                      if (status.isNotEmpty)
                        FitText(
                          status,
                          key: const ValueKey('agent-sheet-status'),
                          style: theme.textTheme.bodySmall!.copyWith(color: blue),
                        ),
                    ],
                  ),
                ),
                if (onNew != null)
                  IconButton(
                    key: const ValueKey('agent-chat-new'),
                    tooltip: l.agentChatNew,
                    icon: Icon(AppIcons.newChat, color: cs.onSurface),
                    onPressed: onNew,
                  ),
                IconButton(
                  key: const ValueKey('agent-sheet-close'),
                  tooltip: l.agentWindowClose,
                  icon: Icon(AppIcons.collapse, color: cs.onSurface),
                  onPressed: onClose,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

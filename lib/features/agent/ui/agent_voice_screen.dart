import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_theme.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/voice_note/voice_note_platform.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_night/ai_orb_stage.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import '../logic/agent_voice_controller.dart';
import 'agent_labels.dart';

/// Ovozli yordamchi (kdoc §1, §11): TH AI'dagi tungi uslub. Markazda holatga qarab nafas oladigan doira
/// ("Eshityapman" / "O'ylayapman" / "Gapiryapman"), ostida suhbat matni (agent javobi doim matnda ham), pastda
/// Ovozsiz · To'xtatish · Tugatish. Ilovada tasdiqlanadigan amal yoki buyurtma — alohida kartada, bitta tugma bilan.
///
/// Ilova fonga ketsa (ekran o'chdi, boshqa ilova) suhbat to'xtaydi: mikrofon fonda va qulf ortida ishlamaydi.
/// Mikrofon ruxsati sozlamalarda berilib qaytilsa — seans o'zi qaytadan boshlanadi.
class AgentVoiceScreen extends ConsumerStatefulWidget {
  const AgentVoiceScreen({super.key, this.args = const AgentVoiceArgs()});

  final AgentVoiceArgs args;

  @override
  ConsumerState<AgentVoiceScreen> createState() => _AgentVoiceScreenState();
}

class _AgentVoiceScreenState extends ConsumerState<AgentVoiceScreen> {
  late final AppLifecycleListener _life;

  /// Yopiq yordamchi tufayli sahifa yopilmoqda (bir marta).
  bool _leaving = false;

  AgentVoiceArgs get args => widget.args;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onStateChange: _onLife);
  }

  void _onLife(AppLifecycleState s) {
    final c = ref.read(agentVoiceProvider(args).notifier);
    switch (s) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        c.halt(AgentVoiceEnd.interrupted);
      case AppLifecycleState.resumed:
        if (ref.read(agentVoiceProvider(args)).phase == AgentVoicePhase.micDenied) unawaited(_recheckMic());
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  /// Sozlamalardan qaytildi: ruxsat berilgan bo'lsa — qaytadan (so'rov oynasi chiqarilmaydi).
  Future<void> _recheckMic() async {
    final granted = await ref.read(voiceNotePlatformProvider).micPermission() == VoiceMicPermission.granted;
    if (!mounted || !granted) return;
    if (ref.read(agentVoiceProvider(args)).phase == AgentVoicePhase.micDenied) {
      ref.read(agentVoiceProvider(args).notifier).restart();
    }
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(agentVoiceProvider(args));
    final c = ref.read(agentVoiceProvider(args).notifier);
    final info = ref.watch(agentVoiceInfoProvider).value;

    void close() => Navigator.of(context).maybePop();

    // Yordamchi bu hisobga yopiq (pilotda emas yoki o'chirildi, kd2.md §1): xato yozilmaydi — sahifa o'zi yopiladi.
    if (s.end == AgentVoiceEnd.unavailable && !_leaving) {
      _leaving = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
    }

    final status = switch (s.phase) {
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
        // Yordamchi bu hisobga yopiq: ekran hech narsa demay yopiladi (pastda).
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
    final live = s.phase == AgentVoicePhase.live;
    final over = s.phase == AgentVoicePhase.closed || s.phase == AgentVoicePhase.failed;

    // Amal kartalari (tasdiqlash, brifing, buyurtma va boshqalar) — doira o'lchami ham ularga qarab.
    final cards = <Widget>[
      if (live && s.lines.isEmpty && s.partial.isEmpty && (info?.briefing ?? false))
        _ActionCard(
          key: const ValueKey('agent-voice-briefing'),
          icon: AppIcons.sun,
          text: l.agentVoiceBriefingLead,
          label: l.agentVoiceBriefing,
          onTap: c.briefing,
        ),
      if (s.approval case final a?)
        _ActionCard(
          key: const ValueKey('agent-voice-approval'),
          icon: AppIcons.shieldCheck,
          // Nimani tasdiqlash: xulosa (ilova tilida ko'rsatiladigan qismi) yoki amal nomi.
          text: switch ((AgentLabels.summaryFor(l, a.actionType, a.summary), a.actionType)) {
            (final summary, _) when summary.isNotEmpty => '${l.agentVoiceAppConfirm}\n${serverText(context, summary)}',
            (_, final type) when type.isNotEmpty => '${l.agentVoiceAppConfirm}\n${AgentLabels.action(l, type)}',
            _ => l.agentVoiceAppConfirm,
          },
          label: l.agentVoiceOpenApproval,
          onTap: () async {
            await context.push(Routes.agentApproval(a.id));
            // Qaror qilinmay qaytilgan bo'lsa karta qoladi.
            await c.refreshApproval();
          },
        ),
      if (s.morePending > 0)
        _ActionCard(
          key: const ValueKey('agent-voice-pending'),
          compact: true,
          icon: AppIcons.checks,
          text: l.agentVoiceMorePending(s.morePending),
          label: l.agentVoiceOpenApprovals,
          onTap: () {
            c.clearPending();
            context.push(Routes.agent);
          },
        ),
      if (s.orderToConfirm.isNotEmpty)
        _ActionCard(
          key: const ValueKey('agent-voice-order'),
          icon: AppIcons.inbox,
          text: l.agentVoiceOrderConfirm,
          label: l.agentVoiceOpenOrder,
          onTap: () {
            final id = s.orderToConfirm;
            c.clearOrder();
            context.push(Routes.sellerOrder(id));
          },
        ),
      if (s.callGone && s.lines.isEmpty)
        _ActionCard(
          key: const ValueKey('agent-voice-call-gone'),
          icon: AppIcons.callMissed,
          text: l.agentVoiceCallGone,
        ),
    ];

    return Theme(
      data: AppTheme.aiNight(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Builder(
          builder: (context) {
            final theme = Theme.of(context);
            final cs = theme.colorScheme;
            return Scaffold(
              backgroundColor: AppColors.aiNightBackground,
              extendBodyBehindAppBar: true,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                foregroundColor: cs.onSurface,
                title: FormBarTitle(l.agentVoiceTitle),
                leading: IconButton(
                  key: const ValueKey('agent-voice-close'),
                  tooltip: l.agentVoiceEnd,
                  icon: Icon(AppIcons.close, color: cs.onSurface),
                  onPressed: close,
                ),
                actions: [
                  if (live && c.canSwitchLanguage && (info?.russian ?? true))
                    IconButton(
                      key: const ValueKey('agent-voice-lang'),
                      tooltip: l.agentLang,
                      icon: Icon(AppIcons.translate, color: cs.onSurface),
                      onPressed: () async {
                        final picked = await showSelectSheet<String>(
                          context,
                          title: l.agentLang,
                          selected: s.language,
                          options: [
                            SelectOption(value: 'uz', label: l.agentLangUz),
                            SelectOption(value: 'ru', label: l.agentLangRu),
                          ],
                        );
                        if (picked != null) c.switchLanguage(picked);
                      },
                    ),
                ],
              ),
              body: Stack(
                children: [
                  const Positioned.fill(child: AiNightBackdrop()),
                  SafeArea(
                    // Doira va holat tepada, boshqaruv pastda — doim to'liq; kichik telefonda doira kichrayadi.
                    // Kartalar o'z balandligida, suhbat matniga joy qolmasa — o'z joyida suriladi.
                    child: LayoutBuilder(
                      builder: (context, box) => CustomMultiChildLayout(
                        delegate: _VoiceLayout(),
                        children: [
                          LayoutId(
                            id: _Slot.head,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(height: 8),
                                _VoiceOrb(
                                  talk: live ? s.talk : null,
                                  muted: s.muted,
                                  // Karta chiqqanda diqqat unga: doira kichrayadi (silliq).
                                  size: cards.isEmpty
                                      ? (box.maxHeight * 0.27).clamp(96.0, _VoiceOrb.full)
                                      : (box.maxHeight * 0.18).clamp(96.0, 140.0),
                                ),
                                const SizedBox(height: 16),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 24),
                                  // Ekran o'quvchiga faqat seans holati o'zgarishi aytiladi (gapirish/eshitish
                                  // almashinuvi yordamchining o'z ovozi ustidan e'lon qilinmaydi).
                                  child: Semantics(
                                    liveRegion: !live,
                                    child: Text(
                                      status,
                                      key: const ValueKey('agent-voice-status'),
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ),
                          ),
                          LayoutId(
                            id: _Slot.transcript,
                            child: _Transcript(
                              state: s,
                              hint: live && s.missed && s.partial.isEmpty
                                  ? l.agentVoiceMissed
                                  : live && s.lines.isEmpty && s.partial.isEmpty
                                  ? l.agentVoiceHint
                                  : '',
                            ),
                          ),
                          LayoutId(
                            id: _Slot.cards,
                            child: _CardStack(children: cards),
                          ),
                          LayoutId(
                            id: _Slot.foot,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(height: 12),
                                if (s.phase == AgentVoicePhase.micDenied)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                    child: WideButton(
                                      key: const ValueKey('agent-voice-settings'),
                                      label: l.agentVoiceOpenSettings,
                                      onPressed: () => ref.read(voiceNotePlatformProvider).openSettings(),
                                    ),
                                  )
                                else if (over)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                    child: WideButton(
                                      key: const ValueKey('agent-voice-restart'),
                                      label: l.agentVoiceRestart,
                                      icon: AppIcons.micFill,
                                      onPressed: c.restart,
                                    ),
                                  )
                                else
                                  _Controls(
                                    muted: s.muted,
                                    speaking: live && s.talk == AgentVoiceTalk.speaking,
                                    onMute: c.toggleMute,
                                    onInterrupt: c.interrupt,
                                    onEnd: () {
                                      c.end();
                                      close();
                                    },
                                  ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Holat doirasi: eshitayotganda sekin nafas, o'ylaganda tezroq, gapirganda kattaroq to'lqin. "Harakatni
/// kamaytirish"da — harakatsiz.
class _VoiceOrb extends StatefulWidget {
  const _VoiceOrb({required this.talk, required this.muted, this.size = full});

  /// Odatdagi o'lcham; kichik ekranda kamroq.
  static const full = 180.0;

  final AgentVoiceTalk? talk;
  final bool muted;
  final double size;

  @override
  State<_VoiceOrb> createState() => _VoiceOrbState();
}

class _VoiceOrbState extends State<_VoiceOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  Duration get _period => switch (widget.talk) {
    AgentVoiceTalk.thinking => const Duration(milliseconds: 900),
    AgentVoiceTalk.speaking => const Duration(milliseconds: 700),
    _ => const Duration(milliseconds: 1800),
  };

  void _sync() {
    final still = widget.talk == null || reduceMotionOf(context);
    if (still) {
      _c.stop();
      return;
    }
    _c.duration = _period;
    if (!_c.isAnimating) _c.repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_VoiceOrb old) {
    super.didUpdateWidget(old);
    if (old.talk != widget.talk) {
      _c.stop();
      _sync();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final amp = widget.talk == AgentVoiceTalk.speaking ? 0.14 : 0.06;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: widget.size),
      duration: motionDurationOf(context, const Duration(milliseconds: 260)),
      curve: Curves.easeOutCubic,
      builder: (context, size, _) => _sized(cs, amp, size),
    );
  }

  Widget _sized(ColorScheme cs, double amp, double size) {
    final core = size * 140 / _VoiceOrb.full;
    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_c.value);
          return Center(
            child: Container(
              width: core * (1 + amp * t),
              height: core * (1 + amp * t),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    cs.primary.withValues(alpha: widget.muted ? 0.35 : 0.95),
                    cs.primary.withValues(alpha: 0.25),
                    cs.primary.withValues(alpha: 0),
                  ],
                  stops: const [0.25, 0.7, 1],
                ),
              ),
              child: Icon(
                widget.muted ? AppIcons.micOff : AppIcons.micFill,
                size: (size * 40 / _VoiceOrb.full).clamp(28.0, 40.0),
                color: cs.onPrimary,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Transcript extends StatelessWidget {
  const _Transcript({required this.state, required this.hint});

  static const _note = '_note';

  final AgentVoiceState state;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lines = state.lines;
    if (lines.isEmpty && state.partial.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            hint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      );
    }
    final items = [
      for (final line in lines) (line.mine, line.mine ? line.text : serverText(context, line.text), line.kind, false),
      if (state.partial.isNotEmpty) (true, state.partial, '', true),
      // Gap tanilmadi — suhbat ostida qisqa izoh (pufakcha emas).
      if (hint.isNotEmpty && state.partial.isEmpty) (false, hint, _note, false),
    ];
    // Yuqoridagi eski gaplar holat yozuvi ostida kesilmasdan so'nadi.
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0x00000000), Color(0xFF000000)],
        stops: [0, r.height <= 0 ? 1 : math.min(1, 24 / r.height)],
      ).createShader(r),
      child: ListView.builder(
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final (mine, text, kind, live) = items[items.length - 1 - i];
          if (kind == _note) {
            return Padding(
              key: const ValueKey('agent-voice-missed'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            );
          }
          final summary = kind == 'call_summary';
          return Align(
            alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
            child: Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: mine ? cs.primary.withValues(alpha: live ? 0.25 : 0.45) : cs.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (summary)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        l.agentVoiceSummary,
                        style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  Text(
                    text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: live ? cs.onSurfaceVariant : cs.onSurface,
                      fontStyle: live ? FontStyle.italic : null,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Sahifa bo'laklari ([_VoiceLayout]).
enum _Slot { head, transcript, cards, foot }

/// Ovozli suhbat joylashuvi: tepada doira va holat, pastda boshqaruv — doim to'liq. Amal kartalari (tasdiqlash —
/// suhbat matnidan muhim) o'z balandligida, suhbat matni — qolgan joyda; kartalarga ham joy yetmasa ular o'z joyida
/// suriladi. Hech narsa ekrandan chiqib ketmaydi.
class _VoiceLayout extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    BoxConstraints upTo(double h) =>
        BoxConstraints(minWidth: size.width, maxWidth: size.width, maxHeight: math.max(0, h));
    final foot = layoutChild(_Slot.foot, upTo(size.height));
    final head = layoutChild(_Slot.head, upTo(size.height - foot.height));
    final room = size.height - foot.height - head.height;
    final cards = layoutChild(_Slot.cards, upTo(room));
    final rest = math.max(0.0, room - cards.height);
    layoutChild(_Slot.transcript, BoxConstraints.tightFor(width: size.width, height: rest));
    positionChild(_Slot.head, Offset.zero);
    positionChild(_Slot.transcript, Offset(0, head.height));
    positionChild(_Slot.cards, Offset(0, head.height + rest));
    positionChild(_Slot.foot, Offset(0, size.height - foot.height));
  }

  @override
  bool shouldRelayout(_VoiceLayout oldDelegate) => false;
}

/// Amal kartalari: o'z balandligida; [_VoiceLayout] chegara qo'ysa — ichida suriladi.
class _CardStack extends StatelessWidget {
  const _CardStack({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({super.key, required this.icon, required this.text, this.label, this.onTap, this.compact = false});

  final IconData icon;
  final String text;
  final String? label;
  final VoidCallback? onTap;

  /// Ikkinchi darajali amal: katta tugmasiz bosiladigan qator ("›"), nomi ekran o'quvchiga [label].
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (compact && onTap != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Material(
          color: cs.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            button: true,
            label: label,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(icon, color: cs.primary),
                      const SizedBox(width: 12),
                      Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
                      const SizedBox(width: 8),
                      Icon(AppIcons.chevronRight, color: cs.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(color: cs.surfaceContainerHigh, borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: cs.primary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
                ],
              ),
              if (label != null && onTap != null) ...[
                const SizedBox(height: 12),
                WideButton(label: label!, onPressed: onTap),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Pastki boshqaruv: uchta doira tugma (≥ 56 pt), ostida nomi.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.muted,
    required this.speaking,
    required this.onMute,
    required this.onInterrupt,
    required this.onEnd,
  });

  final bool muted;
  final bool speaking;
  final VoidCallback onMute;
  final VoidCallback onInterrupt;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    Widget button(Key key, IconData icon, String label, VoidCallback? onTap, {Color? fill, Color? ink}) => Expanded(
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: label,
        child: InkWell(
          key: key,
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: fill ?? cs.surfaceContainerHigh),
                  child: Icon(icon, color: onTap == null ? cs.onSurfaceVariant : (ink ?? cs.onSurface)),
                ),
                const SizedBox(height: 6),
                ExcludeSemantics(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: onTap == null ? cs.onSurfaceVariant : cs.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          button(
            const ValueKey('agent-voice-mute'),
            muted ? AppIcons.micOff : AppIcons.mic,
            muted ? l.agentVoiceUnmute : l.agentVoiceMute,
            onMute,
          ),
          button(
            const ValueKey('agent-voice-interrupt'),
            AppIcons.stopFill,
            l.agentVoiceInterrupt,
            speaking ? onInterrupt : null,
          ),
          button(
            const ValueKey('agent-voice-end'),
            AppIcons.callEnd,
            l.agentVoiceEnd,
            onEnd,
            fill: AppColors.callDecline,
            ink: Colors.white,
          ),
        ],
      ),
    );
  }
}

/// Seans parametrlari havoladan.
AgentVoiceArgs agentVoiceArgsOf(Uri uri) => AgentVoiceArgs(
  callId: uri.queryParameters['call'] ?? '',
  orderId: uri.queryParameters['order'] ?? '',
  briefing: uri.queryParameters['briefing'] == '1',
);

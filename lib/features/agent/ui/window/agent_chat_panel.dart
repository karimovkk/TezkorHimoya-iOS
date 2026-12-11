import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/agent_approval.dart';
import 'package:tezkor_himoya_app/core/agent/agent_chat.dart';
import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/app_language.dart';
import 'package:tezkor_himoya_app/core/live_stt/live_dictation.dart';
import 'package:tezkor_himoya_app/core/live_stt/live_stt_providers.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/voice_note/voice_note_platform.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_chat/ai_chat_question_bubble.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_chat/ai_chat_reply_frame.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_chat/ai_chat_text.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_chat/ai_chat_thinking.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_chat/answer_blocks.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_night/ai_prompt_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_night/ai_suggestion_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/balanced_text.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/hint_fit.dart';
import 'package:tezkor_himoya_app/core/widgets/inline_action.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_chat_controller.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_ui_executor.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_voice_controller.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_window.dart';
import 'package:tezkor_himoya_app/features/agent/ui/agent_labels.dart';

import 'agent_aura.dart';
import 'agent_cards.dart';
import 'agent_orb.dart';
import 'agent_talk_button.dart';
import 'agent_voice_panel.dart' show agentVoiceStatus;

/// Agent oynasidagi matnli suhbat (kd2.md §2 va MD `LexGo_Agent_Mobile_Implementation.md` §I.4): salom va tayyor
/// savollar, suhbat tasmasi (javob, kartalar, natijalar, takliflar, izohlar) va pastda savol maydoni (bo'sh bo'lsa —
/// mikrofon: ovozli suhbat). Oyna "tungi" mavzuda chiziladi.
class AgentChatPanel extends ConsumerStatefulWidget {
  const AgentChatPanel({
    super.key,
    required this.onCard,
    required this.onVoice,
    this.voiceAvailable = true,
    this.talk = false,
  });

  /// Bosib gapirish (egasi 2026-12-08): pastda o'rtada bitta mikrofon — bosib turib gapiriladi, qo'yib yuborilganda
  /// aytilgani yordamchiga ketadi. Yozish maydoni va tayyor savollar yo'q, tasmada faqat oxirgi savol-javob.
  final bool talk;

  /// Karta yoki natija qatori bosildi (oyna yig'iladi, sahifa ochiladi). null qaytsa — kartani ochib bo'lmaydi.
  final VoidCallback? Function(AgentCard card) onCard;

  /// Mikrofon: ovozli suhbat.
  final VoidCallback onVoice;
  final bool voiceAvailable;

  @override
  ConsumerState<AgentChatPanel> createState() => AgentChatPanelState();
}

class AgentChatPanelState extends ConsumerState<AgentChatPanel> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  AgentChatController get _ctl => ref.read(agentChatProvider.notifier);

  // — Bosib gapirish —

  /// Shu oyna boshlagan gapirib yozish seansi (boshqa joydagi seans bu oynaga tegishli emas).
  int _talkSession = -1;

  /// Barmoq tugmada.
  bool _pressing = false;

  /// Oxirgi seans izohi ("Eshitilmadi", xato); bo'sh — yo'q.
  String _talkNote = '';
  bool _talkSettings = false;
  AppLifecycleListener? _life;
  LiveDictation? _dictation;
  ProviderSubscription<AgentVoiceState>? _talkSub;
  AgentVoiceController? _voiceCtl;
  final _noLevel = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _dictation = ref.read(liveDictationProvider.notifier);
    // Ilova fonga ketdi — mikrofon yopiladi (shu paytgacha aytilgani yuboriladi).
    _life = AppLifecycleListener(
      onStateChange: (st) {
        if (st == AppLifecycleState.hidden || st == AppLifecycleState.paused) _talkUp();
      },
    );
  }

  @override
  void dispose() {
    _life?.dispose();
    // Oyna yopildi — shu oyna boshlagan seans bekor (daraxt yopilayotganda emas, keyingi mikrovazifada).
    final d = _dictation;
    final session = _talkSession;
    if (d != null && session >= 0) scheduleMicrotask(() => d.cancelSession(session));
    if (_pressing) _voiceCtl?.release();
    _talkSub?.close();
    _talkSub = null;
    _noLevel.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _talkActive {
    final d = ref.read(liveDictationProvider);
    return d.session == _talkSession && d.active;
  }

  /// Tugma bosildi: bitta tebranish va mikrofon ochiladi.
  Future<void> _talkDown() async {
    if (ref.read(agentTalkOverVoiceProvider)) {
      _pressing = false;
      return _voiceDown();
    }
    if (_pressing) return;
    final stt = ref.read(liveSttAvailableProvider);
    final chat = ref.read(agentChatProvider);
    final d = _dictation;
    if (stt == null || d == null || chat.busy || chat.closed || ref.read(liveDictationProvider).active) return;
    _pressing = true;
    unawaited(HapticFeedback.mediumImpact());
    setState(() {
      _talkNote = '';
      _talkSettings = false;
    });
    final lang = AppLanguage.fromLocale(Localizations.localeOf(context));
    final started = d.start(stt.effective(lang));
    // Seans raqami boshlanishi bilan (birinchi kutishdan oldin) qo'yiladi.
    _talkSession = ref.read(liveDictationProvider).session;
    final ok = await started;
    if (!mounted) return;
    // Ruxsat oynasi turganda barmoq ko'tarildi — seans yopiladi (juda qisqa bo'lsa — "bosib turing").
    if (ok && !_pressing) d.finish();
  }

  void _voiceDown() {
    if (ref.read(agentChatProvider).closed) return;
    _pressing = true;
    unawaited(HapticFeedback.mediumImpact());
    setState(() {
      _talkNote = '';
      _talkSettings = false;
    });
    ref.read(agentWindowProvider.notifier).setTalk(true);
    _talkSub ??= ref.listenManual(agentVoiceProvider(AgentVoiceArgs.talk), _onVoice);
    final ctl = ref.read(agentVoiceProvider(AgentVoiceArgs.talk).notifier);
    _voiceCtl = ctl;
    ctl.press();
  }

  void _onVoice(AgentVoiceState? prev, AgentVoiceState next) {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    var note = '';
    var settings = false;
    if (next.phase == AgentVoicePhase.micDenied) {
      note = l.liveSttMicDenied;
      settings = true;
    } else if (next.phase == AgentVoicePhase.failed) {
      note = agentVoiceStatus(l, next);
    } else if (next.missed) {
      note = l.agentTalkNotHeard;
    } else if (next.short) {
      note = l.agentTalkHold;
    }
    if (note == _talkNote && settings == _talkSettings) return;
    setState(() {
      _talkNote = note;
      _talkSettings = settings;
    });
  }

  /// Barmoq ko'tarildi: aytilgani yakunlanadi va yordamchiga ketadi; mikrofon yopiladi — yordamchi endi eshitmaydi.
  void _talkUp() {
    if (ref.read(agentTalkOverVoiceProvider)) {
      if (!_pressing) return;
      _pressing = false;
      if (_talkSub != null) ref.read(agentVoiceProvider(AgentVoiceArgs.talk).notifier).release();
      if (mounted) setState(() {});
      return;
    }
    if (!_pressing && !_talkActive) return;
    _pressing = false;
    final d = ref.read(liveDictationProvider);
    if (d.session == _talkSession && d.active && d.phase != DictationPhase.starting) _dictation?.finish();
    if (mounted) setState(() {});
  }

  void _onTalkEnd(DictationState d) {
    final end = d.end;
    if (end == null || !mounted) return;
    _pressing = false;
    final l = AppLocalizations.of(context);
    var note = '';
    var settings = false;
    switch (end.kind) {
      case DictationEndKind.done:
        final text = d.text.trim();
        if (text.isEmpty) {
          note = l.agentTalkNotHeard;
        } else {
          unawaited(_ctl.ask(text));
        }
      case DictationEndKind.empty:
        note = l.agentTalkNotHeard;
      case DictationEndKind.short:
        note = l.agentTalkHold;
      case DictationEndKind.cancelled || DictationEndKind.unavailable:
        break;
      case DictationEndKind.offline:
        note = l.commonOffline;
      case DictationEndKind.lost:
        note = l.liveSttLost;
      case DictationEndKind.busy:
        note = l.liveSttBusy;
      case DictationEndKind.rateLimited:
        final wait = end.retryAfter ?? 60;
        note = wait < 60 ? l.liveSttRateSeconds(math.max(1, wait)) : l.liveSttRateMinutes((wait / 60).ceil());
      case DictationEndKind.duplicate:
        note = l.liveSttDuplicate;
      case DictationEndKind.micDenied:
        note = l.liveSttMicDenied;
        settings = true;
      case DictationEndKind.inCall:
        note = l.liveSttInCall;
      case DictationEndKind.micBusy:
        note = l.liveSttMicBusy;
      case DictationEndKind.micFailed:
        note = l.voiceNoteFailed;
      case DictationEndKind.failed:
        note = l.liveSttFailed;
    }
    setState(() {
      _talkNote = note;
      _talkSettings = settings;
    });
  }

  void _ask(String q) => unawaited(_ctl.ask(q));

  /// To'xtatilgan savol maydonga qaytadi (tuzatib qayta yuborish uchun).
  void _stop() {
    final s = ref.read(agentChatProvider);
    final i = s.turns.lastIndexWhere((t) => t.status == AgentChatTurnStatus.sending);
    _ctl.stop();
    if (i >= 0 && _input.text.trim().isEmpty) _input.text = s.turns[i].ask;
  }

  /// Yangi suhbat (sarlavhadagi tugma).
  void newChat() {
    _ctl.newChat();
    _input.clear();
  }

  /// Eng pastga (yangi savol va kutish ko'rinsin).
  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      if (reduceMotionOf(context)) {
        _scroll.jumpTo(0);
      } else {
        unawaited(_scroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic));
      }
    });
  }

  /// Tasdiqlash sahifasi: qaror qilingan bo'lsa yordamchi ishni davom ettiradi — natijasi kutiladi.
  Future<void> _openApproval(AgentChatTurn t, String id) async {
    await context.push(Routes.agentApproval(id));
    if (!mounted) return;
    ref.invalidate(agentApprovalProvider(id));
    AgentApproval? a;
    try {
      a = await ref.read(agentApprovalProvider(id).future);
    } catch (_) {
      // O'qilmadi — ish holati baribir qayta o'qiladi.
    }
    if (!mounted || (a != null && a.pending)) return;
    unawaited(_ctl.follow(t.id, decided: id));
  }

  Future<void> _copy(String text) async {
    final l = AppLocalizations.of(context);
    // Ekrandagidek — ilova yozuvida (kirill, yangi lotin).
    await Clipboard.setData(ClipboardData(text: serverText(context, answerPlain(text))));
    if (mounted) showSnack(context, l.commonCopied);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(agentChatProvider, (prev, next) {
      if ((prev?.turns.length ?? 0) < next.turns.length) _toEnd();
    });
    ref.listen(liveDictationProvider, (prev, next) {
      if (prev != null && next.session == _talkSession && next.ends > prev.ends) _onTalkEnd(next);
    });
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final s = ref.watch(agentChatProvider);
    if (widget.talk) return _talkBody(context, l, s);
    final mic = widget.voiceAvailable
        ? Tooltip(
            message: l.agentVoiceStart,
            child: Semantics(
              button: true,
              label: l.agentVoiceStart,
              child: GestureDetector(
                key: const ValueKey('agent-chat-mic'),
                behavior: HitTestBehavior.opaque,
                onTap: widget.onVoice,
                child: SizedBox.square(
                  dimension: AiPromptBar.buttonSize + 4,
                  child: Center(
                    child: Container(
                      width: AiPromptBar.buttonSize,
                      height: AiPromptBar.buttonSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color.lerp(cs.primary, cs.onPrimary, 0.35)!, cs.primary],
                        ),
                        boxShadow: [BoxShadow(color: cs.primary.withValues(alpha: 0.5), blurRadius: 14)],
                      ),
                      child: Icon(AppIcons.micFill, size: 20, color: cs.onPrimary),
                    ),
                  ),
                ),
              ),
            ),
          )
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            children: [
              // Tasma tepada va pastda yumshoq so'nadi (kartalar keskin kesilmasin). Mazmunning o'zi so'nadi — fon
              // (gradient va tepadagi shu'la) qanday bo'lsa ham chetda chiziq qolmaydi.
              Positioned.fill(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: _edgeFade,
                  child: s.turns.isEmpty ? _intro(context, l) : _thread(context, s),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: AiPromptBar(
            key: const ValueKey('agent-chat-input'),
            controller: _input,
            hints: HintFit.variants(s.awaiting.isNotEmpty ? l.agentChatReplyHints : l.agentWindowHints),
            busy: s.busy,
            onStop: _stop,
            stopTooltip: l.agentChatStop,
            onSubmit: s.closed ? null : _ask,
            maxLength: AgentChatController.maxLength,
            unfocusOnSubmit: false,
            wrapHint: true,
            idle: mic,
          ),
        ),
      ],
    );
  }

  /// Bosib gapirish: tepada aytilayotgan gap yoki oxirgi savol-javob, pastda holat va bitta mikrofon.
  Widget _talkBody(BuildContext context, AppLocalizations l, AgentChatState s) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final reduce = reduceMotionOf(context);
    final d = ref.watch(liveDictationProvider);
    final overVoice = ref.watch(agentTalkOverVoiceProvider) && ref.watch(agentWindowProvider.select((w) => w.talk));
    final v = overVoice ? ref.watch(agentVoiceProvider(AgentVoiceArgs.talk)) : null;
    final speaking = v != null && v.talk == AgentVoiceTalk.speaking;
    final mine = v != null ? (v.holding || _pressing || _voiceFinishing) : d.session == _talkSession && d.active;
    final finishing = v != null
        ? !(v.holding || _pressing) && _voiceFinishing
        : mine && d.phase == DictationPhase.finishing;
    final holding = v != null ? (v.holding || _pressing) : mine && !finishing;
    final liveText = v != null ? v.partial : d.text;
    final level = holding && d.levels.isNotEmpty ? d.levels.last : 0.0;
    final status = finishing
        ? l.agentTalkFinishing
        : holding
        ? (liveText.trim().isEmpty ? l.agentTalkListening : l.agentTalkRelease)
        : speaking
        ? l.agentVoiceSpeaking
        : s.busy
        ? l.agentTalkBusy
        : l.agentTalkHint;

    final Widget middle;
    if (mine) {
      middle = _talkLive(context, liveText.trim(), l);
    } else if (s.turns.isNotEmpty) {
      middle = _talkLast(context, s);
    } else {
      middle = _talkIntro(context, l);
    }
    final aura = s.busy || finishing || speaking
        ? AgentAuraMode.thinking
        : holding
        ? AgentAuraMode.listening
        : AgentAuraMode.idle;
    return Stack(
      children: [
        Positioned(left: 0, right: 0, bottom: 0, height: 300, child: AgentAura(mode: aura)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: _edgeFade,
                child: AnimatedSwitcher(
                  duration: reduce ? Duration.zero : const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, a) => FadeTransition(opacity: a, child: child),
                  child: middle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: AnimatedSwitcher(
                duration: reduce ? Duration.zero : const Duration(milliseconds: 180),
                transitionBuilder: (child, a) => FadeTransition(opacity: a, child: child),
                child: Semantics(
                  key: ValueKey('agent-talk-status-$status'),
                  liveRegion: true,
                  child: FitText(
                    status,
                    key: const ValueKey('agent-talk-status'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: holding ? cs.onSurface : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: ValueListenableBuilder<double>(
                valueListenable: _voiceCtl?.level ?? _noLevel,
                builder: (context, voiceLevel, _) => AgentTalkButton(
                  holding: holding,
                  level: v != null ? (holding ? voiceLevel : 0) : level,
                  busy: v != null ? finishing : s.busy || finishing,
                  label: l.agentTalkButton,
                  onDown: () => unawaited(_talkDown()),
                  onUp: _talkUp,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  bool get _voiceFinishing => _voiceCtl?.finishing ?? false;

  /// Mikrofon ochiq: aytilayotgan gap katta matnda (hali hech narsa yo'q — "Gapiring…" pastda).
  Widget _talkLive(BuildContext context, String text, AppLocalizations l) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      key: const ValueKey('agent-talk-live'),
      builder: (context, box) => SingleChildScrollView(
        reverse: true,
        padding: const EdgeInsets.fromLTRB(24, _fadeTop, 24, _fadeBottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - _fadeTop - _fadeBottom)),
          child: Center(
            child: Text(
              text,
              key: const ValueKey('agent-talk-text'),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w600, height: 1.35),
            ),
          ),
        ),
      ),
    );
  }

  /// Oxirgi savol va javob (kartalar, izohlar) va seans izohi.
  Widget _talkLast(BuildContext context, AgentChatState s) => LayoutBuilder(
    key: const ValueKey('agent-talk-last'),
    // Tepadan: avval aytilgan gap va javob matni, keyin kartalar (sig'masa — pastga suriladi).
    builder: (context, box) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, _fadeTop, 16, _fadeBottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - _fadeTop - _fadeBottom)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _turn(s, s.turns.last, last: true, talk: true),
            if (_talkNote.isNotEmpty) ...[const SizedBox(height: 12), _talkNoteView()],
          ],
        ),
      ),
    ),
  );

  /// Bo'sh oyna: qisqa savol va misol.
  Widget _talkIntro(BuildContext context, AppLocalizations l) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return LayoutBuilder(
      key: const ValueKey('agent-talk-intro'),
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, _fadeTop, 24, _fadeBottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - _fadeTop - _fadeBottom)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BalancedText(
                l.agentTalkGreeting,
                style: theme.textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.w700, color: cs.onSurface),
              ),
              const SizedBox(height: 8),
              BalancedText(
                l.agentTalkLead,
                style: theme.textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant, height: 1.4),
              ),
              if (_talkNote.isNotEmpty) ...[const SizedBox(height: 16), _talkNoteView()],
            ],
          ),
        ),
      ),
    );
  }

  Widget _talkNoteView() {
    final l = AppLocalizations.of(context);
    return FadeSlideIn(
      key: ValueKey('agent-talk-note-$_talkNote'),
      child: _Note(
        text: _talkNote,
        action: _talkSettings
            ? InlineAction(
                label: l.agentVoiceOpenSettings,
                icon: AppIcons.settings,
                chevron: false,
                onPressed: () => unawaited(ref.read(voiceNotePlatformProvider).openSettings()),
              )
            : null,
      ),
    );
  }

  /// Bo'sh suhbat: shar, salom va tayyor savollar (bosilsa — darhol yuboriladi).
  Widget _intro(BuildContext context, AppLocalizations l) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final width = 196 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        key: const ValueKey('agent-chat-intro'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        // Chetdagi so'nish ([_edgeFade]) tinch turgan mazmunga tegmasin.
        padding: const EdgeInsets.symmetric(vertical: _fadeTop),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - 2 * _fadeTop)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FadeSlideIn(child: Center(child: AgentOrb(size: 76))),
              const SizedBox(height: 16),
              FadeSlideIn(
                delay: const Duration(milliseconds: 60),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: BalancedText(
                    l.agentWindowGreeting,
                    style: theme.textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.w700, color: cs.onSurface),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FadeSlideIn(
                delay: const Duration(milliseconds: 100),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: BalancedText(
                    l.agentWindowLead,
                    style: theme.textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant, height: 1.4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FadeSlideIn(
                delay: const Duration(milliseconds: 140),
                child: AiSuggestionRow(
                  key: const ValueKey('agent-chat-prompts'),
                  items: [
                    (AppIcons.work, l.agentWindowPromptOrders),
                    (AppIcons.calendarCheck, l.agentWindowPromptPlan),
                    (AppIcons.checklist, l.agentWindowPromptTask),
                  ],
                  onAsk: _ask,
                  cardWidth: width,
                  maxLines: null,
                  fitWords: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Suhbat tasmasi: pastdan (eng yangisi pastda); qisqa suhbat tepadan boshlanadi.
  Widget _thread(BuildContext context, AgentChatState s) {
    // Pastki joy so'nish bilan bir xil: eng yangi xabar tinch turganda xiralashmaydi.
    const padding = EdgeInsets.fromLTRB(16, 0, 16, _fadeBottom);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        key: const ValueKey('agent-chat-thread'),
        controller: _scroll,
        reverse: true,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - padding.vertical)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < s.turns.length; i++)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? _fadeTop : 22),
                  child: _turn(s, s.turns[i], last: i == s.turns.length - 1),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _turn(AgentChatState s, AgentChatTurn t, {required bool last, bool talk = false}) {
    final stamp = '${t.id}-${t.status.name}-${t.answer?.kind.name}-${t.startedAt.microsecondsSinceEpoch}';
    final ui = t.status == AgentChatTurnStatus.done ? t.answer?.ui : null;
    final cards = ui?.looseCards ?? const <AgentCard>[];
    final results = ui?.results ?? const <AgentResults>[];
    final suggestions = ui != null && ui.ok && last ? ui.suggestions : const <AgentSuggestion>[];
    return Column(
      key: ValueKey('agent-chat-turn-${t.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FadeSlideIn(
          key: ValueKey('q-${t.id}'),
          child: talk ? _TalkSaid(text: t.ask) : AiChatQuestionBubble(text: t.ask),
        ),
        const SizedBox(height: 12),
        if (talk && t.status == AgentChatTurnStatus.sending)
          // O'ylayapti — pastdagi nur va holat qatori aytadi.
          const SizedBox.shrink()
        else if (talk && t.status == AgentChatTurnStatus.done && t.answer?.kind == AgentChatKind.answer)
          FadeSlideIn(
            key: ValueKey('a-$stamp'),
            child: AiChatText(t.answer!.text, key: const ValueKey('agent-talk-reply')),
          )
        else
          FadeSlideIn(
            key: ValueKey('a-$stamp'),
            child: _AgentReply(
              turn: t,
              last: last,
              busy: s.busy,
              onRetry: () => unawaited(_ctl.retry(t.id)),
              onCheck: () => unawaited(_ctl.follow(t.id)),
              onApproval: (id) => unawaited(_openApproval(t, id)),
              onCopy: _copy,
            ),
          ),
        if (cards.isNotEmpty) ...[
          const SizedBox(height: 10),
          FadeSlideIn(
            key: ValueKey('cards-$stamp'),
            delay: const Duration(milliseconds: 80),
            child: AgentCardList(cards: cards, openOf: widget.onCard),
          ),
        ],
        for (final r in results) ...[
          const SizedBox(height: 12),
          FadeSlideIn(
            key: ValueKey('results-$stamp-${r.actionId}'),
            delay: const Duration(milliseconds: 120),
            child: AgentResultsView(results: r, openOf: widget.onCard),
          ),
        ],
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 12),
          FadeSlideIn(
            key: ValueKey('suggestions-$stamp'),
            delay: const Duration(milliseconds: 160),
            child: AgentSuggestionChips(items: suggestions, enabled: !s.busy, onTap: (x) => _ask(x.message)),
          ),
        ],
        for (var i = 0; i < t.notes.length; i++) ...[
          const SizedBox(height: 12),
          FadeSlideIn(
            key: ValueKey('note-${t.id}-$i'),
            child: _UiNote(note: t.notes[i], openOf: widget.onCard),
          ),
        ],
      ],
    );
  }
}

/// Bosib gapirishda aytilgan gap: kulrang, o'rtada, qo'shtirnoqda.
class _TalkSaid extends StatelessWidget {
  const _TalkSaid({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: BalancedText(
        '«$text»',
        key: const ValueKey('agent-talk-said'),
        minScale: 1,
        style: theme.textTheme.bodyLarge!.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4),
      ),
    );
  }
}

/// Ekran amali bajarilmagach yordamchining izohi (server matni, bo'lmasa ilovaniki) va kartalari.
class _UiNote extends StatelessWidget {
  const _UiNote({required this.note, required this.openOf});

  final AgentChatNote note;
  final VoidCallback? Function(AgentCard card) openOf;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = note.text.isNotEmpty
        ? note.text
        : switch (note.code) {
            AgentUiCodes.targetNotFound => l.agentUiNoteTarget,
            AgentUiCodes.formNotFound => l.agentUiNoteForm,
            _ => l.agentUiNoteScreen,
          };
    return Column(
      key: const ValueKey('agent-chat-ui-note'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Note(text: text),
        if (note.cards.isNotEmpty) ...[const SizedBox(height: 10), AgentCardList(cards: note.cards, openOf: openOf)],
      ],
    );
  }
}

/// Yordamchi javobi: holatga qarab matn, tasdiqlash havolalari, aniqlashtiruvchi savol yoki qayta urinish.
class _AgentReply extends StatelessWidget {
  const _AgentReply({
    required this.turn,
    required this.last,
    required this.busy,
    required this.onRetry,
    required this.onCheck,
    required this.onApproval,
    required this.onCopy,
  });

  final AgentChatTurn turn;
  final bool last;
  final bool busy;
  final VoidCallback onRetry;
  final VoidCallback onCheck;
  final ValueChanged<String> onApproval;
  final ValueChanged<String> onCopy;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = turn;
    final retry = last && !busy ? onRetry : null;
    switch (t.status) {
      case AgentChatTurnStatus.sending:
        return AiChatThinking(
          since: t.startedAt,
          name: l.agentTitle,
          label: l.agentChatThinking,
          elapsedLabel: l.agentChatElapsed,
        );
      case AgentChatTurnStatus.stopped:
        return _Note(text: l.agentChatStopped, action: _action(l.commonRetry, AppIcons.refresh, retry));
      case AgentChatTurnStatus.failed:
        final f = t.failure ?? AgentChatFailure.failed;
        final again = f != AgentChatFailure.limit;
        return _Note(
          text: _failureText(l, f),
          tone: f == AgentChatFailure.failed ? AppTone.danger : null,
          action: again ? _action(l.commonRetry, AppIcons.refresh, retry) : null,
        );
      case AgentChatTurnStatus.done:
        break;
    }
    final a = t.answer!;
    return switch (a.kind) {
      AgentChatKind.answer => _Answer(answer: a, onCopy: onCopy),
      AgentChatKind.approval => _Approvals(ids: a.approvals, onOpen: onApproval),
      AgentChatKind.question => _Question(question: a.question, waiting: last),
      AgentChatKind.client => _Note(text: l.agentChatClientWait),
      AgentChatKind.pending => _Note(
        text: l.agentChatPending,
        action: _action(l.agentChatCheck, AppIcons.refresh, busy ? null : onCheck),
      ),
      AgentChatKind.limit => _Note(text: l.agentChatRunLimit, action: _action(l.commonRetry, AppIcons.refresh, retry)),
      // Bugungi chegara ish o'rtasida tugadi: qayta urinish ertagacha behuda.
      AgentChatKind.dailyLimit => _Note(text: l.agentVoiceLimit),
      AgentChatKind.off => _Note(text: l.agentVoiceOff, action: _action(l.commonRetry, AppIcons.refresh, retry)),
      AgentChatKind.cancelled => _Note(
        text: l.agentChatStopped,
        action: _action(l.commonRetry, AppIcons.refresh, retry),
      ),
      AgentChatKind.failed => _Note(
        text: l.agentChatFailed,
        tone: AppTone.danger,
        action: _action(l.commonRetry, AppIcons.refresh, retry),
      ),
    };
  }

  static Widget? _action(String label, IconData icon, VoidCallback? onPressed) =>
      onPressed == null ? null : InlineAction(label: label, icon: icon, chevron: false, onPressed: onPressed);

  static String _failureText(AppLocalizations l, AgentChatFailure f) => switch (f) {
    AgentChatFailure.offline => l.commonOffline,
    AgentChatFailure.timeout => l.agentChatTimeout,
    AgentChatFailure.off => l.agentVoiceOff,
    AgentChatFailure.limit => l.agentVoiceLimit,
    AgentChatFailure.rate => l.agentChatRate,
    AgentChatFailure.failed => l.agentChatFailed,
  };
}

/// Tayyor javob: matn, ochiq masalalar va «Nusxa olish».
class _Answer extends StatelessWidget {
  const _Answer({required this.answer, required this.onCopy});

  final AgentChatAnswer answer;
  final ValueChanged<String> onCopy;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final a = answer;
    final items = a.openItems.map((e) => '- $e').join('\n');
    final full = [a.text, if (items.isNotEmpty) '${l.agentChatOpenItems}:\n$items'].where((e) => e.isNotEmpty);
    if (full.isEmpty) return _Note(text: l.agentChatFailed);
    return AiChatReplyFrame(
      key: const ValueKey('agent-chat-answer'),
      name: l.agentTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (a.text.isNotEmpty) AiChatText(a.text),
          if (items.isNotEmpty) ...[
            if (a.text.isNotEmpty) const SizedBox(height: 14),
            FitText(l.agentChatOpenItems, style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            AiChatText(items),
          ],
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: InlineAction(
              label: l.commonCopy,
              icon: AppIcons.copy,
              chevron: false,
              onPressed: () => onCopy(full.join('\n\n')),
            ),
          ),
        ],
      ),
    );
  }
}

/// Amal tasdiqlashni kutmoqda: har tasdiqlash — bosiladigan qator (tasdiqlash sahifasi).
class _Approvals extends StatelessWidget {
  const _Approvals({required this.ids, required this.onOpen});

  final List<String> ids;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AiChatReplyFrame(
      key: const ValueKey('agent-chat-approval'),
      name: l.agentTitle,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FitText(l.agentChatApproval, style: theme.textTheme.bodyLarge!.copyWith(height: 1.45)),
          const SizedBox(height: 10),
          for (final id in ids) _ApprovalRow(id: id, onOpen: () => onOpen(id)),
        ],
      ),
    );
  }
}

class _ApprovalRow extends ConsumerWidget {
  const _ApprovalRow({required this.id, required this.onOpen});

  final String id;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final a = ref.watch(agentApprovalProvider(id)).value;
    final title = a == null ? l.agentChatApprovalOpen : AgentLabels.summaryOf(l, a);
    final decided = a != null && !a.pending;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Material(
        color: cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('agent-chat-approval-$id'),
          onTap: onOpen,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
              child: Row(
                children: [
                  Icon(decided ? AppIcons.checkCircle : AppIcons.shieldCheck, size: 22, color: cs.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FitText(title, style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 8),
                  Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Yordamchi aniqlashtirish so'rayapti: savoli va (oxirgisi bo'lsa) "javobingizni pastda yozing".
class _Question extends StatelessWidget {
  const _Question({required this.question, required this.waiting});

  final String question;
  final bool waiting;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return AiChatReplyFrame(
      key: const ValueKey('agent-chat-question'),
      name: l.agentTitle,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (question.isNotEmpty)
            AiChatText(question)
          else
            FitText(l.agentChatQuestion, style: theme.textTheme.bodyLarge!.copyWith(height: 1.45)),
          if (waiting) ...[
            const SizedBox(height: 8),
            FitText(l.agentChatAnswerBelow, style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}

/// Qisqa holat matni (kutish, xato) va ixtiyoriy amal.
class _Note extends StatelessWidget {
  const _Note({required this.text, this.tone, this.action});

  final String text;
  final AppTone? tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final fg = tone?.colors(cs).$2 ?? cs.onSurface;
    return AiChatReplyFrame(
      key: const ValueKey('agent-chat-note'),
      name: l.agentTitle,
      tone: tone,
      padding: EdgeInsets.fromLTRB(16, 14, 16, action == null ? 14 : 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FitText(text, style: theme.textTheme.bodyLarge!.copyWith(color: fg, height: 1.45)),
          if (action case final a?) Align(alignment: AlignmentDirectional.centerStart, child: a),
        ],
      ),
    );
  }
}

/// Tasma chetidagi so'nish: oyna fonidan shaffofga.
/// Tasma chetlarida mazmun so'nadi: tepada [_fadeTop], pastda [_fadeBottom] (qisqa tasmada — ko'pi bilan uning beshdan
/// biri). Tasmaning o'z chekkasi shu o'lchamda — tinch turgan birinchi va oxirgi xabar xiralashmaydi.
const double _fadeTop = 20;
const double _fadeBottom = 14;

Shader _edgeFade(Rect rect) {
  final h = rect.height <= 0 ? 1.0 : rect.height;
  final top = (_fadeTop / h).clamp(0.0, 0.2);
  final bottom = (_fadeBottom / h).clamp(0.0, 0.2);
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: const [Color(0x00000000), Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
    stops: [0, top, 1 - bottom, 1],
  ).createShader(rect);
}

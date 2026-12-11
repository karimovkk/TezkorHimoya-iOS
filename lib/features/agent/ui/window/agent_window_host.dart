import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_providers.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_runtime.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_screens.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/live_stt/live_stt_providers.dart';
import 'package:tezkor_himoya_app/core/router/navigator_keys.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/redirect.dart';
import 'package:tezkor_himoya_app/core/router/route_watch.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/scanner/scan_launcher.dart';
import 'package:tezkor_himoya_app/core/security/app_lock_controller.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_theme.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_chat_controller.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_ui_executor.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_voice_controller.dart';
import 'package:tezkor_himoya_app/features/agent/logic/agent_window.dart';

import 'agent_orb.dart';
import 'agent_sheet.dart';
import 'agent_tour_overlay.dart';
import 'agent_voice_panel.dart';

/// Agent tugmasi chizilmaydigan sahifalar (kirish, roziliklar, qo'ng'iroq, to'liq ekranli ovozli suhbat).
const agentWindowHiddenPrefixes = [
  Routes.splash,
  Routes.welcome,
  Routes.consents,
  Routes.pending,
  Routes.useWeb,
  Routes.call,
  Routes.agentVoice,
];

/// Ustida agent tugmasi chizilmaydigan sahifalar nomi (kamera, qo'ng'iroq ekrani).
const agentWindowHiddenNames = {Routes.call, ScanLauncher.capturePath};

/// Yagona agent oynasi (MD `LexGo_Agent_Mobile_Implementation.md` §I, egasi: "AI agentligini yetkazib bera olish"):
/// advokat/yurist kabinetining HAR sahifasida suzuvchi AI shar. Bosilsa — pastdan suhbat oynasi (yopilsa suhbat
/// saqlanadi), bosib turilsa — darhol ovozli suhbat. Faqat pilotdagi tasdiqlangan advokat/yuristga
/// (`GET /agent/voice/info` 200).
///
/// Agent ekranni boshqarganda ([AgentUiExecutor]): oyna yig'iladi, ekran chetida nur aylanadi, sahifa ochiladi va
/// kerakli qator yoritiladi; javob shar yonida qisqa pufakcha bo'lib chiqadi.
class AgentWindowHost extends ConsumerStatefulWidget {
  const AgentWindowHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AgentWindowHost> createState() => _AgentWindowHostState();
}

class _AgentWindowHostState extends ConsumerState<AgentWindowHost> implements AgentUiDriver {
  // Darhol yaratiladi: `dispose` da birinchi marta yaratilsa, u yerda provayder o'qib bo'lmaydi.
  late final AgentUiExecutor _exec;
  late final AppLifecycleListener _life;
  GoRouter? _router;
  RouteWatch? _watch;

  /// Shar markazi (null — odatdagi joy: o'ng chetda, pastki menyu ustida).
  Offset? _fab;
  bool _dragging = false;
  bool _acting = false;
  AgentUiStep? _tour;
  bool _sheetShowing = false;
  Timer? _peekTimer;
  int _peekSeen = 0;

  /// Pufakchaning o'ziga tekkan barmoq (u bosilsa oyna ochiladi — pufakcha yopilmaydi).
  int? _peekPointer;

  static const _fabSize = 58.0;

  /// Forma ustida shar shu o'lchamga kichrayadi va markazi ekran chetidan shuncha ichkarida turadi: forma maydonlari
  /// (sahifa chetidan 32 pt) va tanlash qatoridagi «⌄» ochiq qoladi, shar esa doim qo'l ostida.
  static const _dockScale = 0.78;
  static const _dockInset = 14.0;

  @override
  void initState() {
    super.initState();
    _exec = AgentUiExecutor(
      driver: this,
      hub: ref.read(agentFocusHubProvider),
      prefills: ref.read(agentPrefillProvider.notifier),
    );
    _life = AppLifecycleListener(onStateChange: _onLife);
    WidgetsBinding.instance.addPostFrameCallback((_) => _attach());
  }

  void _attach() {
    if (!mounted) return;
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) {
      // Navigator hali qurilmagan — keyingi kadrda.
      WidgetsBinding.instance.addPostFrameCallback((_) => _attach());
      return;
    }
    final router = GoRouter.of(ctx);
    _router = router;
    router.routerDelegate.addListener(_onRoute);
    final watch = ref.read(routeWatchProvider);
    _watch = watch;
    watch.popups.addListener(_onWatch);
    watch.topName.addListener(_onWatch);
    watch.topIsForm.addListener(_onWatch);
    _onRoute();
  }

  @override
  void dispose() {
    _life.dispose();
    _router?.routerDelegate.removeListener(_onRoute);
    _watch?.popups.removeListener(_onWatch);
    _watch?.topName.removeListener(_onWatch);
    _watch?.topIsForm.removeListener(_onWatch);
    _peekTimer?.cancel();
    _exec.dispose();
    super.dispose();
  }

  void _onWatch() {
    if (mounted) setState(() {});
  }

  /// Sahifa almashdi: agent hozirgi joyni bilsin (`ui_context`).
  void _onRoute() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final router = _router;
      if (!mounted || router == null) return;
      final Uri? uri;
      try {
        uri = routeTop(router.routerDelegate.currentConfiguration);
      } catch (_) {
        return;
      }
      if (uri == null) return;
      ref.read(agentUiLocationProvider.notifier).set(AgentUiLocation(uri: uri, canGoBack: router.canPop()));
      setState(() {});
    });
  }

  void _onLife(AppLifecycleState s) {
    if (s != AppLifecycleState.hidden && s != AppLifecycleState.paused) return;
    // Ilova fonga ketdi: ovozli suhbat to'xtaydi (mikrofon fonda yozmaydi).
    if (ref.read(agentVoiceProvider(AgentVoiceArgs.window).exists)) {
      ref.read(agentVoiceProvider(AgentVoiceArgs.window).notifier).halt(AgentVoiceEnd.interrupted);
    }
    if (ref.read(agentVoiceProvider(AgentVoiceArgs.talk).exists)) {
      ref.read(agentVoiceProvider(AgentVoiceArgs.talk).notifier).halt(AgentVoiceEnd.interrupted);
    }
  }

  // — Oyna —

  void _onOpen(AgentWindowOpen req) {
    final window = ref.read(agentWindowProvider.notifier);
    window.opened(req.seq);
    window.clearPeek();
    // Matnli suhbat bu hisobga yopiq (kd2: o'chirilgan yoki pilotda emas): ovoz ochiq bo'lsa — ovozli suhbat,
    // aks holda oyna ochilmaydi (hech narsa aytilmaydi).
    final chatClosed = ref.read(agentChatProvider).closed;
    final voiceOn = ref.read(agentVoiceInfoProvider).value != null;
    if (chatClosed && !voiceOn) return;
    // Bosib gapirish ochiq (gapirib yozish shu hisobda bor): oynada bitta mikrofon — ovozli seans ochilmaydi.
    final talk = ref.read(agentTalkProvider) && !chatClosed;
    if (req.ask.isNotEmpty && !chatClosed) {
      _setVoice(false);
      unawaited(ref.read(agentChatProvider.notifier).ask(req.ask));
    } else if (talk) {
      _setVoice(false);
    } else if ((req.voice || chatClosed) && voiceOn) {
      _setVoice(true);
    }
    if (ref.read(agentWindowProvider).sheetOpen || _sheetShowing) return;
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    _sheetShowing = true;
    unawaited(HapticFeedback.lightImpact());
    unawaited(
      showAgentSheet(ctx, onCard: _cardOpen, onVoice: _setVoice).whenComplete(() {
        _sheetShowing = false;
        if (mounted) setState(() {});
      }),
    );
    setState(() {});
  }

  /// Ovozli suhbat yoqiladi yoki matnga qaytiladi (seans tugaydi).
  void _setVoice(bool on) {
    final window = ref.read(agentWindowProvider.notifier);
    if (!on && ref.read(agentVoiceProvider(AgentVoiceArgs.window).exists)) {
      ref.read(agentVoiceProvider(AgentVoiceArgs.window).notifier).end();
    }
    if (on && ref.read(agentVoiceProvider(AgentVoiceArgs.window).exists)) {
      final s = ref.read(agentVoiceProvider(AgentVoiceArgs.window));
      if (!s.open && s.phase != AgentVoicePhase.micDenied) {
        ref.read(agentVoiceProvider(AgentVoiceArgs.window).notifier).restart();
      }
    }
    window.setVoice(on);
  }

  /// Ilova topgan sahifa: hisob ocha olmasa — null.
  /// Oxirgi ekran ishi ([AgentDriveJob.seq]). Gapdan topilgan sahifa oyna yig'ilishini kutadi — shu orada server
  /// javobi (filtr, yoritish bilan) kelib ochgan bo'lsa, eski ish uni almashtirib yubormaydi.
  int _driveSeq = 0;

  Future<void> Function()? _routeOpen(String route, {required int seq}) {
    final path = Uri.parse(route).path;
    if (appRedirect(session: ref.read(sessionProvider), consentRequired: false, path: path) != null) {
      final ctx = rootNavigatorKey.currentContext;
      if (ctx != null && ctx.mounted) showSnack(ctx, AppLocalizations.of(ctx).commonPageClosed);
      return null;
    }
    return () async {
      await reveal();
      if (!mounted || _driveSeq != seq) return;
      working(true);
      try {
        await open(route);
      } finally {
        working(false);
      }
    };
  }

  /// Karta yoki natija qatori: oyna yig'iladi, sahifa ochiladi (qator yoritiladi). Ochib bo'lmasa — null.
  VoidCallback? _cardOpen(AgentCard card) {
    final route = agentCardRoute(card);
    if (route.isEmpty) return null;
    final path = Uri.parse(route).path;
    if (appRedirect(session: ref.read(sessionProvider), consentRequired: false, path: path) != null) return null;
    return () async {
      await reveal();
      if (!mounted) return;
      working(true);
      try {
        await open(route);
      } finally {
        working(false);
      }
    };
  }

  // — Ijrochi imkoniyatlari ([AgentUiDriver]) —

  @override
  Future<void> reveal() => ref.read(agentWindowProvider.notifier).minimize();

  @override
  Future<bool> open(String route) async {
    final router = _router;
    if (router == null) return false;
    final ok = openRouteFor(router, ref.read(sessionProvider), route);
    if (!ok) return false;
    // Sahifa qurilsin (ma'lumotini o'qishni boshlasin).
    await _frames(2);
    return true;
  }

  @override
  void back() {
    final router = _router;
    if (router == null) return;
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(Routes.cabinet);
    }
  }

  @override
  void toast(String text, {String level = 'info'}) {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted || text.trim().isEmpty) return;
    showSnack(ctx, text.trim());
  }

  @override
  void notFound() {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    showSnack(ctx, AppLocalizations.of(ctx).agentUiNotFound);
  }

  @override
  Future<void> tour(AgentUiStep step) async {
    if (!mounted) return;
    setState(() => _tour = step);
  }

  @override
  void working(bool on) {
    if (!mounted || _acting == on) return;
    setState(() => _acting = on);
  }

  Future<void> _frames(int n) async {
    for (var k = 0; k < n; k++) {
      final done = Completer<void>();
      WidgetsBinding.instance.addPostFrameCallback((_) => done.complete());
      WidgetsBinding.instance.scheduleFrame();
      await done.future;
    }
  }

  // — Javob pufakchasi —

  void _peek(String text) {
    if (ref.read(agentWindowProvider).sheetOpen || _sheetShowing) return;
    ref.read(agentWindowProvider.notifier).showPeek(_firstSentence(text));
    _peekTimer?.cancel();
    _peekTimer = Timer(const Duration(seconds: 7), () {
      if (mounted) ref.read(agentWindowProvider.notifier).clearPeek();
    });
  }

  void _clearPeek() {
    _peekTimer?.cancel();
    if (ref.read(agentWindowProvider).peek.isNotEmpty) ref.read(agentWindowProvider.notifier).clearPeek();
  }

  /// Ekranning istalgan joyiga tegilsa (sahifani surish, forma maydoni, tugma) pufakcha yo'qoladi — u ostidagi
  /// narsani yopib turmasin. Pufakchaning o'ziga tegilsa — qoladi (bosilsa oyna ochiladi).
  void _onAnyPointer(PointerDownEvent e) {
    if (_peekPointer == e.pointer) return;
    if (ref.read(agentWindowProvider).peek.isEmpty) return;
    _clearPeek();
  }

  /// Ishning o'zi gapiradigan qadamlari bor: tayyorlangan formada banner bor ("Agent tayyorladi, tekshirib saqlang"),
  /// yo'riqnoma o'z matnini ko'rsatadi — pufakcha ularni takrorlab, maydonlarni yopib qo'ymasin.
  static bool _speaksForItself(AgentDriveJob job) =>
      job.ui.steps.any((s) => s.kind == AgentStepKind.prefill || s.kind == AgentStepKind.tour);

  /// Javobning birinchi gapi (pufakcha qisqa bo'lsin; so'z bo'linmaydi, "…" yo'q).
  static String _firstSentence(String text) {
    final t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final m = RegExp(r'^.{12,}?[.!?](\s|$)').firstMatch(t);
    final first = (m?.group(0) ?? t).trim();
    if (first.length <= 160) return first;
    final cut = first.lastIndexOf(' ', 160);
    return first.substring(0, cut > 40 ? cut : 160).trim();
  }

  bool _hiddenAt(Uri uri) {
    final path = uri.path;
    for (final p in agentWindowHiddenPrefixes) {
      if (path == p || path.startsWith('$p/')) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Agent javobi ekranni boshqaradi.
    ref.listen(agentDriveProvider, (prev, next) {
      if (next == null || next.seq == prev?.seq) return;
      _driveSeq = next.seq;
      if (next.route.isNotEmpty && !next.ui.drives) {
        // Gapdan topilgan sahifa: oyna yig'iladi, sahifa ochiladi, javob shar yonida.
        final go = _routeOpen(next.route, seq: next.seq);
        if (go != null) {
          unawaited(
            go().then((_) {
              if (mounted && next.reply.isNotEmpty && !next.voice) _peek(next.reply);
            }),
          );
        }
        return;
      }
      if (next.card case final card? when !next.ui.drives) {
        // Ekran so'ralgan, qadam yo'q, bitta karta — o'zi ochiladi (oyna yig'iladi).
        final go = _cardOpen(card);
        if (go != null) {
          unawaited(Future<void>.sync(go));
          if (next.reply.isNotEmpty && !next.voice) {
            Future<void>.delayed(const Duration(milliseconds: 450), () => mounted ? _peek(next.reply) : null);
          }
        }
        return;
      }
      final quiet = _speaksForItself(next);
      if (quiet) _clearPeek();
      unawaited(
        _exec.run(next).then((_) {
          // Sahifa ochildi, oyna yig'ilgan: javob matni (necha ta topilgani) shar yonida qisqa. Ovozli suhbatda —
          // yordamchi o'zi aytadi; forma va yo'riqnoma — o'zi ko'rsatadi.
          if (mounted && !next.voice && !quiet && next.reply.isNotEmpty) _peek(next.reply);
        }),
      );
    });
    ref.listen(agentWindowProvider.select((w) => w.open), (_, next) {
      if (next != null) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _onOpen(next) : null);
    });
    // Yordamchi shu hisobga yopildi (pilotdan chiqarildi, o'chirildi — 404 `agent_not_in_pilot`): oyna va ovozli
    // suhbat jim yopiladi, shar yo'qoladi (MD §B: "hide the agent button, show no error").
    ref.listen(agentVoiceInfoProvider, (prev, next) {
      if (prev?.value != null && next.hasValue && !next.isLoading && next.value == null) {
        _setVoice(false);
        unawaited(reveal());
      }
    });
    // Matnli suhbat yopildi (kd2: o'chirildi yoki pilotda emas): matnli oyna jim yopiladi. Mikrofon o'zi
    // yoqilmaydi — keyingi bosishda ovoz ochiq bo'lsa ovozli suhbat ochiladi ([_onOpen]).
    ref.listen(agentChatProvider.select((s) => s.closed), (prev, closed) {
      if (closed && prev == false && !ref.read(agentWindowProvider).voice) unawaited(reveal());
    });
    // Oyna yopiq turganda kelgan javob — shar yonida qisqa.
    ref.listen(agentChatProvider, (prev, next) {
      if (next.turns.isEmpty) return;
      final t = next.turns.last;
      final before = prev?.turns.where((p) => p.id == t.id).firstOrNull;
      if (t.status == AgentChatTurnStatus.done && before?.status == AgentChatTurnStatus.sending) {
        final a = t.answer;
        if (a != null && a.text.isNotEmpty) _peek(a.text);
      }
      if (before != null && t.notes.length > before.notes.length && t.notes.last.text.isNotEmpty) {
        _peek(t.notes.last.text);
      }
    });

    final window = ref.watch(agentWindowProvider);
    final voice = window.voice;
    AgentVoiceState? voiceState;
    if (voice) {
      // Ovozli suhbat oyna yopiq bo'lsa ham davom etadi (agent sahifa ochganda).
      voiceState = ref.watch(agentVoiceProvider(AgentVoiceArgs.window));
      ref.listen(agentVoiceProvider(AgentVoiceArgs.window), (prev, next) {
        if (next.end == AgentVoiceEnd.unavailable) {
          ref.read(agentWindowProvider.notifier).setVoice(false);
          return;
        }
        if ((prev?.lines.length ?? 0) < next.lines.length && !next.lines.last.mine) _peek(next.lines.last.text);
        if (prev != null && prev.open && !next.open && !window.sheetOpen && !_sheetShowing) {
          // Suhbat tugadi, oyna yopiq — shar tinch holatga qaytadi.
          ref.read(agentWindowProvider.notifier).setVoice(false);
        }
      });
    }

    AgentVoiceState? talkState;
    if (window.talk) {
      talkState = ref.watch(agentVoiceProvider(AgentVoiceArgs.talk));
      ref.listen(agentVoiceProvider(AgentVoiceArgs.talk), (prev, next) {
        if (next.end == AgentVoiceEnd.unavailable || (prev != null && prev.open && !next.open)) {
          ref.read(agentWindowProvider.notifier).setTalk(false);
          return;
        }
        if ((prev?.lines.length ?? 0) < next.lines.length && !next.lines.last.mine) _peek(next.lines.last.text);
      });
    }

    final available = ref.watch(agentVoiceInfoProvider).value != null;
    if (available) {
      ref.watch(agentUiContractProvider);
      // Bosib gapirish (gapirib yozish) mavjudligi oldindan bilinsin — oyna ochilganda tayyor tursin.
      ref.watch(liveSttAvailableProvider);
    }
    final chatBusy = ref.watch(agentChatProvider.select((s) => s.busy));
    final where = ref.watch(agentUiLocationProvider);
    final locked = ref.watch(appLockProvider.select((s) => s.blocksContent));
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom > 0;
    final popups = _watch?.popups.value ?? 0;
    final topName = _watch?.topName.value;
    final show =
        available &&
        !locked &&
        !keyboard &&
        popups == 0 &&
        _tour == null &&
        !window.sheetOpen &&
        !_sheetShowing &&
        !_hiddenAt(where.uri) &&
        !agentWindowHiddenNames.contains(topName);

    final AgentOrbMood mood;
    if (_acting) {
      mood = AgentOrbMood.acting;
    } else if (voiceState != null && voiceState.open) {
      mood = agentVoiceMood(voiceState);
    } else if (talkState != null && talkState.open) {
      mood = agentVoiceMood(talkState);
    } else if (chatBusy) {
      mood = AgentOrbMood.thinking;
    } else {
      mood = AgentOrbMood.idle;
    }

    final tour = _tour;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onAnyPointer,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          Positioned.fill(child: AgentDriveGlow(active: _acting)),
          if (tour != null)
            Positioned.fill(
              child: AgentTourOverlay(
                key: ValueKey('agent-tour-${tour.actionId}-${tour.tourId}'),
                tour: tour,
                open: open,
                where: () => ref.read(agentUiLocationProvider).uri,
                onDone: () => setState(() => _tour = null),
              ),
            ),
          if (available) _fabLayer(context, media, show: show, mood: mood, peek: window.peek, peekSeq: window.peekSeq),
        ],
      ),
    );
  }

  Widget _fabLayer(
    BuildContext context,
    MediaQueryData media, {
    required bool show,
    required AgentOrbMood mood,
    required String peek,
    required int peekSeq,
  }) {
    final l = AppLocalizations.of(context);
    final size = media.size;
    final pad = media.padding;
    const r = _fabSize / 2;
    final minY = pad.top + 64 + r;
    final maxY = math.max(minY, size.height - pad.bottom - 92 - r);
    final def = Offset(size.width - 12 - r, maxY);
    final at = _fab ?? def;
    final center = Offset(at.dx.clamp(12 + r, size.width - 12 - r), at.dy.clamp(minY, maxY));
    final right = center.dx > size.width / 2;
    // Eng ustki sahifa forma — shar kichrayib chetga suriladi (sudralayotganda — barmoq ostida, odatdagi o'lchamda).
    final docked = (_watch?.topIsForm.value ?? false) && !_dragging;
    final place = docked ? Offset(right ? size.width - _dockInset : _dockInset, center.dy) : center;
    final orbR = docked ? r * _dockScale : r;
    final reduce = reduceMotionOf(context);
    final showPeek = show && peek.isNotEmpty;
    if (showPeek && peekSeq != _peekSeen) _peekSeen = peekSeq;

    return Positioned.fill(
      child: IgnorePointer(
        ignoring: !show,
        child: Stack(
          children: [
            Positioned(
              top: place.dy - 26,
              left: right ? null : place.dx + orbR + 10,
              right: right ? size.width - place.dx + orbR + 10 : null,
              // Kirishi — pufakchaning o'z harakati (so'nib, kattalashib), ketishi — so'nib (keskin yo'qolmaydi).
              child: AnimatedSwitcher(
                duration: reduce ? Duration.zero : const Duration(milliseconds: 320),
                reverseDuration: reduce ? Duration.zero : const Duration(milliseconds: 220),
                switchInCurve: const Threshold(0),
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, a) => FadeTransition(opacity: a, child: child),
                layoutBuilder: (current, previous) =>
                    Stack(alignment: right ? Alignment.topRight : Alignment.topLeft, children: [...previous, ?current]),
                child: showPeek
                    ? _Peek(
                        key: ValueKey('agent-peek-$peekSeq'),
                        text: peek,
                        maxWidth: math.min(260, size.width - _fabSize - 48),
                        onTap: () => ref.read(agentWindowProvider.notifier).open(),
                        onPointer: (p) => _peekPointer = p,
                        label: l.agentPeekOpen,
                      )
                    : const SizedBox.shrink(key: ValueKey('agent-peek-none')),
              ),
            ),
            AnimatedPositioned(
              duration: _dragging || reduce ? Duration.zero : const Duration(milliseconds: 320),
              curve: Curves.easeOutBack,
              left: place.dx - r,
              top: place.dy - r,
              width: _fabSize,
              height: _fabSize,
              child: AnimatedOpacity(
                duration: reduce ? Duration.zero : const Duration(milliseconds: 220),
                opacity: show ? 1 : 0,
                child: AnimatedScale(
                  duration: reduce ? Duration.zero : const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  scale: !show
                      ? 0.6
                      : docked
                      ? _dockScale
                      : 1,
                  child: Theme(
                    data: AppTheme.aiNight(),
                    child: Semantics(
                      button: true,
                      label: l.agentWindowOpen,
                      onLongPressHint: l.agentVoiceStart,
                      child: GestureDetector(
                        key: const ValueKey('agent-fab'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => ref.read(agentWindowProvider.notifier).open(),
                        onLongPress: () {
                          unawaited(HapticFeedback.mediumImpact());
                          ref.read(agentWindowProvider.notifier).open(voice: !ref.read(agentTalkProvider));
                        },
                        // Joy holatda yig'iladi (kadrlar orasida bir nechta barmoq hodisasi kelsa ham hech biri
                        // yo'qolmaydi — eski joydan hisoblanmaydi).
                        onPanStart: (_) => setState(() {
                          _dragging = true;
                          _fab = center;
                        }),
                        onPanUpdate: (d) => setState(() => _fab = (_fab ?? center) + d.delta),
                        onPanEnd: (_) => setState(() {
                          _dragging = false;
                          // Yon chetga yopishadi.
                          final now = _fab ?? center;
                          final x = now.dx > size.width / 2 ? size.width - 12 - r : 12 + r;
                          _fab = Offset(x, now.dy.clamp(minY, maxY));
                        }),
                        onPanCancel: () => setState(() => _dragging = false),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.brandBlue.withValues(alpha: 0.45),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: AgentOrb(size: _fabSize, mood: mood),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shar yonidagi qisqa javob: bosilsa oyna ochiladi.
class _Peek extends StatefulWidget {
  const _Peek({
    super.key,
    required this.text,
    required this.maxWidth,
    required this.onTap,
    required this.onPointer,
    required this.label,
  });

  final String text;
  final double maxWidth;
  final VoidCallback onTap;

  /// Barmoq pufakchaga tegdi (ekranga tegilganda yopilish undan oldin biladi).
  final ValueChanged<int> onPointer;
  final String label;

  @override
  State<_Peek> createState() => _PeekState();
}

class _PeekState extends State<_Peek> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _in.value = 1;
    } else if (!_in.isAnimating && _in.value == 0) {
      unawaited(_in.forward());
    }
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: AppTheme.aiNight(),
    child: Builder(
      builder: (context) {
        final theme = Theme.of(context);
        final cs = theme.colorScheme;
        final a = CurvedAnimation(parent: _in, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: a,
          child: ScaleTransition(
            scale: Tween(begin: 0.92, end: 1.0).animate(a),
            child: Semantics(
              button: true,
              label: widget.label,
              child: Listener(
                onPointerDown: (e) => widget.onPointer(e.pointer),
                child: GestureDetector(
                  onTap: widget.onTap,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: widget.maxWidth, minHeight: 48),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.aiNight(cs).last.withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: cs.primary.withValues(alpha: 0.6)),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 16)],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: FitText(
                          widget.text,
                          key: const ValueKey('agent-peek-text'),
                          style: theme.textTheme.bodyMedium!.copyWith(color: cs.onSurface, height: 1.35),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

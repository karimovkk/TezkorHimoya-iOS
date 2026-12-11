import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/agent_outreach.dart';
import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/calls/active_call.dart';
import 'package:tezkor_himoya_app/core/calls/ringing_call.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/launch/launch_hold.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';
import 'package:tezkor_himoya_app/core/router/intro_state.dart';
import 'package:tezkor_himoya_app/core/router/navigator_keys.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/security/app_lock_controller.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';

import '../logic/agent_voice_controller.dart';
import 'agent_labels.dart';

/// `/ws/users/me` hodisalari (testlarda soxta oqim).
final agentCallEventsProvider = Provider<Stream<Map<String, dynamic>>>((ref) => ref.watch(userSocketProvider).events);

/// `/ws/users/me` qayta ulandi: uzilish paytida o'tkazib yuborilgan jiringlash REST'dan tiklanadi. Testlarda — bo'sh.
final agentCallReconnectsProvider = Provider<Stream<void>>((ref) {
  if (!ref.watch(socketWatchEnabledProvider)) return const Stream.empty();
  return ref.watch(userSocketProvider).reconnected;
});

/// Jiringlash kutadi: ilova qulfi mazmunni yopib turibdi, ishga tushish navbati yoki intro tugamagan, qo'ng'iroq
/// yoki ovozli seans ketmoqda (audio band; server ikkinchi ovozli seansni rad etadi).
final agentCallHeldProvider = Provider<bool>(
  (ref) =>
      ref.watch(appLockProvider.select((s) => s.blocksContent)) ||
      ref.watch(launchHoldProvider.select((h) => h.isNotEmpty)) ||
      !ref.watch(introDoneProvider) ||
      ref.watch(activeCallProvider.select((c) => c != null)) ||
      ref.watch(agentVoiceOpenProvider) > 0,
);

/// Agent qo'ng'irog'i (kdoc §2): ilova ochiq turganda `/ws/users/me` dan jiringlash keladi — pastdan oyna
/// (belgi, nima haqida, [Javob berish] / [Rad etish]). Javob — ovozli seans shu urinish bilan (`?call=`), rad —
/// `POST …/decline`. Jiringlash muddati o'tsa yoki `agent.call.cancelled` kelsa oyna o'zi yopiladi. Ilova qulfi,
/// fon, qo'ng'iroq, ovozli seans yoki odatdagi kiruvchi qo'ng'iroq jiringlayotganda oyna chiqmaydi (ko'rinib
/// turgani yashiriladi, keyin qaytadi). Socket hodisasi qayta yuborilmaydi: kirishda, ilova qaytganda va socket
/// qayta ulanganda hali jiringlayotgan qo'ng'iroq `GET …/calls?state=ringing` dan tiklanadi (backend 10 daqiqagacha
/// kutadi; oyna ko'pi bilan [ringFor]). O'tkazib yuborilgani — «AI yordamchi» sahifasidagi qo'ng'iroqlar ro'yxatida.
/// Faqat tasdiqlangan advokat/yurist (agent imkoniyatlari shu hisobda).
class AgentCallHost extends ConsumerStatefulWidget {
  const AgentCallHost({super.key, required this.child, this.navigatorKey, this.consentRequired = false});

  final Widget child;
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Majburiy rozilik qabul qilinmagan (`app.dart` beradi): jiringlash kutadi. Ruxsat etilgan sahifada (chat,
  /// qo'ng'iroq) turilsa ham «Javob berish»dan keyingi ovozli seans sahifasi darvozaga qaytarilardi.
  final bool consentRequired;

  static const routeName = 'agent-call-sheet';

  /// Oyna ko'pi bilan shuncha turadi (backend muddati uzunroq bo'lsa ham).
  static const ringFor = Duration(seconds: 60);

  /// Bu sahifalar ustida oyna ochilmaydi (`/auth…` ham): majburiy rozilik darvozasi «Javob berish»dan keyingi ovozli
  /// seans sahifasini qaytarib yuborardi — jiringlash yo'qolardi. Jiringlash qoladi, [retryEvery] da qayta uriniladi.
  static const blockedPaths = {
    Routes.splash,
    Routes.useWeb,
    Routes.pending,
    Routes.consents,
    Routes.call,
    Routes.incomingCall,
  };

  static const retryEvery = Duration(seconds: 2);

  @override
  ConsumerState<AgentCallHost> createState() => _AgentCallHostState();
}

class _AgentCallHostState extends ConsumerState<AgentCallHost> {
  StreamSubscription<Map<String, dynamic>>? _sub;
  StreamSubscription<void>? _reconnects;
  late final AppLifecycleListener _life;
  bool _foreground = true;
  DateTime? _recoveredAt;

  /// Ko'rsatilayotgan yoki kutilayotgan jiringlash.
  AgentCallRing? _ring;
  DateTime? _until;
  Route<void>? _route;
  Timer? _expire;
  Timer? _retry;
  bool _showQueued = false;
  final _seen = <String>{};

  GlobalKey<NavigatorState> get _key => widget.navigatorKey ?? rootNavigatorKey;

  @override
  void initState() {
    super.initState();
    final s = WidgetsBinding.instance.lifecycleState;
    _foreground = s == null || s == AppLifecycleState.resumed || s == AppLifecycleState.inactive;
    _life = AppLifecycleListener(
      onStateChange: (s) {
        final was = _foreground;
        _foreground = s == AppLifecycleState.resumed || s == AppLifecycleState.inactive;
        if (!_foreground) return;
        _showLater();
        if (!was) unawaited(_recover());
      },
    );
    ref.listenManual(agentSellerKeyProvider, (_, next) => _listen(next), fireImmediately: true);
    // Mavjudlik (kd2.md: `GET /agent/voice/info`): yopildi — jiringlash olib tashlanadi; endi ochildi (pilot
    // kengaytirildi) — hali jiringlayotgan qo'ng'iroq darhol so'raladi.
    ref.listenManual(agentVoiceInfoProvider, (prev, next) {
      if (next.hasValue && next.value == null) {
        _drop();
      } else if (next.value != null && prev != null && prev.hasValue && prev.value == null) {
        _recoveredAt = null;
        unawaited(_recover());
      }
    });
    ref.listenManual(agentCallHeldProvider, (_, held) => held ? _hide() : _showLater());
    ref.listenManual(ringingCallIdProvider, (_, next) => next != null ? _hide() : _showLater());
  }

  @override
  void didUpdateWidget(AgentCallHost old) {
    super.didUpdateWidget(old);
    if (widget.consentRequired == old.consentRequired) return;
    widget.consentRequired ? _hide() : _showLater();
  }

  /// Kadr oxirida: kutish tugashi (intro, qulf) bilan bir kadrda router sahifani almashtiradi — oyna eski sahifaga
  /// qo'shilib, u bilan birga olib tashlanardi. Kadr tugagach router va Navigator sahifalari bir xil.
  void _showLater() {
    if (_showQueued) return;
    _showQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showQueued = false;
      if (mounted) _show();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _listen(String? seller) {
    unawaited(_sub?.cancel());
    unawaited(_reconnects?.cancel());
    _sub = null;
    _reconnects = null;
    _recoveredAt = null;
    if (seller == null) {
      _drop();
      return;
    }
    _sub = ref.read(agentCallEventsProvider).listen(_onEvent);
    _reconnects = ref.read(agentCallReconnectsProvider).listen((_) => unawaited(_recover()));
    unawaited(_recover());
  }

  void _onEvent(Map<String, dynamic> e) {
    final cancelled = AgentCallRing.cancelledOf(e);
    if (cancelled != null) {
      if (_ring?.attemptId == cancelled) _drop();
      _seen.add(cancelled);
      return;
    }
    final ring = AgentCallRing.of(e);
    if (ring != null) unawaited(_offerIfOpen(ring));
  }

  /// Ovozli yordamchi bu hisobga yopiq (pilot ro'yxatida yo'q — fon vazifalari pilotni bilmaydi, kd2.md): javob
  /// berib bo'lmaydigan jiringlash chiqmaydi. Mavjudlik hali bilinmasa — avval o'sha (oyna ochilib-yopilmasin);
  /// tekshirib bo'lmasa (internet) — oyna chiqadi, ovozli sahifa o'zi tekshiradi.
  Future<void> _offerIfOpen(AgentCallRing ring) async {
    final v = ref.read(agentVoiceInfoProvider);
    var open = true;
    if (v.hasValue && !v.isLoading) {
      open = v.value != null;
    } else {
      try {
        open = await ref.read(agentVoiceInfoProvider.future) != null;
      } catch (_) {}
      if (!mounted) return;
    }
    if (open) {
      _offer(ring);
    } else {
      _seen.add(ring.attemptId);
    }
  }

  /// Hali jiringlayotgan qo'ng'iroq (socket uzilganda yoki ilova fonda turganda kelgani): eng yangisi — o'sha oyna
  /// bilan. 10 s da ko'pi bilan bir marta; xato — jim (keyingi safar).
  Future<void> _recover() async {
    if (ref.read(agentSellerKeyProvider) == null || _ring != null) return;
    final now = DateTime.now();
    if (_recoveredAt != null && now.difference(_recoveredAt!) < const Duration(seconds: 10)) return;
    _recoveredAt = now;
    try {
      // Avval mavjudlik: yopiq bo'lsa (pilotda emas) qo'ng'iroqlar so'ralmaydi.
      if (await ref.read(agentVoiceInfoProvider.future) == null) return;
      if (!mounted || _ring != null) return;
      final calls = await ref.read(agentApiProvider).calls(limit: 5, state: 'ringing');
      if (!mounted || _ring != null) return;
      final at = DateTime.now();
      final live = calls.where((c) => c.answerableAt(at) && !_seen.contains(c.id)).toList()
        ..sort((a, b) => (b.createdAt ?? at).compareTo(a.createdAt ?? at));
      if (live.isEmpty) return;
      final c = live.first;
      _offer(
        AgentCallRing(
          attemptId: c.id,
          kind: c.kind,
          lang: c.lang,
          subjectType: c.subjectType,
          subjectId: c.subjectId,
          expiresAt: c.ringExpiresAt,
        ),
      );
    } catch (_) {
      // O'chiq imkoniyat yoki tarmoq — jim.
    }
  }

  void _offer(AgentCallRing ring) {
    if (_seen.contains(ring.attemptId)) return;
    _seen.add(ring.attemptId);
    if (_seen.length > 50) _seen.remove(_seen.first);
    final now = DateTime.now();
    final cap = now.add(AgentCallHost.ringFor);
    var until = ring.expiresAt ?? cap;
    if (until.isAfter(cap)) until = cap;
    if (!until.isAfter(now)) return;
    _drop();
    _ring = ring;
    _until = until;
    _expire = Timer(until.difference(now), () {
      _drop();
      ref.invalidate(agentCallsProvider);
    });
    _show();
  }

  bool get _blocked {
    if (!_foreground || widget.consentRequired) return true;
    return ref.read(agentCallHeldProvider) || ref.read(ringingCallIdProvider) != null;
  }

  void _show() {
    final ring = _ring;
    if (ring == null || _route != null || _blocked || !mounted) return;
    if (_until != null && !_until!.isAfter(DateTime.now())) return _drop();
    final nav = _key.currentState;
    final context = _key.currentContext;
    if (nav == null || context == null) return;
    if (_pathBlocked(context)) {
      _retry ??= Timer(AgentCallHost.retryEvery, () {
        _retry = null;
        _show();
      });
      return;
    }
    unawaited(HapticFeedback.heavyImpact());
    // Foydalanuvchi yopdi (javob, rad, "orqaga", surish, fonni bosish) — oyna yopilish yo'li bilan; sahifasi bilan
    // birga olib tashlansa (router sahifani almashtirdi) — yo'q.
    var closed = false;
    final route = ModalBottomSheetRoute<void>(
      builder: (sheet) => PopScope(
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) closed = true;
        },
        child: SheetFrame(
          child: _RingSheet(
            ring: ring,
            onAnswer: () {
              Navigator.of(sheet).pop();
              _answer(ring);
            },
            onDecline: () {
              Navigator.of(sheet).pop();
              _decline(ring);
            },
          ),
        ),
      ),
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      sheetAnimationStyle: sheetMotionOf(context),
      settings: const RouteSettings(name: AgentCallHost.routeName),
    );
    _route = route;
    unawaited(
      nav.push(route).whenComplete(() {
        if (_route != route) return;
        _route = null;
        if (_ring?.attemptId != ring.attemptId) return;
        if (closed) {
          // Oyna "orqaga" bilan yopildi — jiringlash shu yerda tugaydi (javobsiz qoladi, hub ro'yxatida).
          _clear();
        } else {
          // Sahifasi bilan olib tashlandi — jiringlash qoladi, oyna qaytadi.
          _retry ??= Timer(AgentCallHost.retryEvery, () {
            _retry = null;
            _show();
          });
        }
      }),
    );
  }

  /// Joriy sahifa [AgentCallHost.blockedPaths] da (router yo'q — testlar — ochiq; o'qib bo'lmadi — kutiladi).
  static bool _pathBlocked(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router == null) return false;
    final String path;
    try {
      path = router.state.uri.path;
    } catch (_) {
      return true;
    }
    return path.isNotEmpty && (AgentCallHost.blockedPaths.contains(path) || path.startsWith(Routes.welcome));
  }

  void _answer(AgentCallRing ring) {
    _clear();
    final context = _key.currentContext;
    if (context == null) return;
    unawaited(GoRouter.of(context).push<void>(Routes.agentVoiceFor(call: ring.attemptId)));
  }

  Future<void> _decline(AgentCallRing ring) async {
    _clear();
    try {
      await ref.read(agentApiProvider).declineCall(ring.attemptId);
    } catch (_) {
      // Muddati o'tgan yoki allaqachon javob berilgan — jim.
    }
    if (mounted) ref.invalidate(agentCallsProvider);
  }

  void _clear() {
    _expire?.cancel();
    _expire = null;
    _retry?.cancel();
    _retry = null;
    _ring = null;
    _until = null;
  }

  void _drop() {
    final route = _route;
    _route = null;
    _clear();
    if (route != null && route.isActive) route.navigator?.removeRoute(route);
  }

  /// Oyna yashiriladi, jiringlash esa qoladi (kutish tugagach qaytadi, muddati o'tmagan bo'lsa).
  void _hide() {
    final route = _route;
    if (route == null) return;
    _route = null;
    if (route.isActive) route.navigator?.removeRoute(route);
  }

  @override
  void dispose() {
    _life.dispose();
    unawaited(_sub?.cancel());
    unawaited(_reconnects?.cancel());
    _expire?.cancel();
    _retry?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _RingSheet extends StatelessWidget {
  const _RingSheet({required this.ring, required this.onAnswer, required this.onDecline});

  final AgentCallRing ring;
  final VoidCallback onAnswer;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = ring.title.isNotEmpty ? serverText(context, ring.title) : AgentLabels.ring(l, ring.kind);
    final body = ring.body.isNotEmpty ? serverText(context, ring.body) : l.agentRingTitle;
    return ActionSheet(
      key: ValueKey('agent-ring-${ring.attemptId}'),
      icon: AgentLabels.ringIcon(ring.kind),
      title: title,
      lead: body,
      confirmLabel: l.agentRingAnswer,
      onConfirm: onAnswer,
      cancelLabel: l.agentRingDecline,
      onCancel: onDecline,
    );
  }
}

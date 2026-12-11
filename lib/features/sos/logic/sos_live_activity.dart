import 'dart:async';
import 'dart:ui' show AppLifecycleState;

import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show AppLifecycleListener;

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/live_activity/live_activity_service.dart';
import 'package:tezkor_himoya_app/core/live_activity/live_content.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import '../data/models/sos_category.dart';
import '../data/models/sos_request.dart';
import '../data/sos_repository.dart';

/// SOS holati Dynamic Island va ekran qulfida (2026-11-30, egasi: "SOS yuborilgach boshqa ilovaga
/// chiqib ketsa ham orolda jonli holat turadi").
///
/// - [track] — `POST /sos` qabul qilingach: "Advokat qidirilmoqda" va yuborilganidan beri o'sib
///   boruvchi taymer (taymer ilova yopiq bo'lsa ham yuradi); xona bo'lsa — "Advokat topildi",
///   advokat ismi va "Chatni ochish".
/// - Kuzatuv: ilova ko'rinib turganda har [poll] da `GET /sos/{id}`, `/ws/users/me` dagi SOS va
///   chat hodisalarida va ilova qaytganda — darhol. Ilova yopiq turganda holat yangilanmaydi (push
///   yo'q): qaytganda yangilanadi.
/// - Yakunlangan murojaat — 2 daqiqa ekran qulfida qoladi, keyin yo'qoladi. Ulanganidan keyin
///   [connectedKeep] o'tsa — orol yopiladi (chat o'z ishini qiladi).
/// - [resume] — ilova qayta ishga tushganda ochiq SOS orolini davom ettiradi (faqat mijoz).
///
/// Bir vaqtda bitta SOS kuzatiladi (yangisi eskisini almashtiradi).
final sosLiveActivityProvider = NotifierProvider<SosLiveActivity, String>(SosLiveActivity.new);

class SosLiveActivity extends Notifier<String> {
  /// [active] — testlarda soxta xizmat bilan yoqiladi (standart — Live Activity bor joyda, ya'ni iPhone).
  SosLiveActivity({this.active, this.visible});

  final bool? active;

  /// Ilova ko'rinib turibdimi (testlarda; standart — tizim holati).
  final bool Function()? visible;

  static const poll = Duration(seconds: 6);
  static const relevance = 90.0;
  static const endDismiss = Duration(minutes: 2);
  static const connectedKeep = Duration(minutes: 30);

  SosRequest? _last;
  String _phase = '';
  DateTime? _connectedAt;
  Timer? _timer;
  StreamSubscription<Map<String, dynamic>>? _events;
  AppLifecycleListener? _lifecycle;
  bool _busy = false;

  LiveActivityService get _live => ref.read(liveActivityProvider);
  AppLocalizations get _l => lookupAppLocalizations(ref.read(localeProvider));

  @override
  String build() {
    // Sessiya bu yerda tinglanmaydi (Live Activity yo'q joyda — Android, testlar — u yaratilmasin): chiqishda
    // orollarni ilova o'zi yopadi, kuzatuv esa keyingi o'qishda to'xtaydi ([refresh]).
    ref.onDispose(_stop);
    return '';
  }

  bool get _on => active ?? _live.enabled;

  bool get _client {
    final s = ref.read(sessionProvider);
    return s.isSignedIn && s.isClient;
  }

  bool get _visible => visible?.call() ?? SchedulerBinding.instance.lifecycleState == AppLifecycleState.resumed;

  /// Yangi SOS so'rovi qabul qilindi (ilova ekranda — orol ochiladi).
  Future<void> track(SosRequest r) async {
    // Live Activity yo'q joyda (Android, testlar) kuzatuv ham, so'rovlar ham yo'q.
    if (r.id.isEmpty || !_on || !_client) return;
    if (state.isNotEmpty && state != r.id) await _live.end(LiveKind.sos, state);
    _last = r;
    _phase = '';
    _connectedAt = null;
    _owner = ref.read(sessionProvider).user?.id;
    state = r.id;
    await _apply(r, create: true);
    _watch();
  }

  /// Ilova qayta ishga tushdi: ochiq SOS orolini topib, holatini yangilaydi.
  Future<void> resume() async {
    if (!_on || !_client) return;
    final open = await _live.active();
    if (!ref.mounted || !_client) return;
    final ids = [
      for (final a in open)
        if (a.kind == LiveKind.sos) a.refId,
    ];
    if (ids.isEmpty) {
      if (state.isNotEmpty) _stop();
      return;
    }
    if (state.isEmpty) state = ids.first;
    _watch();
    await refresh();
  }

  /// Kuzatilayotgan so'rovni qayta o'qiydi.
  Future<void> refresh() async {
    final id = state;
    if (id.isEmpty || _busy) return;
    // Hisobdan chiqildi yoki boshqa hisob — kuzatuv to'xtaydi.
    if (!_client || (_owner != null && _owner != ref.read(sessionProvider).user?.id)) {
      _stop();
      return;
    }
    _busy = true;
    try {
      final r = await ref.read(sosRepositoryProvider).detail(id);
      if (!ref.mounted || state != id) return;
      _last = r;
      await _apply(r, create: false);
    } on ApiError catch (e) {
      // Murojaat yo'q (o'chirilgan) — orol yopiladi; tarmoq xatosi — keyingi safar.
      if (e.isNotFound && ref.mounted && state == id) {
        await _live.end(LiveKind.sos, id);
        _stop();
      }
    } catch (_) {
      // Keyingi o'qishda.
    } finally {
      _busy = false;
    }
  }

  Future<void> _apply(SosRequest r, {required bool create}) async {
    final l = _l;
    final cancelled = const {
      'cancelled',
      'canceled',
      'expired',
      'missed',
      'failed',
      'rejected',
    }.contains(r.status.toLowerCase());
    final phase = r.isFinished
        ? (cancelled ? SosLivePhase.cancelled : SosLivePhase.done)
        : (r.connected ? SosLivePhase.connected : SosLivePhase.searching);
    final category = _category(l, r.category);
    final person = (r.dutyName ?? '').trim();
    final content = switch (phase) {
      SosLivePhase.searching => LiveContent(
        phase: phase,
        title: l.sosLiveSearching,
        subtitle: category,
        startedAt: r.createdAt ?? DateTime.now(),
        timerLabel: l.sosLiveTimer,
      ),
      SosLivePhase.connected => LiveContent(
        phase: phase,
        title: l.sosConnectedTitle,
        subtitle: person.isNotEmpty ? person : l.sosDutyLawyer,
        person: person,
        badge: l.sosLiveBadge,
      ),
      SosLivePhase.cancelled => LiveContent(phase: phase, title: l.sosHistoryCancelled, subtitle: category),
      _ => LiveContent(phase: phase, title: l.sosLiveDone, subtitle: category),
    };
    final alert = _phase.isNotEmpty && _phase != phase && phase == SosLivePhase.connected
        ? LiveAlert(title: l.sosConnectedTitle, body: person.isNotEmpty ? person : l.sosDutyLawyer)
        : null;
    _phase = phase;
    if (phase == SosLivePhase.done || phase == SosLivePhase.cancelled) {
      await _live.end(LiveKind.sos, r.id, last: content, dismissAfter: endDismiss);
      _stop();
      return;
    }
    if (phase == SosLivePhase.connected) {
      _connectedAt ??= DateTime.now();
      if (DateTime.now().difference(_connectedAt!) > connectedKeep) {
        await _live.end(LiveKind.sos, r.id, last: content, dismissAfter: Duration.zero);
        _stop();
        return;
      }
    }
    final room = r.roomId;
    final header = LiveHeader(
      kind: LiveKind.sos,
      refId: r.id,
      appName: l.commonAppName,
      headline: l.sosTitle,
      route: room != null ? Routes.clientChat(room) : '',
      actions: [if (room != null) LiveAction(label: l.sosOpenChat, route: Routes.clientChat(room))],
    );
    if (create) {
      _lastRoom = room;
      await _live.show(header, content, alert: alert, relevance: relevance);
      return;
    }
    // Sarlavha qismi (tugma) yangilanmaydi: xona paydo bo'lganda orol qayta yaratiladi — faqat ilova
    // ekranda (iOS fonda yangisini ochmaydi); fonda — mavjudi yangilanadi.
    if (room != null && _lastRoom != room && _visible) {
      _lastRoom = room;
      await _live.end(LiveKind.sos, r.id);
      await _live.show(header, content, alert: alert, relevance: relevance);
      return;
    }
    await _live.update(LiveKind.sos, r.id, content, alert: alert, relevance: relevance);
  }

  static String _category(AppLocalizations l, String key) => switch (key) {
    SosCategory.arrest => l.sosCatArrest,
    SosCategory.police => l.sosCatPolice,
    SosCategory.court => l.sosCatCourt,
    SosCategory.search => l.sosCatSearch,
    SosCategory.contract => l.sosCatContract,
    _ => l.sosCatOther,
  };

  String? _lastRoom;

  /// Kuzatuv boshlangan hisob.
  String? _owner;

  void _watch() {
    _timer?.cancel();
    _timer = Timer.periodic(poll, (_) {
      if (_visible) unawaited(refresh());
    });
    _lifecycle ??= AppLifecycleListener(onResume: () => unawaited(refresh()));
    _events ??= ref.read(userSocketProvider).events.listen((e) {
      final name = str(e['event']).toLowerCase();
      if (name.contains('sos') || name.startsWith('secure_chat') || name.startsWith('notification')) {
        unawaited(refresh());
      }
    });
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    unawaited(_events?.cancel());
    _events = null;
    _lifecycle?.dispose();
    _lifecycle = null;
    _last = null;
    _lastRoom = null;
    _owner = null;
    _phase = '';
    _connectedAt = null;
    if (ref.mounted) state = '';
  }

  /// Oxirgi ma'lum holat (testlar uchun).
  SosRequest? get last => _last;
}

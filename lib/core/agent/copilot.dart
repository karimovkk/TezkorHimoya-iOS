import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'agent_gate.dart';
import 'agent_providers.dart';

/// Qo'ng'iroqdagi AI yordamchi holati (`GET /agent/copilot/{call_id}/status`, MD §9.3): rozilik — har ishtirokchi.
@immutable
class CopilotStatus {
  const CopilotStatus({
    required this.enabled,
    this.ready = false,
    this.mine,
    this.missing = 0,
    this.denied = 0,
    this.required = 0,
  });

  final bool enabled;
  final bool ready;

  /// Mening oxirgi javobim: true / false / null — hali javob bermaganman.
  final bool? mine;
  final int missing;
  final int denied;
  final int required;

  /// Kimdir yordamchini so'ragan (rozi bo'lgan), men hali javob bermaganman va hech kim rad etmagan — karta.
  /// Backend `enabled` ni yo'l ochiq bo'lsa doim `true` beradi: so'rov bo'lmagan qo'ng'iroqda hamma "javob
  /// bermagan" (`missing == required`) — karta chiqmaydi.
  bool get asksMe => enabled && mine == null && required > 0 && missing < required && denied == 0;

  factory CopilotStatus.fromJson(Object? body) {
    final j = dict(body);
    final c = dict(j['consent']);
    return CopilotStatus(
      enabled: boolOf(j['enabled']),
      ready: boolOf(c['ready']),
      mine: c['mine'] is bool ? c['mine'] as bool : null,
      missing: intOf(c['missing']),
      denied: intOf(c['denied']),
      required: intOf(c['required']),
    );
  }
}

/// Rozilik kartasi holati.
@immutable
class CopilotAsk {
  const CopilotAsk({this.show = false, this.busy = false, this.failed = false});

  final bool show;
  final bool busy;
  final bool failed;
}

/// Widget testlarida o'chiq (qo'ng'iroq testlari so'rovlar ro'yxatini aniq tekshiradi); o'z testida yoqiladi.
final copilotAskEnabledProvider = Provider<bool>((ref) => !Platform.environment.containsKey('FLUTTER_TEST'));

final copilotAskProvider = NotifierProvider.autoDispose.family<CopilotAskController, CopilotAsk, String>(
  CopilotAskController.new,
);

/// Qo'ng'iroq davomida holat har [pollEvery] da so'raladi (yordamchini istalgan paytda so'rashlari mumkin):
/// [CopilotStatus.asksMe] — karta; men javob berdim — so'rov to'xtaydi. O'chiq (`agent_copilot_disabled`, 404) —
/// hech narsa, qayta so'ralmaydi. Vaqtincha xato (tarmoq, 429, 5xx) — kechroq yana: 15 → 30 → 60 s ([retryAfter]),
/// qo'ng'iroq davomida to'xtamaydi (aks holda keyin so'ralgan rozilik hech qachon so'ralmasdi). Qo'ng'iroq tugasa
/// qatlam uni kuzatmaydi — provayder yopiladi. Javob `POST …/consent {allowed, platform}`; rad etilsa backend
/// o'sha zahoti sessiyani to'xtatadi va matnni o'chiradi. Har ishtirokchi (advokat ham) — backend rozilikni hamma
/// qatnashchidan so'raydi.
class CopilotAskController extends Notifier<CopilotAsk> {
  CopilotAskController(this.callId);

  final String callId;

  static const pollEvery = Duration(seconds: 15);
  static const maxBackoff = Duration(seconds: 60);

  /// [failures] ketma-ket xatodan keyingi kutish: 15, 30, 60, 60 … s.
  static Duration retryAfter(int failures) {
    var d = pollEvery;
    for (var i = 1; i < failures && d < maxBackoff; i++) {
      d *= 2;
    }
    return d < maxBackoff ? d : maxBackoff;
  }

  Timer? _next;
  int _failures = 0;
  bool _stopped = false;

  @override
  CopilotAsk build() {
    ref.onDispose(() {
      _stopped = true;
      _next?.cancel();
    });
    if (callId.isEmpty || !ref.read(copilotAskEnabledProvider)) return const CopilotAsk();
    scheduleMicrotask(_check);
    return const CopilotAsk();
  }

  void _schedule([Duration after = pollEvery]) {
    _next?.cancel();
    if (!_stopped && ref.mounted) _next = Timer(after, _check);
  }

  Future<void> _check() async {
    if (_stopped || !ref.mounted) return;
    try {
      final s = await ref.read(agentApiProvider).copilotStatus(callId);
      if (_stopped || !ref.mounted) return;
      _failures = 0;
      // Javob yuborilayotganda karta holatiga tegilmaydi.
      if (!state.busy) state = CopilotAsk(show: s.asksMe, failed: s.asksMe && state.failed);
      if (s.mine != null) {
        _stopped = true;
        return;
      }
      _schedule();
    } catch (e) {
      if (_stopped || !ref.mounted) return;
      if (agentUnavailable(e)) {
        _stopped = true;
        if (!state.busy) state = const CopilotAsk();
        return;
      }
      _schedule(retryAfter(++_failures));
    }
  }

  Future<void> answer(bool allowed) async {
    if (state.busy) return;
    state = const CopilotAsk(show: true, busy: true);
    try {
      await ref
          .read(agentApiProvider)
          .copilotConsent(callId, allowed: allowed, platform: Platform.isIOS ? 'ios' : 'android');
      if (!ref.mounted) return;
      _stopped = true;
      _next?.cancel();
      state = const CopilotAsk();
    } catch (e) {
      if (!ref.mounted) return;
      // Qo'ng'iroq tugagan yoki imkoniyat o'chirilgan — karta yopiladi.
      if (agentUnavailable(e)) {
        _stopped = true;
        _next?.cancel();
        state = const CopilotAsk();
      } else {
        state = const CopilotAsk(show: true, failed: true);
      }
    }
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import 'package:tezkor_himoya_app/core/lawyer_assist/lawyer_assist_providers.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import 'agent_api.dart';
import 'agent_approval.dart';
import 'agent_gate.dart';
import 'agent_insights.dart';
import 'agent_outreach.dart';
import 'agent_voice_info.dart';
import 'client_update_draft.dart';

/// Shu hisobning pilot darvozasi ([AgentPilotGate]): hisob almashsa yoki [refreshAgentProbes] — yangisi (ochiq).
/// Mijozga ham (qo'ng'iroqdagi yordamchi roziligi): hisob bo'yicha.
final agentPilotGateProvider = Provider<AgentPilotGate>((ref) {
  ref.watch(sessionProvider.select((s) => s.isSignedIn ? s.user?.id : null));
  return AgentPilotGate();
});

final agentApiProvider = Provider<AgentApi>(
  (ref) => AgentApi(ref.watch(apiClientProvider), gate: ref.watch(agentPilotGateProvider)),
);

/// AI agent so'rovlari kimga yuboriladi: tasdiqlangan advokat/yurist (aks holda null — hech narsa so'ralmaydi).
final agentSellerKeyProvider = Provider<String?>(
  (ref) => ref.watch(
    sessionProvider.select((s) {
      final u = s.user;
      if (!s.isSignedIn || u == null || !u.isSeller || s.sellerLimited || u.id.isEmpty) return null;
      return u.id;
    }),
  ),
);

/// O'chiq imkoniyat (`agentUnavailable`) — null; boshqa xato — o'zi (sahifa "Qayta urinish" ko'rsatadi).
///
/// [afterProbe] — avval mavjudlik tekshiruvi (`GET /agent/voice/info`) kutiladi: hisob pilotda bo'lmasa darvoza
/// yopiladi ([AgentPilotGate]) va so'rov tarmoqqa chiqmaydi. TH AI tabida birga so'raladigan kirish kartasi
/// tekshiruvlari uchun — pilotdan tashqaridagi advokatga to'rtta emas, bitta so'rov.
Future<T?> agentProbe<T>(Ref ref, Future<T> Function(AgentApi api) load, {bool afterProbe = false}) async {
  if (ref.watch(agentSellerKeyProvider) == null) return null;
  final api = ref.read(agentApiProvider);
  final probe = afterProbe ? ref.watch(agentVoiceInfoProvider.future) : null;
  if (probe != null) {
    try {
      await probe;
    } catch (_) {
      // Tekshirib bo'lmadi (internet) — o'z so'rovi o'z xatosini beradi.
    }
    // Kutish paytida provayder tashlab ketildi (sahifa yopildi) — so'rov kerak emas.
    if (!ref.mounted) return null;
  }
  try {
    return await load(api);
  } catch (e) {
    if (agentUnavailable(e)) return null;
    rethrow;
  }
}

/// Ilova fondan qaytdi yoki `/ws/users/me` qayta ulandi (5 s da ko'pi bilan bir marta). Push hali yo'q: yangi
/// tasdiqlash va hisoblagichlar shu paytlarda qayta o'qiladi. Testlarda — bo'sh oqim.
final agentWakeupsProvider = Provider<Stream<void>>((ref) {
  if (!ref.watch(socketWatchEnabledProvider)) return const Stream.empty();
  final out = StreamController<void>.broadcast();
  DateTime? last;
  void wake(Object? _) {
    final now = DateTime.now();
    if (last != null && now.difference(last!) < const Duration(seconds: 5)) return;
    last = now;
    if (!out.isClosed) out.add(null);
  }

  final subs = [ref.watch(appResumesProvider).listen(wake), ref.watch(userSocketProvider).reconnected.listen(wake)];
  ref.onDispose(() {
    for (final s in subs) {
      unawaited(s.cancel());
    }
    unawaited(out.close());
  });
  return out.stream;
});

/// [agentWakeupsProvider] kelganda provayder qayta o'qiladi (eski qiymat ko'rinib turadi).
void _refreshOnWakeup(Ref ref) {
  final sub = ref.watch(agentWakeupsProvider).listen((_) => ref.invalidateSelf());
  ref.onDispose(() => unawaited(sub.cancel()));
}

/// Agent yadrosi (tasdiqlashlar, tahlil) — `GET /agent/analytics`. Hisob almashguncha keshda; ilova qaytganda va
/// socket qayta ulanganda yangilanadi (kirish kartasidagi kutilayotgan tasdiqlashlar soni).
final agentAnalyticsProvider = FutureProvider<AgentAnalytics?>((ref) {
  _refreshOnWakeup(ref);
  return agentProbe(ref, (api) => api.analytics(), afterProbe: true);
});

/// Kutilayotgan tasdiqlashlar (eng yangisi birinchi).
final agentPendingApprovalsProvider = FutureProvider.autoDispose<List<AgentApproval>?>((ref) {
  _refreshOnWakeup(ref);
  return agentProbe(ref, (api) => api.approvals(status: 'pending'));
});

/// Bitta tasdiqlash (bildirishnoma, ovozli seans yoki ro'yxatdan).
final agentApprovalProvider = FutureProvider.autoDispose.family<AgentApproval?, String>(
  (ref, id) => agentProbe(ref, (api) => api.approval(id)),
);

final ratingAdviceProvider = FutureProvider.autoDispose<RatingAdvice?>(
  (ref) => agentProbe(ref, (api) => api.ratingAdvice()),
);

/// Agent qo'ng'iroqlari (hub ro'yxati): faqat telefonga yetib borganlari ([AgentCall.rang]) — jiringlamagan
/// urinishlar (jim soatlar, qo'ng'iroqlar o'chiq) ko'p bo'lishi mumkin, shuning uchun kengroq so'raladi.
final agentCallsProvider = FutureProvider.autoDispose<List<AgentCall>?>(
  (ref) => agentProbe(ref, (api) async {
    final page = await api.callsPage(limit: 100);
    final rang = [
      for (final c in page.items)
        if (c.rang) c,
    ];
    if (rang.length >= agentCallsShown) return rang;
    // So'nggi qatorlarni rad etilgan urinishlar egallagan (masalan, qo'ng'iroqlar uzoq o'chiq turgan, har tong
    // brifing — `unavailable`): javobdagi sonlar bo'yicha qolgan jiringlaganlar holatma-holat so'raladi.
    final more = await Future.wait([
      for (final s in AgentCall.rangStates)
        if ((page.counts[s] ?? 0) > rang.where((c) => c.state == s).length) api.calls(state: s, limit: agentCallsShown),
    ]);
    final seen = {for (final c in rang) c.id};
    final all = [
      ...rang,
      for (final list in more)
        for (final c in list)
          if (c.rang && seen.add(c.id)) c,
    ]..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
    return all;
  }),
);

/// Hubda ko'rsatiladigan agent qo'ng'iroqlari soni.
const agentCallsShown = 5;

/// Ovozli yordamchi (`GET /agent/voice/info`); o'chiq — null. Hisob almashguncha keshda. Pilot uchun mavjudlik
/// tekshiruvi ham shu (kd2.md §1): boshqa tekshiruvlar uni kutadi.
final agentVoiceInfoProvider = FutureProvider<AgentVoiceInfo?>((ref) => agentProbe(ref, (api) => api.voiceInfo()));

/// Matnli suhbat bu hisobga yopiq (`agent_orchestrator_disabled`, `agent_core_required` — ovoz ishlasa ham):
/// suhbat maydoni chizilmaydi. Hisob almashsa yoki tekshiruvlar qayta so'ralsa ([refreshAgentProbes]) — qaytadan.
final agentChatOffProvider = NotifierProvider<AgentChatOff, bool>(AgentChatOff.new);

class AgentChatOff extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(agentSellerKeyProvider);
    return false;
  }

  void set() => state = true;
}

/// Matnli suhbat bu hisobga ochiqmi (kd2.md §2). Ovozli yordamchi ochiq bo'lsa — ha (`voice/info` 200 bo'lishi uchun
/// suhbat bayroqlari ham yoqiq). Ovoz yopiq, lekin hisob pilotda (masalan, faqat ovoz o'chirilgan) — suhbat alohida
/// tekshiriladi (`GET /agent/runs?mode=chat&limit=1`): ovozni o'chirish suhbatni ham yashirib qo'ymasin.
final agentChatAvailableProvider = FutureProvider<bool>((ref) async {
  if (ref.watch(agentChatOffProvider)) return false;
  if (await ref.watch(agentVoiceInfoProvider.future) != null) return true;
  return await agentProbe(ref, (api) => api.chatRuns(limit: 1)) != null;
});

/// Kirish joylarini ochadigan tekshiruvlar qayta o'qiladi (pilot darvozasiga tegilmaydi: yopiq bo'lsa —
/// tarmoqsiz). Yordamchi yopilgani bilinganda (ovozli seans, suhbat) kirish joylari darhol yashirinsin.
void invalidateAgentProbes(void Function(ProviderOrFamily provider) invalidate) {
  invalidate(agentVoiceInfoProvider);
  invalidate(agentChatOffProvider);
  invalidate(agentChatAvailableProvider);
  invalidate(agentAnalyticsProvider);
  invalidate(agentPendingApprovalsProvider);
  invalidate(outreachSettingsProvider);
  invalidate(trainingConsentProvider);
}

/// «AI yordamchi» kartasini ochadigan tekshiruvlar yangidan so'raladi (TH AI tabida tortib yangilash): pilot
/// darvozasi ham ochiladi — bayroq yoqilsa yoki pilot ro'yxati kengaytirilsa (kd2.md) karta ilovani qayta ochmasdan
/// chiqadi.
void refreshAgentProbes(void Function(ProviderOrFamily provider) invalidate) {
  invalidate(agentPilotGateProvider);
  invalidateAgentProbes(invalidate);
}

final clientUpdateOptionsProvider = FutureProvider.autoDispose<ClientUpdateOptions?>(
  (ref) => agentProbe(ref, (api) => api.clientUpdateOptions()),
);

/// Holat xabari qoralamasi (tasdiqlash sahifasida yuboriladigan aniq matn). O'chiq yo'l — null.
final agentClientDraftProvider = FutureProvider.autoDispose.family<ClientUpdateDraft?, String>(
  (ref, id) => agentProbe(ref, (api) => api.clientUpdate(id)),
);

/// Bugungi brifing; brifing yoqilmagan (409 `briefing_opt_in_required`) yoki imkoniyat o'chiq — null.
final agentBriefingTodayProvider = FutureProvider.autoDispose<AgentBriefing?>((ref) async {
  try {
    return await agentProbe(ref, (api) => api.briefingToday());
  } on ApiError catch (e) {
    if (e.code == 'briefing_opt_in_required') return null;
    rethrow;
  }
});

/// Optimistik saqlash, so'rovlar navbat bilan: bittasi tugamaguncha keyingisi ketmaydi. Backend ularni parallel
/// ishlaydi — sozlamalar butun JSON bo'lib o'qib-yoziladi, rozilik "o'zgarmagan bo'lsa yozilmaydi": ikki tez bosishda
/// ekrandagi holat bilan serverdagisi ajralib qolardi. So'rov ketayotganda qilingan o'zgarishlar bitta keyingi
/// so'rovga birlashadi. Rad etilsa — haqiqiy holat qayta o'qiladi (bo'lmasa serverdagi oxirgi ma'lum holat), xato
/// kutayotgan chaqiruvchilarga qaytadi (ular ko'rsatadi).
mixin _SerialSave<T extends Object> on AsyncNotifier<T?> {
  /// Hisob almashganda oshadi: eski navbat natijasi qo'llanmaydi.
  int _saveGen = 0;

  /// Navbat egasi — hisob ([agentSellerKeyProvider]).
  String? _owner;

  /// Tanlovlar soni: so'rov ketayotganda yangisi bo'lganmi.
  int _asked = 0;
  Completer<void>? _writing;

  /// [confirmed] dan [desired] ga o'tish uchun so'rov; javob — serverdagi yangi holat.
  Future<T> _send(T confirmed, T desired);

  Future<T> _reload();

  /// Serverga yuborishda farqi yo'q.
  bool _same(T a, T b) => a == b;

  /// `build()` da, birinchi `await` dan oldin (hisobni kuzatadi). Hisob almashgan — navbat tashlanadi (eski hisob
  /// so'rovlari unga tegishli emas). O'sha hisob qayta o'qilmoqda (tortib yangilash, ilova qaytdi) — navbat qoladi
  /// va o'qish uni kutadi: aks holda yo'ldagi so'rov bilan parallel yangisi ketardi, o'qilgan eski holat esa
  /// navbatdagi o'zgarishni ekrandan o'chirardi. Qaytgan Future xato bermaydi (xatoni saqlash chaqiruvchisi oladi).
  Future<void> _beforeLoad() async {
    final owner = ref.watch(agentSellerKeyProvider);
    if (owner != _owner) {
      _owner = owner;
      _saveGen++;
      _writing = null;
      return;
    }
    final running = _writing;
    if (running == null) return;
    try {
      await running.future;
    } catch (_) {}
  }

  Future<void> _write(T next) {
    final current = state.value;
    if (current == null || _same(current, next)) return Future.value();
    _asked++;
    state = AsyncData(next);
    if (_writing case final running?) return running.future;
    final done = Completer<void>();
    _writing = done;
    unawaited(_drain(_saveGen, current, done));
    return done.future;
  }

  Future<void> _drain(int gen, T confirmed, Completer<void> done) async {
    bool live() => ref.mounted && gen == _saveGen;
    void finish() {
      if (identical(_writing, done)) _writing = null;
    }

    var server = confirmed;
    try {
      while (live()) {
        final desired = state.value;
        if (desired == null) break;
        if (_same(desired, server)) {
          state = AsyncData(server);
          break;
        }
        final asked = _asked;
        server = await _send(server, desired);
        if (!live()) break;
        if (asked == _asked) {
          // Shu orada yangi tanlov yo'q — serverdagi holat ekranga.
          state = AsyncData(server);
          break;
        }
      }
      finish();
      done.complete();
    } catch (e, st) {
      if (live()) {
        T? fresh;
        try {
          fresh = await _reload();
        } catch (_) {}
        if (live()) state = AsyncData(fresh ?? server);
      }
      final stale = !live();
      finish();
      // Hisob almashgan — bu xato endi hech kimga tegishli emas.
      stale ? done.complete() : done.completeError(e, st);
    }
  }
}

/// Bog'lanish sozlamalari: o'zgarish darhol ko'rinadi, rad etilsa haqiqiy holat qaytadi ([_SerialSave]).
final outreachSettingsProvider = AsyncNotifierProvider<OutreachSettingsController, OutreachSettings?>(
  OutreachSettingsController.new,
);

class OutreachSettingsController extends AsyncNotifier<OutreachSettings?> with _SerialSave<OutreachSettings> {
  @override
  Future<OutreachSettings?> build() {
    final saves = _beforeLoad();
    return agentProbe(ref, (api) async {
      await saves;
      return api.outreachSettings();
    }, afterProbe: true);
  }

  /// [next] dagi o'zgargan maydonlar yuboriladi (navbat bilan, [_SerialSave]).
  Future<void> save(OutreachSettings next) => _write(next);

  @override
  Future<OutreachSettings> _send(OutreachSettings confirmed, OutreachSettings desired) {
    final changes = <String, Object>{
      if (desired.quietStart != confirmed.quietStart) 'quiet_start': desired.quietStart,
      if (desired.quietEnd != confirmed.quietEnd) 'quiet_end': desired.quietEnd,
      if (desired.lang != confirmed.lang) 'lang': desired.lang,
      if (desired.briefingOptIn != confirmed.briefingOptIn) 'briefing_opt_in': desired.briefingOptIn,
      if (desired.briefingTime != confirmed.briefingTime) 'briefing_time': desired.briefingTime,
      if (desired.briefingVoice != confirmed.briefingVoice) 'briefing_voice': desired.briefingVoice,
      if (desired.callsEnabled != confirmed.callsEnabled) 'calls_enabled': desired.callsEnabled,
    };
    if (changes.isEmpty) return Future.value(confirmed);
    return ref.read(agentApiProvider).saveOutreachSettings(changes);
  }

  @override
  Future<OutreachSettings> _reload() => ref.read(agentApiProvider).outreachSettings();
}

final trainingConsentProvider = AsyncNotifierProvider<TrainingConsentController, TrainingConsent?>(
  TrainingConsentController.new,
);

class TrainingConsentController extends AsyncNotifier<TrainingConsent?> with _SerialSave<TrainingConsent> {
  @override
  Future<TrainingConsent?> build() {
    final saves = _beforeLoad();
    return agentProbe(ref, (api) async {
      await saves;
      return api.trainingConsent();
    }, afterProbe: true);
  }

  /// O'zgarish darhol ko'rinadi; so'rovlar navbat bilan ([_SerialSave]).
  Future<void> set(bool granted) {
    final before = state.value;
    if (before == null) return Future.value();
    return _write(
      TrainingConsent(
        granted: granted,
        version: before.version,
        grantedAt: before.grantedAt,
        withdrawnAt: before.withdrawnAt,
      ),
    );
  }

  @override
  bool _same(TrainingConsent a, TrainingConsent b) => a.granted == b.granted;

  @override
  Future<TrainingConsent> _send(TrainingConsent confirmed, TrainingConsent desired) =>
      ref.read(agentApiProvider).setTrainingConsent(desired.granted);

  @override
  Future<TrainingConsent> _reload() => ref.read(agentApiProvider).trainingConsent();
}

/// «AI yordamchi» kirish nuqtasi: kamida bitta agent imkoniyati yoqilgan. Tekshiruv o'tmaganda — yo'q.
final agentHubVisibleProvider = Provider<bool>((ref) {
  bool on<T>(AsyncValue<T?> v) => v.value != null;
  return on(ref.watch(agentAnalyticsProvider)) ||
      on(ref.watch(outreachSettingsProvider)) ||
      on(ref.watch(agentVoiceInfoProvider)) ||
      on(ref.watch(trainingConsentProvider)) ||
      ref.watch(agentChatAvailableProvider).value == true ||
      ref.watch(replyOptionsProvider).value != null ||
      ref.watch(intakeOptionsProvider).value != null ||
      ref.watch(recordingsOpenProvider).value == true;
});

/// «AI yordamchi» shu hisobga yopiqligi allaqachon ma'lum (pilotda emas): sahifa ochilib-yopilmasin (bildirishnoma).
bool agentKnownClosed(WidgetRef ref) => ref.read(agentPilotGateProvider).closed;

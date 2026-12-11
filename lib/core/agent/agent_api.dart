import 'package:dio/dio.dart' show CancelToken;

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'agent_approval.dart';
import 'agent_chat.dart';
import 'agent_gate.dart';
import 'agent_insights.dart';
import 'agent_outreach.dart';
import 'agent_voice_info.dart';
import 'client_update_draft.dart';
import 'copilot.dart';
import 'ui/agent_ui.dart';
import 'ui/agent_ui_contract.dart';

/// AI agent yo'llari (backend `517cf9b`, MD `kdoc.md`). Hammasi advokat/yurist uchun; 403 sessiyaga "ruxsat
/// o'zgardi" deb yuborilmaydi ([ApiClient.withSilentForbidden]) — o'chiq imkoniyat shunchaki chizilmaydi. Har so'rov
/// pilot darvozasidan o'tadi ([AgentPilotGate], kd2.md §1).
class AgentApi {
  AgentApi(ApiClient api, {AgentPilotGate? gate}) : _api = _GatedApi(api, gate ?? AgentPilotGate());

  final _GatedApi _api;

  /// Shu hisobning pilot darvozasi.
  AgentPilotGate get gate => _api.gate;

  Future<dynamic> _get(String path, {Map<String, dynamic>? query}) =>
      ApiClient.withSilentForbidden(() => _api.get(path, query: query));

  // — Tasdiqlashlar (MD §5.4) —

  Future<List<AgentApproval>> approvals({String? status, int limit = 50}) async {
    final raw = await _get('/agent/approvals', query: {'status': ?status, 'limit': limit});
    return mapList(listFrom(raw, const ['items']), AgentApproval.fromJson).where((a) => a.id.isNotEmpty).toList();
  }

  Future<AgentApproval> approval(String id) async =>
      AgentApproval.fromJson(dict(await _get('/agent/approvals/${Uri.encodeComponent(id)}')));

  /// Qaror: ko'rilgan obyektning `payload_hash` i bilan; kanal doim `in_app`.
  Future<AgentApproval> decide(AgentApproval a, {required bool approve, String note = ''}) async {
    final raw = await _api.post(
      '/agent/approvals/${Uri.encodeComponent(a.id)}/decision',
      body: {
        'decision': approve ? 'approve' : 'reject',
        if (a.payloadHash.length == 64) 'payload_hash': a.payloadHash,
        'channel': 'in_app',
        if (note.trim().isNotEmpty) 'note': note.trim(),
      },
    );
    return AgentApproval.fromJson(dict(raw));
  }

  // — Tahlil va reyting (kdoc §8) —

  Future<AgentAnalytics> analytics() async => AgentAnalytics.fromJson(await _get('/agent/analytics'));

  Future<RatingAdvice> ratingAdvice() async => RatingAdvice.fromJson(await _get('/agent/rating-advice'));

  // — Bog'lanish: sozlamalar va qo'ng'iroqlar (kdoc §2–3) —

  Future<OutreachSettings> outreachSettings() async =>
      OutreachSettings.fromJson(await _get('/agent/outreach/settings'));

  /// Faqat o'zgargan maydonlar.
  Future<OutreachSettings> saveOutreachSettings(Map<String, Object> changes) async =>
      OutreachSettings.fromJson(await _api.put('/agent/outreach/settings', body: changes));

  /// [state] — `ringing`, `missed`… (hali jiringlayotganini tiklash uchun).
  Future<List<AgentCall>> calls({int limit = 30, String? state}) async =>
      (await callsPage(limit: limit, state: state)).items;

  /// Qo'ng'iroqlar (eng yangisi birinchi, `limit` ≤ 100) va so'nggi 500 urinishning holatlar bo'yicha soni.
  Future<({List<AgentCall> items, Map<String, int> counts})> callsPage({int limit = 30, String? state}) async {
    final raw = await _get('/agent/outreach/calls', query: {'limit': limit, 'state': ?state});
    final items = mapList(listFrom(raw, const ['items']), AgentCall.fromJson).where((c) => c.id.isNotEmpty).toList();
    final counts = <String, int>{
      for (final e in dict(dict(raw)['counts']).entries)
        if (intOf(e.value) > 0) e.key: intOf(e.value),
    };
    return (items: items, counts: counts);
  }

  Future<AgentCall> call(String id) async =>
      AgentCall.fromJson(dict(await _get('/agent/outreach/calls/${Uri.encodeComponent(id)}')));

  Future<void> declineCall(String id) => _api.post('/agent/outreach/calls/${Uri.encodeComponent(id)}/decline');

  /// Bugungi brifing (`GET /agent/outreach/briefing/today`): yuborilgani yoki hozir yig'ilgani. Brifing
  /// yoqilmagan — 409 `briefing_opt_in_required`.
  Future<AgentBriefing> briefingToday() async => AgentBriefing.fromJson(await _get('/agent/outreach/briefing/today'));

  // — O'qitishga rozilik (kdoc §9) —

  Future<TrainingConsent> trainingConsent() async => TrainingConsent.fromJson(await _get('/agent/training/consent'));

  Future<TrainingConsent> setTrainingConsent(bool granted) async =>
      TrainingConsent.fromJson(await _api.put('/agent/training/consent', body: {'granted': granted}));

  // — Ovozli yordamchi (kdoc §1) —

  Future<AgentVoiceInfo> voiceInfo() async => AgentVoiceInfo.fromJson(await _get('/agent/voice/info'));

  // ---- Matnli suhbat (kd2.md §2) ----

  /// Suhbat javobi odatda 6–10 s; kd2: 60 s dan oldin uzilmasin.
  static const chatTimeout = Duration(seconds: 75);

  /// Savol: har biri alohida ish (run), backend oldingi savollarni eslamaydi. `order_id` — yo'q (umumiy savol).
  /// [ui] — ilova imkoniyatlari va [uiContext] — advokat hozir qaysi sahifada (agent ekranni boshqarsin; MD
  /// `LexGo_Agent_Mobile_Implementation.md` §C). Ikkalasi bo'lmasa — faqat matn.
  Future<AgentChatAnswer> chat(
    String message, {
    Map<String, Object>? ui,
    Map<String, Object>? uiContext,
    String conversationId = '',
    CancelToken? cancel,
  }) async => AgentChatAnswer.fromJson(
    dict(
      await ApiClient.withSilentForbidden(
        () => _api.post(
          '/agent/chat',
          body: {
            'message': message,
            'order_id': null,
            'stream': false,
            if (conversationId.isNotEmpty) 'conversation_id': conversationId,
            'ui': ?ui,
            if (ui != null) 'ui_context': ?uiContext,
          },
          receiveTimeout: chatTimeout,
          cancelToken: cancel,
        ),
      ),
    ),
  );

  // ---- Ekranni boshqarish (MD `LexGo_Agent_Mobile_Implementation.md`, backend `530cd5e`) ----

  /// Ekranlar ro'yxati, amal turlari va chegaralar. Bayroq o'chiq — 404 `agent_ui_disabled` (faqat matnli suhbat).
  Future<AgentUiContract> uiContract() async => AgentUiContract.fromJson(dict(await _get('/agent/ui/contract')));

  /// Ekran amali natijasi. Bajarilmagan amal uchun server izohi qaytadi (chatga yordamchi xabari bo'lib qo'shiladi).
  /// [locale] — `uz`, `ru` yoki `en`.
  Future<AgentUiFollowup?> uiResult({
    required String runId,
    required String actionId,
    required bool ok,
    String code = '',
    String locale = 'uz',
  }) async {
    final raw = await ApiClient.withSilentForbidden(
      () => _api.post(
        '/agent/ui/results',
        body: {
          'run_id': runId,
          'action_id': actionId,
          'status': ok ? 'ok' : 'failed',
          if (code.isNotEmpty) 'code': code,
          'locale': const {'uz', 'ru', 'en'}.contains(locale) ? locale : 'uz',
        },
      ),
    );
    return AgentUiFollowup.fromJson(dict(raw)['followup']);
  }

  /// Ish tafsiloti: holati, natijasi, kutilayotgan savol yoki tasdiqlash.
  Future<AgentChatAnswer> run(String id, {CancelToken? cancel}) async => AgentChatAnswer.fromJson(
    dict(
      await ApiClient.withSilentForbidden(
        () => _api.get('/agent/runs/${Uri.encodeComponent(id)}', cancelToken: cancel),
      ),
    ),
  );

  /// Yordamchining aniqlashtiruvchi savoliga javob: ishni backend fonda davom ettiradi ([run] bilan o'qiladi).
  Future<void> replyRun(String id, String message, {CancelToken? cancel}) => ApiClient.withSilentForbidden(
    () => _api.post('/agent/runs/${Uri.encodeComponent(id)}/reply', body: {'message': message}, cancelToken: cancel),
  );

  /// Ishni to'xtatish: kutilayotgan tasdiqlashlari ham bekor qilinadi (tugagan ish — o'zgarmaydi).
  Future<void> cancelRun(String id) =>
      ApiClient.withSilentForbidden(() => _api.post('/agent/runs/${Uri.encodeComponent(id)}/cancel'));

  /// So'nggi suhbat ishlari (eng yangisi birinchi): javobi yo'qolgan savolning ishini topish va suhbat yopiq-ochiqligini
  /// bilish uchun (ovoz o'chiq bo'lsa ham).
  Future<List<AgentRunRef>> chatRuns({int limit = 5}) async {
    final raw = await _get('/agent/runs', query: {'mode': 'chat', 'limit': limit});
    return mapList(listFrom(raw, const ['items']), AgentRunRef.fromJson).where((r) => r.id.isNotEmpty).toList();
  }

  // — Mijozga holat xabari (kdoc §7) —

  Future<ClientUpdateOptions> clientUpdateOptions() async =>
      ClientUpdateOptions.fromJson(await _get('/agent/client-updates/options'));

  /// [caseId] — buyurtmaga bog'langan ish: "keyingi qadam" faqat ishdan olinadi (buyurtmaning o'zidan emas).
  Future<ClientUpdateDraft> createClientUpdate({
    required String orderId,
    required String language,
    required String tone,
    String caseId = '',
    bool includeNextAction = false,
  }) async => ClientUpdateDraft.fromJson(
    await _api.post(
      '/agent/client-updates/drafts',
      body: {
        'order_id': orderId,
        if (caseId.isNotEmpty) 'case_id': caseId,
        'language': language,
        'kind': 'auto',
        'tone': tone,
        'include_next_action': caseId.isNotEmpty && includeNextAction,
      },
    ),
  );

  /// Bitta qoralama (holat va matn): tasdiqlash sahifasi yuboriladigan aniq matnni shundan ko'rsatadi.
  Future<ClientUpdateDraft> clientUpdate(String id) async =>
      ClientUpdateDraft.fromJson(await _get('/agent/client-updates/drafts/${Uri.encodeComponent(id)}'));

  Future<ClientUpdateDraft> editClientUpdate(String id, String text) async => ClientUpdateDraft.fromJson(
    await _api.patch('/agent/client-updates/drafts/${Uri.encodeComponent(id)}', body: {'body_text': text}),
  );

  Future<void> discardClientUpdate(String id) =>
      _api.post('/agent/client-updates/drafts/${Uri.encodeComponent(id)}/discard');

  /// Advokat ko'rgan matn (`content_hash`) bilan; javob — yuborilgan qoralama.
  Future<ClientUpdateDraft> sendClientUpdate(ClientUpdateDraft d) async => ClientUpdateDraft.fromJson(
    await _api.post(
      '/agent/client-updates/drafts/${Uri.encodeComponent(d.id)}/send',
      body: {'approved': true, 'content_hash': d.contentHash},
    ),
  );

  // — Qo'ng'iroqdagi yordamchi (MD §9.3) —

  Future<CopilotStatus> copilotStatus(String callId) async =>
      CopilotStatus.fromJson(await _get('/agent/copilot/${Uri.encodeComponent(callId)}/status'));

  Future<void> copilotConsent(String callId, {required bool allowed, String? platform}) => _api.post(
    '/agent/copilot/${Uri.encodeComponent(callId)}/consent',
    body: {'allowed': allowed, 'platform': ?platform},
  );
}

/// [ApiClient] ustida: yopiq pilot darvozasida so'rov yuborilmaydi; javobdagi `agent_not_in_pilot` uni yopadi.
class _GatedApi {
  _GatedApi(this._api, this.gate);

  final ApiClient _api;
  final AgentPilotGate gate;

  Future<dynamic> _pass(Future<dynamic> Function() send) async {
    if (gate.closed) throw AgentPilotGate.notInPilot();
    try {
      return await send();
    } on ApiError catch (e) {
      if (e.code == agentNotInPilot) gate.close();
      rethrow;
    }
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query, CancelToken? cancelToken}) =>
      _pass(() => _api.get(path, query: query, cancelToken: cancelToken));

  Future<dynamic> post(String path, {Object? body, Duration? receiveTimeout, CancelToken? cancelToken}) =>
      _pass(() => _api.post(path, body: body, receiveTimeout: receiveTimeout, cancelToken: cancelToken));

  Future<dynamic> put(String path, {Object? body}) => _pass(() => _api.put(path, body: body));

  Future<dynamic> patch(String path, {Object? body}) => _pass(() => _api.patch(path, body: body));
}

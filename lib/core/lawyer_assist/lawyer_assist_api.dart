import 'package:dio/dio.dart' show CancelToken, FormData, MultipartFile;

import 'package:tezkor_himoya_app/core/agent/agent_gate.dart';
import 'package:tezkor_himoya_app/core/doc_requests/doc_request_paths.dart';
import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'lawyer_assist_models.dart';

/// `/lawyer/ai` va `/lawyer/recordings` (backend `c585ce8`). Yo'llar `/agent` bilan bir pilot ro'yxatida — o'sha
/// darvoza ([AgentPilotGate]): pilotdan tashqarida bir marta 404 `agent_not_in_pilot` kelsa, qolgan so'rovlar
/// tarmoqqa chiqmaydi. 403 sessiyaga "ruxsat o'zgardi" deb yuborilmaydi.
class LawyerAssistApi {
  LawyerAssistApi(this._api, {AgentPilotGate? gate}) : gate = gate ?? AgentPilotGate();

  final ApiClient _api;
  final AgentPilotGate gate;

  /// Til modeli 5–40 s javob beradi (backend chegarasi 40 s).
  static const aiTimeout = Duration(seconds: 75);

  /// Yuklash chegarasi (backend `agent_lawyer_recordings_max_mb`).
  static const maxUploadBytes = 100 * 1024 * 1024;

  Future<dynamic> _pass(Future<dynamic> Function() send) async {
    if (gate.closed) throw AgentPilotGate.notInPilot();
    try {
      return await ApiClient.withSilentForbidden(send);
    } on ApiError catch (e) {
      if (e.code == agentNotInPilot) gate.close();
      rethrow;
    }
  }

  Future<dynamic> _get(String path, {Map<String, dynamic>? query}) => _pass(() => _api.get(path, query: query));

  Future<dynamic> _post(String path, {Object? body, Duration? timeout, CancelToken? cancel}) =>
      _pass(() => _api.post(path, body: body ?? const {}, receiveTimeout: timeout, cancelToken: cancel));

  static String _e(String v) => Uri.encodeComponent(v);

  // — Javoblar va shablonlar —

  Future<ReplyOptions> options() async => ReplyOptions.fromJson(await _get('/lawyer/ai/options'));

  Future<ReplySuggestions> suggest({
    required AssistContext context,
    String intent = '',
    String tone = 'formal',
    String language = 'uz',
    String instruction = '',
    CancelToken? cancel,
  }) async {
    final ctx = context.toJson();
    if (ctx == null) throw ApiError(422, code: 'context_required');
    final note = instruction.trim();
    return ReplySuggestions.fromJson(
      await _post(
        '/lawyer/ai/reply-suggestions',
        body: {
          'context': ctx,
          if (intent.isNotEmpty) 'intent': intent,
          'tone': tone,
          'language': language,
          if (note.isNotEmpty) 'instruction': note.length > 300 ? note.substring(0, 300) : note,
        },
        timeout: aiTimeout,
        cancel: cancel,
      ),
    );
  }

  Future<List<ReplyTemplate>> templates({required String language}) async {
    final raw = await _get('/lawyer/ai/templates', query: {'language': language});
    return mapList(listFrom(raw, const ['templates']), ReplyTemplate.fromJson).where((t) => t.key.isNotEmpty).toList();
  }

  Future<TemplateRender> render({
    required String key,
    required String language,
    AssistContext? context,
    Map<String, String> variables = const {},
  }) async {
    final vars = {
      for (final e in variables.entries)
        if (e.value.trim().isNotEmpty) e.key: e.value.trim(),
    };
    return TemplateRender.fromJson(
      await _post(
        '/lawyer/ai/templates/render',
        body: {
          'template_key': key,
          'language': language,
          'context': ?context?.toJson(),
          if (vars.isNotEmpty) 'variables': vars,
        },
      ),
    );
  }

  Future<ReplyTemplate> createTemplate({
    required String title,
    required String body,
    required String category,
    required String language,
  }) async => ReplyTemplate.fromJson(
    dict(
      await _post(
        '/lawyer/ai/templates/custom',
        body: {'title': title.trim(), 'body': body.trim(), 'category': category, 'language': language},
      ),
    ),
  );

  Future<ReplyTemplate> updateTemplate(
    String id, {
    required String title,
    required String body,
    required String category,
    required String language,
  }) async => ReplyTemplate.fromJson(
    dict(
      await _pass(
        () => _api.patch(
          '/lawyer/ai/templates/custom/${_e(id)}',
          body: {'title': title.trim(), 'body': body.trim(), 'category': category, 'language': language},
        ),
      ),
    ),
  );

  Future<void> deleteTemplate(String id) => _pass(() => _api.delete('/lawyer/ai/templates/custom/${_e(id)}'));

  // — Mijozdan nima so'rash —

  Future<IntakeOptions> intakeOptions(String lang) async =>
      IntakeOptions.fromJson(await _get('/lawyer/ai/intake/options'), lang);

  Future<IntakeStep> intakeNext({
    String sessionId = '',
    AssistContext? context,
    String caseText = '',
    String area = '',
    required String language,
    List<IntakeAnswer> answers = const [],
    CancelToken? cancel,
  }) async => IntakeStep.fromJson(
    await _post(
      '/lawyer/ai/intake/next-questions',
      body: {
        if (sessionId.isNotEmpty) 'session_id': sessionId,
        if (sessionId.isEmpty) ...{
          'context': ?context?.toJson(),
          if (caseText.trim().isNotEmpty) 'case_text': caseText.trim(),
        },
        if (area.isNotEmpty) 'practice_area': area,
        'language': language,
        'answers_so_far': [for (final a in answers) a.toJson()],
      },
      timeout: aiTimeout,
      cancel: cancel,
    ),
  );

  Future<IntakeSummary> intakeSummary(String sessionId, {required String language, bool save = false}) async =>
      IntakeSummary.fromJson(
        await _post(
          '/lawyer/ai/intake/sessions/${_e(sessionId)}/summary',
          body: {'language': language, 'save': save},
          timeout: aiTimeout,
        ),
      );

  // — Yozuvlar —

  Future<RecordingList> recordings({String clientId = '', String status = '', int limit = 30, int offset = 0}) async =>
      RecordingList.fromJson(
        await _get(
          '/lawyer/recordings',
          query: {
            if (clientId.isNotEmpty) 'client_id': clientId,
            if (status.isNotEmpty) 'status': status,
            'limit': limit,
            'offset': offset,
          },
        ),
      );

  Future<List<RecordingHit>> search(String q, {String clientId = ''}) async {
    final raw = await _get(
      '/lawyer/recordings/search',
      query: {'q': q.trim(), if (clientId.isNotEmpty) 'client_id': clientId},
    );
    return mapList(
      listFrom(raw, const ['hits']),
      RecordingHit.fromJson,
    ).where((h) => h.recordingId.isNotEmpty).toList();
  }

  Future<LawyerRecording> recording(String id) async =>
      LawyerRecording.fromJson(dict(await _get('/lawyer/recordings/${_e(id)}')));

  Future<RecordingTranscript> transcript(String id) async =>
      RecordingTranscript.fromJson(await _get('/lawyer/recordings/${_e(id)}/transcript'));

  Future<String> versionText(String id, int version) async =>
      str(dict(await _get('/lawyer/recordings/${_e(id)}/versions/$version'))['text']);

  /// Yangi yozuv: audio fayl, rozilik majburiy (aks holda matnga o'girilmaydi).
  Future<LawyerRecording> upload({
    required String path,
    required String fileName,
    required bool consent,
    String clientId = '',
    String orderId = '',
    String title = '',
    String language = 'uz',
    void Function(double fraction)? onProgress,
    CancelToken? cancel,
  }) async {
    final fields = <String, String>{
      'consent': consent ? 'true' : 'false',
      'language': language,
      if (clientId.isNotEmpty) 'client_id': clientId,
      if (orderId.isNotEmpty) 'order_id': orderId,
      if (title.trim().isNotEmpty) 'title': title.trim(),
    };
    final raw = await _pass(
      () => _api.upload(
        '/lawyer/recordings',
        () => FormData.fromMap({...fields, 'file': MultipartFile.fromFileSync(path, filename: fileName)}),
        fields: fields,
        onProgress: onProgress,
        cancelToken: cancel,
      ),
    );
    return LawyerRecording.fromJson(dict(raw));
  }

  /// Ilovadagi qo'ng'iroq yozuvini matnga aylantirish taklifini qabul qilish (`offered`).
  Future<LawyerRecording> accept(String id) async =>
      LawyerRecording.fromJson(dict(await _post('/lawyer/recordings/${_e(id)}/accept')));

  Future<LawyerRecording> rename(String id, String title) async => LawyerRecording.fromJson(
    dict(await _pass(() => _api.patch('/lawyer/recordings/${_e(id)}', body: {'title': title.trim()}))),
  );

  /// 409 `version_conflict` — matn boshqa joyda o'zgargan (`current_version`).
  Future<int> saveText(String id, String text, {required int expectedVersion}) async {
    final raw = dict(
      await _pass(
        () => _api.patch(
          '/lawyer/recordings/${_e(id)}/transcript',
          body: {'text': text, 'expected_version': expectedVersion},
        ),
      ),
    );
    return intOf(raw['version'], expectedVersion);
  }

  Future<LawyerRecording> retranscribe(String id) async =>
      LawyerRecording.fromJson(dict(await _post('/lawyer/recordings/${_e(id)}/retranscribe')));

  Future<LawyerRecording> consent(String id) async =>
      LawyerRecording.fromJson(dict(await _post('/lawyer/recordings/${_e(id)}/consent', body: {'given': true})));

  Future<RecordingSummary> summarize(String id, {required String language}) async => RecordingSummary.fromJson(
    dict(
      await _post('/lawyer/recordings/${_e(id)}/summary', body: {'language': language}, timeout: aiTimeout),
    )['summary'],
  );

  /// [audioOnly] — faqat audio o'chadi, matn qoladi.
  Future<void> delete(String id, {required bool audioOnly}) =>
      _pass(() => _api.delete('/lawyer/recordings/${_e(id)}', query: {'keep_transcript': audioOnly}));

  // — Yordamchi o'qishlar (pilotdan tashqari yo'llar) —

  /// Yozuv audiosi (Fayllarimdagi fayl): imzolangan havola orqali (900 s), eskirgan bo'lsa — bir marta yangisi.
  Future<DownloadedFile> audio(String fileId) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final d = dict(await _api.post('/workspace/files/${_e(fileId)}/signed-url'));
      String? path;
      for (final v in [d['relative_url'], d['url'], d['download_url']]) {
        path = docRequestFilePath(str(v));
        if (path != null) break;
      }
      if (path == null) break;
      try {
        return await _api.download(path, authorized: false);
      } on ApiError catch (e) {
        if (e.status != 401 || attempt == 1) rethrow;
      }
    }
    throw ApiError(404, message: 'Not Found');
  }

  /// Bog'lash uchun mijozlar: faqat platformadagi mijozlar (qo'lda qo'shilganini backend topa olmaydi).
  Future<List<({String id, String name})>> clients() async {
    final out = <({String id, String name})>[];
    for (final raw in listFrom(await _api.get('/lawyers/me/clients'), const ['items', 'clients', 'results'])) {
      final j = dict(raw);
      final inner = dict(j['client']);
      final type = str(pick(j, const ['type', 'client_type', 'source']) ?? inner['type']).toLowerCase();
      if (type == 'manual' || boolOf(j['is_manual'])) continue;
      final id = str(pick(j, const ['client_user_id', 'user_id', 'id', 'client_id']) ?? inner['id']).trim();
      final name = str(pick(j, const ['name', 'full_name', 'client_name']) ?? pick(inner, const ['name', 'full_name']))
          .trim();
      if (id.isNotEmpty && name.isNotEmpty) out.add((id: id, name: name));
    }
    return out;
  }
}

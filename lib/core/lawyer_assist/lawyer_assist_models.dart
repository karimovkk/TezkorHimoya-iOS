import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Advokat AI vositalari (backend `c585ce8`, MD `LexGo_Lawyer_AI_Mobile.md`, 2026-12-08): javob variantlari va
/// shablonlar (`/lawyer/ai`), mijozdan nima so'rash (`/lawyer/ai/intake`), qo'ng'iroq va uchrashuv yozuvlari matni
/// (`/lawyer/recordings`). Faqat pilot hisob; boshqalarga 404 `agent_not_in_pilot` — hech narsa chizilmaydi.

/// Javob qaysi narsa bo'yicha (backend aynan bittasini talab qiladi).
class AssistContext {
  const AssistContext({this.orderId = '', this.clientId = '', this.caseId = '', this.chatRoomId = ''});

  const AssistContext.chat(String id) : this(chatRoomId: id);
  const AssistContext.order(String id) : this(orderId: id);
  const AssistContext.client(String id) : this(clientId: id);

  final String orderId;
  final String clientId;
  final String caseId;
  final String chatRoomId;

  bool get isEmpty => orderId.isEmpty && clientId.isEmpty && caseId.isEmpty && chatRoomId.isEmpty;

  /// Bitta id: chat → buyurtma → ish → mijoz (eng aniq manba birinchi).
  Map<String, String>? toJson() {
    if (chatRoomId.isNotEmpty) return {'chat_room_id': chatRoomId};
    if (orderId.isNotEmpty) return {'order_id': orderId};
    if (caseId.isNotEmpty) return {'case_id': caseId};
    if (clientId.isNotEmpty) return {'client_id': clientId};
    return null;
  }
}

class ReplyOptions {
  const ReplyOptions({
    this.languages = const ['uz', 'ru', 'en'],
    this.tones = const ['formal', 'friendly'],
    this.intents = const [],
    this.categories = const [],
    this.variables = const [],
    this.disclaimer = '',
  });

  factory ReplyOptions.fromJson(Object? raw) {
    final j = dict(raw);
    List<String> or(List<String> v, List<String> d) => v.isEmpty ? d : v;
    return ReplyOptions(
      languages: or(strList(j['languages']), const ['uz', 'ru', 'en']),
      tones: or(strList(j['tones']), const ['formal', 'friendly']),
      intents: strList(j['intents']),
      categories: strList(j['categories']),
      variables: strList(j['variables']),
      disclaimer: str(j['disclaimer']).trim(),
    );
  }

  final List<String> languages;
  final List<String> tones;
  final List<String> intents;
  final List<String> categories;
  final List<String> variables;
  final String disclaimer;
}

class ReplySuggestion {
  const ReplySuggestion({
    required this.rank,
    required this.text,
    this.rationale = '',
    this.riskNotes = const [],
    this.missingVariables = const [],
  });

  factory ReplySuggestion.fromJson(Map<String, dynamic> j) => ReplySuggestion(
    rank: intOf(j['rank']),
    text: str(j['text']).trim(),
    rationale: str(j['rationale']).trim(),
    riskNotes: strList(j['risk_notes']),
    missingVariables: strList(j['missing_variables']),
  );

  final int rank;
  final String text;
  final String rationale;
  final List<String> riskNotes;
  final List<String> missingVariables;
}

class ReplySuggestions {
  const ReplySuggestions({this.items = const [], this.disclaimer = '', this.fromTemplates = false});

  factory ReplySuggestions.fromJson(Object? raw) {
    final j = dict(raw);
    final items = mapList(j['suggestions'], ReplySuggestion.fromJson).where((s) => s.text.isNotEmpty).toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    return ReplySuggestions(
      items: items.take(3).toList(),
      disclaimer: str(j['disclaimer']).trim(),
      fromTemplates: str(j['mode']) == 'template',
    );
  }

  final List<ReplySuggestion> items;
  final String disclaimer;

  /// Til modeli javob bermadi — shablonlardan (`mode: template`).
  final bool fromTemplates;
}

class ReplyTemplate {
  const ReplyTemplate({
    required this.key,
    required this.title,
    required this.body,
    this.id = '',
    this.category = '',
    this.language = 'uz',
    this.variables = const [],
    this.custom = false,
  });

  factory ReplyTemplate.fromJson(Map<String, dynamic> j) {
    final id = str(j['id']);
    return ReplyTemplate(
      id: id,
      key: str(pick(j, const ['key', 'template_key'])).ifEmpty(id.isEmpty ? '' : 'custom:$id'),
      title: str(j['title']).trim(),
      body: str(j['body']),
      category: str(j['category']),
      language: str(j['language'], 'uz'),
      variables: strList(j['variables']),
      custom: boolOf(j['custom']),
    );
  }

  final String key;
  final String id;
  final String title;
  final String body;
  final String category;
  final String language;
  final List<String> variables;

  /// Advokatning o'z shabloni (tahrirlanadi, o'chiriladi).
  final bool custom;

  /// Qidiruv: nom va matn, katta-kichik harf farqsiz.
  bool matches(String q) {
    final n = q.trim().toLowerCase();
    return n.isEmpty || title.toLowerCase().contains(n) || body.toLowerCase().contains(n);
  }
}

class TemplateRender {
  const TemplateRender({required this.text, this.missingVariables = const [], this.riskNotes = const []});

  factory TemplateRender.fromJson(Object? raw) {
    final j = dict(raw);
    return TemplateRender(
      text: str(j['text']),
      missingVariables: strList(j['missing_variables']),
      riskNotes: strList(j['risk_notes']),
    );
  }

  final String text;
  final List<String> missingVariables;
  final List<String> riskNotes;
}

/// `{client_name}` / `{{meeting_time}}` — to'ldirilmagan joylar (bitta yoki ikki qavs).
final assistPlaceholder = RegExp(r'\{\{?([a-z_]{2,32})\}?\}');

// — Mijozdan nima so'rash (intake) —

class IntakeArea {
  const IntakeArea(this.key, this.title);

  final String key;
  final String title;
}

class IntakeOptions {
  const IntakeOptions({this.areas = const [], this.disclaimer = ''});

  factory IntakeOptions.fromJson(Object? raw, String lang) {
    final j = dict(raw);
    final areas = <IntakeArea>[];
    for (final item in listOf(j['practice_areas'])) {
      final a = dict(item);
      final key = str(a['key']);
      if (key.isEmpty) continue;
      final t = a['title'];
      final title = t is Map ? str(t[lang] ?? t['uz']) : str(t);
      areas.add(IntakeArea(key, title.isEmpty ? key : title));
    }
    final d = j['disclaimer'];
    return IntakeOptions(areas: areas, disclaimer: (d is Map ? str(d[lang] ?? d['uz']) : str(d)).trim());
  }

  final List<IntakeArea> areas;
  final String disclaimer;
}

/// Javob turi: matn, sana, son, ha/yo'q, tanlov, hujjat.
enum IntakeAnswerType {
  text,
  date,
  number,
  yesNo,
  choice,
  document;

  static IntakeAnswerType of(String v) => switch (v) {
    'date' => date,
    'number' => number,
    'yes_no' => yesNo,
    'choice' => choice,
    'document' => document,
    _ => text,
  };
}

class IntakeQuestion {
  const IntakeQuestion({
    required this.id,
    required this.question,
    this.why = '',
    this.type = IntakeAnswerType.text,
    this.choices = const [],
    this.priority = 2,
  });

  factory IntakeQuestion.fromJson(Map<String, dynamic> j) {
    final choices = strList(j['choices']);
    final type = IntakeAnswerType.of(str(j['answer_type']));
    return IntakeQuestion(
      id: str(j['id']),
      question: str(j['question']).trim(),
      why: str(j['why']).trim(),
      // Tanlovsiz "choice" — oddiy matn bo'lib qoladi.
      type: type == IntakeAnswerType.choice && choices.isEmpty ? IntakeAnswerType.text : type,
      choices: choices,
      priority: intOf(j['priority'], 2),
    );
  }

  final String id;
  final String question;
  final String why;
  final IntakeAnswerType type;
  final List<String> choices;
  final int priority;
}

class IntakeFact {
  const IntakeFact({required this.fact, required this.value, this.confidence});

  factory IntakeFact.fromJson(Map<String, dynamic> j) =>
      IntakeFact(fact: str(j['fact']).trim(), value: str(j['value']).trim(), confidence: numOrNull(j['confidence']));

  final String fact;
  final String value;

  /// 0..1 yoki null.
  final num? confidence;
}

class IntakeStep {
  const IntakeStep({
    required this.sessionId,
    this.area = '',
    this.areaTitle = '',
    this.facts = const [],
    this.missing = const [],
    this.questions = const [],
    this.redFlags = const [],
    this.documents = const [],
    this.answered = 0,
    this.total = 0,
    this.ready = false,
    this.disclaimer = '',
  });

  factory IntakeStep.fromJson(Object? raw) {
    final j = dict(raw);
    final progress = dict(j['progress']);
    return IntakeStep(
      sessionId: str(j['session_id']),
      area: str(j['practice_area']),
      areaTitle: str(j['practice_area_title']).trim(),
      facts: mapList(j['known_facts'], IntakeFact.fromJson).where((f) => f.fact.isNotEmpty).toList(),
      missing: strList(j['missing_facts']),
      questions: mapList(j['next_questions'], IntakeQuestion.fromJson).where((q) => q.question.isNotEmpty).toList(),
      redFlags: [
        for (final f in listOf(j['red_flags']))
          if (f is Map) str(f['text']).trim() else str(f).trim(),
      ].where((s) => s.isNotEmpty).toList(),
      documents: strList(j['documents_to_request']),
      answered: intOf(progress['answered']),
      total: intOf(progress['total']),
      ready: boolOf(progress['ready_for_summary']),
      disclaimer: str(j['disclaimer']).trim(),
    );
  }

  final String sessionId;
  final String area;
  final String areaTitle;
  final List<IntakeFact> facts;
  final List<String> missing;
  final List<IntakeQuestion> questions;
  final List<String> redFlags;
  final List<String> documents;
  final int answered;
  final int total;
  final bool ready;
  final String disclaimer;
}

class IntakeAnswer {
  const IntakeAnswer({required this.questionId, required this.question, required this.answer});

  final String questionId;
  final String question;
  final String answer;

  Map<String, String> toJson() => {
    if (questionId.isNotEmpty) 'question_id': questionId,
    if (question.isNotEmpty) 'question': question.length > 300 ? question.substring(0, 300) : question,
    'answer': answer,
  };
}

class IntakeSummary {
  const IntakeSummary({required this.text, this.saved = false, this.fileId = ''});

  factory IntakeSummary.fromJson(Object? raw) {
    final j = dict(raw);
    return IntakeSummary(text: str(j['text']).trim(), saved: boolOf(j['saved']), fileId: str(j['file_id']));
  }

  final String text;
  final bool saved;
  final String fileId;
}

// — Yozuvlar —

/// Yozuv holati (backend `status`).
enum RecordingStatus {
  queued,
  processing,
  done,
  failed,
  offered,
  consentRequired,
  audioDeleted;

  static RecordingStatus of(String v) => switch (v) {
    'processing' => processing,
    'done' => done,
    'failed' => failed,
    'offered' => offered,
    'consent_required' => consentRequired,
    'audio_deleted' => audioDeleted,
    _ => queued,
  };

  bool get working => this == queued || this == processing;

  /// Matn bor (audio o'chirilgan bo'lsa ham).
  bool get hasText => this == done || this == audioDeleted;
}

class RecordingSummary {
  const RecordingSummary({this.summary = '', this.actions = const [], this.facts = const []});

  factory RecordingSummary.fromJson(Object? raw) {
    final j = dict(raw);
    return RecordingSummary(
      summary: str(j['summary']).trim(),
      actions: [
        for (final a in listOf(j['action_items']))
          if (str(dict(a)['title']).trim() case final t when t.isNotEmpty)
            (title: t, due: str(dict(a)['due_hint']).trim(), owner: str(dict(a)['owner']).trim()),
      ],
      facts: [
        for (final f in listOf(j['key_facts']))
          if (str(dict(f)['fact']).trim() case final k when k.isNotEmpty)
            (fact: k, value: str(dict(f)['value']).trim()),
      ],
    );
  }

  final String summary;
  final List<({String title, String due, String owner})> actions;
  final List<({String fact, String value})> facts;

  bool get isEmpty => summary.isEmpty && actions.isEmpty && facts.isEmpty;
}

class LawyerRecording {
  const LawyerRecording({
    required this.id,
    required this.title,
    this.displayName = '',
    this.status = RecordingStatus.queued,
    this.source = 'upload',
    this.language = 'uz',
    this.clientId = '',
    this.orderId = '',
    this.audioFileId = '',
    this.transcriptFileId = '',
    this.consent = false,
    this.recordedAt,
    this.createdAt,
    this.duration,
    this.version = 0,
    this.chars = 0,
    this.errorCode = '',
    this.summary,
    this.disclaimer = '',
    this.text,
  });

  factory LawyerRecording.fromJson(Map<String, dynamic> j) {
    final secs = numOrNull(j['duration_seconds']);
    final summary = j['summary'];
    return LawyerRecording(
      id: str(j['id']),
      title: str(j['title']).trim(),
      displayName: str(j['display_name']).trim(),
      status: RecordingStatus.of(str(j['status'])),
      source: str(j['source'], 'upload'),
      language: str(j['language'], 'uz'),
      clientId: str(j['client_id']),
      orderId: str(j['order_id']),
      audioFileId: str(j['audio_file_id']),
      transcriptFileId: str(j['transcript_file_id']),
      consent: boolOf(dict(j['consent'])['given']),
      recordedAt: dateOf(j['recorded_at']),
      createdAt: dateOf(j['created_at']),
      duration: secs == null || secs <= 0 ? null : Duration(milliseconds: (secs * 1000).round()),
      version: intOf(j['version']),
      chars: intOf(j['chars']),
      errorCode: str(j['error_code']),
      summary: summary is Map ? RecordingSummary.fromJson(summary) : null,
      disclaimer: str(j['disclaimer']).trim(),
      text: j.containsKey('text') ? str(j['text']) : null,
    );
  }

  final String id;
  final String title;
  final String displayName;
  final RecordingStatus status;

  /// `upload` — yuklangan, `call` — ilovadagi qo'ng'iroq.
  final String source;
  final String language;
  final String clientId;
  final String orderId;
  final String audioFileId;
  final String transcriptFileId;
  final bool consent;
  final DateTime? recordedAt;
  final DateTime? createdAt;
  final Duration? duration;
  final int version;
  final int chars;
  final String errorCode;
  final RecordingSummary? summary;
  final String disclaimer;
  final String? text;

  /// Ro'yxatdagi nom: backend yasagan "YYYY-MM-DD HH-MM - Mijoz - sarlavha" yoki sarlavha.
  String get name => displayName.isNotEmpty ? displayName : title;

  bool get fromCall => source == 'call';

  DateTime? get when => recordedAt ?? createdAt;

  bool get hasAudio => audioFileId.isNotEmpty && status != RecordingStatus.audioDeleted;

  LawyerRecording withSummary(RecordingSummary s) => LawyerRecording(
    id: id,
    title: title,
    displayName: displayName,
    status: status,
    source: source,
    language: language,
    clientId: clientId,
    orderId: orderId,
    audioFileId: audioFileId,
    transcriptFileId: transcriptFileId,
    consent: consent,
    recordedAt: recordedAt,
    createdAt: createdAt,
    duration: duration,
    version: version,
    chars: chars,
    errorCode: errorCode,
    summary: s,
    disclaimer: disclaimer,
    text: text,
  );
}

class RecordingList {
  const RecordingList({this.items = const [], this.total = 0});

  factory RecordingList.fromJson(Object? raw) {
    final j = dict(raw);
    final items = mapList(j['recordings'], LawyerRecording.fromJson).where((r) => r.id.isNotEmpty).toList();
    return RecordingList(items: items, total: intOf(j['total'], items.length));
  }

  final List<LawyerRecording> items;
  final int total;
}

class TranscriptVersion {
  const TranscriptVersion({required this.version, this.kind = 'auto', this.chars = 0, this.at});

  factory TranscriptVersion.fromJson(Map<String, dynamic> j) => TranscriptVersion(
    version: intOf(j['version']),
    kind: str(j['kind'], 'auto'),
    chars: intOf(j['chars']),
    at: dateOf(j['at']),
  );

  final int version;

  /// `auto` — avtomatik, `edit` — qo'lda, `import` — qo'ng'iroq matnidan.
  final String kind;
  final int chars;
  final DateTime? at;
}

class RecordingTranscript {
  const RecordingTranscript({this.text = '', this.version = 0, this.versions = const [], this.disclaimer = ''});

  factory RecordingTranscript.fromJson(Object? raw) {
    final j = dict(raw);
    final versions = mapList(j['versions'], TranscriptVersion.fromJson)..sort((a, b) => b.version.compareTo(a.version));
    return RecordingTranscript(
      text: str(j['text']),
      version: intOf(j['version']),
      versions: versions,
      disclaimer: str(j['disclaimer']).trim(),
    );
  }

  final String text;
  final int version;
  final List<TranscriptVersion> versions;
  final String disclaimer;
}

class RecordingHit {
  const RecordingHit({required this.recordingId, required this.name, this.snippet = '', this.when});

  factory RecordingHit.fromJson(Map<String, dynamic> j) => RecordingHit(
    recordingId: str(j['recording_id']),
    name: str(pick(j, const ['display_name', 'title'])).trim(),
    snippet: str(j['snippet']).trim(),
    when: dateOf(j['recorded_at']),
  );

  final String recordingId;
  final String name;
  final String snippet;
  final DateTime? when;
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

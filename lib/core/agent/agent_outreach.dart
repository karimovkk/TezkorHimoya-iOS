import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Agent bog'lanish sozlamalari (`GET/PUT /agent/outreach/settings` → `settings`, MD §7): jim soatlar, ertalabki
/// brifing va agent qo'ng'iroqlari.
@immutable
class OutreachSettings {
  const OutreachSettings({
    this.quietStart = '22:00',
    this.quietEnd = '07:00',
    this.lang = 'uz',
    this.briefingOptIn = false,
    this.briefingTime = '08:00',
    this.briefingVoice = false,
    this.callsEnabled = true,
  });

  final String quietStart;
  final String quietEnd;

  /// `uz` / `ru` — agent gapiradigan til.
  final String lang;
  final bool briefingOptIn;
  final String briefingTime;
  final bool briefingVoice;
  final bool callsEnabled;

  factory OutreachSettings.fromJson(Object? body) {
    final root = dict(body);
    final j = root['settings'] is Map ? dict(root['settings']) : root;
    return OutreachSettings(
      quietStart: str(j['quiet_start'], '22:00'),
      quietEnd: str(j['quiet_end'], '07:00'),
      lang: str(j['lang'], 'uz'),
      briefingOptIn: boolOf(j['briefing_opt_in']),
      briefingTime: str(j['briefing_time'], '08:00'),
      briefingVoice: boolOf(j['briefing_voice']),
      callsEnabled: boolOf(j['calls_enabled'], true),
    );
  }

  OutreachSettings copyWith({
    String? quietStart,
    String? quietEnd,
    String? lang,
    bool? briefingOptIn,
    String? briefingTime,
    bool? briefingVoice,
    bool? callsEnabled,
  }) => OutreachSettings(
    quietStart: quietStart ?? this.quietStart,
    quietEnd: quietEnd ?? this.quietEnd,
    lang: lang ?? this.lang,
    briefingOptIn: briefingOptIn ?? this.briefingOptIn,
    briefingTime: briefingTime ?? this.briefingTime,
    briefingVoice: briefingVoice ?? this.briefingVoice,
    callsEnabled: callsEnabled ?? this.callsEnabled,
  );

  @override
  bool operator ==(Object other) =>
      other is OutreachSettings &&
      other.quietStart == quietStart &&
      other.quietEnd == quietEnd &&
      other.lang == lang &&
      other.briefingOptIn == briefingOptIn &&
      other.briefingTime == briefingTime &&
      other.briefingVoice == briefingVoice &&
      other.callsEnabled == callsEnabled;

  @override
  int get hashCode => Object.hash(quietStart, quietEnd, lang, briefingOptIn, briefingTime, briefingVoice, callsEnabled);
}

/// Agentning ilova ichidagi qo'ng'irog'i (`GET /agent/outreach/calls`, MD §7 va kdoc §2).
@immutable
class AgentCall {
  const AgentCall({
    required this.id,
    required this.kind,
    required this.state,
    this.subjectType = '',
    this.subjectId = '',
    this.reason = '',
    this.lang = 'uz',
    this.ringExpiresAt,
    this.createdAt,
    this.durationSeconds,
    this.summary = '',
    this.retryNo = 0,
  });

  final String id;

  /// `order_accept`, `approval`, `reminder`, `morning_briefing`.
  final String kind;

  /// `ringing`, `answered`, `completed`, `missed`, `declined`, `cancelled`.
  final String state;
  final String subjectType;
  final String subjectId;
  final String reason;
  final String lang;
  final DateTime? ringExpiresAt;
  final DateTime? createdAt;
  final int? durationSeconds;
  final String summary;
  final int retryNo;

  bool get ringing => state == 'ringing';

  /// Qo'ng'iroq telefonga yetib bordi (jiringladi). Backend ro'yxatida rad etilgan urinishlar ham bor: jim soatlar,
  /// ish vaqtidan tashqari, kunlik chegara yoki qo'ng'iroqlar o'chiq (`suppressed`, `unavailable`, `failed`,
  /// `pending`) — ular "yordamchi qo'ng'iroq qildi" deb ko'rsatilmaydi.
  bool get rang => rangStates.contains(state);

  static const rangStates = {'ringing', 'answered', 'completed', 'missed', 'declined', 'cancelled'};

  /// Hali javob berish mumkin: jiringlayapti va muddati (`ring_expires_at`) o'tmagan.
  bool answerableAt(DateTime now) => ringing && (ringExpiresAt == null || now.isBefore(ringExpiresAt!));

  factory AgentCall.fromJson(Map<String, dynamic> j) => AgentCall(
    id: str(pick(j, const ['id', 'attempt_id'])).trim(),
    kind: str(j['kind']).trim(),
    state: str(j['state']).trim(),
    subjectType: str(j['subject_type']).trim(),
    subjectId: str(j['subject_id']).trim(),
    reason: str(j['reason']).trim(),
    lang: str(j['lang'], 'uz').trim(),
    ringExpiresAt: dateOf(j['ring_expires_at']),
    createdAt: dateOf(pick(j, const ['created_at', 'ring_started_at'])),
    durationSeconds: intOrNull(j['duration_seconds']),
    summary: str(j['summary']).trim(),
    retryNo: intOf(j['retry_no']),
  );
}

/// `/ws/users/me` dagi jiringlash (`type: agent_call_ring`; `event` — `agent.<kind>.call`) va bekor qilish
/// (`agent.call.cancelled`). Push hali yo'q — faqat ilova ochiq turganda keladi.
@immutable
class AgentCallRing {
  const AgentCallRing({
    required this.attemptId,
    required this.kind,
    this.title = '',
    this.body = '',
    this.lang = 'uz',
    this.subjectType = '',
    this.subjectId = '',
    this.expiresAt,
  });

  final String attemptId;
  final String kind;
  final String title;
  final String body;
  final String lang;
  final String subjectType;
  final String subjectId;

  /// Jiringlash qachongacha (`ring_expires_at`); null — 60 s.
  final DateTime? expiresAt;

  static final _eventKind = RegExp(r'^agent\.(.+)\.call$');

  /// Jiringlash hodisasimi (aks holda null).
  static AgentCallRing? of(Map<String, dynamic> e) {
    final type = str(e['type']).trim();
    final event = str(pick(e, const ['event', 'name'])).trim();
    final ring =
        type == 'agent_call_ring' ||
        event == 'agent.call.incoming' ||
        (event.startsWith('agent.') && event.endsWith('.call'));
    if (!ring) return null;
    final id = str(pick(e, const ['attempt_id', 'call_attempt_id', 'id'])).trim();
    if (id.isEmpty) return null;
    var kind = str(e['kind']).trim();
    // `agent.<kind>.call`; `agent.call` (push turi) — turi yo'q (substring xato bermasin).
    if (kind.isEmpty) kind = _eventKind.firstMatch(event)?.group(1) ?? '';
    return AgentCallRing(
      attemptId: id,
      kind: kind,
      title: str(e['title']).trim(),
      body: str(e['body']).trim(),
      lang: str(e['lang'], 'uz').trim(),
      subjectType: str(e['subject_type']).trim(),
      subjectId: str(e['subject_id']).trim(),
      expiresAt: dateOf(pick(e, const ['ring_expires_at', 'expires_at'])),
    );
  }

  /// `agent.call.cancelled` — bekor qilingan jiringlash id'si (aks holda null).
  static String? cancelledOf(Map<String, dynamic> e) {
    if (str(pick(e, const ['event', 'name'])).trim() != 'agent.call.cancelled') return null;
    final id = str(pick(e, const ['attempt_id', 'id'])).trim();
    return id.isEmpty ? null : id;
  }
}

/// Bugungi ertalabki brifing (`GET /agent/outreach/briefing/today`): ko'rsatiladigan matn (qatorlar, `- ` bilan
/// boshlanganlari — ro'yxat bandi), til va sonlar. Matn backenddan, sotuvchining bog'lanish tilida.
@immutable
class AgentBriefing {
  const AgentBriefing({this.date = '', this.text = '', this.lang = 'uz', this.counts = const {}});

  final String date;
  final String text;
  final String lang;
  final Map<String, int> counts;

  /// Bo'sh bo'lmagan qatorlar: (ro'yxat bandimi, matn).
  List<(bool, String)> get lines => [
    for (final raw in text.split('\n'))
      if (raw.trim().isNotEmpty)
        raw.trimLeft().startsWith('- ') ? (true, raw.trimLeft().substring(2).trim()) : (false, raw.trim()),
  ];

  bool get isEmpty => lines.isEmpty;

  factory AgentBriefing.fromJson(Object? body) {
    final j = dict(body);
    final c = dict(j['counts']);
    return AgentBriefing(
      date: str(j['date']).trim(),
      text: str(j['text']),
      lang: str(j['lang'], 'uz').trim(),
      counts: {for (final e in c.entries) e.key: intOf(e.value)},
    );
  }
}

import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'ui/agent_ui.dart';

/// Yordamchi javobining turi: `POST /agent/chat` yoki `GET /agent/runs/{id}` (kd2.md §2; backend
/// `orchestrator/chat.py` va `routes.py`, `5915169`).
enum AgentChatKind {
  /// Tayyor javob (`completed`).
  answer,

  /// Amal tasdiqlashni kutmoqda (`waiting_lawyer`, tasdiqlash yaratilgan).
  approval,

  /// Yordamchi aniqlashtirish so'rayapti (`waiting_lawyer`, `ask_lawyer`): keyingi xabar — shu savolga javob.
  question,

  /// Mijoz javobini kutmoqda (`waiting_client`).
  client,

  /// Hali ishlanmoqda (`planning`, `running` yoki javob berilgan savol): keyinroq qayta o'qiladi.
  pending,

  /// Qadam yoki vaqt chegarasiga yetdi (`max_steps`, `max_tokens`, `time_limit`): natija to'liq emas.
  limit,

  /// Bugungi token chegarasi ish o'rtasida tugadi (`failed` + `agent_daily_token_limit`): bugun qayta urinish behuda.
  dailyLimit,

  /// Yordamchi vaqtincha o'chirildi (`failed` + `agent_kill_switch`).
  off,

  /// To'xtatilgan (`cancelled`).
  cancelled,

  /// Bajarilmadi (`failed`).
  failed,
}

/// Bitta yordamchi ishi (run) natijasi. Suhbat javobi va ish tafsiloti bir xil o'qiladi: suhbat javobida
/// `run_id`, `reply`, `open_items`, `approvals`; tafsilotda `id`, `result`, `waiting` va qadamlar `output` bilan.
///
/// Tayyor bo'lmagan holatlarning backend matni (o'zbekcha, o'zgarmas) olinmaydi — ilova o'z tilida aytadi.
@immutable
class AgentChatAnswer {
  const AgentChatAnswer({
    required this.runId,
    required this.kind,
    this.text = '',
    this.openItems = const [],
    this.approvals = const [],
    this.question = '',
    this.ui,
    this.conversationId = '',
  });

  factory AgentChatAnswer.fromJson(Map<String, dynamic> j) {
    final status = str(j['status']);
    final result = dict(j['result']);
    final waiting = dict(j['waiting']);
    final answered = waiting['answer'] != null;
    final steps = [for (final s in listOf(j['steps'])) dict(s)];
    final approvals = <String>{
      ...strList(j['approvals']),
      if (!answered && str(waiting['approval_id']).isNotEmpty) str(waiting['approval_id']),
      for (final s in steps)
        if (str(s['status']) == 'pending_approval' && str(s['approval_id']).isNotEmpty) str(s['approval_id']),
    }.toList();
    // Suhbat javobida `waiting` yo'q (savol matni ham — tafsilotdan o'qiladi); tafsilotda — kutish turi.
    final waitKind = str(waiting['kind']);
    final error = str(j['error_code']);
    final kind = switch (status) {
      'completed' => AgentChatKind.answer,
      'waiting_lawyer' when answered => AgentChatKind.pending,
      'waiting_lawyer' when approvals.isNotEmpty => AgentChatKind.approval,
      'waiting_lawyer' when waitKind.isEmpty || waitKind == 'lawyer_reply' => AgentChatKind.question,
      'waiting_lawyer' => AgentChatKind.pending,
      'waiting_client' => AgentChatKind.client,
      'planning' || 'running' => AgentChatKind.pending,
      'failed' when _limitCodes.contains(error) => AgentChatKind.limit,
      'failed' when error == 'agent_daily_token_limit' => AgentChatKind.dailyLimit,
      'failed' when error == 'agent_kill_switch' || error == 'kill_switch' => AgentChatKind.off,
      'cancelled' => AgentChatKind.cancelled,
      _ => AgentChatKind.failed,
    };
    return AgentChatAnswer(
      runId: str(pick(j, const ['run_id', 'id'])).trim(),
      kind: kind,
      text: kind == AgentChatKind.answer ? str(result['summary'] ?? j['reply']).trim() : '',
      openItems: kind == AgentChatKind.answer ? strList(result['open_items'] ?? j['open_items']) : const [],
      approvals: kind == AgentChatKind.approval ? approvals : const [],
      question: kind == AgentChatKind.question ? _questionOf(steps, waiting) : '',
      ui: AgentUi.fromJson(j),
      conversationId: str(j['conversation_id']).trim(),
    );
  }

  final String conversationId;
  final String runId;
  final AgentChatKind kind;

  /// Tayyor javob matni ([AgentChatKind.answer]; shaxsiy ma'lumotlarni backend yashirgan).
  final String text;

  /// Javobdagi ochiq masalalar ro'yxati.
  final List<String> openItems;

  /// Tasdiqlash kutayotgan amallar id'lari ([AgentChatKind.approval]).
  final List<String> approvals;

  /// Yordamchining aniqlashtiruvchi savoli ([AgentChatKind.question]); bo'sh — suhbat javobida savol matni
  /// yo'q (u faqat ish tafsilotidagi qadam natijasida keladi).
  final String question;

  /// Ekran qismi (kartalar, takliflar, telefonda bajariladigan qadamlar); bayroq o'chiq yoki eski backend — null.
  /// Ish tafsilotida (`GET /agent/runs/{id}`) ham to'liq keladi (backend 1497525) — yo'qolgan javob kuzatilganda
  /// ekran ham boshqariladi.
  final AgentUi? ui;

  /// Shu javob [ui] siz (bajarilgan qadamlar qayta bajarilmasin).
  AgentChatAnswer withUi(AgentUi? next) => AgentChatAnswer(
    runId: runId,
    kind: kind,
    text: text,
    openItems: openItems,
    approvals: approvals,
    question: question,
    ui: next,
  );

  static const _limitCodes = {'max_steps', 'max_tokens', 'time_limit'};

  /// `ask_lawyer` qadamining savoli: kutilayotgan qadam (`waiting.step_seq`), bo'lmasa oxirgi `ask_lawyer`.
  static String _questionOf(List<Map<String, dynamic>> steps, Map<String, dynamic> waiting) {
    final seq = intOrNull(waiting['step_seq']);
    for (final s in steps.reversed) {
      if (str(s['tool']) != 'ask_lawyer') continue;
      if (seq != null && intOrNull(s['seq']) != seq) continue;
      final q = str(dict(s['output'])['question']).trim();
      if (q.isNotEmpty) return q;
    }
    return '';
  }

  /// Ish hali tugamagan: keyinroq qayta o'qish mumkin.
  bool get pending => kind == AgentChatKind.pending;
}

/// Suhbat ishi ro'yxatdan (`GET /agent/runs?mode=chat`, eng yangisi birinchi).
@immutable
class AgentRunRef {
  const AgentRunRef({required this.id, required this.status, this.goal = '', this.createdAt});

  factory AgentRunRef.fromJson(Map<String, dynamic> j) => AgentRunRef(
    id: str(j['id']).trim(),
    status: str(j['status']),
    goal: str(j['goal']),
    createdAt: dateOf(j['created_at']),
  );

  final String id;
  final String status;

  /// Savol — backend shaxsiy ma'lumotlarni yashirib saqlagan (`mask_pii`, 4000 belgigacha).
  final String goal;
  final DateTime? createdAt;

  /// Bajarilmay tugagan (xato yoki to'xtatilgan).
  bool get ended => status == 'failed' || status == 'cancelled';

  static final _masked = RegExp(r'\[(?:PHONE|PINFL|PASSPORT|EMAIL)_REDACTED\]');

  /// Ish aynan shu savol uchunmi. Telefon, e-pochta, pasport va JShShIR backendda `[PHONE_REDACTED]` kabi
  /// belgiga almashadi — ular istalgan matnga mos keladi.
  bool isFor(String ask) {
    final q = ask.trim();
    final g = goal.trim();
    if (q.isEmpty || g.isEmpty) return false;
    final whole = goal.length < 4000;
    if (!_masked.hasMatch(g)) return whole ? g == q : q.startsWith(g);
    final pattern = g.split(_masked).map(RegExp.escape).join('.+?');
    return RegExp('^$pattern${whole ? r'$' : ''}', dotAll: true).hasMatch(q);
  }
}

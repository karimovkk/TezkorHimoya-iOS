import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart' show immutable, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/agent/agent_api.dart';
import 'package:tezkor_himoya_app/core/agent/agent_chat.dart';
import 'package:tezkor_himoya_app/core/agent/agent_gate.dart';
import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_providers.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

import 'agent_conversation.dart';
import 'agent_local_intent.dart';
import 'agent_local_nav.dart';
import 'agent_ui_executor.dart';

/// Navbat holati.
enum AgentChatTurnStatus { sending, done, failed, stopped }

/// Yetib bormagan savol sababi.
enum AgentChatFailure {
  /// Internet yo'q.
  offline,

  /// Javob kelmadi (uzoq kutildi).
  timeout,

  /// Yordamchi vaqtincha o'chirilgan (`agent_kill_switch`).
  off,

  /// Bugungi chegara tugadi (`agent_daily_token_limit`).
  limit,

  /// Juda tez-tez so'raldi (429).
  rate,

  /// Boshqa xato.
  failed,
}

/// Ekran amali bajarilmagach yordamchining izohi (server `followup`; u o'qilmasa — ilovaning o'z matni, [code]
/// bo'yicha).
@immutable
class AgentChatNote {
  const AgentChatNote({this.text = '', this.cards = const [], this.code = ''});

  final String text;
  final List<AgentCard> cards;

  /// Bajarilmagan amal kodi (`target_not_found`…): [text] bo'sh bo'lsa ilova shu bo'yicha yozadi.
  final String code;
}

/// Suhbatdagi bitta savol va unga javob.
@immutable
class AgentChatTurn {
  const AgentChatTurn({
    required this.id,
    required this.ask,
    required this.startedAt,
    this.status = AgentChatTurnStatus.sending,
    this.answer,
    this.failure,
    this.replyTo = '',
    this.notes = const [],
  });

  final int id;

  /// Advokat yozgani (o'girilmaydi).
  final String ask;
  final DateTime startedAt;
  final AgentChatTurnStatus status;
  final AgentChatAnswer? answer;
  final AgentChatFailure? failure;

  /// Shu xabar yordamchining aniqlashtiruvchi savoliga javob — o'sha ish (run) id'si; bo'sh — yangi savol.
  final String replyTo;

  /// Javobdan keyingi izohlar (ekran amali bajarilmadi).
  final List<AgentChatNote> notes;

  AgentChatTurn copyWith({
    AgentChatTurnStatus? status,
    DateTime? startedAt,
    AgentChatAnswer? answer,
    AgentChatFailure? failure,
    List<AgentChatNote>? notes,
  }) => AgentChatTurn(
    id: id,
    ask: ask,
    startedAt: startedAt ?? this.startedAt,
    status: status ?? this.status,
    answer: answer ?? this.answer,
    failure: failure,
    replyTo: replyTo,
    notes: notes ?? this.notes,
  );
}

@immutable
class AgentChatState {
  const AgentChatState({this.turns = const [], this.closed = false});

  final List<AgentChatTurn> turns;

  /// Suhbat bu hisobga yopiq (pilotda emas yoki o'chirildi, kd2.md §1): sahifa jim yopiladi.
  final bool closed;

  bool get busy => turns.any((t) => t.status == AgentChatTurnStatus.sending);

  /// Yordamchi javob kutayotgan savol (oxirgi navbat): keyingi xabar unga javob sifatida ketadi. Bo'sh — yo'q.
  String get awaiting {
    if (turns.isEmpty) return '';
    final t = turns.last;
    final a = t.answer;
    return t.status == AgentChatTurnStatus.done && a != null && a.kind == AgentChatKind.question ? a.runId : '';
  }
}

/// Matnli suhbat (kd2.md §2): `POST /agent/chat`. Backend har savolni alohida ish sifatida bajaradi; yordamchi
/// aniqlashtirish so'rasa (`ask_lawyer`) keyingi xabar `POST /agent/runs/{id}/reply` bilan ketadi va ish fonda
/// davom etadi — natija `GET /agent/runs/{id}` dan kuzatiladi. Hech narsa saqlanmaydi (faqat xotirada).
///
/// `POST /agent/chat` sinxron va takrorlanmaydigan emas (`client_request_id` yo'q): javob yo'qolsa ham ish serverda
/// oxiriga yetadi. Shuning uchun javobi yo'qolgan savolning ishi ro'yxatdan topilib kuzatiladi
/// (`GET /agent/runs?mode=chat`), qayta yuborilmaydi — aks holda ikkinchi ish (token ikki baravar, tasdiqlash takror).
///
/// Yagona agent oynasi (MD `LexGo_Agent_Mobile_Implementation.md` §I): suhbat varaq yopilsa ham saqlanadi (hisob
/// almashsa — toza). Savol bilan `ui` (ilova imkoniyatlari) va `ui_context` (advokat hozir qaysi sahifada) ketadi;
/// javobdagi ekran qadamlarini oyna xosti bajaradi ([agentDriveProvider]), bajarilmagani serverga aytiladi va uning
/// izohi shu navbatga qo'shiladi.
final agentChatProvider = NotifierProvider<AgentChatController, AgentChatState>(AgentChatController.new);

class AgentChatController extends Notifier<AgentChatState> {
  /// Savolning eng ko'p uzunligi (backend `ChatIn.message`).
  static const maxLength = 4000;

  /// Suhbat xotirada shuncha navbatdan oshmaydi.
  static const maxTurns = 60;

  /// Fonda davom etayotgan ishni qayta o'qish: avval tez (3 s × 10), keyin siyrakroq (5 s) — jami ~3 daqiqa. O'qish
  /// chegarasi minutiga 30 ta (`GET /agent/runs/{id}` ro'yxat va brif bilan umumiy), uzoq ishni esa backend
  /// 60 soniyalik navbat bilan davom ettiradi.
  static Duration gapAfter(int n) => n < 10 ? const Duration(seconds: 3) : const Duration(seconds: 5);
  static const maxPolls = 40;

  /// Javobi yo'qolgan savolning ishi savol yuborilgandan keyin yaratilgan bo'lishi kerak; telefon soatining farqi
  /// uchun shuncha zaxira. Oldingi xuddi shu savolning eski javobi yangisi deb ko'rsatilmasin.
  static const clockSlack = Duration(minutes: 2);

  /// To'xtatilgan birinchi so'rovning ishi shundan keyin qidiriladi (backend uni yaratib ulgursin).
  static const stopLookupAfter = Duration(seconds: 2);

  /// Shundan keyin tarmoq xatosi "javob kelmadi" hisoblanadi (aks holda — "internet yo'q").
  static const timeoutAfter = Duration(seconds: 30);

  CancelToken? _cancel;
  int _seq = 0;

  /// Hozir kuzatilayotgan (fonda davom etayotgan) ish: to'xtatilsa — backendda ham to'xtatiladi.
  String _following = '';

  /// To'xtatilgan ishlar: ularga javob endi ketmaydi — qayta urinish savolni yangidan beradi.
  final _cancelledRuns = <String>{};

  /// Suhbatda allaqachon bor ishlar: javobi yo'qolgan savol uchun boshqasining ishi olinmasin.
  final _seenRuns = <String>{};

  /// Navbatning ishi (ma'lum bo'lgach) — qayta urinishda o'sha kuzatiladi.
  final _runOf = <int, String>{};

  /// Hozir bajarilayotgan navbat.
  int _working = -1;

  final _early = <int>{};

  @override
  AgentChatState build() {
    ref.watch(agentSellerKeyProvider);
    ref.onDispose(() => _cancel?.cancel());
    // Suhbat qayta ochildi (hisob pilotga qo'shildi — tortib yangilash yoki qayta tekshiruv): yopiq holat olinadi,
    // suhbat o'z joyida qoladi.
    ref.listen(agentChatOffProvider, (prev, off) {
      if (prev == true && !off && state.closed) state = AgentChatState(turns: state.turns);
    });
    _cancel = null;
    return const AgentChatState();
  }

  /// Savol yoki yordamchi savoliga javob. Javob kutilayotganda — e'tiborsiz.
  Future<void> ask(String text) async {
    final q = text.trim();
    if (q.isEmpty || state.busy || state.closed) return;
    final message = q.length > maxLength ? q.substring(0, maxLength) : q;
    final turn = AgentChatTurn(id: ++_seq, ask: message, startedAt: DateTime.now(), replyTo: state.awaiting);
    final turns = [...state.turns, turn];
    _set(turns.length > maxTurns ? turns.sublist(turns.length - maxTurns) : turns);
    if (turn.replyTo.isEmpty) unawaited(_openEarly(turn));
    await _run(turn, (api, cancel) => turn.replyTo.isEmpty ? _chat(api, turn, cancel) : _reply(api, turn, cancel));
  }

  Future<void> _openEarly(AgentChatTurn turn) async {
    final route = await agentOpenLocally(
      ref,
      turn.ask,
      key: 'chat-${turn.id}-${turn.startedAt.microsecondsSinceEpoch}',
      voice: false,
      stale: () => state.turns.isEmpty || state.turns.last.id != turn.id,
    );
    if (route.isNotEmpty) _early.add(turn.id);
  }

  int voiceAsked(String text) {
    final q = text.trim();
    if (q.isEmpty || state.closed) return -1;
    final message = q.length > maxLength ? q.substring(0, maxLength) : q;
    final turn = AgentChatTurn(id: ++_seq, ask: message, startedAt: DateTime.now());
    final turns = [...state.turns, turn];
    _set(turns.length > maxTurns ? turns.sublist(turns.length - maxTurns) : turns);
    return turn.id;
  }

  void voiceAnswered(
    int id, {
    required String text,
    String runId = '',
    AgentUi? ui,
    List<String> openItems = const [],
  }) {
    if (id < 0 || !state.turns.any((t) => t.id == id)) return;
    _update(id, (t) {
      final before = t.answer;
      return t.copyWith(
        status: AgentChatTurnStatus.done,
        answer: AgentChatAnswer(
          runId: runId.isNotEmpty ? runId : (before?.runId ?? ''),
          kind: before != null && before.approvals.isNotEmpty ? AgentChatKind.approval : AgentChatKind.answer,
          text: text,
          openItems: openItems,
          approvals: before?.approvals ?? const [],
          ui: ui ?? before?.ui,
        ),
      );
    });
  }

  void voiceApproval(int id, String approvalId) {
    if (id < 0 || approvalId.isEmpty) return;
    final t = state.turns.where((e) => e.id == id).firstOrNull;
    if (t == null) return;
    final before = t.answer;
    if (before != null && before.approvals.contains(approvalId)) return;
    _update(
      id,
      (e) => e.copyWith(
        status: AgentChatTurnStatus.done,
        answer: AgentChatAnswer(
          runId: before?.runId ?? '',
          kind: AgentChatKind.approval,
          text: before?.text ?? '',
          openItems: before?.openItems ?? const [],
          approvals: [...?before?.approvals, approvalId],
          ui: before?.ui,
        ),
      ),
    );
    ref.invalidate(agentPendingApprovalsProvider);
  }

  void voiceAbandoned(int id) {
    if (id < 0) return;
    final t = state.turns.where((e) => e.id == id).firstOrNull;
    if (t == null || t.status != AgentChatTurnStatus.sending) return;
    _update(id, (e) => e.copyWith(status: AgentChatTurnStatus.failed, failure: AgentChatFailure.timeout));
  }

  void voiceFinished(int id, {bool drove = false}) {
    if (id < 0) return;
    final t = state.turns.where((e) => e.id == id).firstOrNull;
    if (t == null || t.status != AgentChatTurnStatus.sending) return;
    if (drove) {
      _set([
        for (final e in state.turns)
          if (e.id != id) e,
      ]);
      return;
    }
    voiceAbandoned(id);
  }

  static const _againKinds = {AgentChatKind.failed, AgentChatKind.limit, AgentChatKind.off, AgentChatKind.cancelled};

  /// Javobi kelmagan oxirgi savol (xato, to'xtatilgan yoki bajarilmagan ish) qayta yuboriladi. Javobi yo'qolgan
  /// (uzilish, kutish tugadi) savolning ishi serverda bo'lishi mumkin — avval o'sha kuzatiladi.
  Future<void> retry(int id) async {
    if (state.busy || state.closed || state.turns.isEmpty || state.turns.last.id != id) return;
    final t = state.turns.last;
    final kind = t.answer?.kind;
    if (t.status == AgentChatTurnStatus.done && !_againKinds.contains(kind)) return;
    // Ish o'zi bajarilmay tugagan (xato, chegara, to'xtatilgan) yoki biz to'xtatganmiz — savol yangidan beriladi.
    final known = _runOf[t.id] ?? '';
    final over = t.status == AgentChatTurnStatus.done || _cancelledRuns.contains(known);
    final fresh = AgentChatTurn(
      id: t.id,
      ask: t.ask,
      startedAt: DateTime.now(),
      replyTo: over || _cancelledRuns.contains(t.replyTo) ? '' : t.replyTo,
    );
    // Javob yo'qolgan (uzilish, kutish tugadi, to'xtatildi) — ish serverda davom etgan bo'lishi mumkin.
    final lost =
        !over &&
        (t.status == AgentChatTurnStatus.stopped ||
            t.failure == AgentChatFailure.offline ||
            t.failure == AgentChatFailure.timeout);
    if (over) _runOf.remove(t.id);
    _set([...state.turns.sublist(0, state.turns.length - 1), fresh]);
    await _run(fresh, (api, cancel) async {
      if (lost && fresh.replyTo.isEmpty) {
        if (known.isNotEmpty) return _poll(api, known, cancel);
        AgentRunRef? found;
        try {
          found = await _find(api, t.ask, t.startedAt, cancel, endedToo: false);
        } on ApiError catch (e) {
          // Ro'yxat o'qilmadi — savol yangidan beriladi.
          if (e.isAborted) rethrow;
        }
        if (found != null) return _poll(api, found.id, cancel);
      }
      return fresh.replyTo.isEmpty ? _chat(api, fresh, cancel) : _reply(api, fresh, cancel);
    });
  }

  /// Javobi hali tayyor bo'lmagan ish ([AgentChatKind.pending]) yoki tasdiqlash qarori kutilgan ish qayta
  /// o'qiladi va tugaguncha kuzatiladi. [decided] — shu tasdiqlash hal qilingan: ish undan keyin davom etadi.
  Future<void> follow(int id, {String decided = ''}) async {
    if (state.busy || state.closed) return;
    final i = state.turns.indexWhere((t) => t.id == id);
    if (i < 0) return;
    final t = state.turns[i];
    final runId = t.answer?.runId ?? '';
    if (runId.isEmpty) return;
    final turn = t.copyWith(status: AgentChatTurnStatus.sending, startedAt: DateTime.now());
    _update(id, (_) => turn);
    await _run(turn, (api, cancel) => _poll(api, runId, cancel, decided: decided), refresh: decided.isNotEmpty);
  }

  /// Kutilayotgan javob to'xtatiladi va ish backendda ham to'xtatiladi (aks holda u kerak bo'lmagan tasdiqlash
  /// yaratishi mumkin). Birinchi `POST /agent/chat` paytida ish id'si hali noma'lum — biroz kutib ro'yxatdan
  /// topiladi.
  void stop() {
    final i = state.turns.lastIndexWhere((t) => t.status == AgentChatTurnStatus.sending);
    if (i < 0) return;
    final turn = state.turns[i];
    _cancel?.cancel();
    _cancel = null;
    final run = _following;
    _following = '';
    _working = -1;
    if (run.isNotEmpty) {
      unawaited(_cancelRun(run));
    } else if (turn.replyTo.isEmpty) {
      unawaited(_cancelLost(turn));
    }
    _update(turn.id, (t) => t.copyWith(status: AgentChatTurnStatus.stopped));
  }

  Future<void> _cancelRun(String id, [AgentApi? api]) async {
    _cancelledRuns.add(id);
    _seenRuns.add(id);
    try {
      final AgentApi client = api ?? ref.read(agentApiProvider);
      await client.cancelRun(id);
    } catch (_) {
      // To'xtatib bo'lmadi (internet yo'q): ish o'z chegarasida tugaydi.
    }
  }

  /// To'xtatilgan birinchi so'rovning ishi topilsa — u ham to'xtatiladi (sahifa yopilgan bo'lsa ham: foydalanuvchi
  /// to'xtatdi).
  Future<void> _cancelLost(AgentChatTurn turn) async {
    final api = ref.read(agentApiProvider);
    await Future<void>.delayed(stopLookupAfter);
    try {
      final found = await _find(api, turn.ask, turn.startedAt, null, endedToo: false);
      if (found == null) return;
      // Shu savol yana berilgan (qayta urinish yoki yangi navbat): topilgani o'shaniki bo'lishi mumkin — tegilmaydi.
      if (ref.mounted && state.busy && state.turns.last.ask == turn.ask) return;
      await _cancelRun(found.id, api);
    } catch (_) {}
  }

  /// Yangi suhbat: oldingisi o'chadi (kuzatilayotgan ish ham to'xtatiladi).
  void newChat() {
    if (state.busy) stop();
    _cancel?.cancel();
    _cancel = null;
    ref.read(agentConversationProvider.notifier).reset();
    state = AgentChatState(closed: state.closed);
  }

  Future<AgentChatAnswer> _chat(AgentApi api, AgentChatTurn turn, CancelToken cancel) async {
    final a = await _send(api, turn.ask, turn.startedAt, cancel);
    // Backend "Ekranda ochaymi?" deb so'radi (gap ekran so'zisiz aytildi): advokat ochishni so'ragan — taklif o'zi
    // yuboriladi, ekran darhol ochiladi (egasi 2026-12-08: "to'g'ridan-to'g'ri ochib ketishi kerak"). Bir marta.
    final confirm = a.ui?.screenConfirm;
    if (confirm == null || a.kind != AgentChatKind.answer || _early.contains(turn.id)) return a;
    try {
      return await _send(api, confirm.message, DateTime.now(), cancel);
    } on ApiError catch (e) {
      if (e.isAborted) rethrow;
      // Tasdiq o'tmadi — birinchi javob (taklifi bilan) qoladi.
      return a;
    }
  }

  Future<AgentChatAnswer> _send(AgentApi api, String ask, DateTime startedAt, CancelToken cancel) async {
    AgentChatAnswer a;
    final ui = await agentUiPayloadOf(ref);
    if (cancel.isCancelled) throw ApiError.aborted();
    final conversation = ref.read(agentConversationProvider.notifier);
    final cid = conversation.current();
    try {
      try {
        a = await api.chat(ask, ui: ui?.ui, uiContext: ui?.context, conversationId: cid, cancel: cancel);
      } on ApiError catch (e) {
        // Ekran ma'lumoti rad etildi (eski yoki boshqacha shartnoma): savol faqat matn bilan — suhbat to'xtamaydi.
        if (ui == null || e.status != 422) rethrow;
        a = await api.chat(ask, conversationId: cid, cancel: cancel);
      }
    } on ApiError catch (e) {
      if (!_lost(e)) rethrow;
      // Javob yo'qoldi (uzilish, kutish tugadi, shlyuz): ish serverda davom etayotgan bo'lishi mumkin.
      AgentRunRef? found;
      try {
        found = await _find(api, ask, startedAt, cancel, endedToo: true);
      } on ApiError catch (f) {
        if (f.isAborted) rethrow;
      }
      if (found == null) rethrow;
      return _poll(api, found.id, cancel);
    }
    if (ref.mounted) conversation.adopt(a.conversationId);
    if (a.runId.isEmpty) return a;
    _track(a.runId, cancel);
    // Savol matni faqat ish tafsilotida (qadam natijasi).
    if (a.kind == AgentChatKind.question && a.question.isEmpty) {
      try {
        a = await api.run(a.runId, cancel: cancel);
      } on ApiError catch (e) {
        if (e.isAborted) rethrow;
        // Savol matnisiz ham javob berish mumkin.
      }
    }
    return a.pending ? _poll(api, a.runId, cancel, first: a) : a;
  }

  Future<AgentChatAnswer> _reply(AgentApi api, AgentChatTurn turn, CancelToken cancel) async {
    _track(turn.replyTo, cancel);
    try {
      await api.replyRun(turn.replyTo, turn.ask, cancel: cancel);
    } on ApiError catch (e) {
      // Ish allaqachon davom etgan (masalan, vazifa orqali javob berilgan) — holati o'qiladi.
      if (e.code != 'run_not_waiting_for_reply') rethrow;
    }
    return _poll(api, turn.replyTo, cancel);
  }

  /// Ish tugaguncha (yoki [maxPolls] marta) o'qiladi. [first] — allaqachon o'qilgani.
  Future<AgentChatAnswer> _poll(
    AgentApi api,
    String runId,
    CancelToken cancel, {
    AgentChatAnswer? first,
    String decided = '',
  }) async {
    bool waits(AgentChatAnswer a) =>
        a.pending || (decided.isNotEmpty && a.kind == AgentChatKind.approval && a.approvals.contains(decided));
    _track(runId, cancel);
    var a = first ?? await _read(api, runId, cancel);
    for (var n = 0; waits(a) && n < maxPolls; n++) {
      await Future<void>.delayed(gapAfter(n));
      if (cancel.isCancelled) throw ApiError.aborted();
      a = await _read(api, runId, cancel);
    }
    return a;
  }

  /// Ish holati. O'qish chegarasiga yetilsa (429) — aytilgan vaqt (bo'lmasa 10 s) kutib, yana (3 martagacha).
  Future<AgentChatAnswer> _read(AgentApi api, String id, CancelToken cancel) async {
    for (var tries = 0; ; tries++) {
      try {
        return await api.run(id, cancel: cancel);
      } on ApiError catch (e) {
        final limited = e.status == 429 && (e.code == null || e.code == 'rate_limit_exceeded');
        if (!limited || tries >= 3) rethrow;
        await Future<void>.delayed(Duration(seconds: e.retryAfterSec(10).clamp(1, 60)));
        if (cancel.isCancelled) throw ApiError.aborted();
      }
    }
  }

  /// Javobi yo'qolgan savolning ishi: shu savol uchun ([AgentRunRef.isFor]), savol yuborilgandan keyin yaratilgan
  /// ([sent], [clockSlack] zaxira bilan) va suhbatda hali yo'q; eng yangisi (ro'yxat yangidan eskiga). Yaratilgan
  /// vaqti noma'lum ish olinmaydi. [endedToo] — bajarilmay tugaganlari ham (aks holda qayta urinishda — yangi savol).
  Future<AgentRunRef?> _find(
    AgentApi api,
    String ask,
    DateTime sent,
    CancelToken? cancel, {
    required bool endedToo,
  }) async {
    final runs = await api.chatRuns();
    if (cancel != null && cancel.isCancelled) throw ApiError.aborted();
    final from = sent.subtract(clockSlack);
    for (final r in runs) {
      if (_seenRuns.contains(r.id) || (!endedToo && r.ended)) continue;
      final at = r.createdAt;
      if (at == null || at.isBefore(from)) continue;
      if (r.isFor(ask)) return r;
    }
    return null;
  }

  /// Ish shu navbatniki: kuzatiladi, to'xtatilsa — backendda ham. To'xtatilgan navbatning kech kelgan ishi
  /// olinmaydi (uni to'xtatilgandan keyingi qidiruv topadi).
  void _track(String runId, CancelToken cancel) {
    if (runId.isEmpty || cancel.isCancelled) return;
    _following = runId;
    _seenRuns.add(runId);
    if (_working >= 0) _runOf[_working] = runId;
  }

  /// Javob yo'qoldi, lekin so'rov serverga yetgan bo'lishi mumkin: uzilish yoki kutish tugadi (0), shlyuz (502,
  /// 504; 503 — kodsiz).
  static bool _lost(ApiError e) =>
      !e.isAborted &&
      (e.status == 0 || e.status == 502 || e.status == 504 || (e.status == 503 && (e.code ?? '').isEmpty));

  Future<void> _run(
    AgentChatTurn turn,
    Future<AgentChatAnswer> Function(AgentApi api, CancelToken cancel) work, {
    bool refresh = false,
  }) async {
    _cancel?.cancel();
    final cancel = _cancel = CancelToken();
    _working = turn.id;
    try {
      final a = await work(ref.read(agentApiProvider), cancel);
      if (!_live(turn, cancel)) return;
      _update(turn.id, (t) => t.copyWith(status: AgentChatTurnStatus.done, answer: a));
      final ui = a.ui;
      final card = ui?.soleCard;
      if (ui != null && (ui.drives || card != null) && a.runId.isNotEmpty) {
        ref
            .read(agentDriveProvider.notifier)
            .submit(
              runId: a.runId,
              ui: ui,
              reply: a.text,
              card: ui.drives ? null : card,
              report: (actionId, code) => unawaited(_reportFailure(turn.id, a.runId, actionId, code)),
            );
      }
      // Backend sahifa bermadi (ekran boshqaruvi o'chiq yoki qadam yo'q) — ilova gapning o'zidan topadi.
      if ((ui == null || (!ui.drives && card == null)) && a.kind == AgentChatKind.answer && !_early.contains(turn.id)) {
        unawaited(_openLocal(turn, a));
      }
      // Tasdiqlash yaratildi yoki hal qilindi — «AI yordamchi» sanoqlari yangilansin (o'qish vositalari hech narsani
      // o'zgartirmaydi).
      if (refresh || a.kind == AgentChatKind.approval) {
        ref.invalidate(agentPendingApprovalsProvider);
        ref.invalidate(agentAnalyticsProvider);
      }
    } catch (e) {
      if (!_live(turn, cancel)) return;
      if (closes(e)) {
        _close(e);
        return;
      }
      final aborted = e is ApiError && e.isAborted;
      _update(
        turn.id,
        (t) => t.copyWith(
          status: aborted ? AgentChatTurnStatus.stopped : AgentChatTurnStatus.failed,
          failure: aborted ? null : failureOf(e, DateTime.now().difference(turn.startedAt)),
        ),
      );
    } finally {
      if (identical(_cancel, cancel)) {
        _cancel = null;
        _following = '';
        _working = -1;
      }
    }
  }

  /// Gapdan topilgan sahifa ochiladi (mijoz ismi aytilgan bo'lsa — bitta mos mijoz bilan).
  Future<void> _openLocal(AgentChatTurn turn, AgentChatAnswer a) async {
    final intent = AgentLocalIntent.of(turn.ask);
    if (intent == null) return;
    // Backend ataylab suhbat rejimini tanladi ("topib ber") — buyruq so'zisiz sahifa ochilmaydi.
    final ui = a.ui;
    if (ui != null && ui.ok && ui.mode == AgentUiMode.chat && !intent.explicit) return;
    final client = intent.wantsClient ? await agentClientFor(ref, intent) : '';
    // Shu orada yangi savol berildi yoki suhbat tozalandi — eski buyruq bajarilmaydi.
    if (!ref.mounted || state.turns.isEmpty || state.turns.last.id != turn.id || state.busy) return;
    ref
        .read(agentDriveProvider.notifier)
        .submit(
          runId: a.runId.isEmpty ? 'local-${turn.id}' : a.runId,
          ui: a.ui ?? const AgentUi(),
          reply: a.text,
          route: intent.routeFor(clientId: client),
          report: (_, _) {},
        );
  }

  /// Ekran amali bajarilmadi: server xabardor qilinadi (u yozgan izoh, bo'lmasa ilovaning o'z matni — shu navbatga).
  /// Jim qayta urinilmaydi.
  Future<void> _reportFailure(int turnId, String runId, String actionId, String code) async {
    AgentChatNote note = AgentChatNote(code: code);
    try {
      final f = await ref
          .read(agentApiProvider)
          .uiResult(runId: runId, actionId: actionId, ok: false, code: code, locale: ref.read(langCodeProvider));
      if (f != null) note = AgentChatNote(text: f.text, cards: f.cards, code: code);
    } catch (_) {
      // Izoh o'qilmadi (internet, 404 `ui_action_not_found`) — ilovaning o'z matni.
    }
    if (!ref.mounted || !state.turns.any((t) => t.id == turnId)) return;
    _update(turnId, (t) => t.copyWith(notes: [...t.notes, note]));
  }

  bool _live(AgentChatTurn turn, CancelToken cancel) =>
      ref.mounted &&
      !cancel.isCancelled &&
      state.turns.any((t) => t.id == turn.id && t.status == AgentChatTurnStatus.sending);

  /// Suhbat bu hisobga yopiq: butun yordamchi (pilotda emas) yoki faqat suhbat (o'chirilgan).
  @visibleForTesting
  static bool closes(Object e) =>
      agentUnavailable(e) ||
      (e is ApiError && const {'agent_orchestrator_disabled', 'agent_core_required'}.contains(e.code));

  void _close(Object e) {
    _cancel?.cancel();
    _cancel = null;
    // Butun yordamchi yopilgan bo'lsa (pilot, rol) — kirish joylari ham yashirinadi: pilotda emas bo'lsa darvoza
    // allaqachon yopiq, qayta tekshiruv tarmoqsiz.
    if (agentUnavailable(e)) invalidateAgentProbes(ref.invalidate);
    ref.read(agentChatOffProvider.notifier).set();
    state = AgentChatState(turns: state.turns, closed: true);
  }

  @visibleForTesting
  static AgentChatFailure failureOf(Object e, Duration elapsed) {
    if (e is! ApiError) return AgentChatFailure.failed;
    if (e.status == 0) return elapsed >= timeoutAfter ? AgentChatFailure.timeout : AgentChatFailure.offline;
    final code = e.code ?? '';
    if (code == 'agent_kill_switch' || code == 'kill_switch') return AgentChatFailure.off;
    if (code == 'agent_daily_token_limit' || code == 'agent_daily_run_limit') return AgentChatFailure.limit;
    if (e.status == 429) return AgentChatFailure.rate;
    // Shlyuz javobni kutmadi (502/504, kodsiz 503): ish serverda davom etgan bo'lishi mumkin — "javob kelmadi".
    if (_lost(e)) return AgentChatFailure.timeout;
    if (e.status == 503) return AgentChatFailure.off;
    return AgentChatFailure.failed;
  }

  void _set(List<AgentChatTurn> turns) => state = AgentChatState(turns: turns, closed: state.closed);

  void _update(int id, AgentChatTurn Function(AgentChatTurn t) f) =>
      _set([for (final t in state.turns) t.id == id ? f(t) : t]);
}

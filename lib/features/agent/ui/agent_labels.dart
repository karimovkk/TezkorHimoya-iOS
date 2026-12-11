import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/agent_approval.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';

/// AI agent matnlari va belgilari (backend kalitlari → ilova tili).
abstract final class AgentLabels {
  /// Tasdiqlash muddati: bugun bo'lsa — faqat soat, aks holda sana va soat (hub ro'yxati va tasdiqlash sahifasi bir
  /// xil).
  static String when(DateTime d, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final local = d.toLocal();
    final today = local.year == n.year && local.month == n.month && local.day == n.day;
    return today ? formatTime(d) : formatDateTime(d);
  }

  static String action(AppLocalizations l, String type) => switch (type) {
    'agent.artifact.save' => l.agentActionSaveDraft,
    'agent.lawyer_draft.confirm' => l.agentActionConfirmDraft,
    'agent.client_message.send' => l.agentActionClientMessage,
    'agent.task.create' => l.agentActionTask,
    'agent.task.set_status' => l.agentActionTaskStatus,
    'agent.reminder.schedule' => l.agentActionReminder,
    _ => l.agentActionOther,
  };

  /// Qoralama turi (`agent.artifact.save` → `payload.action_type`); noma'lum — bo'sh.
  static String artifactKind(AppLocalizations l, String kind) => switch (kind) {
    'save_draft' => l.agentArtifactDraft,
    'save_note' => l.agentArtifactNote,
    'save_work_plan' => l.agentArtifactPlan,
    'save_timeline' => l.agentArtifactTimeline,
    'save_evidence_map' => l.agentArtifactEvidence,
    'save_meeting_summary' => l.agentArtifactMeeting,
    'draft_client_reply' => l.agentArtifactReply,
    'draft_complaint' => l.agentArtifactComplaint,
    'draft_document' => l.agentArtifactDocument,
    'create_handoff' => l.agentArtifactHandoff,
    _ => '',
  };

  /// Tasdiqlash nomining amal nomidan tashqari qismi (bo'sh — amal nomi yetadi). Backend xulosasi doim o'zbekcha:
  /// - qoralama saqlash: "Qoralamani saqlash: save_work_plan" — ichki kalit; o'rniga qoralama turi ilova tilida;
  /// - mijozga xabar, advokat qoralamasi, vazifa holati: o'zgarmas gap (yoki holat kaliti) — amal nomini takrorlaydi,
  ///   ru/en da o'zbekcha chiqardi;
  /// - vazifa va eslatma: "Vazifa yaratish: …" — faqat foydalanuvchi bergan nomi;
  /// - noma'lum amal — backend matni (boshqa tavsif yo'q).
  ///
  /// [payload] — tasdiqlash yozuvidan; ovozli seans hodisasida yo'q (u holda xulosaning ":" dan keyingi qismi).
  static String summaryFor(
    AppLocalizations l,
    String actionType,
    String summary, [
    Map<String, dynamic> payload = const {},
  ]) {
    String tail() {
      final i = summary.indexOf(': ');
      return i < 0 ? '' : summary.substring(i + 2).trim();
    }

    String field(String key) => str(payload[key]).trim();
    return switch (actionType) {
      // Ovozli seansda payload yo'q, xulosaga esa sarlavha qo'shiladi: "Qoralamani saqlash: draft_document (Ijara
      // shartnomasi)" — kalit — birinchi so'z.
      'agent.artifact.save' => artifactKind(
        l,
        field('action_type').isNotEmpty ? field('action_type') : tail().split(RegExp(r'[\s(]')).first,
      ),
      'agent.client_message.send' || 'agent.lawyer_draft.confirm' || 'agent.task.set_status' => '',
      'agent.task.create' || 'agent.reminder.schedule' => field('title').isNotEmpty ? field('title') : tail(),
      _ => summary,
    };
  }

  static String summaryOf(AppLocalizations l, AgentApproval a) => summaryFor(l, a.actionType, a.summary, a.payload);

  static IconData actionIcon(String type) => switch (type) {
    'agent.client_message.send' => AppIcons.chatText,
    'agent.lawyer_draft.confirm' => AppIcons.documentDone,
    'agent.artifact.save' => AppIcons.editNote,
    'agent.task.create' || 'agent.task.set_status' => AppIcons.checklist,
    'agent.reminder.schedule' => AppIcons.notifications,
    _ => AppIcons.sparkle,
  };

  static String ring(AppLocalizations l, String kind) => switch (kind) {
    'order_accept' => l.agentRingOrder,
    'approval' => l.agentRingApproval,
    'reminder' => l.agentRingReminder,
    'morning_briefing' => l.agentRingBriefing,
    _ => l.agentRingTitle,
  };

  static IconData ringIcon(String kind) => switch (kind) {
    'order_accept' => AppIcons.inbox,
    'approval' => AppIcons.shieldCheck,
    'reminder' => AppIcons.notifications,
    'morning_briefing' => AppIcons.sun,
    _ => AppIcons.robot,
  };

  static String callState(AppLocalizations l, String state) => switch (state) {
    'ringing' => l.agentCallRinging,
    'answered' => l.agentCallAnswered,
    'completed' => l.agentCallCompleted,
    'missed' => l.agentCallMissed,
    'declined' => l.agentCallDeclined,
    'cancelled' => l.agentCallCancelled,
    _ => '',
  };

  static String tone(AppLocalizations l, String tone) => switch (tone) {
    'neutral' => l.agentToneNeutral,
    'warm' => l.agentToneWarm,
    'formal' => l.agentToneFormal,
    'brief' => l.agentToneBrief,
    _ => tone,
  };

  static String lang(AppLocalizations l, String code) => code.startsWith('ru') ? l.agentLangRu : l.agentLangUz;

  /// Reyting bali: bitta kasr, til ajratgichi bilan ("4,6").
  static String score(double v, String localeName) {
    final s = v.toStringAsFixed(1);
    return localeName.startsWith('en') ? s : s.replaceAll('.', ',');
  }

  /// Maslahat ta'siri ko'rsatiladimi: bitta kasrda nolga yaxlitlanadigan ("+0,0 ball") — yo'q.
  static bool shownGain(double delta) => (delta * 10).round() > 0;

  /// Yarim soatlik vaqtlar (jim soatlar va brifing).
  static final times = List<String>.unmodifiable([
    for (var h = 0; h < 24; h++)
      for (final m in ['00', '30']) '${h.toString().padLeft(2, '0')}:$m',
  ]);

  /// Vaqtlar ro'yxati; saqlangan qiymat yarim soatlik bo'lmasa (vebda boshqacha qo'yilgan) — u ham, o'z o'rnida.
  static List<String> timesWith(String current) {
    if (current.isEmpty || times.contains(current) || _minutes(current) == null) return times;
    return [...times, current]..sort();
  }

  static int? _minutes(String t) {
    final m = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(t);
    return m == null ? null : int.parse(m.group(1)!) * 60 + int.parse(m.group(2)!);
  }

  /// Brifing jim soatlarga to'g'ri kelsa (backend: brifing [time] dan 3 soat ichida, o'sha kun tugaguncha va jim
  /// soatlardan tashqarida yuboriladi; jim soatlar oxiri kirmaydi): null — vaqtida; '' — umuman kelmaydi; `HH:MM` —
  /// shu paytda keladi.
  static String? briefingShift(String time, String quietStart, String quietEnd) {
    final t = _minutes(time), qs = _minutes(quietStart), qe = _minutes(quietEnd);
    if (t == null || qs == null || qe == null || qs == qe) return null;
    bool quiet(int x) => qs < qe ? x >= qs && x < qe : x >= qs || x < qe;
    if (!quiet(t)) return null;
    final end = math.min(t + 180, 24 * 60);
    for (var x = t + 1; x < end; x++) {
      if (!quiet(x)) return '${(x ~/ 60).toString().padLeft(2, '0')}:${(x % 60).toString().padLeft(2, '0')}';
    }
    return '';
  }
}

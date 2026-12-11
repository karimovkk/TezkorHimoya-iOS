import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Agent amalini tasdiqlash (`GET /agent/approvals`, MD §5.4). Ilova `payload_hash` ni o'zgartirmasdan qaytaradi:
/// foydalanuvchi aynan shu obyektdagi xulosa va ma'lumotni ko'rib tasdiqlaydi.
@immutable
class AgentApproval {
  const AgentApproval({
    required this.id,
    required this.actionType,
    required this.risk,
    required this.summary,
    required this.status,
    required this.payloadHash,
    this.channel = 'in_app',
    this.requestedAt,
    this.expiresAt,
    this.decidedAt,
    this.executionState = '',
    this.decisionNote = '',
    this.payload = const {},
    this.result = const {},
  });

  final String id;
  final String actionType;

  /// `draft` / `external` (eski — `medium` / `high`).
  final String risk;
  final String summary;

  /// `pending`, `approved`, `rejected`, `expired`, `executed`.
  final String status;
  final String payloadHash;
  final String channel;
  final DateTime? requestedAt;
  final DateTime? expiresAt;
  final DateTime? decidedAt;
  final String executionState;
  final String decisionNote;
  final Map<String, dynamic> payload;
  final Map<String, dynamic> result;

  bool get pending => status == 'pending';

  /// Muddati o'tgan (server hali `expired` qilmagan bo'lsa ham).
  bool expiredAt(DateTime now) => status == 'expired' || (pending && expiresAt != null && !expiresAt!.isAfter(now));

  /// Tasdiqlandi, lekin bajarilmadi (`result.error`).
  bool get failed => status == 'approved' && executionState == 'failed';

  String get error => str(result['error']).trim();

  /// Tashqi (mijozga yuboriladigan) yoki yuqori xavfli amal.
  bool get external => risk == 'external' || risk == 'high';

  /// Ko'rsatiladigan matn (mijozga xabar, qoralama mazmuni) — bo'lsa.
  String get content => str(pick(payload, const ['final_content', 'content', 'text', 'body_text'])).trim();

  String get title => str(payload['title']).trim();

  factory AgentApproval.fromJson(Map<String, dynamic> j) => AgentApproval(
    id: str(pick(j, const ['id', 'approval_id'])).trim(),
    actionType: str(j['action_type']).trim(),
    risk: str(j['risk']).trim(),
    summary: str(j['summary']).trim(),
    status: str(j['status'], 'pending').trim(),
    payloadHash: str(j['payload_hash']).trim(),
    channel: str(j['channel'], 'in_app').trim(),
    requestedAt: dateOf(j['requested_at']),
    expiresAt: dateOf(j['expires_at']),
    decidedAt: dateOf(j['decided_at']),
    executionState: str(j['execution_state']).trim(),
    decisionNote: str(j['decision_note']).trim(),
    payload: dict(j['payload']),
    result: dict(j['result']),
  );
}

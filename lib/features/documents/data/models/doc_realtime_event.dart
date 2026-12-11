import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/documents/data/models/doc_payment_gate.dart';

/// `/ws/users/me` dagi hujjat so'rovi hodisasi turi.
enum DocRealtimeKind {
  /// To'lov darvozasi ochildi.
  required,

  /// So'rov advokatlar navbatiga tushdi (yoki to'lov tasdiqlandi).
  pooled,

  /// To'lov rad etildi / bekor qilindi.
  rejected,

  /// Operator mijoz uchun so'rov yaratdi.
  created,

  /// Boshqa `document_request.*` o'zgarishi.
  changed,
}

/// Hujjat so'rovi hodisasi (to'g'ridan-to'g'ri yoki `notification.created`
/// ichida keladi).
///
/// Web: `docRealtimeOf` (`law/lib/services/backend.ts`).
class DocRealtimeEvent {
  const DocRealtimeEvent({required this.kind, required this.name, required this.ids, required this.gate});

  final DocRealtimeKind kind;

  /// Hodisa nomi (`document_request.claimed`, ...).
  final String name;

  /// Tegishli hujjat so'rovi identifikatorlari (bo'sh bo'lishi mumkin).
  final List<String> ids;
  final DocPaymentGate? gate;

  static const _kinds = {
    'document_request.payment_required': DocRealtimeKind.required,
    'document_request.pool_created': DocRealtimeKind.pooled,
    'document_request.sent': DocRealtimeKind.pooled,
    'document_request.payment_approved': DocRealtimeKind.pooled,
    'document_request.payment_rejected': DocRealtimeKind.rejected,
    'document_request.payment_cancelled': DocRealtimeKind.rejected,
    'support.assist_document_request_created': DocRealtimeKind.created,
    'document_review_payment_required': DocRealtimeKind.required,
    'document_review_payment_approved': DocRealtimeKind.pooled,
    'document_review_payment_rejected': DocRealtimeKind.rejected,
  };

  /// Hujjatga oid hodisa bo'lmasa — null.
  static DocRealtimeEvent? tryParse(Map<String, dynamic> ev) {
    var name = str(ev['event']);
    var src = ev;
    if (name == 'notification.created') {
      final n = dict(ev['notification']);
      src = dict(n['data'] ?? n['meta']);
      name = str(src['event']);
    }
    final kind = _kinds[name] ?? (name.startsWith('document_request.') ? DocRealtimeKind.changed : null);
    if (kind == null) return null;
    final action = dict(src['action'] ?? dict(src['message'])['action']);
    final ids = <String>{};
    void add(Object? v) {
      final s = v is String || v is num ? '$v'.trim() : '';
      if (s.isNotEmpty) ids.add(s);
    }

    for (final x in [src, action, dict(src['lawyer_request']), dict(action['lawyer_request']), dict(src['payment_gate'])]) {
      add(x['document_request_id']);
      add(x['request_id']);
    }
    for (final x in [dict(src['document_request']), dict(action['document_request'])]) {
      add(x['document_request_id']);
      if (strOrNull(x['document_request_id']) == null) add(x['id']);
    }
    add(dict(src['request'])['id']);
    add(dict(action['request'])['id']);
    final gate = kind == DocRealtimeKind.required || kind == DocRealtimeKind.created
        ? DocPaymentGate.tryParse(src['payment_gate'] ?? action['payment_gate'] ?? (kind == DocRealtimeKind.required ? src : null))
        : null;
    return DocRealtimeEvent(kind: kind, name: name, ids: ids.toList(), gate: gate);
  }
}

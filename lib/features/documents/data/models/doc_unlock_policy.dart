import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/documents/data/doc_text.dart';

/// Hujjat faylini yaratish/yuklab olish qoidasi:
/// `GET /document-requests/{id}/unlock-policy`. Generatsiya faqat
/// [canGenerate] bo'lsa chaqiriladi.
///
/// Web: `getDocumentUnlockPolicy` (`law/lib/services/backend.ts`).
class DocUnlockPolicy {
  const DocUnlockPolicy({
    required this.status,
    required this.paid,
    required this.requiresPayment,
    required this.amount,
    required this.currency,
    required this.paymentId,
    required this.canGenerate,
    required this.formats,
  });

  final String status;
  final bool paid;

  /// Server bermasa — `!paid`.
  final bool requiresPayment;
  final num amount;
  final String currency;
  final String? paymentId;
  final bool canGenerate;

  /// `pdf`, `docx` (kichik harflarda).
  final List<String> formats;

  factory DocUnlockPolicy.fromJson(Map<String, dynamic> j) {
    final paid = boolOf(j['paid']);
    return DocUnlockPolicy(
      status: str(j['status']),
      paid: paid,
      requiresPayment: j['requires_payment'] == null ? !paid : boolOf(j['requires_payment']),
      amount: uzs(j, const ['amount']),
      currency: str(j['currency'] ?? 'UZS'),
      paymentId: strOrNull(j['payment_id']),
      canGenerate: boolOf(j['can_generate']),
      formats: strList(j['formats']).map((f) => f.toLowerCase()).toList(),
    );
  }
}

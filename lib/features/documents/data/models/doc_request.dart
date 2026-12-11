import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/documents/data/doc_text.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_constructor_action.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_contract_file.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_payment_gate.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_question.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_rating.dart';

/// Hujjat so'rovi: `GET /document-requests/{id}` (va yaratish, javoblar,
/// to'lov, generatsiya javoblari). Ro'yxatdagi (`GET /document-requests`)
/// qatorlar ingichkaroq, lekin shu model bilan o'qiladi.
///
/// Web: `normDocRequest` (`law/lib/services/backend.ts`).
class DocRequest {
  const DocRequest({
    required this.id,
    required this.requestedDocumentType,
    required this.requestedDocumentTypeIsCustom,
    required this.workId,
    required this.rating,
    required this.contractId,
    required this.orderId,
    required this.paymentId,
    required this.templateId,
    required this.title,
    required this.documentType,
    required this.status,
    required this.price,
    required this.currency,
    required this.questionnaire,
    required this.answers,
    required this.createdAt,
    required this.paid,
    required this.paymentStatus,
    required this.requiresPayment,
    required this.autoConfirmPayment,
    required this.assignedLawyerName,
    required this.lawyerRequestActive,
    required this.canSendLawyerRequest,
    required this.lawyerRequestBlockReason,
    required this.constructorAction,
    required this.gate,
    required this.paymentRequired,
    required this.contractFile,
    required this.paymentUrl,
    this.paymentProvider = '',
  });

  final String id;
  final String requestedDocumentType;
  final bool requestedDocumentTypeIsCustom;

  /// `LGD-20260928-F9D03095` — mijoz va advokat shu raqamni ishlatadi.
  final String workId;
  final DocRating rating;
  final String? contractId;
  final String? orderId;
  final String? paymentId;
  final String templateId;
  final String title;
  final String documentType;

  /// `questionnaire`, `ready_to_generate`, `awaiting_payment`,
  /// `payment_pending`, `file_ready`, `open_pool`, `claimed`, ...
  final String status;

  /// Butun so'm.
  final num price;
  final String currency;
  final List<DocQuestion> questionnaire;

  /// Saqlangan javoblar (xom ko'rinishda).
  final Map<String, dynamic> answers;
  final DateTime? createdAt;

  /// To'lov holati bayroqlari: birortasi "to'langan" desa, to'lov ekrani
  /// ko'rsatilmaydi (null — server bermagan).
  final bool? paid;
  final String? paymentStatus;
  final bool? requiresPayment;
  final bool? autoConfirmPayment;
  final String? assignedLawyerName;
  final bool lawyerRequestActive;

  /// Yo'q bo'lsa — ruxsat (`!== false`).
  final bool canSendLawyerRequest;
  final String lawyerRequestBlockReason;
  final DocConstructorAction? constructorAction;
  final DocPaymentGate? gate;
  final bool paymentRequired;
  final DocContractFile? contractFile;

  /// To'lov sahifasi (faqat https).
  final String? paymentUrl;

  /// To'lov provayderi: `payment.provider`, bo'lmasa `payment_gate.provider`,
  /// bo'lmasa javob tepasidagi `provider`/`payment_provider` ('' — noma'lum).
  /// Qayta ochilgan so'rovda to'lov kartasi shu provayder bilan havolani
  /// yangilaydi (MOBILE 2026-11-21 §1.2).
  final String paymentProvider;

  factory DocRequest.fromJson(Map<String, dynamic> j) {
    final pay = dict(j['payment']);
    final lr = dict(j['lawyer_request']);
    final al = dict(j['assigned_lawyer'] ?? lr['assigned_lawyer']);
    final questionnaire = listOf(j['questionnaire']).isNotEmpty ? j['questionnaire'] : j['fields'];
    final payment = j['payment'];
    final invoice = dict(j['invoice'] ?? pay['invoice']);
    return DocRequest(
      id: str(j['id']),
      requestedDocumentType: str(j['requested_document_type']),
      requestedDocumentTypeIsCustom: boolOf(j['requested_document_type_is_custom']),
      workId: str(j['work_id'] ?? lr['work_id']),
      rating: DocRating.fromJson(j['rating'], j),
      contractId: strOrNull(j['contract_id']),
      orderId: strOrNull(j['order_id']),
      paymentId: strOrNull(j['payment_id']),
      templateId: str(j['template_id'] ?? j['templateId']),
      title: cleanDocTitle(str(j['title'])),
      documentType: str(j['document_type'] ?? j['documentType']),
      status: str(j['status']),
      price: uzs(j, const ['price']),
      currency: str(j['currency'] ?? 'UZS'),
      questionnaire: DocQuestion.listFromJson(questionnaire),
      answers: dict(j['answers']),
      createdAt: dateOf(j['created_at']),
      paid: j['paid'] is bool ? j['paid'] as bool : null,
      paymentStatus: strOrNull(j['payment_status']),
      requiresPayment: j['requires_payment'] is bool ? j['requires_payment'] as bool : null,
      autoConfirmPayment: j['auto_confirm_payment'] is bool ? j['auto_confirm_payment'] as bool : null,
      assignedLawyerName: strOrNull(al['name'] ?? al['full_name'] ?? j['assigned_lawyer_name']),
      lawyerRequestActive: boolOf(j['lawyer_request_active']),
      canSendLawyerRequest: j['can_send_lawyer_request'] != false,
      lawyerRequestBlockReason: str(j['lawyer_request_block_reason']),
      constructorAction: DocConstructorAction.tryParse(j['constructor_action']),
      gate: DocPaymentGate.tryParse(j['payment_gate']),
      paymentRequired: j['payment_required'] == true,
      contractFile: DocContractFile.tryParse(j['contract_file']),
      paymentUrl: safeHttpsUrl(
        payment is String ? payment : (j['payment_url'] ?? pay['payment_url'] ?? invoice['payment_url']),
      ),
      paymentProvider: str(
        pick(pay, const ['provider', 'payment_provider']) ??
            pick(dict(j['payment_gate']), const ['provider', 'payment_provider']) ??
            pick(j, const ['provider', 'payment_provider']),
      ).trim().toLowerCase(),
    );
  }

  /// `GET /document-requests`: massiv yoki `items` / `data` / `requests` ichida.
  static List<DocRequest> listFromJson(Object? body) =>
      mapList(listFrom(body, const ['items', 'data', 'requests']), DocRequest.fromJson);

  /// Formaga boshlang'ich qiymatlar: bo'sh bo'lmagan oddiy (matn/son/bool) javoblar.
  Map<String, String> get initialAnswers {
    final out = <String, String>{};
    answers.forEach((k, v) {
      if (v == null || v is Map || v is List) return;
      final s = str(v);
      if (s.isNotEmpty) out[k] = s;
    });
    return out;
  }
}

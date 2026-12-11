import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/payments/payment_info.dart';

import 'package:tezkor_himoya_app/features/documents/data/models/doc_constructor_action.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_payment_gate.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_request.dart';

/// Navbatchi advokatga yuborish javobi:
/// `POST /document-requests/{id}/lawyer-review`.
///
/// Uch natija bor: so'rov advokatlarga ketdi; to'lov darvozasi ochildi
/// ([paymentRequired] — "yuborildi" deyilmaydi); yoki takroriy so'rov rad
/// etildi ([alreadyExists] / `!canSendLawyerRequest`).
///
/// 2026-11-21 dan (BACKEND §1, FRONTEND §1.3) javobda darvoza bilan birga
/// to'liq `payment` ham keladi (Click yoki ATMOS, `payment_url` bilan): u
/// darvozaga qo'shiladi ([gate] — `payment_id`, provayder, havola), havola
/// olingan vaqt — [DocPaymentGate.linkAt]. To'langach so'rov advokatlarga
/// o'zi boradi.
///
/// Web: `normDocLawyerSubmit` (`law/lib/services/backend.ts`).
class DocLawyerSubmit {
  const DocLawyerSubmit({
    required this.request,
    required this.paymentRequired,
    required this.gate,
    required this.alreadyExists,
    required this.canSendLawyerRequest,
    required this.message,
    required this.constructorAction,
    this.payment,
  });

  final DocRequest request;
  final bool paymentRequired;
  final DocPaymentGate? gate;
  final bool alreadyExists;
  final bool canSendLawyerRequest;

  /// Serverning o'z matni (`message`, bo'lmasa `detail`).
  final String message;
  final DocConstructorAction? constructorAction;

  /// Javob tepasidagi to'lov yozuvi (id bo'lsa; bo'lmasa null).
  final PaymentInfo? payment;

  /// Hech narsa yangi yaratilmadi.
  bool get refused => alreadyExists || !canSendLawyerRequest;

  /// So'rov yaratildi, lekin to'lov darvozasida turibdi: advokatlarga hali
  /// ketmagan, "yuborildi" deyilmaydi (web: `paymentRequired` yoki `gate`).
  bool get gated => !refused && (paymentRequired || gate != null);

  /// [at] — javob olingan vaqt (havolaning yoshi uchun; null — hozir).
  factory DocLawyerSubmit.fromJson(Map<String, dynamic> j, {DateTime? at}) {
    final pay = dict(j['payment']);
    final payment = str(pay['id']).isNotEmpty ? PaymentInfo.fromJson({'payment': pay}) : null;
    final paymentRequired = boolOf(j['payment_required']);
    final parsed = DocPaymentGate.tryParse(j['payment_gate']);
    // Darvoza yo'q, lekin to'lov so'ralgan va to'lov yozuvi keldi — darvoza to'lovdan.
    final gate = parsed != null || (paymentRequired && payment != null)
        ? DocPaymentGate.merge(parsed, payment, at: at ?? DateTime.now())
        : null;
    return DocLawyerSubmit(
      request: DocRequest.fromJson(dict(j['request'] ?? j['document_request'] ?? j)),
      paymentRequired: paymentRequired,
      gate: gate,
      alreadyExists: boolOf(j['already_exists']),
      canSendLawyerRequest: j['can_send_lawyer_request'] != false,
      message: strOrNull(j['message']) ?? (j['detail'] is String ? str(j['detail']) : ''),
      constructorAction: DocConstructorAction.tryParse(j['constructor_action']),
      payment: payment,
    );
  }
}

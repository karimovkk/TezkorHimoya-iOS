import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/documents/data/doc_text.dart';

/// "Yuridik hujjatlarim" qatoridagi to'lov holati (darvoza, so'rov yoki
/// qatorning o'zidan). 2026-11-21 dan `telegram_sent` kelmaydi va o'qilmaydi
/// (to'lov faqat Click yoki ATMOS orqali).
///
/// Web: `normDocFlowPayment` (`law/lib/services/backend.ts`).
class DocFlowPayment {
  const DocFlowPayment({required this.required, required this.status, required this.amount, required this.currency});

  /// Darvoza ochiq yoki to'lov kutilyapti.
  final bool required;
  final String status;
  final num amount;
  final String currency;

  /// To'lovni kutayotgan holatlar (darvoza ochiq).
  static const waitStatuses = {'payment_required', 'pending_payment'};

  factory DocFlowPayment.fromJson(Map<String, dynamic> d) {
    final gate = dict(d['payment_gate']);
    final req = dict(d['document_request']);
    final lr = dict(d['lawyer_request']);
    final gateStatus = str(gate['status']);
    final amount =
        uzsOpt(gate, const ['amount']) ??
        uzsOpt(d, const ['payment_amount', 'amount']) ??
        uzsOpt(req, const ['price']) ??
        uzsOpt(d, const ['price']) ??
        0;
    return DocFlowPayment(
      required:
          d['payment_required'] == true ||
          req['payment_required'] == true ||
          gateStatus == 'pending' ||
          waitStatuses.contains(str(d['status'])) ||
          waitStatuses.contains(str(lr['status'])),
      status: gateStatus.isNotEmpty ? gateStatus : (strOrNull(d['payment_status']) ?? str(req['payment_status'])),
      amount: amount < 0 ? 0 : amount,
      currency: strOrNull(gate['currency']) ?? strOrNull(req['currency']) ?? strOrNull(d['currency']) ?? 'UZS',
    );
  }
}

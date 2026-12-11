import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Call-markazning mijozga taklifi: boshqa mutaxassis yoki to'liq qaytarish
/// (`resolution.offer`). Muddat serverniki, ilova faqat qolgan vaqtni
/// ko'rsatadi.
///
/// Web: `offerOf` (`law/lib/services/resolution.ts`).
class OrderResolutionOffer {
  const OrderResolutionOffer({
    required this.id,
    required this.status,
    required this.options,
    required this.deadlineAt,
    required this.message,
    required this.selectedChoice,
    required this.selectedAt,
    required this.refundAmount,
    required this.currency,
  });

  final String id;

  /// `pending_client_choice`, `selected`, `expired`, ...
  final String status;

  /// Taklif qilingan yo'llar: `reassign`, `refund`.
  final List<String> options;
  final DateTime? deadlineAt;

  /// Operatorning mijozga yozgan matni.
  final String message;
  final String selectedChoice;
  final DateTime? selectedAt;

  /// Qaytariladigan summa (server aytsa; aks holda null).
  final num? refundAmount;
  final String currency;

  /// `id` ham, `status` ham bo'lmasa — null.
  static OrderResolutionOffer? tryParse(Object? v) {
    final d = dict(v);
    final id = str(d['id']);
    if (id.isEmpty && str(d['status']).isEmpty) return null;
    final preview = dict(d['refund_preview']);
    final amount = d['refund_amount'] ?? preview['amount'];
    return OrderResolutionOffer(
      id: id,
      status: str(d['status']),
      options: listOf(d['options']).map((x) => str(x)).where((s) => s.isNotEmpty).toList(),
      deadlineAt: dateOf(d['deadline_at']),
      message: str(d['message']),
      selectedChoice: str(d['selected_choice']),
      selectedAt: dateOf(d['selected_at']),
      refundAmount: amount == '' ? null : numOrNull(amount),
      currency: strOrNull(d['currency'] ?? preview['currency']) ?? 'UZS',
    );
  }
}

import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/order_option.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// Qo'shimcha to'lov so'rovi holati.
enum SupplementalStatus { pending, approved, rejected, escalated, expired, cancelled }

/// Advokatning qo'shimcha to'lov so'rovi (qo'shimcha opsiyalar uchun).
///
/// Web: `normSupplemental`, `supplementalOf` (`marketplace.ts`).
class SupplementalRequest {
  const SupplementalRequest({
    required this.id,
    required this.status,
    required this.amount,
    required this.newTotal,
    required this.note,
    required this.options,
    required this.expiresAt,
    required this.createdAt,
  });

  final String id;
  final SupplementalStatus status;

  /// Qo'shimcha summa (so'm).
  final num amount;

  /// Yangi umumiy narx (so'm).
  final num newTotal;
  final String note;
  final List<OrderOption> options;
  final DateTime? expiresAt;
  final DateTime? createdAt;

  bool get pending => status == SupplementalStatus.pending;

  static const _statuses = {
    'pending': SupplementalStatus.pending,
    'pending_payment': SupplementalStatus.pending,
    'waiting_payment': SupplementalStatus.pending,
    'requested': SupplementalStatus.pending,
    'approved': SupplementalStatus.approved,
    'paid': SupplementalStatus.approved,
    'rejected': SupplementalStatus.rejected,
    'declined': SupplementalStatus.rejected,
    'escalated': SupplementalStatus.escalated,
    'expired': SupplementalStatus.expired,
    'cancelled': SupplementalStatus.cancelled,
    'canceled': SupplementalStatus.cancelled,
    'replaced': SupplementalStatus.cancelled,
  };

  /// Bo'sh obyekt — null.
  static SupplementalRequest? tryParse(Object? v) {
    final d = dict(v);
    if (d.isEmpty) return null;
    final quote = dict(d['quote']);
    final options = mapList(
      d['selected_options'] ?? d['options'] ?? quote['breakdown'],
      OrderOption.fromJson,
    ).where((o) => o.id.isNotEmpty || o.label.isNotEmpty).toList();
    final ids = strList(d['selected_option_ids']);
    final amount = uzs(d, const ['amount', 'additional_amount']);
    final total = uzs(d, const ['new_total', 'total_price']);
    return SupplementalRequest(
      id: str(d['id'] ?? d['request_id']),
      status: _statuses[str(d['status']).toLowerCase()] ?? SupplementalStatus.pending,
      amount: amount != 0 ? amount : uzs(quote, const ['additional_amount']),
      newTotal: total != 0 ? total : uzs(quote, const ['total_price']),
      note: str(d['note']).trim(),
      options: options.isNotEmpty ? options : [for (final id in ids) OrderOption(id: id, label: '', amount: 0)],
      expiresAt: dateOf(d['expires_at'] ?? d['deadline_at']),
      createdAt: dateOf(d['created_at']),
    );
  }

  /// Buyurtma qatoridan: to'g'ridan-to'g'ri obyekt yoki ro'yxatdagi
  /// kutilayotgani (bo'lmasa oxirgisi).
  static SupplementalRequest? ofOrder(Map<String, dynamic> d, Map<String, dynamic> details) {
    final direct =
        d['additional_payment'] ??
        d['additional_payment_request'] ??
        details['additional_payment_request'] ??
        details['additional_payment'];
    if (direct is Map) return tryParse(direct);
    final list = listOf(d['additional_payment_requests'] ?? details['additional_payment_requests'])
        .map(tryParse)
        .whereType<SupplementalRequest>()
        .toList();
    if (list.isEmpty) return null;
    return list.firstWhere((x) => x.pending, orElse: () => list.last);
  }
}

import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';

import 'package:tezkor_himoya_app/features/orders/data/order_text.dart';
import 'package:tezkor_himoya_app/features/orders/data/models/order_option.dart';

/// Ijrochi so'ragan qo'shimcha to'lov (to'languncha ish to'xtatiladi).
///
/// 2026-11-21 dan (BACKEND §1, FRONTEND §1.3) mijoz uni ilovada Click yoki
/// ATMOS orqali to'laydi: so'rovning `payload` ida `provider` va `payment_url`
/// keladi (bo'lsa `payment` yoki `payment_id` ham). To'langach buyurtma narxi
/// backendda o'zi yangilanadi — ilova "to'landi" demaydi.
///
/// Web: `normSupplemental`, `supplementalOf` (`law/lib/services/marketplace.ts`).
class OrderSupplemental {
  const OrderSupplemental({
    required this.id,
    required this.status,
    required this.amount,
    required this.newTotal,
    required this.note,
    required this.options,
    required this.expiresAt,
    required this.createdAt,
    this.provider = '',
    this.paymentUrl,
    this.paymentId = '',
  });

  final String id;

  /// `pending`, `approved`, `rejected`, `escalated`, `expired`, `cancelled`.
  final String status;
  final num amount;
  final num newTotal;
  final String note;
  final List<OrderOption> options;
  final DateTime? expiresAt;
  final DateTime? createdAt;

  /// `click` yoki `atmos` ('' — kelmagan): `payload.provider`, bo'lmasa
  /// so'rovning o'zi yoki `payment` ichidan.
  final String provider;

  /// To'lov sahifasi — faqat provayderning ruxsat etilgan hostida
  /// ([checkoutUrlOf]). Bir martalik; saqlanmaydi va log qilinmaydi.
  final String? paymentUrl;

  /// To'lov id si — faqat backend bersa: `payment.id`, `payment_id` yoki
  /// `payload.payment_id` (backend savoli 6). Usiz havolani yangilab ham,
  /// holatini kuzatib ham bo'lmaydi.
  final String paymentId;

  /// To'lov sahifasi ochiladigan holat: kutilmoqda va havola yoki to'lov id si bor.
  bool get payable => status == 'pending' && (paymentId.isNotEmpty || paymentUrl != null);

  static const _statusMap = {
    'pending': 'pending',
    'pending_payment': 'pending',
    'waiting_payment': 'pending',
    'requested': 'pending',
    'approved': 'approved',
    'paid': 'approved',
    'rejected': 'rejected',
    'declined': 'rejected',
    'escalated': 'escalated',
    'expired': 'expired',
    'cancelled': 'cancelled',
    'canceled': 'cancelled',
    'replaced': 'cancelled',
  };

  /// Bo'sh obyekt — null.
  static OrderSupplemental? tryParse(Object? v) {
    final raw = filledDict(v);
    if (raw == null) return null;
    // So'rov (call-center yozuvi) maydonlari tepada yoki `payload` ichida
    // keladi (FRONTEND 2026-11-21 §1.3: `request.payload.provider`,
    // `request.payload.payment_url`); tepadagisi ustun.
    final payload = dict(raw['payload']);
    final d = {...payload, ...raw};
    final quote = dict(d['quote']);
    var options = OrderOption.listFromJson(d['selected_options'] ?? d['options'] ?? quote['breakdown']);
    if (options.isEmpty) {
      options = strList(d['selected_option_ids']).map((id) => OrderOption(id: id, label: '', amount: 0)).toList();
    }
    final amount = uzs(d, const ['amount', 'additional_amount']);
    final total = uzs(d, const ['new_total', 'total_price']);
    final pay = dict(raw['payment'] ?? payload['payment']);
    const own = ['provider', 'payment_provider'];
    final provider = str(pick(payload, own) ?? pick(raw, own) ?? pick(pay, own)).trim().toLowerCase();
    final via = provider.isEmpty ? 'click' : provider;
    return OrderSupplemental(
      id: str(d['id'] ?? d['request_id']),
      status: _statusMap[str(d['status']).toLowerCase()] ?? 'pending',
      amount: amount != 0 ? amount : uzs(quote, const ['additional_amount']),
      newTotal: total != 0 ? total : uzs(quote, const ['total_price']),
      note: str(d['note']).trim(),
      options: options,
      expiresAt: dateOf(d['expires_at'] ?? d['deadline_at']),
      createdAt: dateOf(d['created_at']),
      provider: provider,
      paymentUrl:
          checkoutUrlOf(payload['payment_url'], provider: via) ??
          checkoutUrlOf(raw['payment_url'], provider: via) ??
          checkoutUrlOf(pay['payment_url'], provider: via),
      paymentId: str(pick(pay, const ['id']) ?? raw['payment_id'] ?? payload['payment_id']).trim(),
    );
  }

  /// Buyurtmadagi joriy so'rov: to'g'ridan-to'g'ri obyekt, bo'lmasa
  /// ro'yxatdan kutilayotgani yoki oxirgisi.
  static OrderSupplemental? of(Map<String, dynamic> d, Map<String, dynamic> details) {
    final direct =
        d['additional_payment'] ??
        d['additional_payment_request'] ??
        details['additional_payment_request'] ??
        details['additional_payment'];
    if (direct is Map) return tryParse(direct);
    final list = listOf(d['additional_payment_requests'] ?? details['additional_payment_requests'])
        .map(tryParse)
        .whereType<OrderSupplemental>()
        .toList();
    if (list.isEmpty) return null;
    return list.firstWhere((x) => x.status == 'pending', orElse: () => list.last);
  }
}

import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/features/seller_clients/data/models/client_records.dart';

/// To'lov turi (bosqichi) — faqat tanilganlari ko'rsatiladi.
enum ClientPayKind { advance, full, extra, extension, none }

/// Mijoz to'lovlarining jami (faqat so'mdagilari qo'shiladi; boshqa
/// valyutadagisi — qatorda o'z yozuvi bilan). Ilova o'zi narx hisoblamaydi:
/// summa — backend qatorlaridan.
@immutable
class ClientPaymentSummary {
  const ClientPaymentSummary({
    required this.paid,
    required this.pending,
    required this.paidCount,
    required this.pendingCount,
  });

  /// To'langan (so'm).
  final num paid;

  /// Kutilayotgan yoki amalga oshirilayotgan (so'm).
  final num pending;
  final int paidCount;
  final int pendingCount;

  static const paidStatuses = {'paid', 'succeeded', 'success', 'completed'};
  static const pendingStatuses = {
    'pending',
    'pending_payment',
    'payment_pending',
    'waiting_payment',
    'created',
    'processing',
  };

  static bool isPaid(ClientPayment p) => paidStatuses.contains(p.status.trim().toLowerCase());

  static bool isPending(ClientPayment p) => pendingStatuses.contains(p.status.trim().toLowerCase());

  factory ClientPaymentSummary.of(List<ClientPayment> payments) {
    num paid = 0, pending = 0;
    var paidCount = 0, pendingCount = 0;
    for (final p in payments) {
      final som = p.currency.toUpperCase() == 'UZS';
      if (isPaid(p)) {
        paidCount++;
        if (som) paid += p.amount;
      } else if (isPending(p)) {
        pendingCount++;
        if (som) pending += p.amount;
      }
    }
    return ClientPaymentSummary(paid: paid, pending: pending, paidCount: paidCount, pendingCount: pendingCount);
  }

  /// `kind` / `stage` / `target_type` dan tanilgan tur.
  static ClientPayKind kindOf(ClientPayment p) {
    final k = p.kind;
    if (k.isEmpty) return ClientPayKind.none;
    if (k.contains('advance') || k == 'avans') return ClientPayKind.advance;
    if (k.contains('supplement') || k.contains('additional') || k.contains('extra')) return ClientPayKind.extra;
    if (k.contains('extension') || k.contains('extend')) return ClientPayKind.extension;
    if (k == 'full' || k.contains('full_payment') || k == 'marketplace_full') return ClientPayKind.full;
    return ClientPayKind.none;
  }
}

import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// Narx bo'yicha kelishuv (mijoz taklifi, advokatning qarshi taklifi).
///
/// Web: `normNegotiation`, `negotiationSideOf` (`marketRuntime.ts`),
/// `negotiationActions` (`order/negotiationRules.ts`).
class OrderNegotiation {
  const OrderNegotiation({
    required this.id,
    required this.orderId,
    required this.status,
    required this.amount,
    required this.counterAmount,
    required this.finalAmount,
    required this.maxAmount,
    required this.note,
    required this.responseNote,
    required this.currentProposer,
    required this.clientUserId,
    required this.sellerUserId,
    required this.availableActions,
    required this.expiresAt,
    required this.reminderAt,
    required this.createdAt,
    required this.updatedAt,
    this.orderPrice = 0,
  });

  final String id;
  final String orderId;

  /// Kichik harflarda (`pending`, `countered`, `accepted`, ...).
  final String status;

  /// Mijoz taklif qilgan narx (so'm).
  final num amount;

  /// Ijrochi taklif qilgan narx (so'm, 0 — yo'q).
  final num counterAmount;
  final num finalAmount;

  /// Xizmat uchun eng yuqori narx (0 — noma'lum).
  final num maxAmount;
  final String note;
  final String responseNote;

  /// Navbat kimda: rol (`client`/`seller`) yoki foydalanuvchi id.
  final String currentProposer;
  final String clientUserId;
  final String sellerUserId;

  /// Server bergan amallar (`accept`, `reject`, `counter`); bo'sh — aytmagan.
  final List<String> availableActions;
  final DateTime? expiresAt;
  final DateTime? reminderAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Buyurtmaning joriy narxi (`current_price` / `order_price`) — buyurtma
  /// hali yuklanmagan (to'lovdan oldin) paytda hodisa shu narxni beradi
  /// (0 — aytilmagan).
  final num orderPrice;

  /// Kelishilgan narx: yakuniy, qarshi yoki taklif qilingan (web `dealAmount`).
  num get dealAmount => finalAmount != 0 ? finalAmount : (counterAmount != 0 ? counterAmount : amount);

  static final _sellerSide = RegExp(
    r'^(seller|lawyer|yurist|advokat|advocate|advokat_tashkiloti|organization|provider|executor)$',
  );
  static final _clientSide = RegExp(r'^(client|customer|buyer)$');

  /// [who] qaysi tomon: `client`, `seller` yoki null.
  static String? sideOf(String who, {String clientUserId = '', String sellerUserId = ''}) {
    final w = who.trim();
    if (w.isEmpty) return null;
    final low = w.toLowerCase();
    if (_clientSide.hasMatch(low)) return 'client';
    if (_sellerSide.hasMatch(low)) return 'seller';
    if (clientUserId.isNotEmpty && w == clientUserId) return 'client';
    if (sellerUserId.isNotEmpty && w == sellerUserId) return 'seller';
    return null;
  }

  static String _party(Object? v) {
    if (v is String || v is num) return '$v'.trim();
    final d = dict(v);
    return trimmed(d['role'] ?? d['side'] ?? d['party'] ?? d['user_id'] ?? d['id']);
  }

  factory OrderNegotiation.fromJson(Map<String, dynamic> d) {
    final n = dict(d['negotiation']);
    final src = n.isNotEmpty ? n : d;
    final amount = uzs(src, const ['amount', 'proposed_amount']);
    final proposed = uzs(src, const ['proposed_amount']);
    final clientId = trimmed(src['client_user_id']);
    final sellerId = trimmed(src['seller_user_id'] ?? src['lawyer_user_id']);
    final proposer = _party(src['current_proposer']);
    // Tarixdagi ijrochi qadamlari (qarshi narx shu yerda bo'lishi mumkin).
    final steps = listOf(src['history']).whereType<Map>().map((x) {
      final s = dict(x);
      return (
        by: _party(s['by'] ?? s['proposed_by'] ?? s['actor'] ?? s['role'] ?? s['actor_role'] ?? s['user_id']),
        amount: uzs(s, const ['amount', 'proposed_amount', 'counter_amount', 'final_amount']),
        note: str(s['note'] ?? s['comment']),
      );
    }).toList();
    final sellerSteps = steps
        .where((s) => s.amount > 0 && sideOf(s.by, clientUserId: clientId, sellerUserId: sellerId) == 'seller')
        .toList();
    final lastSeller = sellerSteps.isEmpty ? null : sellerSteps.last;
    final sellerTurn = sideOf(proposer, clientUserId: clientId, sellerUserId: sellerId) == 'seller';
    final counterRaw = uzs(src, const ['counter_amount']);
    final counter = counterRaw != 0
        ? counterRaw
        : (lastSeller?.amount ?? (sellerTurn && proposed > 0 && proposed != uzs(src, const ['amount']) ? proposed : 0));
    final responseNote = str(src['response_note'] ?? src['seller_note']);
    final maxOwn = uzs(src, const ['maximum_price', 'max_price', 'seller_maximum_price']);
    final actions =
        d['available_actions'] ?? d['actions'] ?? d['allowed_actions'] ?? dict(d['negotiation'])['available_actions'];
    return OrderNegotiation(
      id: trimmed(src['id'] ?? src['negotiation_id']),
      orderId: trimmed(src['order_id'] ?? dict(d['order'])['id']),
      status: trimmed(src['status'] ?? src['state']).toLowerCase(),
      amount: amount,
      counterAmount: counter,
      finalAmount: uzs(src, const ['final_amount']),
      maxAmount: maxOwn != 0 ? maxOwn : uzs(d, const ['maximum_price', 'max_price']),
      note: str(src['note'] ?? src['client_note']),
      responseNote: responseNote.isNotEmpty ? responseNote : (lastSeller?.note ?? ''),
      currentProposer: proposer,
      clientUserId: clientId,
      sellerUserId: sellerId,
      availableActions: actions is List
          ? actions.whereType<String>().map((x) => x.trim().toLowerCase()).where((x) => x.isNotEmpty).toList()
          : const [],
      expiresAt: dateOf(src['expires_at']),
      reminderAt: dateOf(src['reminder_at']),
      createdAt: dateOf(src['created_at']),
      updatedAt: dateOf(src['updated_at']),
      orderPrice: uzs(src, const ['current_price', 'order_price']) != 0
          ? uzs(src, const ['current_price', 'order_price'])
          : uzs(d, const ['current_price', 'order_price']),
    );
  }

  /// Vaqt belgisi: yangilangan, bo'lmasa yaratilgan.
  DateTime? get stamp => updatedAt ?? createdAt;

  /// Bir xil kelishuvning eskiroq ([this]) va yangiroq ([newer]) nusxasi:
  /// yangisidagi bo'sh bo'lmagan qiymatlar ustun (web `mergeSame`).
  OrderNegotiation mergedWith(OrderNegotiation newer) {
    T pickOf<T>(T a, T b, bool Function(T) filled) => filled(b) ? b : a;
    bool text(String v) => v.isNotEmpty;
    bool money(num v) => v != 0;
    return OrderNegotiation(
      id: pickOf(id, newer.id, text),
      orderId: pickOf(orderId, newer.orderId, text),
      status: pickOf(status, newer.status, text),
      amount: pickOf(amount, newer.amount, money),
      counterAmount: pickOf(counterAmount, newer.counterAmount, money),
      finalAmount: pickOf(finalAmount, newer.finalAmount, money),
      maxAmount: pickOf(maxAmount, newer.maxAmount, money),
      note: pickOf(note, newer.note, text),
      responseNote: pickOf(responseNote, newer.responseNote, text),
      currentProposer: pickOf(currentProposer, newer.currentProposer, text),
      clientUserId: pickOf(clientUserId, newer.clientUserId, text),
      sellerUserId: pickOf(sellerUserId, newer.sellerUserId, text),
      availableActions: newer.availableActions.isNotEmpty ? newer.availableActions : availableActions,
      expiresAt: newer.expiresAt ?? expiresAt,
      reminderAt: newer.reminderAt ?? reminderAt,
      createdAt: newer.createdAt ?? createdAt,
      updatedAt: newer.updatedAt ?? updatedAt,
      orderPrice: pickOf(orderPrice, newer.orderPrice, money),
    );
  }

  /// Ikki nusxadan eng so'nggisi (bir xil id — birlashtiriladi; vaqti
  /// noma'lum bo'lsa — keyingisi). Web: `pickNegotiation`.
  static OrderNegotiation? latest(OrderNegotiation? a, OrderNegotiation? b) {
    if (a == null) return b;
    if (b == null) return a;
    final x = a.stamp;
    final y = b.stamp;
    final laterWins = x == null || y == null || !y.isBefore(x);
    if (a.id.isNotEmpty && a.id == b.id) return laterWins ? a.mergedWith(b) : b.mergedWith(a);
    return laterWins ? b : a;
  }
}

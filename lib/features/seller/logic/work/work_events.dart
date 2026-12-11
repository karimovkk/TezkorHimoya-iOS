import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/order_negotiation.dart';

/// `/ws/users/me` hodisalarini advokat ishlari uchun ajratish.
///
/// Web: `marketSignalOf` (`law/lib/services/marketplace.ts`),
/// `isUrgentEvent` (`backend.ts`), `DocumentRequestsInbox.tsx`,
/// `DocumentEditorWorkspace.tsx`.
abstract final class WorkEvents {
  static String nameOf(Map<String, dynamic> ev) => str(ev['event']);

  static Map<String, dynamic> _notificationData(Map<String, dynamic> ev) => dict(dict(ev['notification'])['data']);

  /// Marketplace buyurtmasiga oid hodisa.
  static bool isMarketplace(Map<String, dynamic> ev) {
    final name = nameOf(ev);
    if (name.startsWith('marketplace.') || name == 'support.assist_marketplace_purchase_requested') return true;
    if (name != 'notification.created') return false;
    final data = _notificationData(ev);
    final inner = str(data['event']);
    if (inner == 'order_payment_updated' && str(data['order_id']).isNotEmpty) return true;
    if (inner == 'payment_paid' && str(data['target_type']) == 'marketplace_order') return true;
    return inner.startsWith('marketplace_');
  }

  static List<Map<String, dynamic>> _sources(Map<String, dynamic> ev) {
    final data = dict(ev['data']);
    final out = <Map<String, dynamic>>[ev];
    for (final s in [data, dict(ev['payload']), dict(data['payload']), dict(data['data']), _notificationData(ev)]) {
      if (s.isNotEmpty) out.add(s);
    }
    final action = dict(ev['action'] ?? dict(ev['message'])['action']);
    if (action.isNotEmpty) out.add(action);
    return out;
  }

  static String _pick(List<Map<String, dynamic>> srcs, List<String> keys, {List<String> objects = const []}) {
    for (final s in srcs) {
      for (final k in keys) {
        final v = s[k];
        if ((v is String && v.trim().isNotEmpty) || v is num) return '$v'.trim();
      }
    }
    for (final s in srcs) {
      for (final o in objects) {
        final inner = dict(s[o]);
        for (final k in keys) {
          final v = inner[k];
          if ((v is String && v.trim().isNotEmpty) || v is num) return '$v'.trim();
        }
      }
    }
    return '';
  }

  /// Marketplace hodisasi shu buyurtmaga tegishlimi (id, raqam yoki xona).
  /// Hodisada hech qanday bog'lovchi bo'lmasa — false.
  static bool concernsOrder(
    Map<String, dynamic> ev, {
    required String orderId,
    String workId = '',
    String roomId = '',
  }) {
    if (!isMarketplace(ev)) return false;
    final srcs = _sources(ev);
    final oid = _pick(srcs, const ['order_id', 'marketplace_order_id', 'target_id'], objects: const ['order']);
    if (oid.isNotEmpty) return oid == orderId;
    final wid = _pick(srcs, const ['work_id'], objects: const ['purchase_request', 'order']);
    if (wid.isNotEmpty && workId.isNotEmpty) return wid == workId;
    final rid = _pick(srcs, const ['room_id', 'secure_chat_room_id', 'chat_room_id'], objects: const ['chat', 'order']);
    return rid.isNotEmpty && roomId.isNotEmpty && rid == roomId;
  }

  /// Hodisaning marketplace nomi: `marketplace.payout_paid` yoki
  /// bildirishnoma ichidagi `marketplace_payout_paid` → `marketplace.payout_paid`.
  static String marketNameOf(Map<String, dynamic> ev) {
    final name = nameOf(ev);
    if (name != 'notification.created') return name;
    return str(_notificationData(ev)['event']).replaceFirst(RegExp('^marketplace_'), 'marketplace.');
  }

  static final _moneyLive = RegExp(r'^marketplace\.(payout_|checklist_updated|order_completed|complaint_)');

  /// Buyurtma puli qayta o'qiladigan hodisa: to'lov qatori (`payout_*`),
  /// nazorat ro'yxati, yakunlash va shikoyat (web `PAYOUT_LIVE`).
  static bool isMoneyChange(Map<String, dynamic> ev) => _moneyLive.hasMatch(marketNameOf(ev));

  /// Hodisa buyurtmaga bog'lovchi (id, raqam yoki xona) beradimi.
  static bool hasOrderBinding(Map<String, dynamic> ev) {
    final srcs = _sources(ev);
    return _pick(srcs, const ['order_id', 'marketplace_order_id', 'target_id'], objects: const ['order']).isNotEmpty ||
        _pick(srcs, const ['work_id'], objects: const ['purchase_request', 'order']).isNotEmpty ||
        _pick(
          srcs,
          const ['room_id', 'secure_chat_room_id', 'chat_room_id'],
          objects: const ['chat', 'order'],
        ).isNotEmpty;
  }

  /// Narx kelishuvi hodisasi (`marketplace.negotiation_created|updated` yoki
  /// bildirishnoma ichida).
  static bool isNegotiation(Map<String, dynamic> ev) =>
      RegExp(r'^marketplace\.negotiation_(created|updated)$').hasMatch(marketNameOf(ev));

  /// Hodisadagi narx kelishuvi (buyurtma id'si bilan) — buyurtma hali
  /// yuklanmagan (to'lovdan oldin) bo'lsa ham javob berish uchun. Topilmasa
  /// yoki buyurtma noma'lum bo'lsa — null. Web: `negotiationOfEvent`.
  static OrderNegotiation? negotiationOf(Map<String, dynamic> ev) {
    if (!isNegotiation(ev)) return null;
    final roots = <Map<String, dynamic>>[ev, if (nameOf(ev) == 'notification.created') _notificationData(ev)];
    final cands = <Map<String, dynamic>>[];
    for (final root in roots) {
      final data = dict(root['data']);
      for (final c in [
        dict(root['negotiation']),
        dict(data['negotiation']),
        dict(data['payload']),
        data,
        dict(root['payload']),
        root,
      ]) {
        if (c.isNotEmpty) cands.add(c);
      }
    }
    final srcs = _sources(ev);
    final orderId = _pick(srcs, const ['order_id', 'marketplace_order_id'], objects: const ['order']);
    final status = _pick(srcs, const ['negotiation_status', 'action', 'outcome']).toLowerCase();
    num price = 0;
    for (final c in cands) {
      for (final k in const ['current_price', 'order_price']) {
        final v = numOrNull(c[k]);
        if (price == 0 && v != null && v > 0) price = v;
      }
    }
    for (final c in cands) {
      final n = OrderNegotiation.fromJson(c);
      if (n.id.isEmpty && n.amount <= 0) continue;
      final id = n.orderId.isNotEmpty ? n.orderId : orderId;
      if (id.isEmpty) return null;
      return OrderNegotiation.fromJson({
        ...c,
        'order_id': id,
        if (str(c['status']).trim().isEmpty && status.isNotEmpty) 'status': status,
        if (n.orderPrice == 0 && price > 0) 'current_price': price,
      });
    }
    return null;
  }

  /// Xona faqat o'qish uchun bo'ldi yoki qo'ng'iroq tugadi.
  static bool roomChanged(Map<String, dynamic> ev, String roomId) {
    final name = nameOf(ev);
    if (name != 'secure_chat.read_only' && name != 'call.ended') return false;
    final room = str(ev['room_id'] ?? dict(ev['data'])['room_id']);
    return roomId.isNotEmpty && room == roomId;
  }

  /// Tezkor advokat hodisasi (`urgent_advokat.*`).
  static bool isUrgent(Map<String, dynamic> ev) => nameOf(ev).startsWith('urgent_advokat.');

  /// Navbatdagi hujjat so'rovlari o'zgardi.
  static bool isDocPool(Map<String, dynamic> ev) => const {
    'document_request.pool_created',
    'document_request.claimed',
    'document_request.pool_removed',
  }.contains(nameOf(ev));

  /// Advokatning o'z hujjat so'rovlari o'zgardi.
  static bool isDocMine(Map<String, dynamic> ev) => const {
    'document_request.claimed',
    'document_request.completed',
    'document_request.payment_approved',
  }.contains(nameOf(ev));

  /// Shu yozuvga tegishli hujjat hodisasi (yozuv id ko'rsatilmagan bo'lsa ham).
  static bool concernsDocRecord(Map<String, dynamic> ev, String recordId) {
    const names = {
      'document_request.claimed',
      'document_request.completed',
      'document_request.sent',
      'document_request.meeting_created',
      'document_request.payment_approved',
    };
    if (!names.contains(nameOf(ev))) return false;
    final id = ev['record_id'] is String ? ev['record_id'] as String : (ev['id'] is String ? ev['id'] as String : '');
    return id.isEmpty || id == recordId;
  }
}

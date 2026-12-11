import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Bildirishnoma bo'limi. "Hammasi" — bo'lim emas, ko'rinish (null).
/// Web: `lib/notifications.ts` (`NOTIF_CATEGORIES`, `categoryOf`).
enum NotificationCategory {
  orders,
  payments,
  chat,
  documents,
  system,
  marketing;

  /// Backend nomi (`?category=`).
  String get wire => name;

  static NotificationCategory? fromWire(String v) {
    final s = v.trim().toLowerCase();
    for (final c in values) {
      if (c.name == s) return c;
    }
    return null;
  }
}

/// Inbox `kind` sifatida keladigan kanal nomlari.
const notificationChannels = {'in_app', 'push', 'telegram', 'email', 'sms', 'secure_chat', 'meeting_invite'};

bool isNotificationChannel(String v) => notificationChannels.contains(v);

const _eventCategory = <String, NotificationCategory>{
  'order_created': NotificationCategory.orders,
  'order_assigned': NotificationCategory.orders,
  'order_accepted': NotificationCategory.orders,
  'order_declined': NotificationCategory.orders,
  'order_status_changed': NotificationCategory.orders,
  'sos_request': NotificationCategory.orders,
  'payment_paid': NotificationCategory.payments,
  'order_payment_updated': NotificationCategory.payments,
  'milestone_paid': NotificationCategory.payments,
  'milestone_released': NotificationCategory.payments,
  'document_payment_created': NotificationCategory.payments,
  'document_request_created': NotificationCategory.documents,
  'document_request_file_ready': NotificationCategory.documents,
  'document_constructor_continue_prompt': NotificationCategory.documents,
  'contract_signature_otp': NotificationCategory.documents,
  'secure_chat_message': NotificationCategory.chat,
  'meeting_invite': NotificationCategory.chat,
  'upsell_redeemed': NotificationCategory.marketing,
  'seller_register_approved': NotificationCategory.system,
  'seller_register_rejected': NotificationCategory.system,
  'marketplace_purchase_requested': NotificationCategory.orders,
  'marketplace_purchase_approved': NotificationCategory.orders,
  'marketplace_order_paid': NotificationCategory.orders,
  'marketplace_purchase_rejected': NotificationCategory.orders,
};

final _eventRules = <(RegExp, NotificationCategory)>[
  (RegExp(r'^marketplace[._]cancellation_review'), NotificationCategory.orders),
  (RegExp(r'^(order|sos|milestone_(created|updated|approved|rejected))'), NotificationCategory.orders),
  (RegExp(r'^(payment|payout|invoice|refund|subscription|milestone|upsell_paid|gift_paid)'), NotificationCategory.payments),
  (RegExp(r'^(secure_chat|chat|message|call|meeting|video|voice)'), NotificationCategory.chat),
  // `workspace*` — advokatning fayl maydoni va "Mijozdan hujjat so'rash" (2026-11-21).
  (RegExp(r'^(document|contract|signature|workspace|file_)'), NotificationCategory.documents),
  (RegExp(r'^(upsell|promo|campaign|offer|gift|referral|bonus|discount|marketing|academy)'), NotificationCategory.marketing),
  (
    RegExp(r'^(register|seller_register|identity|security|account|password|2fa|two_factor|login|session|consent|system)'),
    NotificationCategory.system,
  ),
];

/// Hodisasiz qatorlar (admin yuborgan, eski) uchun sarlavha bo'yicha taxmin.
final _titleRules = <(RegExp, NotificationCategory)>[
  (RegExp(r'buyurtma|заказ|order|sos|bosqich|milestone', caseSensitive: false), NotificationCategory.orders),
  (
    RegExp(r"to['‘’ʼ]?lov|оплат|платеж|платёж|payment|obuna|подписк|subscription|chek|чек|receipt|invoice|hisob", caseSensitive: false),
    NotificationCategory.payments,
  ),
  (
    RegExp(r"xabar|сообщени|message|chat|чат|qo['‘’ʼ]?ng['‘’ʼ]?iroq|звонок|звонк|\bcall\b|uchrashuv|встреч|meeting|video|видео", caseSensitive: false),
    NotificationCategory.chat,
  ),
  (
    RegExp(r'hujjat|документ|document|shartnoma|договор|contract|imzo|подпис|sign', caseSensitive: false),
    NotificationCategory.documents,
  ),
  (
    RegExp(r"taklif|предложен|offer|aksiya|акци|promo|chegirma|скидк|discount|sovg['‘’ʼ]?a|подар|gift|referal|referral|реферал|bonus|бонус", caseSensitive: false),
    NotificationCategory.marketing,
  ),
];

final _calendarCall = RegExp(r'call|meeting|video|uchrashuv|qo.?ng.?iroq|встреч|звон', caseSensitive: false);

/// Qator bo'limi: avval hodisa nomi, keyin yetkazish kanali (secure_chat /
/// meeting_invite → chat), keyin sarlavha so'zlari, bo'lmasa `system`.
NotificationCategory categoryOf(String event, List<String> channels, String title, Map<String, dynamic> data) {
  final ev = event.trim().toLowerCase();
  // Hodisasiz qatorning aniq bo'limi (admin yuborganida `data.category`).
  final explicit = ev.isEmpty ? NotificationCategory.fromWire(str(data['category'])) : null;
  if (explicit != null) return explicit;
  if (ev.isNotEmpty) {
    final exact = _eventCategory[ev];
    if (exact != null) return exact;
    if (ev.startsWith('calendar_event')) {
      return _calendarCall.hasMatch(str(data['type'])) ? NotificationCategory.chat : NotificationCategory.system;
    }
    // AI yordamchi eslatmasi (2026-12-07): buyurtmaga bog'langani — «Buyurtmalar», qolgani — tizim.
    if (ev.startsWith('agent.') || ev.startsWith('agent_')) {
      return str(data['order_id']).trim().isNotEmpty ? NotificationCategory.orders : NotificationCategory.system;
    }
    for (final (re, cat) in _eventRules) {
      if (re.hasMatch(ev)) return cat;
    }
  }
  if (channels.map((c) => c.trim().toLowerCase()).any((c) => c == 'secure_chat' || c == 'meeting_invite')) {
    return NotificationCategory.chat;
  }
  final t = title.trim();
  if (t.isNotEmpty) {
    for (final (re, cat) in _titleRules) {
      if (re.hasMatch(t)) return cat;
    }
  }
  return NotificationCategory.system;
}

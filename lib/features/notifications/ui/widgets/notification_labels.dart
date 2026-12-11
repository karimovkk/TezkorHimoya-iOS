import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';

import '../../data/models/notification_category.dart';
import '../../data/models/notification_delivery.dart';
import '../../data/models/notification_prefs.dart';
import '../../logic/notification_template.dart';

/// Foydalanuvchi tekshira oladigan tashqi kanallar (yetkazish holati shular uchun).
const inboxDeliveryChannels = {'push', 'telegram', 'email'};

/// "... orqali" qatorida ko'rsatiladigan kanallar (ilova ichidagisi emas).
const viaChannels = {'push', 'telegram', 'email', 'sms', 'secure_chat', 'meeting_invite'};

String notificationCategoryLabel(AppLocalizations l, NotificationCategory? c) => switch (c) {
  null => l.notificationsCatAll,
  NotificationCategory.orders => l.notificationsCatOrders,
  NotificationCategory.payments => l.notificationsCatPayments,
  NotificationCategory.chat => l.notificationsCatChat,
  NotificationCategory.documents => l.notificationsCatDocuments,
  NotificationCategory.system => l.notificationsCatSystem,
  NotificationCategory.marketing => l.notificationsCatMarketing,
};

/// Filtr bo'lagidagi belgi (Phosphor; tanlanganda to'ldirilgan) — sarlavhadagi
/// "Xabarlar" va pastki menyudagi "Buyurtmalar" belgilari bilan bir xil.
/// null — "Hammasi" (qo'ng'iroqcha).
IconData notificationFilterIcon(NotificationCategory? c, {bool selected = false}) => switch (c) {
  null => selected ? AppIcons.notificationsFill : AppIcons.notifications,
  NotificationCategory.orders => selected ? AppIcons.ordersNavActive : AppIcons.ordersNav,
  NotificationCategory.payments => selected ? AppIcons.walletFill : AppIcons.wallet,
  NotificationCategory.chat => selected ? AppIcons.chatsActive : AppIcons.chats,
  NotificationCategory.documents => selected ? AppIcons.documentFill : AppIcons.document,
  NotificationCategory.system => AppIcons.info,
  NotificationCategory.marketing => AppIcons.campaign,
};

/// Bo'lim belgisi. Buyurtmalar — portfel ([AppIcons.experience]): [AppIcons.work]
/// bilan bitta kod nuqtasidagi [AppIcons.roleLawyer] glif jadvalida advokat
/// rasmini olib kelardi (0xe0ee to'qnashuvi).
IconData notificationCategoryIcon(NotificationCategory c) => switch (c) {
  NotificationCategory.orders => AppIcons.experience,
  NotificationCategory.payments => AppIcons.payments,
  NotificationCategory.chat => AppIcons.chat,
  NotificationCategory.documents => AppIcons.document,
  NotificationCategory.system => AppIcons.info,
  NotificationCategory.marketing => AppIcons.campaign,
};

/// Bo'lim belgisi rangi (ilova qoidasi — bitta brend ko'ki, belgilar bir
/// rangli; sariq, yashil va qizil yo'q): ish bilan bog'liq bo'limlar
/// (buyurtmalar, to'lovlar, xabarlar, hujjatlar) — ko'k, tizim va marketing —
/// kulrang. Bo'limlar belgisi bilan farqlanadi.
Color notificationCategoryColor(ColorScheme cs, NotificationCategory c) => switch (c) {
  NotificationCategory.orders ||
  NotificationCategory.payments ||
  NotificationCategory.chat ||
  NotificationCategory.documents => cs.primary,
  NotificationCategory.system || NotificationCategory.marketing => cs.onSurfaceVariant,
};

/// Sozlama kaliti belgisi.
IconData notificationPrefIcon(NotificationPrefKey k) => switch (k) {
  NotificationPrefKey.push => AppIcons.smartphone,
  NotificationPrefKey.sms => AppIcons.sms,
  NotificationPrefKey.telegram => AppIcons.telegram,
  NotificationPrefKey.email => AppIcons.envelope,
  NotificationPrefKey.orders => notificationCategoryIcon(NotificationCategory.orders),
  NotificationPrefKey.payments => notificationCategoryIcon(NotificationCategory.payments),
  NotificationPrefKey.messages => notificationCategoryIcon(NotificationCategory.chat),
  NotificationPrefKey.marketing => notificationCategoryIcon(NotificationCategory.marketing),
};

/// Sozlama kaliti rangi: kanallar — ko'k, mavzular — bo'lim rangi.
Color notificationPrefColor(ColorScheme cs, NotificationPrefKey k) => switch (k) {
  NotificationPrefKey.orders => notificationCategoryColor(cs, NotificationCategory.orders),
  NotificationPrefKey.payments => notificationCategoryColor(cs, NotificationCategory.payments),
  NotificationPrefKey.messages => notificationCategoryColor(cs, NotificationCategory.chat),
  NotificationPrefKey.marketing => notificationCategoryColor(cs, NotificationCategory.marketing),
  _ => cs.primary,
};

String notificationChannelLabel(AppLocalizations l, String channel) => switch (channel) {
  'in_app' => l.notificationsChannelInApp,
  'push' => l.notificationsChannelPush,
  'telegram' => l.notificationsChannelTelegram,
  'email' => l.notificationsChannelEmail,
  'sms' => l.notificationsChannelSms,
  'secure_chat' => l.notificationsChannelSecureChat,
  'meeting_invite' => l.notificationsChannelMeetingInvite,
  _ => humanizeSlug(channel),
};

String notificationDeliveryLabel(AppLocalizations l, NotificationDelivery d) => switch (d.tone) {
  DeliveryTone.delivered => l.notificationsDeliveryDelivered,
  DeliveryTone.pending => l.notificationsDeliveryPending,
  DeliveryTone.failed => l.notificationsDeliveryFailed,
  DeliveryTone.unknown => d.status.trim().isEmpty ? l.notificationsDeliveryUnknown : humanizeSlug(d.status),
};

String notificationPrefLabel(AppLocalizations l, NotificationPrefKey k) => switch (k) {
  NotificationPrefKey.push => l.notificationsPrefPush,
  NotificationPrefKey.sms => l.notificationsPrefSms,
  NotificationPrefKey.telegram => l.notificationsPrefTelegram,
  NotificationPrefKey.email => l.notificationsPrefEmail,
  NotificationPrefKey.orders => l.notificationsPrefOrders,
  NotificationPrefKey.payments => l.notificationsPrefPayments,
  NotificationPrefKey.messages => l.notificationsPrefMessages,
  NotificationPrefKey.marketing => l.notificationsPrefMarketing,
};

/// Buyurtma holati (web `useOrderStatusLabel`): ma'lum so'z tarjima
/// qilinadi, noma'lumi tartiblanib ko'rsatiladi.
String notificationOrderStatusLabel(AppLocalizations l, String status) {
  final s = status.trim().toLowerCase();
  return switch (s) {
    'new' => l.notificationsOrderStatusNew,
    'waiting_info' => l.notificationsOrderStatusWaitingInfo,
    'waiting_docs' => l.notificationsOrderStatusWaitingDocs,
    'waiting_payment' => l.notificationsOrderStatusWaitingPayment,
    'pending_payment' => l.notificationsOrderStatusPendingPayment,
    'payment_pending' => l.notificationsOrderStatusPaymentPending,
    'full_payment_required' => l.notificationsOrderStatusFullPaymentRequired,
    'pending' => l.notificationsOrderStatusPending,
    'cancellation_review' => l.notificationsOrderStatusCancellationReview,
    'seller_selection' => l.notificationsOrderStatusSellerSelection,
    'sent_to_seller' => l.notificationsOrderStatusSentToSeller,
    'paid' => l.notificationsOrderStatusPaid,
    'accepted' => l.notificationsOrderStatusAccepted,
    'started' => l.notificationsOrderStatusStarted,
    'in_progress' => l.notificationsOrderStatusInProgress,
    'result_ready' => l.notificationsOrderStatusResultReady,
    'quality_check' => l.notificationsOrderStatusQualityCheck,
    'delivered' => l.notificationsOrderStatusDelivered,
    'client_confirmation' => l.notificationsOrderStatusClientConfirmation,
    'completed' => l.notificationsOrderStatusCompleted,
    'rated' => l.notificationsOrderStatusRated,
    'lost' => l.notificationsOrderStatusLost,
    'cancelled' => l.notificationsOrderStatusCancelled,
    'declined' => l.notificationsOrderStatusDeclined,
    'resolution_required' => l.notificationsOrderStatusResolutionRequired,
    'refund_pending' => l.notificationsOrderStatusRefundPending,
    'refunded' => l.notificationsOrderStatusRefunded,
    'reassigned' => l.notificationsOrderStatusReassigned,
    _ => humanizeSlug(s),
  };
}

/// To'lov holati (`data.payment_status`).
String notificationPaymentStatusLabel(AppLocalizations l, String status) => switch (status) {
  'paid' => l.notificationsPayStatusPaid,
  'advance_paid' => l.notificationsPayStatusAdvancePaid,
  'partial_paid' => l.notificationsPayStatusPartialPaid,
  'pending' => l.notificationsPayStatusPending,
  'unpaid' => l.notificationsPayStatusUnpaid,
  'refunded' => l.notificationsPayStatusRefunded,
  'failed' => l.notificationsPayStatusFailed,
  _ => humanizeSlug(status),
};

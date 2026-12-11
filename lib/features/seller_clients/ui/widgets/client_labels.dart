import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/regions/region_label.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:tezkor_himoya_app/core/utils/uz_script.dart';
import 'package:tezkor_himoya_app/core/utils/phone_format.dart';

import 'package:tezkor_himoya_app/features/seller_clients/data/models/client_phone_gate.dart';

/// Mijozlar bazasi matnlari: holatlar, sabablar, hudud va telefon qatori.
/// Noma'lum kod odam o'qiydigan ko'rinishga keltiriladi — xom kod
/// ko'rsatilmaydi.
abstract final class ClientLabels {
  /// Ajratgich: nuqta oldingi bo'lakka yopishadi (tor joyda yolg'iz "·" qolmaydi).
  static const sep = ' · ';

  /// Bo'sh bo'lmagan bo'laklarni [sep] bilan.
  static String join(Iterable<String> parts) => parts.where((s) => s.trim().isNotEmpty).join(sep);

  /// Bo'linmaydigan bo'lak (summa "350 000 so'm", "2 ta ish"): oddiy
  /// bo'shliqlar bo'linmas bo'shliqqa almashadi — qator faqat [sep] da
  /// bo'linadi, "350" bir qatorda, "000 so'm" keyingisida qolmaydi.
  static String tight(String s) => s.replaceAll(' ', '\u00A0');

  /// Qisqa sana ro'yxat qatori uchun: "21-noy" (yil boshqa bo'lsa — "21-noy 2025"); '' — sana yo'q.
  static String dayShort(DateTime? d, String lang) {
    if (d == null) return '';
    final local = d.toLocal();
    final code = switch (lang.split(RegExp('[-_]')).first) {
      'ru' => 'ru',
      'en' => 'en',
      _ => 'uz',
    };
    try {
      final f = local.year == DateTime.now().year ? DateFormat.MMMd(code) : DateFormat.yMMMd(code);
      return inUzScript(f.format(local).replaceAll('.', ''), lang);
    } catch (_) {
      return '${local.day}.${local.month.toString().padLeft(2, '0')}';
    }
  }

  /// `on_hold` → `On hold`.
  static String humanize(String slug) {
    final s = slug.trim().replaceAll(RegExp(r'[_\-]+'), ' ').trim();
    if (s.isEmpty) return '';
    return s[0].toUpperCase() + s.substring(1);
  }

  /// Telefon qatori: backend raqamni bergan bo'lsa (faol, to'langan xizmat yoki o'zi qo'shgan mijoz) — to'liq
  /// (`displayPhone`; 2026-12-03, egasi: "xizmat faol bo'lsa nomer ko'rib turishi kerak"); backend yashirgan —
  /// sababi ("to'lovdan keyin ochiladi" yoki "yashirilgan"); platforma mijozida raqam hali kelmagan — "to'lovdan
  /// keyin ochiladi"; qo'lda qo'shilganda raqam yo'q — ''.
  ///
  /// Web: `phoneLocked` (`ClientsPanel.tsx`), `ClientDetailModal`.
  static String phoneLine(
    AppLocalizations l, {
    required String phone,
    required ClientPhoneGate gate,
    required bool platform,
  }) {
    if (gate.hidden) return gate.waitsForPayment ? l.sellerClientsPhoneLocked : l.sellerClientsPhoneHidden;
    if (phone.trim().isEmpty) return platform ? l.sellerClientsPhoneLocked : '';
    final shown = displayPhone(phone);
    return shown.isEmpty ? l.sellerClientsPhoneHidden : shown;
  }

  /// Telefon qatori qulfli (raqam emas, sabab).
  static bool phoneLocked({required String phone, required ClientPhoneGate gate, required bool platform}) =>
      gate.hidden || (phone.trim().isEmpty && platform);

  /// Buyurtma holati (advokat ko'rinishi).
  static String orderStatus(AppLocalizations l, String status) => switch (status.trim().toLowerCase()) {
    '' => '',
    'new' => l.sellerWorkOrderNew,
    'waiting_info' => l.sellerWorkOrderWaitingInfo,
    'waiting_docs' => l.sellerWorkOrderWaitingDocs,
    'waiting_payment' || 'pending_payment' || 'payment_pending' => l.sellerWorkOrderWaitingPayment,
    'full_payment_required' => l.sellerWorkOrderFullPaymentRequired,
    'pending' => l.sellerWorkOrderPending,
    'cancellation_review' => l.sellerWorkOrderCancellationReview,
    'seller_selection' => l.sellerWorkOrderSellerSelection,
    'sent_to_seller' || 'awaiting_seller' || 'assigned' || 'seller_assigned' => l.sellerWorkOrderSentToSeller,
    'paid' => l.sellerWorkOrderPaid,
    'accepted' => l.sellerWorkOrderAccepted,
    'started' => l.sellerWorkOrderStarted,
    'in_progress' => l.sellerWorkOrderInProgress,
    'result_ready' => l.sellerWorkOrderResultReady,
    'quality_check' => l.sellerWorkOrderQualityCheck,
    'delivered' => l.sellerWorkOrderDelivered,
    'client_confirmation' => l.sellerWorkOrderClientConfirmation,
    'completed' || 'done' => l.sellerWorkOrderCompleted,
    'rated' => l.sellerWorkOrderRated,
    'lost' => l.sellerWorkOrderLost,
    'cancelled' || 'canceled' => l.sellerWorkOrderCancelled,
    'declined' || 'rejected' => l.sellerWorkOrderDeclined,
    'resolution_required' => l.sellerWorkOrderResolutionRequired,
    'refund_pending' => l.sellerWorkOrderRefundPending,
    'refunded' => l.sellerWorkOrderRefunded,
    'reassigned' => l.sellerWorkOrderReassigned,
    _ => humanize(status),
  };

  /// Ish va chat holati.
  static String caseStatus(AppLocalizations l, String status) => switch (status.trim().toLowerCase()) {
    '' => '',
    'open_pool' => l.sellerWorkStatusOpenPool,
    'claimed' => l.sellerWorkStatusClaimed,
    'scheduled' => l.sellerWorkStatusScheduled,
    'in_progress' => l.sellerWorkStatusInProgress,
    'meeting_active' => l.sellerWorkStatusMeetingActive,
    'completed' || 'closed' || 'done' => l.sellerWorkStatusCompleted,
    'cancelled' || 'canceled' => l.sellerWorkStatusCancelled,
    'expired' => l.sellerWorkStatusExpired,
    'new' => l.sellerWorkStatusNew,
    'active' || 'open' => l.sellerWorkStatusActive,
    'investigation' => l.sellerWorkStatusInvestigation,
    'court' => l.sellerWorkStatusCourt,
    'appeal' => l.sellerWorkStatusAppeal,
    'archived' => l.sellerWorkStatusArchived,
    _ => humanize(status),
  };

  /// To'lov holati.
  static String paymentStatus(AppLocalizations l, String status) => switch (status.trim().toLowerCase()) {
    '' => '',
    'paid' || 'succeeded' || 'success' => l.sellerClientsPayPaid,
    'pending' || 'pending_payment' || 'payment_pending' || 'waiting_payment' || 'created' => l.sellerClientsPayPending,
    'processing' => l.sellerClientsPayProcessing,
    'failed' || 'error' || 'rejected' => l.sellerClientsPayFailed,
    'cancelled' || 'canceled' => l.sellerClientsPayCancelled,
    'refunded' || 'refund_pending' => l.sellerClientsPayRefunded,
    'partially_refunded' => l.sellerClientsPayPartlyRefunded,
    'expired' => l.sellerClientsPayExpired,
    'unpaid' => l.sellerClientsPayUnpaid,
    _ => humanize(status),
  };

  /// To'lov usuli (brend nomlari tarjima qilinmaydi).
  static String paymentMethod(AppLocalizations l, String method) => switch (method.trim().toLowerCase()) {
    '' => '',
    'click' => 'Click',
    'payme' => 'Payme',
    'atmos' => 'ATMOS',
    'uzum' => 'Uzum',
    'telegram_manual' || 'telegram' => l.sellerClientsPayTelegram,
    _ => humanize(method),
  };

  /// Hujjat so'rovi holati (mijoz hujjatlari bo'limidagi matnlar).
  static String documentStatus(AppLocalizations l, String status) => switch (status.trim().toLowerCase()) {
    '' => '',
    'questionnaire' => l.documentsStatusQuestionnaire,
    'ready_to_generate' => l.documentsStatusReadyToGenerate,
    'awaiting_payment' ||
    'payment_pending' ||
    'pending_payment' ||
    'payment_required' => l.documentsStatusPendingPayment,
    'payment_cancelled' || 'payment_rejected' => l.documentsStatusPaymentCancelled,
    'lawyer_review_requested' => l.documentsStatusLawyerReviewRequested,
    'open_pool' => l.documentsStatusOpenPool,
    'claimed' => l.documentsStatusClaimed,
    'lawyer_review' => l.documentsStatusLawyerReview,
    'pending_review' => l.documentsStatusPendingReview,
    'in_review' => l.documentsStatusInReview,
    'review' => l.documentsStatusReview,
    'file_ready' => l.documentsStatusFileReady,
    'rated' => l.documentsStatusRated,
    'closed' => l.documentsStatusClosed,
    'rejected' => l.documentsStatusRejected,
    'cancelled' || 'canceled' => l.documentsStatusCancelled,
    _ => humanize(status),
  };

  /// Tarix qatori turi.
  static String eventType(AppLocalizations l, String type) => switch (type) {
    'order' || 'marketplace_order' => l.sellerClientsEventOrder,
    'case' => l.sellerClientsEventCase,
    'secure_chat' || 'chat' => l.sellerClientsEventChat,
    'manual_client' => l.sellerClientsEventAdded,
    _ => l.sellerClientsEventOther,
  };

  /// Tarix qatori holati — turiga qarab.
  static String eventStatus(AppLocalizations l, String type, String status) => switch (type) {
    'order' || 'marketplace_order' => orderStatus(l, status),
    _ => caseStatus(l, status),
  };

  /// Viloyat nomi: kalit (yoki `tashkent_city` kabi boshqa tizim kaliti) —
  /// yadrodagi [regionLabelOf] nomi; odam yozgan erkin matn — o'zi, ilova
  /// yozuvida (taxmin qilinmaydi).
  static String region(AppLocalizations l, String value) => regionLabelOf(l, value, strict: true);
}

import 'package:tezkor_himoya_app/core/calls/call_starter.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/payments/payment_info.dart';
import 'package:tezkor_himoya_app/core/utils/order_handover.dart';

import 'package:tezkor_himoya_app/features/orders/data/order_text.dart';
import 'package:tezkor_himoya_app/features/orders/data/models/order_advance.dart';
import 'package:tezkor_himoya_app/features/orders/data/models/order_assignment.dart';
import 'package:tezkor_himoya_app/features/orders/data/models/order_cancellation_review.dart';
import 'package:tezkor_himoya_app/features/orders/data/models/order_complaint.dart';
import 'package:tezkor_himoya_app/features/orders/data/models/order_option.dart';
import 'package:tezkor_himoya_app/features/orders/data/models/order_rating.dart';
import 'package:tezkor_himoya_app/features/orders/data/models/order_resolution.dart';
import 'package:tezkor_himoya_app/features/orders/data/models/order_result_file.dart';
import 'package:tezkor_himoya_app/features/orders/data/models/order_supplemental.dart';
import 'package:tezkor_himoya_app/features/orders/data/models/order_urls.dart';

/// Marketplace buyurtmasi: `GET /marketplace/me/orders` qatori va
/// `GET /marketplace/me/orders/{id}` tafsiloti (boy shakl: amal
/// bayroqlari va havolalari, baho, chat, to'lov, natija).
///
/// Web: `normMarketOrder` (`law/lib/services/marketplace.ts`) — mijoz
/// ekrani ishlatadigan maydonlar.
class MarketOrder {
  const MarketOrder({
    required this.id,
    required this.workId,
    required this.status,
    required this.paymentStatus,
    required this.serviceTitle,
    required this.price,
    required this.currency,
    required this.note,
    required this.preferredChannel,
    required this.preferredTime,
    required this.contactSpeed,
    required this.contactSpeedLabel,
    required this.contactDeadlineAt,
    required this.contactStartedAt,
    required this.lawyerName,
    required this.lawyerPhone,
    required this.lawyerPhoneVisible,
    required this.lawyerPhoneHiddenReason,
    required this.lawyerUserId,
    required this.roomId,
    required this.canStartChat,
    required this.canCancel,
    required this.createdAt,
    required this.serviceId,
    required this.packageTitle,
    required this.packageTier,
    required this.selectedOptions,
    required this.resultText,
    required this.resultFiles,
    required this.completedAt,
    required this.rating,
    required this.ratingUrl,
    required this.complaint,
    required this.assignment,
    required this.clientStatus,
    required this.clientMessage,
    required this.advance,
    required this.waitingReplacement,
    required this.reassignmentCount,
    required this.supplemental,
    required this.workPaused,
    required this.startedAt,
    required this.expectedCompletedAt,
    required this.deadlinePaused,
    required this.chatReadOnly,
    required this.cancellationReview,
    required this.canRequestCancellation,
    required this.explicitCancel,
    required this.urls,
    required this.payment,
    this.resolution,
    this.callFacts = const OrderCallFacts(roomId: '', status: '', paid: false),
    this.reassigned = false,
  });

  final String id;

  /// `MP-…` ko'rinishidagi raqam.
  final String workId;

  /// Kichik harflarda. 19 ta asosiy holatdan tashqari marketplace holatlari
  /// ham keladi (report docs_orders-3) — yopiq enum emas.
  final String status;
  final String paymentStatus;
  final String serviceTitle;
  final num price;
  final String currency;
  final String note;

  /// `chat`, `audio`, `video`.
  final String preferredChannel;
  final String preferredTime;
  final String contactSpeed;
  final String contactSpeedLabel;
  final DateTime? contactDeadlineAt;
  final DateTime? contactStartedAt;

  /// Almashtiruvchi mutaxassis hali qabul qilmagan bo'lsa — bo'sh.
  final String lawyerName;

  /// Faqat `phone_visible` ruxsat bersa (ekranda yashirilgan ko'rinishda).
  final String lawyerPhone;
  final bool? lawyerPhoneVisible;
  final String lawyerPhoneHiddenReason;
  final String lawyerUserId;

  /// Xavfsiz chat xonasi (`secure_chat_room_id` yoki `chat_url` dan).
  final String roomId;

  /// `can_start_chat == true`, `contact_unlocked != false` va xona bor.
  final bool canStartChat;

  /// `cancel_url` bor va `can_cancel != false`.
  final bool canCancel;
  final DateTime? createdAt;
  final String serviceId;
  final String packageTitle;
  final String packageTier;
  final List<OrderOption> selectedOptions;
  final String resultText;
  final List<OrderResultFile> resultFiles;
  final DateTime? completedAt;
  final OrderRating rating;
  final String ratingUrl;
  final OrderComplaint complaint;
  final OrderAssignment? assignment;

  /// Serverning mijozga mo'ljallangan holati va xabari (faqat o'zbekcha).
  final String clientStatus;
  final String clientMessage;
  final OrderAdvance? advance;

  /// `waiting_replacement_acceptance == true`. Yolg'iz u almashtirishni
  /// isbotlamaydi ([reassigned] ga qarang).
  final bool waitingReplacement;

  /// `reassignment_history[]` yozuvlari soni.
  final int reassignmentCount;

  /// Mutaxassis haqiqatan almashtirilgan: tarixda avvalgi mutaxassisi bor
  /// yozuv ([OrderHandover]). Faqat shunda "boshqa mutaxassisga topshirildi".
  final bool reassigned;
  final OrderSupplemental? supplemental;

  /// Qo'shimcha to'lov tasdiqlanguncha ish to'xtatilgan.
  final bool workPaused;
  final DateTime? startedAt;
  final DateTime? expectedCompletedAt;
  final bool deadlinePaused;

  /// Chat faqat o'qish uchun (server aytmasa — yakunlangan buyurtmada).
  final bool chatReadOnly;
  final OrderCancellationReview? cancellationReview;

  /// null — server bayroq bermagan.
  final bool? canRequestCancellation;

  /// Server `can_cancel` ni aniq bergan.
  final bool explicitCancel;
  final OrderUrls urls;

  /// Buyurtmaning to'lovi (`payment` obyekti bo'lsa).
  final PaymentInfo? payment;

  /// Ijrochi rad etgan/javob bermagan buyurtma bo'yicha call-markaz qarori
  /// (mijoz tanlovi va qaytarish).
  final OrderResolution? resolution;

  /// Qo'ng'iroq bayroqlari (web `canCreateCall`, `callsAllowed`, `callTypes`):
  /// `can_create_call`, `calls_allowed`, `allowed_call_types`, to'lov va chat.
  final OrderCallFacts callFacts;

  String get title => serviceTitle.isNotEmpty ? serviceTitle : packageTitle;

  static final _roomRe = RegExp(r'/secure-chats/([^/?#]+)');
  static const _done = {'completed', 'rated', 'done', 'closed'};
  static const _stopped = {'cancelled', 'canceled', 'declined', 'rejected', 'lost', 'refunded', 'refund_pending'};

  factory MarketOrder.fromJson(Map<String, dynamic> d, {DateTime? now}) {
    final details = dict(d['details']);
    final lawyer = dict(d['lawyer']);
    final payment = dict(d['payment']);
    // Mutaxassis faqat haqiqiy almashtirishda (yoki tarix noma'lum bo'lsa) yashiriladi:
    // mijozning o'zi tanlagan mutaxassisi qabulni kutayotganda ham ko'rinadi (GM A1).
    final handover = OrderHandover.of(d, details);
    final hideSeller = handover.hideSeller;
    final chatUrl = str(d['chat_url']);
    final roomRaw = str(d['secure_chat_room_id'] ?? details['secure_chat_room_id']);
    final roomId = roomRaw.isNotEmpty ? roomRaw : (_roomRe.firstMatch(chatUrl)?.group(1) ?? '');
    final status = str(d['status']).toLowerCase();
    final pkg = dict(d['package'] ?? d['package_snapshot'] ?? details['package_snapshot'] ?? details['package']);
    final quote = dict(d['quote'] ?? d['quote_snapshot'] ?? details['quote_snapshot'] ?? details['quote']);
    final result = dict(d['result']);
    final supplemental = OrderSupplemental.of(d, details);
    final paymentStatus = str(d['payment_status'] ?? payment['status']).toLowerCase();
    final done = _done.contains(status);
    final chatState = dict(d['chat'] ?? d['chat_state'] ?? details['chat_state']);
    final readOnlyFlag = firstBool([d['chat_read_only'], details['chat_read_only'], chatState['read_only']]);
    final reviewRaw =
        filledDict(d['cancellation_review']) ??
        filledDict(d['cancellation_review_request']) ??
        filledDict(details['cancellation_review']);
    final actions = filledDict(d['actions']) ?? const <String, dynamic>{};

    String actionUrl(String k) {
      final a = actions[k.replaceFirst(RegExp(r'_url$'), '')] ?? actions[k];
      final s = (a is String ? a : str(dict(a)['url'] ?? dict(a)['href'])).trim();
      return RegExp(r'^(https?://|/)', caseSensitive: false).hasMatch(s) ? s : '';
    }

    String url(String k) => d.containsKey(k) ? str(d[k]).trim() : actionUrl(k);
    bool urlGate(String k) => !d.containsKey(k) || url(k).isNotEmpty;
    bool? flag(String k) => d[k] is bool ? d[k] as bool : null;

    final cancelFlag = flag('can_cancel');
    final reviewFlag = flag('can_request_cancellation');
    final negotiationsUrl = d.containsKey('negotiations_url') || d.containsKey('negotiation_url')
        ? str(d['negotiations_url'] ?? d['negotiation_url']).trim()
        : (actionUrl('negotiations').isNotEmpty ? actionUrl('negotiations') : actionUrl('negotiation'));

    // Telefon: `phone_visible == false` yoki sabab bo'lsa — yashirin.
    final phoneReason = str(lawyer['phone_hidden_reason']).trim();
    final phoneFlag = lawyer['phone_visible'];
    final bool? phoneVisible = phoneFlag == false || (phoneFlag != true && phoneReason.isNotEmpty)
        ? false
        : (phoneFlag == true ? true : null);
    String phone() {
      if (phoneVisible == false) return '';
      for (final c in [lawyer['phone'], d['lawyer_phone']]) {
        final s = c is String || c is num ? '$c'.trim() : '';
        if (s.isNotEmpty) return s;
      }
      return '';
    }

    final serviceTitle = cleanTitle(str(d['service_title'] ?? details['service_title']));
    final price = uzs(d, const ['price']);
    return MarketOrder(
      id: str(d['id'] ?? d['order_id']),
      workId: str(d['work_id']),
      status: status,
      paymentStatus: paymentStatus,
      serviceTitle: serviceTitle,
      price: price != 0 ? price : uzs(payment, const ['amount']),
      currency: strOrNull(d['currency']) ?? 'UZS',
      note: str(details['client_note'] ?? d['note']).trim(),
      preferredChannel: str(details['preferred_channel'] ?? d['preferred_channel']).toLowerCase(),
      preferredTime: str(details['preferred_time'] ?? d['preferred_time']).trim(),
      contactSpeed: (strOrNull(d['contact_speed']) ?? str(details['contact_speed'])).trim().toLowerCase(),
      contactSpeedLabel: str(d['contact_speed_label'] ?? details['contact_speed_label']).trim(),
      contactDeadlineAt: dateOf(d['contact_deadline_at'] ?? details['contact_deadline_at']),
      contactStartedAt: dateOf(d['contact_started_at'] ?? details['contact_started_at']),
      lawyerName: hideSeller ? '' : str(d['lawyer_name'] ?? lawyer['name']).trim(),
      lawyerPhone: hideSeller ? '' : phone(),
      lawyerPhoneVisible: hideSeller ? false : phoneVisible,
      lawyerPhoneHiddenReason: hideSeller || phoneVisible != false ? '' : phoneReason,
      lawyerUserId: hideSeller ? '' : str(d['lawyer_user_id'] ?? lawyer['id']),
      roomId: roomId,
      canStartChat:
          d['can_start_chat'] == true && d['contact_unlocked'] != false && roomId.isNotEmpty && urlGate('chat_url'),
      canCancel: url('cancel_url').isNotEmpty && cancelFlag != false,
      createdAt: dateOf(d['created_at']),
      serviceId: str(d['service_id'] ?? details['service_id']),
      packageTitle: str(pkg['title'] ?? d['package_title'] ?? details['package_title']),
      packageTier: str(pkg['tariff'] ?? pkg['tier'] ?? d['package_tier'] ?? details['package_tier']).toUpperCase(),
      selectedOptions: OrderOption.listFromJson(
        d['selected_options'] ?? details['selected_options'] ?? quote['breakdown'],
      ),
      resultText: str(d['result_text'] ?? details['result_text'] ?? result['text']).trim(),
      resultFiles: OrderResultFile.listFromJson(d['result_files'] ?? details['result_files'] ?? result['files']),
      completedAt: dateOf(d['completed_at'] ?? details['completed_at']),
      rating: OrderRating.fromJson(d, details, now: now),
      ratingUrl: str(d['rating_url']),
      complaint: OrderComplaint.fromJson(d, details),
      assignment: OrderAssignment.tryParse(d, details),
      clientStatus: str(details['client_status'] ?? d['client_status']),
      clientMessage: str(details['client_status_message'] ?? d['client_status_message']),
      advance: OrderAdvance.tryParse(d),
      waitingReplacement: handover.flag,
      reassignmentCount: handover.rows.length,
      reassigned: handover.happened,
      supplemental: supplemental,
      workPaused:
          supplemental?.status == 'pending' ||
          (status == 'waiting_payment' && (paymentStatus == 'paid' || supplemental != null)),
      startedAt: dateOf(d['started_at'] ?? details['started_at'] ?? details['work_started_at']),
      expectedCompletedAt: dateOf(d['expected_completed_at'] ?? details['expected_completed_at'] ?? d['deadline_at']),
      deadlinePaused:
          d['deadline_paused'] == true || details['deadline_paused'] == true || status == 'cancellation_review',
      chatReadOnly: readOnlyFlag ?? done,
      cancellationReview: reviewRaw == null ? null : OrderCancellationReview.fromJson(reviewRaw),
      canRequestCancellation: reviewFlag == null ? null : reviewFlag && url('cancellation_review_url').isNotEmpty,
      explicitCancel: cancelFlag != null,
      urls: OrderUrls(
        start: url('start_url'),
        checklist: url('checklist_url'),
        negotiations: negotiationsUrl,
        cancellationReview: url('cancellation_review_url'),
        secondOpinion: url('second_opinion_url'),
        complete: url('complete_url'),
        cancel: url('cancel_url'),
        chat: url('chat_url'),
        callCreate: url('call_create_url'),
      ),
      payment: payment.isNotEmpty ? PaymentInfo.fromJson(d) : null,
      resolution: OrderResolution.tryParse(d['resolution'] ?? details['resolution']),
      callFacts: OrderCallFacts.fromOrderJson(d),
    );
  }

  /// To'xtatilgan (bekor qilingan, rad etilgan, qaytarilgan) holat.
  bool get isStopped => _stopped.contains(status);

  /// Yakunlangan holat.
  bool get isDone => _done.contains(status);
}

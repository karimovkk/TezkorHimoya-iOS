import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/utils/order_handover.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/doc_title.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/checklist_progress.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/contact_sla.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_call_flags.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_negotiation.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_option.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_pricing.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_rework.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/phone_gate.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/rating_window.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/reassignment_entry.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_cancellation_review.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order_urls.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/supplemental_request.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/work_duration.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/work_file_ref.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// Marketplace buyurtmasi, advokat (sotuvchi) ko'rinishi:
/// `GET /marketplace/me/orders?role_view=seller` qatori va
/// `GET /marketplace/me/orders/{id}` tafsiloti.
///
/// Web: `normMarketOrder` (`law/lib/services/marketplace.ts`) — sotuvchi
/// ekrani o'qiydigan maydonlar, hamma zaxira kalitlari bilan.
class SellerOrder {
  const SellerOrder({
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
    required this.clientName,
    required this.clientPhone,
    required this.clientPhoneGate,
    required this.clientUserId,
    required this.lawyerUserId,
    required this.roomId,
    required this.canStartChat,
    required this.chatReadOnly,
    required this.canComplete,
    required this.canCancel,
    required this.createdAt,
    required this.serviceId,
    required this.packageId,
    required this.packageTitle,
    required this.selectedOptions,
    required this.resultText,
    required this.resultFiles,
    required this.completedAt,
    required this.ratingValue,
    required this.assignmentStatus,
    required this.assignmentDeadlineAt,
    required this.hasAssignment,
    required this.advanceStatus,
    required this.waitingReplacement,
    required this.reassignmentCount,
    required this.supplemental,
    required this.workPaused,
    required this.startedAt,
    required this.expectedCompletedAt,
    required this.duration,
    required this.deadlinePaused,
    required this.negotiation,
    required this.negotiationAvailable,
    required this.cancellationReview,
    required this.checklistProgress,
    required this.canStart,
    required this.canRequestCancellation,
    required this.canNegotiate,
    required this.explicitComplete,
    required this.explicitCancel,
    required this.urls,
    this.pricing,
    this.rework = OrderRework.none,
    this.contactSla = ContactSla.none,
    this.reassignments = const [],
    this.deadlineRemainingSeconds,
    this.ratingWindow = RatingWindow.none,
    this.callFlags = const OrderCallFlags(
      canCreateCall: false,
      callsAllowed: false,
      types: OrderCallFlags.kinds,
      explicit: false,
    ),
    this.responseMinutes,
    this.handedOver = false,
    this.paymentId = '',
  });

  final String id;

  /// `MP-…` / `ADV-…` ko'rinishidagi raqam (UUID emas).
  final String workId;

  /// Kichik harflarda; 19 ta asosiy holatdan tashqari marketplace holatlari
  /// ham keladi (report docs_orders-3) — yopiq enum emas.
  final String status;
  final String paymentStatus;
  final String serviceTitle;

  /// So'm.
  final num price;
  final String currency;

  /// Mijoz izohi.
  final String note;
  final String preferredChannel;
  final String preferredTime;
  final String contactSpeed;
  final String contactSpeedLabel;
  final String clientName;

  /// Faqat [clientPhoneGate] ruxsat bersa (ekranda yashirilgan ko'rinishda).
  final String clientPhone;
  final PhoneGate clientPhoneGate;
  final String clientUserId;

  /// Ijrochi id (narx hisobi uchun).
  final String lawyerUserId;

  /// Xavfsiz chat xonasi ('' — yo'q).
  final String roomId;

  /// `can_start_chat == true`, `contact_unlocked != false` va xona bor.
  final bool canStartChat;
  final bool chatReadOnly;

  /// `complete_url` bor va `can_complete != false`.
  final bool canComplete;

  /// `cancel_url` bor va `can_cancel != false`.
  final bool canCancel;
  final DateTime? createdAt;
  final String serviceId;
  final String packageId;
  final String packageTitle;
  final List<OrderOption> selectedOptions;
  final String resultText;
  final List<WorkFileRef> resultFiles;
  final DateTime? completedAt;

  /// Mijoz bahosi (0 — baholanmagan).
  final num ratingValue;

  /// `waiting_seller_response` / `waiting_seller_acceptance` va boshqalar.
  final String assignmentStatus;

  /// Qabul qilish muddati (`acceptance_deadline_at`).
  final DateTime? assignmentDeadlineAt;

  /// Javob oynasi, daqiqada (`details.seller_response_minutes`, bo'lmasa
  /// tepadagi; web `assignmentOf`; 1..1440): javob halqasi shu oynadan
  /// sanaladi. null — server bermagan.
  final int? responseMinutes;

  /// Biriktirish ma'lumoti bor (holat yoki muddat).
  final bool hasAssignment;

  /// Avans to'lovi holati (`awaiting_seller_acceptance` va hokazo, '' — yo'q).
  final String advanceStatus;

  /// `waiting_replacement_acceptance == true` — xom bayroq. Yolg'iz u
  /// almashtirishni isbotlamaydi (har biriktirishda kelishi mumkin) —
  /// [reassigned] ga qarang.
  final bool waitingReplacement;
  final int reassignmentCount;

  /// Tarixda haqiqiy almashtirish yozuvi bor (avvalgi mutaxassis ma'lum va
  /// yangisi boshqa odam) — yadrodagi yagona qoida [OrderHandover.happened].
  final bool handedOver;

  /// To'lov yozuvi (`payment_id` yoki `payment.id`; '' — aytilmagan): «Chekni ochish» ([OrderReceiptButton]) rasmiy
  /// PDF chek uchun.
  final String paymentId;
  final SupplementalRequest? supplemental;

  /// Qo'shimcha to'lov tasdiqlanguncha ish to'xtatilgan.
  final bool workPaused;
  final DateTime? startedAt;
  final DateTime? expectedCompletedAt;
  final WorkDuration? duration;
  final bool deadlinePaused;
  final OrderNegotiation? negotiation;

  /// null — server aytmagan.
  final bool? negotiationAvailable;
  final SellerCancellationReview? cancellationReview;
  final ChecklistProgress? checklistProgress;

  /// Ishni boshlash mumkin (`can_start` + `start_url`, bayroq bo'lmasa
  /// to'langan va boshlanmagan).
  final bool canStart;

  /// null — server bayroq bermagan.
  final bool? canRequestCancellation;
  final bool? canNegotiate;

  /// Server `can_complete` ni aniq bergan.
  final bool explicitComplete;

  /// Server `can_cancel` ni aniq bergan.
  final bool explicitCancel;
  final SellerOrderUrls urls;

  /// Buyurtma berilganda qayd etilgan narx (snapshot yo'q — null).
  final OrderPricing? pricing;

  /// Shikoyatdan keyin qayta bajarish (`complaint`).
  final OrderRework rework;

  /// Mijoz bilan bog'lanish muddati.
  final ContactSla contactSla;

  /// Mutaxassis almashtirishlar tarixi (eng yangisi birinchi).
  final List<ReassignmentEntry> reassignments;

  /// To'xtatilgan muddatning qolgani (soniya; null — aytilmagan).
  final num? deadlineRemainingSeconds;

  /// Mijozning baholash oynasi.
  final RatingWindow ratingWindow;

  /// Buyurtmadan qo'ng'iroq bayroqlari.
  final OrderCallFlags callFlags;

  /// Boshqa mutaxassisdan o'tkazilgan (avvalgi chat yangi ijrochiga
  /// ko'rinmaydi). Faqat `reassignment_history` dagi haqiqiy almashtirish
  /// yozuvi hisobga olinadi — mijoz tomoni bilan bitta qoida
  /// ([OrderHandover], GM A1, 2026-11-23): yolg'iz `waiting_replacement_acceptance`
  /// birinchi biriktirishda ham keladi va "boshqa mutaxassisdan o'tkazildi"
  /// deb aytilmaydi.
  bool get reassigned => handedOver;

  /// Sarlavha: xizmat yoki paket nomi.
  String get title => serviceTitle.isNotEmpty ? serviceTitle : packageTitle;

  static final _roomRe = RegExp(r'/secure-chats/([^/?#]+)');
  static const done = {'completed', 'rated', 'done', 'closed'};
  static const stopped = {'cancelled', 'canceled', 'declined', 'rejected', 'lost', 'refunded', 'refund_pending'};

  factory SellerOrder.fromJson(Map<String, dynamic> d) {
    final details = dict(d['details']);
    final client = dict(d['client']);
    final lawyer = dict(d['lawyer']);
    final payment = dict(d['payment']);
    final hideSeller = (d['waiting_replacement_acceptance'] ?? details['waiting_replacement_acceptance']) == true;
    final chatUrl = str(d['chat_url']);
    final roomOwn = str(d['secure_chat_room_id'] ?? details['secure_chat_room_id']);
    final roomId = roomOwn.isNotEmpty ? roomOwn : (_roomRe.firstMatch(chatUrl)?.group(1) ?? '');
    final status = str(d['status']).toLowerCase();
    final pkg = dict(d['package'] ?? d['package_snapshot'] ?? details['package_snapshot'] ?? details['package']);
    final quote = dict(d['quote'] ?? d['quote_snapshot'] ?? details['quote_snapshot'] ?? details['quote']);
    final result = dict(d['result']);
    final supplemental = SupplementalRequest.ofOrder(d, details);
    final paymentStatus = str(d['payment_status'] ?? payment['status']).toLowerCase();
    final isDone = done.contains(status);
    final isStopped = stopped.contains(status);
    final startedAt = dateOf(d['started_at'] ?? details['started_at'] ?? details['work_started_at']);
    final chatState = dict(d['chat'] ?? d['chat_state'] ?? details['chat_state']);
    final readOnlyFlag = firstBool([d['chat_read_only'], details['chat_read_only'], chatState['read_only']]);
    final phoneGate = PhoneGate.of([client, details['client']], [d, details]);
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

    final negotiationsUrl = d.containsKey('negotiations_url') || d.containsKey('negotiation_url')
        ? str(d['negotiations_url'] ?? d['negotiation_url']).trim()
        : (actionUrl('negotiations').isNotEmpty ? actionUrl('negotiations') : actionUrl('negotiation'));
    final startFlag = flag('can_start');
    final completeFlag = flag('can_complete');
    final cancelFlag = flag('can_cancel');
    final reviewFlag = flag('can_request_cancellation');
    final negotiateFlag = flag('can_negotiate');

    // Biriktirish va avans (web `assignmentOf`).
    final assignmentStatus = str(details['assignment_status'] ?? d['assignment_status']);
    final deadlineRaw = str(details['acceptance_deadline_at'] ?? d['acceptance_deadline_at']);
    final stage = str(dict(payment['provider_payload'])['stage'] ?? payment['stage']);
    final isAdvance = str(payment['target_type']) == 'marketplace_advance' || stage == 'advance';

    // Baho qiymati (web `ratingOf().value`).
    final rating = filledDict(d['rating']) ?? dict(d['rating_window'] ?? details['rating_window']);
    final own = d['rating'] is num ? d['rating'] as num : numOf(rating['value'] ?? rating['rating'] ?? rating['score']);
    final detailsRating = details['rating'] is num ? details['rating'] as num : numOf(dict(details['rating'])['value']);

    // Narx kelishuvi (web `negotiationOfRow`).
    final negList = listOf(d['negotiations'] ?? details['negotiations']);
    final negRaw =
        filledDict(d['negotiation']) ??
        filledDict(d['current_negotiation']) ??
        filledDict(d['active_negotiation']) ??
        filledDict(details['negotiation']) ??
        (negList.isEmpty ? null : filledDict(negList.last));
    final neg = negRaw == null ? null : OrderNegotiation.fromJson(negRaw);

    final price = uzs(d, const ['price']);
    final startUrl = url('start_url');
    final reassignments = ReassignmentEntry.listOfOrder(d, details);
    final handover = OrderHandover.of(d, details);
    final speed = str(d['contact_speed']).isNotEmpty ? str(d['contact_speed']) : str(details['contact_speed']);
    return SellerOrder(
      id: str(d['id'] ?? d['order_id']),
      workId: str(d['work_id']),
      status: status,
      paymentStatus: paymentStatus,
      serviceTitle: cleanDocTitle(str(d['service_title'] ?? details['service_title'])),
      price: price != 0 ? price : uzs(payment, const ['amount']),
      currency: str(d['currency']).isNotEmpty ? str(d['currency']) : 'UZS',
      note: str(details['client_note'] ?? d['note']).trim(),
      preferredChannel: str(details['preferred_channel'] ?? d['preferred_channel']).toLowerCase(),
      preferredTime: str(details['preferred_time'] ?? d['preferred_time']).trim(),
      contactSpeed: speed.trim().toLowerCase(),
      contactSpeedLabel: str(d['contact_speed_label'] ?? details['contact_speed_label']).trim(),
      clientName: str(client['name'] ?? d['client_name']).trim(),
      clientPhone: phoneGate.phoneOf([client['phone'], d['client_phone'], details['client_phone']]),
      clientPhoneGate: phoneGate,
      clientUserId: str(d['client_user_id'] ?? client['id']),
      lawyerUserId: hideSeller ? '' : str(d['lawyer_user_id'] ?? lawyer['id']),
      roomId: roomId,
      canStartChat:
          d['can_start_chat'] == true && d['contact_unlocked'] != false && roomId.isNotEmpty && urlGate('chat_url'),
      chatReadOnly: readOnlyFlag ?? isDone,
      canComplete: url('complete_url').isNotEmpty && completeFlag != false,
      canCancel: url('cancel_url').isNotEmpty && cancelFlag != false,
      createdAt: dateOf(d['created_at']),
      serviceId: str(d['service_id'] ?? details['service_id']),
      packageId: str(d['package_id'] ?? details['package_id'] ?? pkg['id']),
      packageTitle: str(pkg['title'] ?? d['package_title'] ?? details['package_title']),
      selectedOptions: mapList(
        d['selected_options'] ?? details['selected_options'] ?? quote['breakdown'],
        OrderOption.fromJson,
      ).where((o) => o.id.isNotEmpty || o.label.isNotEmpty).toList(),
      resultText: str(d['result_text'] ?? details['result_text'] ?? result['text']).trim(),
      resultFiles: mapList(
        d['result_files'] ?? details['result_files'] ?? result['files'],
        WorkFileRef.result,
      ).where((f) => f.name.isNotEmpty || f.url.isNotEmpty).toList(),
      completedAt: dateOf(d['completed_at'] ?? details['completed_at']),
      ratingValue: own != 0 ? own : detailsRating,
      assignmentStatus: assignmentStatus,
      assignmentDeadlineAt: dateOf(deadlineRaw),
      hasAssignment: assignmentStatus.isNotEmpty || deadlineRaw.isNotEmpty,
      advanceStatus: isAdvance ? str(payment['status']) : '',
      waitingReplacement: handover.flag,
      reassignmentCount: reassignments.length,
      supplemental: supplemental,
      workPaused:
          supplemental?.status == SupplementalStatus.pending ||
          (status == 'waiting_payment' && (paymentStatus == 'paid' || supplemental != null)),
      startedAt: startedAt,
      expectedCompletedAt: dateOf(d['expected_completed_at'] ?? details['expected_completed_at'] ?? d['deadline_at']),
      duration: WorkDuration.ofRow(d['duration'] ?? details['duration']),
      deadlinePaused:
          d['deadline_paused'] == true || details['deadline_paused'] == true || status == 'cancellation_review',
      negotiation: neg != null && (neg.id.isNotEmpty || neg.amount > 0) ? neg : null,
      negotiationAvailable: firstBool([
        d['negotiation_available'] ?? d['negotiation_allowed'] ?? details['negotiation_available'],
      ]),
      cancellationReview: reviewRaw == null ? null : SellerCancellationReview.fromJson(reviewRaw),
      checklistProgress: ChecklistProgress.ofRow(
        d['checklist_progress'] ?? dict(d['checklist'])['progress'] ?? details['checklist_progress'],
      ),
      canStart: startFlag != null
          ? startFlag && startUrl.isNotEmpty
          : paymentStatus == 'paid' &&
                startedAt == null &&
                !isDone &&
                !isStopped &&
                (status == 'paid' ||
                    (startUrl.isNotEmpty && status != 'in_progress' && status != 'cancellation_review')),
      canRequestCancellation: reviewFlag == null ? null : reviewFlag && url('cancellation_review_url').isNotEmpty,
      canNegotiate: negotiateFlag == null ? null : negotiateFlag && negotiationsUrl.isNotEmpty,
      explicitComplete: completeFlag != null,
      explicitCancel: cancelFlag != null,
      urls: SellerOrderUrls(
        start: startUrl,
        checklist: url('checklist_url'),
        negotiations: negotiationsUrl,
        cancellationReview: url('cancellation_review_url'),
        complete: url('complete_url'),
        cancel: url('cancel_url'),
        chat: url('chat_url'),
      ),
      pricing: OrderPricing.of(d, details),
      rework: OrderRework.of(d, details),
      contactSla: ContactSla.of(d, details),
      reassignments: reassignments,
      deadlineRemainingSeconds: firstFinite([
        d['deadline_remaining_seconds'],
        details['deadline_remaining_seconds'],
        d['remaining_seconds_at_pause'],
      ]),
      ratingWindow: RatingWindow.of(d, details),
      callFlags: OrderCallFlags.of(d, details, roomId: roomId, open: !isDone && !isStopped),
      responseMinutes: _minutes(details['seller_response_minutes']) ?? _minutes(d['seller_response_minutes']),
      handedOver: handover.happened,
      paymentId: str(d['payment_id'] ?? payment['id']).trim(),
    );
  }

  /// Musbat butun daqiqa (1..1440), aks holda null.
  static int? _minutes(Object? raw) {
    final m = intOrNull(raw);
    return m == null || m <= 0 || m > 1440 ? null : m;
  }

  /// `{order: {...}}`, yalang'och buyurtma yoki `{items: [...]}` ichidan
  /// [orderId] li buyurtma (web `orderIn`).
  static Map<String, dynamic>? pick(Object? body, String orderId) {
    final d = dict(body);
    final direct = filledDict(d['order']) ?? d;
    if (str(direct['id'] ?? direct['order_id']) == orderId) return direct;
    for (final x in listOf(d['items'])) {
      final m = dict(x);
      if (str(m['id'] ?? m['order_id']) == orderId) return m;
    }
    return null;
  }
}

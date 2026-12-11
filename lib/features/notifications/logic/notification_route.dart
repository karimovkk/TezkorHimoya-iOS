import 'package:tezkor_himoya_app/core/doc_requests/doc_request_events.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/router/redirect.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/call_permissions.dart';
import 'package:tezkor_himoya_app/core/session/role_policy.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import '../data/models/notification_category.dart';
import '../data/models/notification_item.dart';

final _reviewEvent = RegExp(r'^marketplace[._]cancellation_review(?:_|$)');
final _marketplaceDotted = RegExp(r'^marketplace[._]');

/// Advokatdan javob kutadigan hodisalar (yangi so'rov, biriktirish) — `order_id`
/// siz kelsa "Yangi" filtri.
const _sellerAnswerEvents = {'marketplace_purchase_requested', 'order_created', 'order_assigned', 'new_order'};

/// `marketplace.assignment_*` (biriktirish: yangi, eslatma).
final _sellerAssignment = RegExp(r'^marketplace\.assignment_');
final _docRequestInUrl = RegExp(r'/document-requests/([^/?#]+)', caseSensitive: false);
final _sellerReview = RegExp(r'^marketplace[._](advocate_license|advocate_practice|achievement|experience)_');

/// Vazifa hodisalari (`task_*`, `task.*`, `tasks.*`; backend nomi hali e'lon
/// qilinmagan — 2026-11-23).
final _taskEvent = RegExp(r'^tasks?[._]');

/// Javobsiz qo'ng'iroq (`call_missed`, `call.missed`).
final _missedCall = RegExp(r'^call[._]missed');

/// Javob berilmagan uchrashuv davom etmoqda (MOBILE §7.3).
const _meetingInProgress = 'meeting_in_progress';

/// Buyurtma boshqa advokatga o'tkazildi (`marketplace.assignment_revoked`,
/// pastki chiziqli nusxasi ham).
final _assignmentRevoked = RegExp(r'^marketplace[._]assignment_revoked$');

/// Matnga o'girish tugadi (backend STT 2026-11-23, §5): `transcription.ready`
/// yoki `transcription.failed`; `data.source_type` — manba.
const _transcriptionEvents = {'transcription.ready', 'transcription.failed'};

/// Hisobga yangi qurilmadan kirildi (2026-12-03 MD §1.7: `security_new_device`, nuqtali nusxasi ham).
final _newDevice = RegExp(r'^security[._]new_device$');

/// AI yordamchi hodisalari (2026-12-07, kdoc.md va agent MD §I.1): `agent.reminder` (yordamchi eslatmasi — ilova
/// ichida ham keladi), `agent.approval…` va yordamchining javobsiz qo'ng'irog'i (`missed_call`, `agent.missed_call`;
/// backend 1497525 dan ilova ichida ham — `missed_call`, `order_id` bo'lsa buyurtma).
final _agentEvent = RegExp(r'^(agent[._]|missed_call$)');

/// Bildirishnoma ochadigan ekran (rolga mos `Routes`), null — ochadigan
/// sahifa yo'q. Hisob ocholmaydigan sahifaga havola berilmaydi (web
/// `notifLink` + `isPathHidden`): yo'l routerning o'z qoidasi
/// ([appRedirect]) bilan tekshiriladi — rol siyosatida yashirin sahifa,
/// tasdiqlanmagan advokatga yopiq bo'lim yoki `secure_chat` yopiq chat
/// havola bo'lmaydi.
String? notificationRoute(NotificationItem n, SessionState session) {
  final user = session.user;
  if (user == null) return null;
  final seller = user.isSeller;
  final chatAllowed = !seller || (session.seller?.secureChat ?? !session.sellerLimited);
  final route = notificationRouteFor(
    n,
    isSeller: seller,
    chatAllowed: chatAllowed,
    policy: session.policy,
    meetingsOpen: meetingsOpenFor(session),
  );
  if (route == null) return null;
  bool open(String r) => appRedirect(session: session, consentRequired: false, path: r.split('?').first) == null;
  if (open(route)) return route;
  // «Fayllarim» hisobga yopiq — qo'ng'iroq yozuvining matni chat ustida.
  final chat = _callTranscriptChatRoute(n, isSeller: seller, chatAllowed: chatAllowed);
  return chat != null && chat != route && open(chat) ? chat : null;
}

/// Qo'ng'iroq yozuvi matni tayyor (`transcription.*`, manbasi qo'ng'iroq yozuvi — [_transcriptSource]) — o'sha
/// chat va ustida qo'ng'iroq matni (`?transcript=`); null — bunday bildirishnoma emas yoki chat yopiq.
String? _callTranscriptChatRoute(NotificationItem n, {required bool isSeller, required bool chatAllowed}) {
  if (!isSeller || !chatAllowed || !_transcriptionEvents.contains(n.event)) return null;
  String id(String key) => str(n.data[key]).trim();
  final roomId = id('room_id');
  final callId = id('call_id');
  if (_transcriptSource(n.data) != 'call_recording' || roomId.isEmpty || callId.isEmpty) return null;
  return '${Routes.chatFor(seller: true, roomId: roomId)}?transcript=${Uri.encodeQueryComponent(callId)}';
}

/// `transcription.*` manbasi: `source_type`; aytilmagan bo'lsa (yangi shakl hujjatlanmagan) — `call_id` bor
/// bo'lsa qo'ng'iroq yozuvi (socketdagi `TranscriptNotice` bilan bir qoida). Yolg'iz `file_id` dan taxmin
/// qilinmaydi: ovozli xabarning fayli «Fayllarim» fayli emas.
String _transcriptSource(Map<String, dynamic> data) {
  final source = str(data['source_type']).trim();
  if (source.isNotEmpty) return source;
  return str(data['call_id']).trim().isNotEmpty ? 'call_recording' : '';
}

/// [notificationRoute] ning sof qismi (test uchun): web `rawNotifLink`,
/// mobil yo'llarga moslangan. Ilovada yo'q sahifalar (shikoyatlar,
/// reklama) uchun null. [meetingsOpen] — advokatning "Uchrashuvlar" bo'limi
/// ochiq ([meetingsOpenFor]): javobsiz qo'ng'iroq (xonasiz) shu yerga.
String? notificationRouteFor(
  NotificationItem n, {
  required bool isSeller,
  required bool chatAllowed,
  required RolePolicyState policy,
  bool meetingsOpen = false,
}) {
  final data = n.data;
  final event = n.event;
  String id(String key) => str(data[key]).trim();
  final roomId = id('room_id');
  final orderId = id('order_id');

  // Yangi qurilmadan kirildi → «Faol qurilmalar», o'sha qurilmaning amallari («Bu men emasman») o'zi ochiladi.
  if (_newDevice.hasMatch(event) || _newDevice.hasMatch(id('type'))) {
    final device = id('device_id');
    return device.isEmpty ? Routes.settingsSessions : Routes.settingsDevice(device);
  }

  // Uchrashuvga taklif (2026-11-23) → taklif bo'yicha qo'shilish sahifasi
  // (join-token): xona a'zosi bo'lmasa ham, chat yopiq bo'lsa ham.
  if (event == 'meeting_invite' && roomId.isNotEmpty && id('call_id').isNotEmpty) {
    return Routes.meetingJoin(roomId, id('call_id'));
  }

  // Javob berilmagan uchrashuv hali davom etmoqda (MOBILE §7.3: taklif ochiq
  // qoladi) → qo'shilish sahifasi. `data` kalitlari hujjatlanmagan (backend
  // savoli 7) — xona va qo'ng'iroq id'si bo'lsagina; bo'lmasa advokatga
  // «Uchrashuvlar» (ochiq bo'lsa), qolganlarga havola yo'q.
  if (event == _meetingInProgress) {
    final callId = id('call_id').isNotEmpty ? id('call_id') : str(dict(data['call'])['id']).trim();
    if (roomId.isNotEmpty && callId.isNotEmpty) return Routes.meetingJoin(roomId, callId);
    return isSeller && meetingsOpen ? Routes.meetings : null;
  }

  // Advokat yozuvi (MD `LexGo_Lawyer_AI_Mobile.md` §3): `lawyer_recording.ready|failed` (`recording_id`) — o'sha
  // yozuv; `lawyer_recording.offered` (yozilgan qo'ng'iroq, faqat `call_id`) — "Matnga aylantiraymi?" takliflari.
  if (event.startsWith('lawyer_recording.')) {
    if (!isSeller) return null;
    final rec = id('recording_id');
    if (event == 'lawyer_recording.offered') return Routes.assistRecordingsFor(filter: 'offered');
    return rec.isEmpty ? Routes.assistRecordings : Routes.assistRecording(rec);
  }

  // Matnga o'girish tugadi (§6 "Push handling", 2026-12-03 §3.2): «Fayllarim»dagi fayli ma'lum
  // (`workspace_file_id`; qo'ng'iroq yozuvi va fayl manbasida — `file_id` ham) — o'sha faylning matn sahifasi
  // (pleer, bo'lak vaqtini bosib tinglash); faylsiz qo'ng'iroq yozuvi — o'sha chat va ustida qo'ng'iroq matni
  // (`?transcript=`); faylsiz fayl hodisasi — "Fayllar". Faqat advokat va yurist (mijozga bu hodisa kelmaydi).
  if (_transcriptionEvents.contains(event)) {
    if (!isSeller) return null;
    final source = _transcriptSource(data);
    var fileId = id('workspace_file_id');
    if (fileId.isEmpty && (source == 'call_recording' || source == 'workspace_file')) fileId = id('file_id');
    if (fileId.isNotEmpty) return Routes.sellerFileTranscript(fileId);
    return switch (source) {
      'call_recording' => _callTranscriptChatRoute(n, isSeller: isSeller, chatAllowed: chatAllowed),
      'workspace_file' => Routes.sellerFiles,
      _ => null,
    };
  }

  // Buyurtma boshqa advokatga o'tdi (MOBILE §8, egasi qarori 8 — tavsiya):
  // yo'qolgan buyurtma sahifasi ochilmaydi, "Buyurtmalar" ning "Yangi" filtri.
  if (isSeller && _assignmentRevoked.hasMatch(event)) return Routes.sellerRequestsAt(Routes.sectionNew);

  // Chat xabari, qo'ng'iroqsiz uchrashuv taklifi yoki chat bo'limidagi xona → o'sha xona.
  if (roomId.isNotEmpty &&
      (event == 'secure_chat_message' || event == 'meeting_invite' || n.category == NotificationCategory.chat)) {
    if (!chatAllowed) return null;
    return Routes.chatFor(seller: isSeller, roomId: roomId);
  }

  // Yordam xizmati murojaati → o'sha suhbat, id bo'lmasa — yordam markazi
  // (web: `/support?ticket=<id>`).
  if (event.startsWith('support.')) {
    final ticketId = _supportTicketId(data);
    return ticketId.isNotEmpty ? Routes.supportTicket(ticketId) : Routes.support;
  }
  // Mijoz shikoyatlari — ilovada sahifasi yo'q.
  if (event.startsWith('quality_complaint.') && !isSeller) return null;
  // Advokat: guvohnoma, yutuq va tajriba tekshiruvi (qaror, izoh, dastur tahlili) → o'z sahifasi.
  final reviewPage = isSeller ? _sellerReviewPage(event) : null;
  if (reviewPage != null) return reviewPage;

  // ID siz advokat havolasi (2026-11-21, v3): "Buyurtmalar" tabining mos
  // filtri — javob kutadigan hodisa (yangi so'rov, biriktirish) — "Yangi",
  // qolgani — "Faol" (web: marketplace buyurtmalari ro'yxati); Tezkor va
  // hujjat so'rovlari — o'z ro'yxat sahifalari (menyu ustida ochiladi,
  // "orqaga" bildirishnomalarga qaytadi).
  final sellerOrders = Routes.sellerRequestsAt(
    _sellerAnswerEvents.contains(event) || _sellerAssignment.hasMatch(event) ? Routes.sectionNew : Routes.sectionActive,
  );
  String sellerOrder() => orderId.isNotEmpty ? Routes.sellerOrder(orderId) : sellerOrders;
  String clientOrder() => orderId.isNotEmpty ? Routes.order(orderId) : Routes.orders;

  // Bekor qilishni ko'rib chiqish → buyurtmaning o'zi.
  if (_reviewEvent.hasMatch(event)) return isSeller ? sellerOrder() : clientOrder();
  // Sotuvchiga biriktirilgan marketplace buyurtmasi → o'sha buyurtma.
  if (isSeller && _marketplaceDotted.hasMatch(event) && orderId.isNotEmpty) return Routes.sellerOrder(orderId);
  if (event.startsWith('marketplace_')) {
    if (isSeller) return sellerOrders;
    if (event == 'marketplace_purchase_approved' && roomId.isNotEmpty && chatAllowed) {
      return Routes.chatFor(seller: false, roomId: roomId);
    }
    return clientOrder();
  }
  // Sotuvchining reklama sahifasi ilovada yo'q.
  if (isSeller && event.startsWith('promotion.')) return null;
  // Kalendar eslatmasi (sud majlisi, muddat; 2026-11-23) → Kalendar, voqea kuni
  // tanlangan (`starts_at`, telefon vaqti bo'yicha). Mijozda — bo'limiga qarab.
  if (isSeller && event.startsWith('calendar_event')) {
    return Routes.sellerCalendarAt(day: _dayOf(dateOf(pick(data, const ['starts_at', 'start_at']))));
  }
  // Vazifa (muddat, biriktirish; 2026-11-23) → Vazifalar, id bo'lsa — o'sha vazifa.
  if (isSeller && _taskEvent.hasMatch(event)) {
    return Routes.sellerTasksAt(focus: id('task_id'), open: true);
  }
  // AI yordamchi (2026-12-07): tasdiqlash — o'sha sahifa, buyurtmaga bog'langan eslatma — buyurtma, qolgani —
  // «AI yordamchi» (`task_id` — yordamchining o'z vazifasi, «Vazifalarim» emas).
  if (_agentEvent.hasMatch(event)) {
    if (!isSeller) return null;
    final approval = id('approval_id');
    if (approval.isNotEmpty) return Routes.agentApproval(approval);
    // Buyurtmaga bog'langan (qabul zanjiri, eslatma): `order_id`, bo'lmasa `subject_type: service_order`.
    final order = orderId.isNotEmpty ? orderId : (id('subject_type') == 'service_order' ? id('subject_id') : '');
    return order.isNotEmpty ? Routes.sellerOrder(order) : Routes.agent;
  }

  // Mijozga: hujjatni o'zi to'ldirishni davom ettirasizmi?
  if (event == 'document_constructor_continue_prompt' && !isSeller) {
    final fromUrl = _docRequestInUrl.firstMatch(str(data['constructor_continue_url']))?.group(1) ?? '';
    final docId = id('document_request_id').isNotEmpty ? id('document_request_id') : fromUrl;
    return docId.isNotEmpty ? Routes.documentRequest(docId) : Routes.documentRequests;
  }

  // Tezkor advokat: yozuv (`record_id`, bo'lmasa `request_id`) bo'lsa o'sha so'rov, bo'lmasa ro'yxat.
  if (event.startsWith('urgent_advokat.')) {
    final recordId = id('record_id').isNotEmpty ? id('record_id') : id('request_id');
    if (isSeller) {
      if (policy.hides(PageIds.urgentJobs)) return null;
      return recordId.isNotEmpty ? Routes.sellerUrgent(recordId) : Routes.sellerUrgentList;
    }
    return recordId.isNotEmpty ? Routes.urgentRequest(recordId) : Routes.urgentRequests;
  }

  // "Mijozdan hujjat so'rash" (2026-11-21; hodisa nomi backenddan hali
  // kelmagan — `DocRequestEvents`): mijoz — o'sha so'rov (`?focus=`) yoki
  // ro'yxat, advokat — so'ralgan hujjatlar sahifasi. Shablon hujjatlari
  // (`document_request_*`) bu yerga tushmaydi.
  if (DocRequestEvents.isWorkspaceEvent(event, data)) {
    final docId = DocRequestEvents.requestIdOf(data);
    return isSeller ? Routes.sellerDocRequestsFor(focus: docId) : Routes.requestedDoc(docId);
  }

  // TH AI bepul davri tugayapti (MD 2026-11-26 §6, oxirgi 3 kunda bir marta) — TH AI tariflari.
  if (event == 'subscription.trial_ending') return isSeller ? Routes.plansAi : null;

  switch (n.category) {
    // `order_*` hodisalari marketplace buyurtmalari haqida (`order_id`).
    case NotificationCategory.orders:
      return isSeller ? sellerOrder() : clientOrder();
    case NotificationCategory.payments:
      if (orderId.isNotEmpty) return isSeller ? Routes.sellerOrder(orderId) : Routes.order(orderId);
      // Advokat (2026-11-23): buyurtmasiz pul hodisasi (to'lov o'tkazildi, bosqich
      // to'lovi) — "Hisob-kitob", obuna hodisasi — Tariflar.
      if (!isSeller) return null;
      return event.startsWith('subscription') ? Routes.plans : Routes.sellerMoney;
    case NotificationCategory.documents:
      if (isSeller) {
        return policy.hides(PageIds.lawyerDocumentRequests) ? null : Routes.sellerDocumentsList;
      }
      final docId = id('document_request_id');
      return docId.isNotEmpty ? Routes.documentRequest(docId) : Routes.documentRequests;
    case NotificationCategory.chat:
      // Javobsiz qo'ng'iroq (xonasiz) — advokatda "Uchrashuvlar" (qo'ng'iroqlar tarixi shu yerda).
      if (isSeller && meetingsOpen && _missedCall.hasMatch(event)) return Routes.meetings;
      if (!chatAllowed) return null;
      return isSeller ? Routes.sellerChats : Routes.clientChats;
    case NotificationCategory.system:
    case NotificationCategory.marketing:
      return null;
  }
}

/// Advokatning tekshiruv hodisasi (2026-11-21) → sahifasi: guvohnoma
/// (`marketplace.advocate_license_*`, `..._practice_*`), yutuqlar
/// (`marketplace.achievement_*`), tajriba (`marketplace.experience_*`);
/// boshqasi — null.
String? _sellerReviewPage(String event) => switch (_sellerReview.firstMatch(event)?.group(1)) {
  'advocate_license' || 'advocate_practice' => Routes.license,
  'achievement' => Routes.achievements,
  'experience' => Routes.experience,
  _ => null,
};

/// Voqea kuni `YYYY-MM-DD` (telefon vaqti bo'yicha; '' — sana yo'q).
String _dayOf(DateTime? at) {
  if (at == null) return '';
  final d = at.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
}

/// Yordam hodisasidagi murojaat id si: `ticket_id`, `ticket.id` yoki
/// `message.ticket_id` ('' — yo'q).
String _supportTicketId(Map<String, dynamic> data) {
  for (final v in [data['ticket_id'], dict(data['ticket'])['id'], dict(data['message'])['ticket_id']]) {
    final id = str(v).trim();
    if (id.isNotEmpty) return id;
  }
  return '';
}

/// Ilova yo'llari. Ekranlar bir-birini shu konstantalar orqali ochadi:
/// `context.push(Routes.lawyer(id))`. Bo'limlar `app_router.dart` ni import
/// QILMAYDI.
abstract final class Routes {
  // ── Umumiy ──────────────────────────────────────────────────────────
  static const splash = '/splash';

  /// Kirmagan foydalanuvchining birinchi sahifasi (2026-11-18): "Hisob
  /// yaratish" va "Kirish". Kirish, ro'yxatdan o'tish, 2FA va parolni tiklash
  /// uning ichida (`/auth/...`) — orqaga qaytilsa shu sahifa.
  static const welcome = '/auth';

  static const login = '/auth/login';

  /// Ro'yxatdan o'tish: rol, forma, kod kanali va kod — bitta sahifada,
  /// qadamma-qadam (holat `auth` controllerida, URL'da emas). `?ref=KOD` —
  /// taklif havolasidan kelgan kod (2026-11-21, MOBILE §5): formadagi "Taklif
  /// kodi" maydonini to'ldiradi va darhol tekshiriladi, o'zi hech narsa
  /// yubormaydi ([registerWithReferral]).
  static const register = '/auth/register';

  /// [register] taklif kodi bilan (`/auth/register?ref=KOD`).
  static String registerWithReferral(String code) => Uri(path: register, queryParameters: {'ref': code}).toString();
  static const twoFactor = '/auth/2fa';

  /// Parolni tiklash: telefon, kod va yangi parol — bitta sahifada.
  static const forgot = '/auth/forgot';

  /// Eski (tokensiz) ro'yxatdan o'tish javobi: ariza ko'rib chiqilmoqda.
  static const pending = '/pending';

  /// Xodim roli: veb-saytdan foydalaning.
  static const useWeb = '/use-web';

  /// Kirgandan keyin majburiy rozilik oynasi.
  static const consents = '/consents';

  /// Hisob o'chirish kutilmoqda (`deletion_pending`, 2026-11-28) — kirgan foydalanuvchiga yagona ochiq sahifa.
  static const accountClosure = '/account-closure';

  /// Hisob o'chirishga yuborildi — hisobdan chiqilgandan keyingi tasdiq sahifasi.
  static const accountClosureDone = '/account-closure/done';
  static const legalPrefix = '/legal';
  static String legal(String slug) => '/legal/${Uri.encodeComponent(slug)}';

  /// Hujjat ko'ruvchisi (2026-11-20, "Varaq + O'qish"): asl ko'rinishdagi A4
  /// varaqlar va "O'qish" rejimi — alohida to'liq sahifa (ildiz navigatorida,
  /// pastki menyusiz). Faqat `openDocViewer(context, DocViewerArgs)` orqali
  /// (`extra` bilan) ochiladi; `extra` siz — o'zini yopadi. Hamma holatda
  /// ochiq (kirmagan, rozilik kutilmoqda, xodim, tasdiqlanmagan advokat —
  /// ro'yxatdan o'tishdagi hujjat havolalari ham); tashqi havolalar
  /// (Live Activity, vidjet, tezkor menyu) uni ocha olmaydi.
  static const docViewer = '/doc-view';

  /// Mehmon AI (ro'yxatdan o'tmagan, 2 ta savolgacha).
  static const guestAi = '/guest/ai';

  /// Qo'ng'iroq ekrani sahifasining nomi. GoRouter yo'li EMAS (2026-11-21):
  /// `openCall(ref, session)` (`core/calls/active_call.dart`) ekranni ildiz
  /// navigatorida oddiy sahifa qilib ochadi (`RouteSettings.name` — shu) —
  /// `extra` dagi `CallSession` router yangilanganda yo'qolib, qo'ng'iroq
  /// uzilardi. Yo'naltirish istisnolari (`redirect.dart`, `under(call)`)
  /// qoladi — ular kiruvchi qo'ng'iroq sahifasini ([incomingCall]) ham qamraydi.
  static const call = '/call';

  /// Kiruvchi qo'ng'iroq: `context.push(Routes.incomingCall, extra: <payload Map>)`.
  static const incomingCall = '/call/incoming';

  /// Uchrashuvga taklif bo'yicha qo'shilish (2026-11-23, w2-meetings): hamma
  /// kirgan rol — xona a'zosi bo'lmasa ham (`meeting_invite` bildirishnomasi).
  /// Sahifa join-token olib, o'zini yopadi va qo'ng'iroqni ochadi. Rozilik va
  /// tasdiqlanmagan hisob uni to'smaydi (qo'ng'iroq istisnosi kabi).
  static const meetingJoinPath = '/calls/join';

  /// [meetingJoinPath] — xona va qo'ng'iroq bilan.
  static String meetingJoin(String roomId, String callId) =>
      '$meetingJoinPath?room=${Uri.encodeQueryComponent(roomId)}&call=${Uri.encodeQueryComponent(callId)}';

  // ── Ikkala rol uchun umumiy ekranlar ────────────────────────────────
  static const notifications = '/notifications';

  /// "Uchrashuv yozuvlari" (8-band, 2026-11-21): qo'ng'iroqda yozilgan
  /// yozuvlar — asl WAV telefonda, qo'ng'iroq yozuvi to'xtagach m4a bo'lib
  /// Tezkor Himoyaga yuklanadi (MD 2026-12-03 §3.1). Hamma rol uchun
  /// (tasdiqlanmagan advokat ham), ildiz navigatorida, pastki menyusiz: profil,
  /// yon menyu va qo'ng'iroq tugagandagi "Ochish".
  static const recordings = '/recordings';

  /// "Skanerlarim" (2026-11-21): skanerlangan hujjatlar (PDF) — faqat shu
  /// telefonda. Hamma rol (tasdiqlanmagan advokat ham), ildiz navigatorida,
  /// pastki menyusiz: profil, yon menyu va saqlangandagi xabar ("Skanerlarim").
  static const scans = '/scans';

  /// Skanerdan keyin ko'rib chiqish (tartib, burish, o'chirish, nom, "PDF
  /// saqlash"). Faqat skaner ochadi (`ScanLauncher`) — varaqlar `scanJobProvider`
  /// orqali keladi (`extra` emas); varaqsiz ochilsa — bo'sh holat.
  static const scanReview = '/scans/review';

  /// [scanReview]; [fromList] — "Skanerlarim"dan ochildi (saqlangach o'sha
  /// sahifaga qaytiladi).
  static String scanReviewFor({bool fromList = false}) => fromList ? '$scanReview?from=list' : scanReview;

  /// Yordam (qo'llab-quvvatlash) murojaatlari — hamma rol uchun
  /// (sarlavhadagi naushnik belgisi).
  static const support = '/support';

  /// Yangi murojaat (operator bilan yangi suhbat).
  static const supportNew = '/support/new';

  /// "Xato va takliflar" (2026-11-23, w3-account) — hamma rol (tasdiqlanmagan
  /// advokat ham, web kabi): [supportNew] yo'lining `?kind=feedback` holati —
  /// router alohida formani (`SupportFeedbackScreen`) ochadi.
  static const supportFeedback = '$supportNew?kind=feedback';

  /// Bitta murojaat (operator bilan yozishma).
  static String supportTicket(String id) => '/support/${Uri.encodeComponent(id)}';

  /// «Sozlamalar» (2026-11-24): yon menyudagi qatordan — hisob, xavfsizlik,
  /// ilova va huquqiy sozlamalar bir sahifada. Hamma kirgan rol (tasdiqlanmagan
  /// advokat ham), ildiz navigatorida, pastki menyusiz. Ichki sahifalar
  /// (`/settings/...`) — alohida yo'llar, ustiga ochiladi.
  static const settings = '/settings';
  static const settingsProfile = '/settings/profile';
  static const settingsLanguage = '/settings/language';
  static const settingsSecurity = '/settings/security';

  /// Ilova qulfi PIN-kodi (to'liq ekran, ko'k panel): `mode` — `create`
  /// (yoqish), `change`, `off` (o'chirish), `verify` (qo'shimcha ruxsat).
  /// Natija — `true` (bajarildi) yoki `null` (bekor qilindi).
  static const settingsAppLockPin = '/settings/security/pin';
  static String appLockPin(String mode) => '$settingsAppLockPin?mode=$mode';
  static const settingsSessions = '/settings/sessions';

  /// "Yangi qurilmadan kirildi" (2026-12-03 MD §1.7): o'sha qurilmaning amallari o'zi ochiladi.
  static String settingsDevice(String id) => '$settingsSessions?device=${Uri.encodeQueryComponent(id)}';

  /// Parolni o'zgartirish (kirgan foydalanuvchi, 2026-12-03 MD §1.6).
  static const settingsPassword = '/settings/security/password';
  static const settingsOtpChannel = '/settings/otp-channel';
  static const settingsNotifications = '/settings/notifications';
  static const settingsLegal = '/settings/legal';

  /// Tariflar (mijoz — "Shaxsiy advokat" va TH AI, advokat — TH AI va boshqa
  /// tariflari). Oddiy yo'l (profil, yon menyu, kabinet) joriy obuna oilasi
  /// bilan ochiladi, obuna bo'lmasa — TH AI.
  static const plans = '/plans';

  /// [plans] ning `focus` qiymatlari: "Shaxsiy advokat" va TH AI oilasi.
  static const plansFocusPersonal = 'personal';
  static const plansFocusAi = 'ai';

  /// "Shaxsiy advokat" tariflari bilan ochiladi (bosh sahifadagi "Shaxsiy
  /// advokatim tariflari" kartasi, SOS'dagi "Tarifni tanlash", oila a'zolari).
  static const plansPersonal = '$plans?focus=$plansFocusPersonal';

  /// TH AI tariflari bilan ochiladi (AI sahifasidagi toj, AI limiti kartasi).
  static const plansAi = '$plans?focus=$plansFocusAi';
  static String checkout(String planId) => '/plans/${Uri.encodeComponent(planId)}/checkout';

  // ── Mijoz (pastki menyu: home, lawyers, ai, orders, profile) ────────
  static const clientHome = '/c/home';
  static const lawyers = '/c/lawyers';

  /// Filtrlangan advokatlar ro'yxati (bosh sahifadan): faqat bo'sh bo'lmagan parametrlar.
  /// [view]: `areas` — kartalar (filtrsiz), `all` — barcha mutaxassislar ro'yxati.
  /// [category]: kategoriya kaliti (slug'dan, xeshsiz — `mehnat_va_ish_haqi`) —
  /// shu kategoriyaning xizmatlari; topilmasa [area] (yo'nalish so'zlari) ishlaydi.
  static String lawyersFiltered({
    String q = '',
    String area = '',
    String category = '',
    String region = '',
    String type = '',
    String view = '',
  }) {
    final params = {
      if (q.trim().isNotEmpty) 'q': q.trim(),
      if (category.isNotEmpty) 'category': category,
      if (area.isNotEmpty) 'area': area,
      if (region.isNotEmpty) 'region': region,
      if (type.isNotEmpty) 'type': type,
      if (view.isNotEmpty) 'view': view,
    };
    return params.isEmpty ? lawyers : Uri(path: lawyers, queryParameters: params).toString();
  }

  static String lawyer(String id) => '/c/lawyers/${Uri.encodeComponent(id)}';

  /// Mutaxassisning xizmati sahifasi (2026-11-19): narx, muddat, hujjatlar,
  /// mutaxassis bahosi va "Buyurtma berish" ([lawyerServiceBuy]).
  static String lawyerService(String lawyerId, String serviceId) =>
      '/c/lawyers/${Uri.encodeComponent(lawyerId)}/services/${Uri.encodeComponent(serviceId)}';

  /// Mutaxassis xizmatini sotib olish formasi (`purchase-request`).
  static String lawyerServiceBuy(String lawyerId, String serviceId) => '${lawyerService(lawyerId, serviceId)}/buy';

  /// Xizmat sahifasi, mutaxassis tanlanmagan (2026-11-19, Xizmatlar tabidagi
  /// kategoriya xizmati): "Buyurtma berish" — [serviceBuy], "Mutaxassisni o'zim
  /// tanlayman" — shu xizmatni taklif qilayotganlar ro'yxati.
  /// (`services` nomi band — advokatning o'z xizmatlari.)
  static String serviceDetail(String serviceId) => '/c/lawyers/service/${Uri.encodeComponent(serviceId)}';

  /// Xizmatni mutaxassis tanlamasdan xarid qilish formasi (mutaxassisni backend tanlaydi, `POST /orders`).
  static String serviceBuy(String serviceId) => '${serviceDetail(serviceId)}/buy';

  /// Mijozning chatlari — pastki menyuda emas (2026-11-18, foydalanuvchi
  /// qarori): sarlavhadagi "Xabarlar" tugmasidan `push` bilan ochiladi. Yo'llar
  /// avvalgidek — havolalar, bildirishnomalar va Live Activity ishlayveradi.
  static const clientChats = '/c/chats';
  static String clientChat(String roomId) => '/c/chats/${Uri.encodeComponent(roomId)}';
  static const ai = '/c/ai';

  /// AI yordamchiga savol bilan kirish: AiHomeScreen `q` ni o'qib, avtomatik yuboradi.
  /// `t` — bir martalik belgi: bir xil savolni qayta yuborish ham yangi yo'l bo'ladi.
  static String aiAsk(String q) => '$ai?q=${Uri.encodeQueryComponent(q)}&t=${DateTime.now().millisecondsSinceEpoch}';
  static String aiChat(String chatId) => '/c/ai/${Uri.encodeComponent(chatId)}';
  static const clientProfile = '/c/profile';

  static const urgent = '/c/urgent';

  /// Shoshilinch yuridik yordam (SOS, `POST /sos`) — mijoz uchun.
  static const sos = '/c/sos';
  static String urgentNew(String serviceKind) => '/c/urgent/new?kind=${Uri.encodeQueryComponent(serviceKind)}';
  static const urgentRequests = '/c/urgent/requests';
  static String urgentRequest(String id) => '/c/urgent/requests/${Uri.encodeComponent(id)}';

  static const documents = '/c/documents';
  static String documentTemplate(String id) => '/c/documents/${Uri.encodeComponent(id)}';
  static const documentRequests = '/c/document-requests';
  static String documentRequest(String id) => '/c/document-requests/${Uri.encodeComponent(id)}';

  /// "So'ralgan hujjatlar" (2026-11-21, 2-band): advokat mijozdan so'ragan
  /// hujjatlar — menyu ustida, ildiz navigatorida (profil qatori, bosh sahifa
  /// kartasi, bildirishnoma).
  static const requestedDocs = '/c/requested-documents';

  /// [requestedDocs] — `?focus=<id>` bilan o'sha so'rovga suriladi (bo'sh id — ro'yxatning o'zi).
  static String requestedDoc(String id) =>
      id.trim().isEmpty ? requestedDocs : '$requestedDocs?focus=${Uri.encodeQueryComponent(id.trim())}';

  /// Buyurtmalar — pastki menyudagi bo'lim (2026-11-18, "Xabarlar" o'rnida):
  /// `go` bilan ochiladi ([isTabRoot]). Bitta buyurtma ([order]) — ustiga `push`.
  static const orders = '/c/orders';
  static String order(String id) => '/c/orders/${Uri.encodeComponent(id)}';

  /// Buyurtma sahifasi baholash bo'limiga surilgan holda (ro'yxatdagi "Baholash").
  static String orderRate(String id) => '${order(id)}?focus=rate';

  static const family = '/c/profile/family';
  static const paymentCards = '/c/profile/cards';
  static const referrals = '/c/profile/referrals';
  static const reviews = '/c/profile/reviews';

  // ── Advokat / yurist (pastki menyu, 2026-11-21 — v3 "A": Bosh sahifa,
  // Buyurtmalar, Xizmatlarim, Profil; "Xabarlar" — sarlavhadagi tugmada) ──
  static const cabinet = '/s/cabinet';

  /// "Buyurtmalar" tabi (ildiz): bitta qator kapsula filtr — Yangi · Faol ·
  /// Yakunlangan ([sectionNew], [sectionActive], [sectionDone]).
  static const sellerRequests = '/s/requests';

  /// "Buyurtmalar" tabining filtri (`?section=`, [sellerRequestsAt]).
  /// Yangi — javob kutayotgan biriktirishlar va takliflar.
  static const sectionNew = 'new';

  /// Faol — ishdagi buyurtmalar.
  static const sectionActive = 'active';

  /// Yakunlangan.
  static const sectionDone = 'done';

  /// Eski qiymatlar — havolalar (bildirishnoma, vidjet, Siri, eski kabinet)
  /// ishlashda davom etadi: [sectionOffers] — "Yangi", [sectionOrders] —
  /// "Faol" (filtrni tab o'zi tanlaydi); [sectionUrgent] va
  /// [sectionDocuments] — alohida sahifalar ([sellerUrgentList],
  /// [sellerDocumentsList]; router yo'naltiradi — `sellerSectionRedirect`).
  static const sectionOffers = 'offers';
  static const sectionOrders = 'orders';
  static const sectionUrgent = 'urgent';
  static const sectionDocuments = 'documents';

  /// "Buyurtmalar" tabi aniq filtrida (bildirishnoma, bosh sahifadagi
  /// "Barchasi"): tab avval boshqa filtrda qolgan bo'lsa ham shu filtr
  /// ochiladi. Tab ildizi — `go` bilan ([isTabRoot]).
  static String sellerRequestsAt(String section) => '$sellerRequests?section=${Uri.encodeQueryComponent(section)}';

  /// Yangi buyurtma takliflari (`GET /orders`, qabul/rad etish). page_id: opportunities.
  static String sellerOffer(String id) => '/s/requests/offers/${Uri.encodeComponent(id)}';

  /// Marketplace buyurtmasi (sotuvchi ko'rinishi).
  static String sellerOrder(String id) => '/s/requests/orders/${Uri.encodeComponent(id)}';

  /// "Tezkor so'rovlar" ro'yxati — alohida sahifa (2026-11-21: Buyurtmalar
  /// tabidan chiqdi; bosh sahifa to'ri va yon menyudan `push`, eski
  /// `?section=urgent` havolasidan `go`). Menyu ustida, orqaga — ochilgan
  /// joyga (`go` bilan — Buyurtmalar tabiga). page_id: urgent_jobs.
  static const sellerUrgentList = '/s/requests/urgent';

  /// Biriktirilgan Tezkor advokat so'rovi. page_id: urgent_jobs.
  static String sellerUrgent(String id) => '$sellerUrgentList/${Uri.encodeComponent(id)}';

  /// "Hujjat so'rovlari" ro'yxati — alohida sahifa ([sellerUrgentList] kabi).
  /// page_id: lawyer_document_requests.
  static const sellerDocumentsList = '/s/requests/documents';

  /// Hujjat so'rovi (advokat ishi). page_id: lawyer_document_requests.
  static String sellerDocument(String id) => '$sellerDocumentsList/${Uri.encodeComponent(id)}';

  /// "Mijozlardan hujjatlar" (2026-11-21, 2-band): advokat/yurist mijozlardan
  /// so'ragan hujjatlar — menyu ustida, ildiz navigatorida (yon menyu,
  /// buyurtma sahifasidagi "Hammasini ko'rish", bildirishnoma). Tasdiqlanmagan
  /// hisobga yopiq (bosh sahifaga).
  static const sellerDocRequests = '/s/doc-requests';

  /// [sellerDocRequests] — `?client=<id>` (bitta mijozniki) va `?focus=<id>`
  /// (o'sha so'rov); faqat bo'sh bo'lmagan parametrlar qo'shiladi.
  static String sellerDocRequestsFor({String client = '', String focus = ''}) {
    final q = <String, String>{
      if (client.trim().isNotEmpty) 'client': client.trim(),
      if (focus.trim().isNotEmpty) 'focus': focus.trim(),
    };
    return q.isEmpty ? sellerDocRequests : Uri(path: sellerDocRequests, queryParameters: q).toString();
  }

  /// Advokatning chatlari — pastki menyuda emas (2026-11-21, mijozdagi
  /// [clientChats] kabi): sarlavhadagi "Xabarlar" tugmasidan `push` bilan,
  /// menyu ustida ochiladi. Yo'llar o'zgarmagan — bildirishnoma, Live
  /// Activity, tezkor menyu va [chatFor] havolalari ishlayveradi.
  static const sellerChats = '/s/chats';
  static String sellerChat(String roomId) => '/s/chats/${Uri.encodeComponent(roomId)}';

  /// TH AI — advokat va yurist yordamchisi: 2026-11-23 dan pastki menyuning
  /// "AI" tabi (egasi), bosh sahifadagi AI maydoni ham shu tabni ochadi.
  /// Tasdiqlanmagan hisobga yopiq (`sellerLimitedAllows` da yo'q — bosh
  /// sahifaga). Tashqi havolalar (Siri, vidjet, Live Activity, bildirishnoma,
  /// `core/launch`) uni ochmaydi — savol faqat ilova ichidan keladi.
  static const sellerAi = '/s/ai';

  /// TH AI biror ish, buyurtma, chat yoki hujjat bilan (`lawyerAiAboutRoute`,
  /// `?page=&entity=&id=&room=&title=&c_*=`): o'sha sahifa USTIDA, ildiz
  /// navigatorida (`push`) — "orqaga" o'sha sahifaga qaytadi. Tab ([sellerAi])
  /// emas: tabga `go` sahifalar zanjirini yo'qotardi va tab suhbati bitta
  /// (bosh sahifa) kontekstida qoladi. Qoidalari [sellerAi] niki bilan bir xil.
  static const sellerAiAbout = '/s/assistant';

  /// TH AI'ga savol bilan (bosh sahifadagi maydon): sahifa `q` ni bir marta
  /// yuboradi; `t` — bir martalik belgi (qayta qurilish, orqaga qaytish yoki
  /// router yangilanishida savol takror ketmaydi).
  static String sellerAiAsk(String q) =>
      '$sellerAi?q=${Uri.encodeQueryComponent(q)}&t=${DateTime.now().millisecondsSinceEpoch}';

  /// "Hisob-kitob" (2026-11-21) — balans kartasi va yon menyudan `push`,
  /// menyu ustida; faqat o'qish (yechib olish va to'lov yo'q). Tasdiqlanmagan
  /// hisobga yopiq (bosh sahifaga).
  static const sellerMoney = '/s/money';

  /// "Natijalarim" sahifasi (2026-11-21) — bosh sahifadagi Mijozlar,
  /// Buyurtmalar va Reyting kartalaridan `push`, menyu ustida; faqat o'qish.
  /// `?tab=clients|orders|rating` — ochiladigan bo'lim ([sellerResultsAt]).
  /// Tasdiqlanmagan hisobga yopiq (bosh sahifaga).
  static const sellerResults = '/s/results';
  static String sellerResultsAt(String tab) => '$sellerResults?tab=${Uri.encodeQueryComponent(tab)}';

  // ── Ish joyi (2026-11-23, web bilan tenglik): mijozlar, kalendar, vazifalar,
  // fayllar, shablonlar, uchrashuvlar, tashkilot. Hammasi menyu ustida (ildiz
  // navigatorida), "orqaga" — ochilgan joyga. Tasdiqlanmagan hisobga yopiq
  // (`sellerLimitedAllows` da yo'q — bosh sahifaga; web `PENDING_ALLOWED`),
  // mijozga — yopiq (`/s/*`). Ichki sahifalar (formalar, kalkulyator, papkalar,
  // vazifa va mijoz tafsilotlari bundan mustasno) sahifalarning o'zidan
  // `MaterialPageRoute` bilan ochiladi. ──

  /// "Mijozlar" — mijozlar bazasi: ro'yxat, qo'lda qo'shish, ziddiyat tekshiruvi.
  static const sellerClients = '/s/clients';

  /// Mijoz kartasi (`GET /lawyers/me/clients/{id}`).
  static String sellerClient(String id) => '$sellerClients/${Uri.encodeComponent(id)}';

  /// "Kalendar": sud majlislari, muddatlar, kalkulyator.
  static const sellerCalendar = '/s/calendar';

  /// [sellerCalendar]: `?day=YYYY-MM-DD` — tanlanadigan kun, `?case=<id>` —
  /// yangi voqea shu ishga bog'lanadi (filtr emas), `?new=1` — sahifa ochilgach
  /// "Yangi voqea" formasi. Faqat bo'sh bo'lmagan parametrlar qo'shiladi.
  static String sellerCalendarAt({String day = '', String caseId = '', bool create = false}) {
    final q = <String, String>{
      if (day.trim().isNotEmpty) 'day': day.trim(),
      if (caseId.trim().isNotEmpty) 'case': caseId.trim(),
      if (create) 'new': '1',
    };
    return q.isEmpty ? sellerCalendar : Uri(path: sellerCalendar, queryParameters: q).toString();
  }

  /// "Vazifalar".
  static const sellerTasks = '/s/tasks';

  /// [sellerTasks]: `?client=<id>` — faqat shu mijoz vazifalari (MD 2026-11-26 §1); `?case=<id>` — faqat shu ish vazifalari (yangisi shu ishga
  /// bog'lanadi), `?new=1` — forma, `?focus=` — filtr (`today|todo|doing|review|done`)
  /// yoki vazifa id si (yoritiladi; [open] — keyin tafsiloti ochiladi: bildirishnoma, agent kartasi).
  static String sellerTasksAt({
    String caseId = '',
    bool create = false,
    String focus = '',
    String clientId = '',
    bool open = false,
  }) {
    final q = <String, String>{
      if (caseId.trim().isNotEmpty) 'case': caseId.trim(),
      if (clientId.trim().isNotEmpty) 'client': clientId.trim(),
      if (create) 'new': '1',
      if (focus.trim().isNotEmpty) 'focus': focus.trim(),
      if (open && focus.trim().isNotEmpty) 'open': '1',
    };
    return q.isEmpty ? sellerTasks : Uri(path: sellerTasks, queryParameters: q).toString();
  }

  /// Yangi vazifa formasi (sahifasiz — kalendardan, buyurtma sahifasidan): `?due=YYYY-MM-DD`, `?case=<id>`,
  /// `?client=<id>` (shu mijoz bilan). Saqlangach vazifa bilan yopiladi (`context.push<Object?>` natijasi).
  static const sellerTaskNew = '/s/tasks/new';

  static String sellerTaskNewAt({String due = '', String caseId = '', String clientId = ''}) {
    final q = <String, String>{
      if (due.trim().isNotEmpty) 'due': due.trim(),
      if (caseId.trim().isNotEmpty) 'case': caseId.trim(),
      if (clientId.trim().isNotEmpty) 'client': clientId.trim(),
    };
    return q.isEmpty ? sellerTaskNew : Uri(path: sellerTaskNew, queryParameters: q).toString();
  }

  /// «Xizmat takliflarim» (2026-12-03 MD §3.1): advokat/yurist yangi xizmat yoki mavjud xizmatni yaxshilashni taklif
  /// qiladi; `/s/proposals/<id>` — bitta taklif, `/edit` — tahrirlash.
  static const sellerProposals = '/s/proposals';

  static String sellerProposal(String id) => '$sellerProposals/${Uri.encodeComponent(id)}';
  static String sellerProposalEdit(String id) => '${sellerProposal(id)}/edit';

  /// Yangi taklif formasi: `?kind=improvement&service=<id>&name=<xizmat nomi>` — yaxshilash, aks holda yangi xizmat.
  static const sellerProposalNewPath = '$sellerProposals/new';

  static String sellerProposalNew({String serviceId = '', String serviceName = ''}) {
    if (serviceId.trim().isEmpty) return sellerProposalNewPath;
    return Uri(
      path: sellerProposalNewPath,
      queryParameters: {
        'kind': 'improvement',
        'service': serviceId.trim(),
        if (serviceName.trim().isNotEmpty) 'name': serviceName.trim(),
      },
    ).toString();
  }

  /// "Fayllar" — ish fayllari (1 GB).
  static const sellerFiles = '/s/files';

  /// Bitta «Fayllarim» faylining yozuv matni sahifasi (pleer va matn) — qo'ng'iroq yozuvlari, mijoz kartasi,
  /// bildirishnomalar. Orqaga — ochilgan joyga (Fayllarim ildizi orqali emas).
  static const sellerFileTranscriptPath = '/s/files/transcript/:id';
  static String sellerFileTranscript(String fileId) => '/s/files/transcript/${Uri.encodeComponent(fileId.trim())}';

  /// [sellerFiles]: `?folder=<id>` — papka, `?case=<id>` — faqat shu ishning fayllari.
  static String sellerFilesAt({String folderId = '', String caseId = ''}) {
    final q = <String, String>{
      if (folderId.trim().isNotEmpty) 'folder': folderId.trim(),
      if (caseId.trim().isNotEmpty) 'case': caseId.trim(),
    };
    return q.isEmpty ? sellerFiles : Uri(path: sellerFiles, queryParameters: q).toString();
  }

  /// "Hujjat shablonlari" — faqat yurist (advokatga — bosh sahifa).
  static const sellerTemplates = '/s/templates';

  /// "Uchrashuvlar" (Faol · Rejalashtirilgan · O'tgan, "Yangi uchrashuv",
  /// qo'ng'iroqlar tarixi) — `meetingsOpenFor` ochiq bo'lsa
  /// (`core/session/call_permissions.dart`), aks holda bosh sahifa.
  static const meetings = '/s/meetings';

  /// "Qo'ng'iroqlar" (2026-11-23, egasi: bosh sahifada "Uchrashuvlar" o'rniga) — qo'ng'iroqlar tarixi
  /// (`GET /calls/invited`; `meetings.manage` shart emas — tashqi advokatga ham ochiq).
  static const sellerCalls = '/s/calls';

  /// «AI yordamchi» (backend `517cf9b`, MD `kdoc.md` 2026-12-07; faqat tasdiqlangan advokat/yurist, server bayrog'i
  /// yoqilganda): tasdiqlashlar, holat, reyting maslahatlari, agent qo'ng'iroqlari va sozlamalar.
  static const agent = '/s/agent';

  /// Bitta agent amalini tasdiqlash.
  static const agentApprovalPath = '/s/agent/approvals/:id';
  static String agentApproval(String id) => '/s/agent/approvals/${Uri.encodeComponent(id)}';

  /// Ovozli yordamchi; `?call=` — agent qo'ng'irog'iga javob, `?order=` — shu buyurtma haqida, `?briefing=1`.
  static const agentVoice = '/s/agent/voice';
  static String agentVoiceFor({String call = '', String order = '', bool briefing = false}) {
    final q = {if (call.isNotEmpty) 'call': call, if (order.isNotEmpty) 'order': order, if (briefing) 'briefing': '1'};
    return q.isEmpty ? agentVoice : Uri(path: agentVoice, queryParameters: q).toString();
  }

  /// Advokat AI vositalari (backend `c585ce8`, MD `LexGo_Lawyer_AI_Mobile.md`, faqat pilot): javob shablonlari.
  static const assistTemplates = '/s/agent/templates';

  /// «Mijozga savollar»: `?client=` / `?order=` — shu mijoz yoki buyurtma bo'yicha, `&name=` — mijoz ismi.
  static const assistIntake = '/s/agent/intake';
  static String assistIntakeFor({String client = '', String order = '', String name = ''}) {
    final q = {
      if (client.isNotEmpty) 'client': client,
      if (order.isNotEmpty) 'order': order,
      if (name.isNotEmpty) 'name': name,
    };
    return q.isEmpty ? assistIntake : Uri(path: assistIntake, queryParameters: q).toString();
  }

  /// «Yozuv matnlari»: `?client=&name=` — bitta mijozniki, `?filter=offered` — matnga aylantirish takliflari.
  static const assistRecordings = '/s/agent/recordings';
  static String assistRecordingsFor({String client = '', String name = '', String filter = ''}) {
    final q = {
      if (client.isNotEmpty) 'client': client,
      if (name.isNotEmpty) 'name': name,
      if (filter.isNotEmpty) 'filter': filter,
    };
    return q.isEmpty ? assistRecordings : Uri(path: assistRecordings, queryParameters: q).toString();
  }

  /// Bitta yozuv.
  static const assistRecordingPath = '/s/agent/recordings/:id';
  static String assistRecording(String id) => '/s/agent/recordings/${Uri.encodeComponent(id)}';

  /// "Tashkilot" (advokat tashkiloti egasi): tashkilotlar ro'yxati va yaratish.
  /// Rol siyosati `organization` ni yopsa (oddiy advokat) va yuristga — bosh sahifa.
  static const organizations = '/s/organization';

  /// Bitta tashkilot (egasining sahifasi: a'zolar, ish yuklamasi).
  static String organization(String id) => '$organizations/${Uri.encodeComponent(id)}';

  static const sellerProfile = '/s/profile';
  static const sellerProfileEdit = '/s/profile/edit';

  /// "Mijozlar sizni qanday ko'radi" (2026-11-21) — ommaviy profil ko'rinishi,
  /// menyu ustida.
  static const sellerPublicProfile = '/s/profile/public';

  /// "Hamkasblarni taklif qilish" (2026-11-23) — advokat/yurist referali
  /// (`ReferralsScreen` rolni sessiyadan o'qiydi), menyu ustida. `/s/profile`
  /// ostida bo'lsa ham tasdiqlanmagan hisobga yopiq (bosh sahifaga).
  static const sellerReferrals = '/s/profile/referrals';

  /// Ishlar. page_id: lawyer_works.
  static const cases = '/s/cases';
  static String caseDetail(String id) => '/s/cases/${Uri.encodeComponent(id)}';

  /// "Xizmatlarim" — pastki menyu bo'limi (2026-11-21; avval alohida sahifa
  /// edi): `go` bilan ochiladi ([isTabRoot]), `push` qilinmaydi.
  static const services = '/s/services';
  static const availability = '/s/availability';
  static const onboarding = '/s/onboarding';
  static const license = '/s/license';
  static const achievements = '/s/achievements';
  static const experience = '/s/experience';

  /// Chat xonasini ochib, darhol qo'ng'iroqqa qo'shilish (`meeting_invite`).
  static String chatJoin({required bool seller, required String roomId, required String callId}) =>
      '${chatFor(seller: seller, roomId: roomId)}?join=${Uri.encodeQueryComponent(callId)}';

  /// Chat xonasi joriy rolga mos yo'lda.
  static String chatFor({required bool seller, required String roomId}) =>
      seller ? sellerChat(roomId) : clientChat(roomId);

  /// Pastki menyu bo'limlarining ildiz sahifalari (mijoz, keyin advokat) —
  /// menyudagi tartibda.
  static const clientTabs = [clientHome, lawyers, ai, orders, clientProfile];

  /// Advokat/yurist pastki menyusi (2026-11-23, egasi): Bosh sahifa, Buyurtmalar, TH AI, Xizmatlarim, Profil
  /// ("Vazifalarim" — bosh sahifadagi "Bo'limlar"da va yon menyuda).
  static const sellerTabs = [cabinet, sellerRequests, sellerAi, services, sellerProfile];

  /// [location] pastki menyu bo'limining ildizimi (so'rov qismi hisobga
  /// olinmaydi). Bunday yo'l `go` bilan ochiladi: `push` uni joriy bo'lim
  /// ichiga qo'yadi (menyuda boshqa bo'lim belgilangan bo'lib qoladi), boshqa
  /// sahifa ustidan esa router'ni buzadi (takroriy sahifa kaliti).
  static bool isTabRoot(String location) {
    final path = Uri.tryParse(location)?.path ?? location;
    return clientTabs.contains(path) || sellerTabs.contains(path);
  }
}

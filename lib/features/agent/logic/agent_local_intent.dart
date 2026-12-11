import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/router/routes.dart';

/// Ilova o'zi ochadigan sahifa (backend ekran qadamini bermaganda).
enum AgentLocalScreen {
  docRequests,
  files,
  tasks,
  calendar,
  orders,
  clients,
  chats,
  notifications,
  meetings,
  results,
  cases,
  settings,
  services,
  home,
  profile,
  scans,
  recordings,
  templates,
  money,
  calls,
  proposals,
}

/// Advokat aytgan buyruqdan sahifa (egasi 2026-12-08: "aytgan buyruqni to'g'ridan-to'g'ri bajarsin").
///
/// Backend ekranni boshqarishi o'chiq bo'lsa yoki sahifa qadamini bermasa (javob faqat "Fayllar bo'limi
/// ochilmoqda" matni), ilova gapning o'zidan sahifani topadi: kalit so'z (o'zbekcha lotin va kirill, ruscha,
/// inglizcha), "och / ko'rsat" kabi buyruq va mijoz ismi ([nameStems]). Savol ("nechta", "qachon", "?") — sahifa
/// ochilmaydi, javob matni yetadi.
@immutable
class AgentLocalIntent {
  const AgentLocalIntent({required this.screen, this.nameStems = const [], this.today = false, this.explicit = false});

  final AgentLocalScreen screen;

  /// Gapdagi boshqa so'zlar (qo'shimchasiz): mijoz ismi bo'lishi mumkin.
  final List<String> nameStems;

  /// "bugun" aytildi.
  final bool today;

  /// Buyruq so'zi bor ("och", "ko'rsat", "open"); yo'q — faqat bo'lim nomi ("Mijozlarim").
  final bool explicit;

  /// Sahifa ochiladigan kalit so'zlar — tartib muhim (birinchi mos kelgani olinadi).
  static const _keys = <AgentLocalScreen, List<String>>{
    AgentLocalScreen.scans: ['skaner', 'skanerlarim', 'сканер', 'scanner', 'scan'],
    AgentLocalScreen.recordings: [
      'yozuvlarim',
      'yozib olingan',
      'uchrashuv yozuv',
      'суҳбат ёзув',
      'ёзувларим',
      'учрашув ёзув',
      'записи',
      'запись встреч',
      'recordings',
      'recording',
    ],
    AgentLocalScreen.templates: ['shablon', 'namunalar', 'шаблон', 'намуна', 'template'],
    AgentLocalScreen.docRequests: [
      "hujjat so'rov",
      "so'ralgan hujjat",
      'ҳужжат сўров',
      'сўралган ҳужжат',
      'запрос документ',
      'запросы документ',
      'document request',
      'requested document',
    ],
    AgentLocalScreen.files: [
      'fayl',
      'hujjat',
      'papka',
      'файл',
      'ҳужжат',
      'хужжат',
      'документ',
      'папк',
      'file',
      'document',
      'folder',
    ],
    AgentLocalScreen.tasks: ['vazifa', 'вазифа', 'задач', 'task', 'to-do', 'todo'],
    AgentLocalScreen.calendar: [
      'kalendar',
      'taqvim',
      'majlis',
      'календар',
      'тақвим',
      'мажлис',
      'заседан',
      'calendar',
      'hearing',
    ],
    AgentLocalScreen.orders: [
      'buyurtma',
      "so'rovlarim",
      "so'rovlar",
      'буюртма',
      'сўровлар',
      'заказ',
      'заявк',
      'order',
      'requests',
    ],
    AgentLocalScreen.clients: ['mijoz', 'мижоз', 'клиент', 'client'],
    AgentLocalScreen.chats: ['chat', 'xabar', 'чат', 'хабар', 'сообщен', 'переписк', 'message'],
    AgentLocalScreen.notifications: ['bildirishnoma', 'билдиришнома', 'уведомлен', 'notification'],
    AgentLocalScreen.meetings: ['uchrashuv', 'учрашув', 'встреч', 'meeting'],
    AgentLocalScreen.results: [
      'natija',
      'statistika',
      'reyting',
      'натижа',
      'статистик',
      'рейтинг',
      'result',
      'statistic',
      'rating',
    ],
    AgentLocalScreen.cases: [
      'ishlarim',
      'sud ishlar',
      'ишларим',
      'суд ишлар',
      'мои дела',
      'судебные дела',
      'my cases',
      'court cases',
    ],
    AgentLocalScreen.settings: ['sozlama', 'созлама', 'настройк', 'setting'],
    AgentLocalScreen.services: ['xizmat', 'хизмат', 'услуг', 'service'],
    AgentLocalScreen.profile: ['profil', 'профил', 'профайл', 'profile'],
    AgentLocalScreen.money: [
      'hamyon',
      'balans',
      "to'lov",
      'tolov',
      'daromad',
      'ҳамён',
      'баланс',
      'тўлов',
      'даромад',
      'кошел',
      'оплат',
      'доход',
      'wallet',
      'balance',
      'payment',
      'earnings',
    ],
    AgentLocalScreen.calls: ["qo'ng'iroq", "qong'iroq", 'қўнғироқ', 'звонк', 'звонок', 'calls'],
    AgentLocalScreen.proposals: ['taklifnoma', 'taklifim', 'таклифнома', 'предложени', 'proposal'],
    AgentLocalScreen.home: [
      'bosh sahifa',
      'asosiy sahifa',
      'bosh ekran',
      'bosh oyna',
      'kabinet',
      'бош саҳифа',
      'асосий саҳифа',
      'кабинет',
      'главн',
      'домой',
      'home',
      'dashboard',
    ],
  };

  /// Buyruq so'zlari ("och", "ko'rsat", "kir", "open"…): aniq shakllar (ism — «Ochilov», «Kirill» — buyruq emas).
  static const _openWords = {
    'och',
    'oching',
    'ochib',
    'ochgin',
    'ochsang',
    'ochsangiz',
    'ochvor',
    'ochvoring',
    'ochingchi',
    'ochaver',
    'kir',
    'kiring',
    'kirib',
    'kirgin',
    "o'ting",
    "o'tib",
    "o'tgin",
    'оч',
    'очинг',
    'очиб',
    'очгин',
    'кир',
    'киринг',
    'кириб',
    'ўтинг',
    'ўтиб',
    'open',
    'show',
    'navigate',
    'display',
    'launch',
    'go',
  };

  /// Buyruq so'zining boshi (qo'shimchasi bilan keladigan fe'llar).
  static const _openStems = [
    "ko'rsat",
    'korsat',
    'kursat',
    'chiqarib',
    "yo'naltir",
    "o'tkaz",
    'кўрсат',
    'йўналтир',
    'ўтказ',
    'откр',
    'покаж',
    'перейд',
    'перейт',
    'зайд',
    'зайт',
    'выведи',
    'отобраз',
  ];

  /// Buyruq iboralari.
  static const _openPhrases = [
    'olib bor',
    'олиб бор',
    'go to',
    'take me',
    'bring up',
    'pull up',
  ];

  static bool _isOpen(String w) => _openWords.contains(w) || _openStems.any(w.startsWith);

  /// Savol belgilari: javob matnining o'zi kerak — sahifa ochilmaydi.
  static const _question = [
    'nechta',
    'qancha',
    'qachon',
    'nima',
    'kim',
    'qaysi',
    'bormi',
    'нечта',
    'қанча',
    'қачон',
    'нима',
    'ким',
    'қайси',
    'борми',
    'сколько',
    'когда',
    'что',
    'кто',
    'какой',
    'какие',
    'есть ли',
    'how many',
    'how much',
    'what',
    'when',
    'who',
    'which',
    'is there',
    'are there',
  ];

  /// "Ochma", "chatda ayt" — sahifa ochilmaydi.
  static const _negate = [
    'ochma',
    'ochmasdan',
    'ekransiz',
    'chatda ayt',
    'очма',
    'не открывай',
    'без экрана',
    "don't open",
    'do not open',
  ];

  static const _today = ['bugun', 'бугун', 'сегодня', 'today'];

  /// Ism bo'lmaydigan so'zlar (bog'lovchi, olmosh, odob).
  static const _filler = {
    'menga',
    'mening',
    'meni',
    'iltimos',
    'barcha',
    'hamma',
    'hammasini',
    'yangi',
    'ber',
    'bering',
    'qil',
    'qiling',
    'beray',
    'ekranda',
    'ekranga',
    'shu',
    'u',
    'bu',
    'менга',
    'менинг',
    'илтимос',
    'барча',
    'ҳамма',
    'бер',
    'беринг',
    'экранда',
    'мне',
    'мои',
    'мой',
    'все',
    'пожалуйста',
    'please',
    'my',
    'all',
    'the',
    'me',
    'of',
  };

  /// O'zbekcha qo'shimchalar (uzunidan qisqasiga): «Kamronning» → «kamron».
  static const _suffixes = [
    'larining',
    'lariga',
    'laridan',
    'larini',
    'larida',
    'larni',
    'ning',
    'nikiga',
    'niki',
    'ni',
    'ga',
    'dan',
    'da',
    'lar',
    'нинг',
    'лари',
    'ларни',
    'ни',
    'га',
    'дан',
    'да',
    'лар',
    'а',
    'у',
    "'s",
  ];

  /// Gapni tushunib bo'lmasa yoki bu savol bo'lsa — null.
  static AgentLocalIntent? of(String text) {
    final t = normalize(text);
    if (t.isEmpty || _negate.any(t.contains)) return null;
    AgentLocalScreen? screen;
    var hitWord = '';
    for (final e in _keys.entries) {
      for (final k in e.value) {
        if (t.contains(k)) {
          screen = e.key;
          hitWord = k;
          break;
        }
      }
      if (screen != null) break;
    }
    if (screen == null) return null;
    final words = t.split(' ').where((w) => w.isNotEmpty).toList();
    final opens = words.any(_isOpen) || _openPhrases.any(t.contains);
    final asks = t.contains('?') || _question.any((q) => q.contains(' ') ? t.contains(q) : words.contains(q));
    // Buyruqsiz qisqa nom ("Kamronning hujjatlari") ham ochiladi; savol — yo'q.
    if (asks && !opens) return null;
    // Buyruqsiz faqat qisqa nom ("Mijozlarim", "Kamronning fayllari").
    if (!opens && words.length > 3) return null;
    final names = <String>[];
    for (final w in words) {
      if (w.length < 3 || _filler.contains(w) || w.contains(hitWord) || hitWord.contains(w)) continue;
      if (_isOpen(w)) continue;
      if (_today.any(w.startsWith) || _keys.values.any((ks) => ks.any((k) => !k.contains(' ') && w.startsWith(k)))) {
        continue;
      }
      final stem = stemOf(w);
      if (stem.length >= 3) names.add(stem);
    }
    return AgentLocalIntent(
      screen: screen,
      nameStems: names,
      today: words.any((w) => _today.any(w.startsWith)),
      explicit: opens,
    );
  }

  /// Kichik harf, apostroflar bitta, tinish belgilari bo'sh joy.
  static String normalize(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[ʻʼ‘’`´]'), "'")
      .replaceAll(RegExp(r"[^\p{L}\p{N}'?\- ]", unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static String stemOf(String w) {
    for (final s in _suffixes) {
      if (w.length - s.length >= 3 && w.endsWith(s)) return w.substring(0, w.length - s.length);
    }
    return w;
  }

  /// Mijoz ismi gapdagi so'zga mosmi (ism yoki familiyaning boshi).
  bool matchesName(String name) {
    if (nameStems.isEmpty) return false;
    final parts = normalize(name).split(' ').where((p) => p.length >= 3).toList();
    return nameStems.any((s) => parts.any((p) => p.startsWith(s) || s.startsWith(p)));
  }

  /// Mijoz ismi kerak bo'ladigan sahifa.
  bool get wantsClient =>
      nameStems.isNotEmpty &&
      const {
        AgentLocalScreen.files,
        AgentLocalScreen.clients,
        AgentLocalScreen.tasks,
        AgentLocalScreen.docRequests,
        AgentLocalScreen.cases,
      }.contains(screen);

  /// Ochiladigan yo'l ([clientId] — topilgan mijoz, bo'sh — yo'q).
  String routeFor({String clientId = ''}) {
    String q(String base) => clientId.isEmpty ? base : '$base?client=${Uri.encodeQueryComponent(clientId)}';
    return switch (screen) {
      AgentLocalScreen.docRequests => q(Routes.sellerDocRequests),
      AgentLocalScreen.files => q(Routes.sellerFiles),
      AgentLocalScreen.tasks => q(Routes.sellerTasks),
      AgentLocalScreen.cases => q(Routes.cases),
      AgentLocalScreen.clients => clientId.isEmpty ? Routes.sellerClients : Routes.sellerClient(clientId),
      AgentLocalScreen.orders => today ? '${Routes.sellerRequests}?date=today' : Routes.sellerRequests,
      AgentLocalScreen.calendar => Routes.sellerCalendar,
      AgentLocalScreen.chats => Routes.sellerChats,
      AgentLocalScreen.notifications => Routes.notifications,
      AgentLocalScreen.meetings => Routes.meetings,
      AgentLocalScreen.results => Routes.sellerResults,
      AgentLocalScreen.settings => Routes.settings,
      AgentLocalScreen.services => Routes.services,
      AgentLocalScreen.home => Routes.cabinet,
      AgentLocalScreen.profile => Routes.sellerProfile,
      AgentLocalScreen.scans => Routes.scans,
      AgentLocalScreen.recordings => Routes.recordings,
      AgentLocalScreen.templates => Routes.sellerTemplates,
      AgentLocalScreen.money => Routes.sellerMoney,
      AgentLocalScreen.calls => Routes.sellerCalls,
      AgentLocalScreen.proposals => Routes.sellerProposals,
    };
  }
}

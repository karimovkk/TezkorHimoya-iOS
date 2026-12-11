import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/router/redirect.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import 'agent_ui.dart';

/// Agent ekranlari (backend `registry.py` dagi kalitlar) va ularning telefondagi yo'llari. Ilova faqat shu yerda
/// bor, ocha oladigan VA yorita oladigan sahifalarni e'lon qiladi ([agentUiScreensFor]) — server boshqa sahifaga
/// amal yubormaydi.
abstract final class AgentScreens {
  static const home = 'home';
  static const files = 'files';
  static const clientFolder = 'client_folder';
  static const file = 'file';
  static const clients = 'clients';
  static const client = 'client';
  static const orders = 'orders';
  static const order = 'order';
  static const orderOffers = 'order_offers';
  static const tasks = 'tasks';
  static const task = 'task';
  static const calendar = 'calendar';
  static const notifications = 'notifications';
  static const chats = 'chats';
  static const chat = 'chat';
  static const docRequests = 'doc_requests';
  static const meetings = 'meetings';
  static const cases = 'cases';
  static const caseDetail = 'case';
  static const ai = 'ai';
  static const results = 'results';
  static const settings = 'settings';

  /// Kalit → ruxsatni tekshirish uchun yo'l (parametrlarsiz).
  static const paths = <String, String>{
    home: Routes.cabinet,
    files: Routes.sellerFiles,
    clientFolder: Routes.sellerFiles,
    file: Routes.sellerFiles,
    clients: Routes.sellerClients,
    client: '${Routes.sellerClients}/x',
    orders: Routes.sellerRequests,
    order: '${Routes.sellerRequests}/orders/x',
    orderOffers: Routes.sellerRequests,
    tasks: Routes.sellerTasks,
    task: Routes.sellerTasks,
    calendar: Routes.sellerCalendar,
    notifications: Routes.notifications,
    chats: Routes.sellerChats,
    chat: '${Routes.sellerChats}/x',
    docRequests: Routes.sellerDocRequests,
    meetings: Routes.meetings,
    cases: Routes.cases,
    caseDetail: '${Routes.cases}/x',
    ai: Routes.sellerAi,
    results: Routes.sellerResults,
    settings: Routes.settings,
  };
}

/// Shu hisob ocha oladigan agent ekranlari (rol siyosati va tasdiq holati — [appRedirect] bilan bir qoida).
List<String> agentUiScreensFor(SessionState session) => [
  for (final e in AgentScreens.paths.entries)
    if (appRedirect(session: session, consentRequired: false, path: e.value) == null) e.key,
];

/// Advokat hozir qayerda: ekran kaliti va yo'ldan chiqadigan tanlangan obyekt (buyurtma, mijoz, ish, suhbat).
@immutable
class AgentPlace {
  const AgentPlace({required this.screen, this.selectedType = '', this.selectedId = '', this.folderId = ''});

  /// Agent ekran kaliti; bo'sh — agent bilmaydigan sahifa (masalan, profil tahriri).
  final String screen;
  final String selectedType;
  final String selectedId;

  /// «Fayllarim» da ochiq papka.
  final String folderId;

  static final _id = RegExp(r'^[A-Za-z0-9_\-]{1,64}$');

  /// Backend id qoidasi (`ID_RE`): boshqa ko'rinishdagi qiymat yuborilmaydi (aks holda butun so'rov 422).
  static bool validId(String id) => _id.hasMatch(id);

  /// Yo'ldan ekranni topadi (`/s/requests/orders/<id>` → buyurtma, tanlangan — o'sha buyurtma).
  static AgentPlace of(Uri uri) {
    final seg = uri.pathSegments;
    final q = uri.queryParameters;
    String at(int i) => i < seg.length ? seg[i] : '';
    AgentPlace detail(String screen, String type, String id) =>
        validId(id) ? AgentPlace(screen: screen, selectedType: type, selectedId: id) : AgentPlace(screen: screen);
    if (seg.isEmpty) return const AgentPlace(screen: '');
    if (seg.first == 'notifications') return const AgentPlace(screen: AgentScreens.notifications);
    if (seg.first == 'settings') return const AgentPlace(screen: AgentScreens.settings);
    if (seg.first != 's') return const AgentPlace(screen: '');
    return switch (at(1)) {
      'cabinet' => const AgentPlace(screen: AgentScreens.home),
      'files' when at(2) == 'transcript' => detail(AgentScreens.file, 'file', at(3)),
      'files' => AgentPlace(screen: AgentScreens.files, folderId: validId(q['folder'] ?? '') ? q['folder']! : ''),
      'clients' when at(2).isNotEmpty => detail(AgentScreens.client, 'client', at(2)),
      'clients' => const AgentPlace(screen: AgentScreens.clients),
      'requests' when at(2) == 'orders' => detail(AgentScreens.order, 'order', at(3)),
      'requests' when at(2) == 'offers' => const AgentPlace(screen: AgentScreens.orderOffers),
      'requests' when at(2).isEmpty => const AgentPlace(screen: AgentScreens.orders),
      'tasks' => const AgentPlace(screen: AgentScreens.tasks),
      'calendar' => const AgentPlace(screen: AgentScreens.calendar),
      'chats' when at(2).isNotEmpty => detail(AgentScreens.chat, 'room', at(2)),
      'chats' => const AgentPlace(screen: AgentScreens.chats),
      'doc-requests' => const AgentPlace(screen: AgentScreens.docRequests),
      'meetings' => const AgentPlace(screen: AgentScreens.meetings),
      'cases' when at(2).isNotEmpty => detail(AgentScreens.caseDetail, 'case', at(2)),
      'cases' => const AgentPlace(screen: AgentScreens.cases),
      'ai' || 'assistant' => const AgentPlace(screen: AgentScreens.ai),
      'results' => const AgentPlace(screen: AgentScreens.results),
      _ => const AgentPlace(screen: ''),
    };
  }
}

/// Kartaning «Ochish» tugmasi qaysi sahifani ochadi (MD §F, ekranlar ro'yxati bo'yicha). Bo'sh — ochib bo'lmaydi.
String agentCardRoute(AgentCard c) {
  if (!AgentPlace.validId(c.id)) return '';
  String q(Map<String, String> params) => Uri(path: '', queryParameters: params).query;
  return switch (c.kind) {
    AgentCardKind.file =>
      '${Routes.sellerFiles}?${q({if (AgentPlace.validId(c.folderId)) 'folder': c.folderId, 'file': c.id})}',
    AgentCardKind.folder => '${Routes.sellerFiles}?${q({'folder': c.id})}',
    AgentCardKind.order => Routes.sellerOrder(c.id),
    AgentCardKind.client => Routes.sellerClient(c.id),
    AgentCardKind.task => Routes.sellerTasksAt(focus: c.id, open: true),
    AgentCardKind.event =>
      '${Routes.sellerCalendar}?${q({if (c.day.isNotEmpty) 'day': c.day else if (c.startsAt != null) 'day': tashkentDay(c.startsAt!), 'focus': c.id})}',
    AgentCardKind.unknown => '',
  };
}

/// Toshkent vaqti (UTC+5, yozgi vaqt yo'q): agent sanalarni shu kun bo'yicha hisoblaydi.
DateTime tashkentOf(DateTime t) => t.toUtc().add(const Duration(hours: 5));

/// `YYYY-MM-DD` — Toshkent kuni.
String tashkentDay(DateTime t) {
  final d = tashkentOf(t);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

/// `YYYY-MM-DD` (Toshkent kuni) → o'sha kun boshidan oxirigacha (UTC). Noto'g'ri sana — null.
({DateTime from, DateTime to})? tashkentDays(String from, String to) {
  DateTime? day(String s) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s.trim());
    if (m == null) return null;
    final y = int.parse(m.group(1)!), mo = int.parse(m.group(2)!), d = int.parse(m.group(3)!);
    final t = DateTime.utc(y, mo, d);
    if (t.year != y || t.month != mo || t.day != d) return null;
    return t.subtract(const Duration(hours: 5));
  }

  final a = day(from);
  final b = day(to.trim().isEmpty ? from : to);
  if (a == null || b == null || b.isBefore(a)) return null;
  return (from: a, to: b.add(const Duration(days: 1)));
}

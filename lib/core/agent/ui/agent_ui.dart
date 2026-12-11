import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Agent ekranni boshqaradi (backend `530cd5e`, `app/domains/ai_agent/ui/`; MD
/// `LexGo_Agent_Mobile_Implementation.md`). Advokat so'zidan server uch rejimdan birini tanlaydi:
/// - [AgentUiMode.screen] — "ekranda ko'rsat": sahifa ochiladi, kerakli qator yoritiladi, chatda karta;
/// - [AgentUiMode.chat] — "topib ber": sahifa o'zgarmaydi, faqat chatdagi kartalar;
/// - [AgentUiMode.ask] — noaniq: kartalar va «Ekranda ochaymi?» taklifi.
enum AgentUiMode { chat, screen, ask }

/// Telefonda bajariladigan qadam turi (`ui_render.mobile[].type`, backend `render.py`). Yoritish (focus) alohida
/// qadam emas — u ochiladigan yo'lning o'zida (`?focus=`, `?file=`, `?room=`, `?case=`).
enum AgentStepKind { navigate, prefill, tour, back, toast, unknown }

/// Yo'riqnoma qadami (`tour`): sahifa, yoritiladigan joy (web'dagi `data-ai-id` bilan bir xil nom — ilovada
/// [AgentTargets] ga shu nom bilan yoziladi), matn (ilova tilida — server o'zi tanlaydi) va sahifa yo'li.
@immutable
class AgentTourStep {
  const AgentTourStep({required this.screen, this.target = '', this.text = '', this.route = ''});

  factory AgentTourStep.fromJson(Map<String, dynamic> j) => AgentTourStep(
    screen: str(j['screen']).trim(),
    target: str(j['target']).trim(),
    text: str(j['text']).trim(),
    route: str(j['route']).trim(),
  );

  final String screen;
  final String target;
  final String text;
  final String route;
}

/// Telefon uchun tayyor qadam (`ui_render.mobile[]`). Har mijoz faqat o'z ro'yxatini bajaradi (web — `web`).
@immutable
class AgentUiStep {
  const AgentUiStep({
    required this.actionId,
    required this.kind,
    this.actionIds = const [],
    this.route = '',
    this.pageId = '',
    this.params = const {},
    this.title = '',
    this.requiresConfirmation = false,
    this.prefill = const {},
    this.steps = const [],
  });

  factory AgentUiStep.fromJson(Map<String, dynamic> j) {
    final id = str(j['action_id']).trim();
    final ids = strList(j['action_ids']);
    return AgentUiStep(
      actionId: id,
      actionIds: ids.isEmpty && id.isNotEmpty ? [id] : ids,
      kind: switch (str(j['type']).trim()) {
        'navigate' => AgentStepKind.navigate,
        'prefill' => AgentStepKind.prefill,
        'tour' => AgentStepKind.tour,
        'back' => AgentStepKind.back,
        'toast' => AgentStepKind.toast,
        _ => AgentStepKind.unknown,
      },
      route: str(j['route']).trim(),
      pageId: str(j['page_id']).trim(),
      params: {for (final e in dict(j['params']).entries) e.key: str(e.value)},
      title: str(j['title']).trim(),
      requiresConfirmation: boolOf(j['requires_confirmation']),
      prefill: {for (final e in dict(j['prefill']).entries) e.key: str(e.value)},
      steps: mapList(j['steps'], AgentTourStep.fromJson).where((s) => s.screen.isNotEmpty).toList(),
    );
  }

  /// Birinchi kanonik amal (`a1`…): natija shu id bilan xabar qilinadi.
  final String actionId;

  /// Shu qadamga birlashgan kanonik amallar (masalan, `navigate` + `apply_filter` + `focus`).
  final List<String> actionIds;
  final AgentStepKind kind;

  /// To'liq yo'l so'rov parametrlari bilan (`/s/requests?section=new&focus=…`).
  final String route;

  /// Ekran kaliti (`orders`, `files`…).
  final String pageId;

  /// Kanonik parametrlar (matn ko'rinishida).
  final Map<String, String> params;
  final String title;
  final bool requiresConfirmation;

  /// Forma maydonlari (`prefill`).
  final Map<String, String> prefill;

  /// Yo'riqnoma qadamlari (`tour`).
  final List<AgentTourStep> steps;

  /// `prefill` formasi: `task`, `reminder`, `client_message`, `document_request`.
  String get form => params['form'] ?? '';

  /// `toast` darajasi: `info`, `warning`, `error`.
  String get level => params['level'] ?? 'info';

  String get tourId => params['tour_id'] ?? '';
}

/// Chatdagi karta turi (`cards[].type`).
enum AgentCardKind { file, folder, order, client, task, event, unknown }

/// Chat ichidagi karta (backend `queries.py`): fayl, buyurtma, mijoz, vazifa yoki kalendar voqeasi. Matnlar —
/// foydalanuvchi ma'lumoti (fayl va mijoz nomi), o'girilmaydi.
@immutable
class AgentCard {
  const AgentCard({
    required this.kind,
    required this.id,
    this.title = '',
    this.clientId = '',
    this.clientName = '',
    this.folderId = '',
    this.folderPath = '',
    this.modifiedAt,
    this.size = 0,
    this.mime = '',
    this.snippet = '',
    this.status = '',
    this.paymentStatus = '',
    this.createdAt,
    this.amount,
    this.activeOrders = 0,
    this.lastActivity,
    this.dueAt,
    this.priority = '',
    this.startsAt,
    this.location = '',
    this.eventKind = '',
    this.dueDayOnly = false,
    this.day = '',
  });

  /// [type] — bo'lim turi (`show_results.sections[].type`): kartaning o'zida `type` bo'lmasa.
  factory AgentCard.fromJson(Map<String, dynamic> j, [String type = '']) {
    final kind = switch ((str(j['type']).trim().isEmpty ? type : str(j['type'])).trim()) {
      'file' => AgentCardKind.file,
      'folder' => AgentCardKind.folder,
      'order' => AgentCardKind.order,
      'client' => AgentCardKind.client,
      'task' => AgentCardKind.task,
      'event' => AgentCardKind.event,
      _ => AgentCardKind.unknown,
    };
    return AgentCard(
      kind: kind,
      id: str(j['id']).trim(),
      title: str(pick(j, const ['name', 'title'])).trim(),
      clientId: str(j['client_id']).trim(),
      clientName: str(j['client_name']).trim(),
      folderId: str(j['folder_id']).trim(),
      folderPath: str(j['folder_path']).trim(),
      modifiedAt: dateOf(j['modified_at'] ?? j['updated_at']),
      size: intOf(j['size']),
      mime: str(j['mime']).trim(),
      snippet: str(j['snippet']).trim(),
      status: str(j['status']).trim(),
      paymentStatus: str(j['payment_status']).trim(),
      createdAt: dateOf(j['created_at']),
      amount: numOrNull(j['amount']),
      activeOrders: intOf(j['active_orders']),
      lastActivity: dateOf(j['last_activity']),
      dueAt: dateOf(j['due_at']),
      priority: str(j['priority']).trim(),
      startsAt: dateOf(j['starts_at']),
      location: str(j['location']).trim(),
      eventKind: str(j['kind']).trim(),
      dueDayOnly: RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(str(j['due_at']).trim()),
      day: RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(str(j['day']).trim()) ? str(j['day']).trim() : '',
    );
  }

  final AgentCardKind kind;
  final String id;

  /// Fayl nomi, buyurtma/vazifa/voqea sarlavhasi yoki mijoz ismi.
  final String title;

  // Fayl.
  final String clientId;
  final String clientName;
  final String folderId;
  final String folderPath;
  final DateTime? modifiedAt;

  /// Vazifa muddati faqat kun (`2026-12-10`, soatsiz) — soat ko'rsatilmaydi.
  final bool dueDayOnly;

  /// Hodisa kuni (`day`, Toshkent; backend 1497525) — bo'sh bo'lsa [startsAt] dan.
  final String day;
  final int size;
  final String mime;

  /// Topilgan matn bo'lagi (fayl ichidan qidiruvda).
  final String snippet;

  // Buyurtma va vazifa.
  final String status;
  final String paymentStatus;
  final DateTime? createdAt;
  final num? amount;

  // Mijoz.
  final int activeOrders;
  final DateTime? lastActivity;

  // Vazifa.
  final DateTime? dueAt;
  final String priority;

  // Kalendar voqeasi.
  final DateTime? startsAt;
  final String location;
  final String eventKind;

  bool get usable => id.isNotEmpty && kind != AgentCardKind.unknown;
}

/// Ko'p natija ro'yxati (`show_results`): bo'limlar bo'yicha kartalar (bugungi reja — vazifa, voqea, buyurtma).
@immutable
class AgentResultSection {
  const AgentResultSection({required this.kind, this.title = '', this.items = const []});

  factory AgentResultSection.fromJson(Map<String, dynamic> j) {
    final type = str(j['type']).trim();
    final items = [for (final m in listOf(j['items']).whereType<Map>()) AgentCard.fromJson(dict(m), type)]
        .where((c) => c.usable)
        .toList();
    return AgentResultSection(
      kind: items.isNotEmpty ? items.first.kind : AgentCard.fromJson({'type': type}).kind,
      title: str(j['title']).trim(),
      items: items,
    );
  }

  final AgentCardKind kind;

  /// Backend sarlavhasi doim o'zbekcha ("Vazifalar") — ilova o'z nomini ko'rsatadi ([kind] bo'yicha).
  final String title;
  final List<AgentCard> items;
}

@immutable
class AgentResults {
  const AgentResults({required this.actionId, this.title = '', this.total = 0, this.sections = const []});

  factory AgentResults.fromJson(Map<String, dynamic> j) => AgentResults(
    actionId: str(j['id']).trim(),
    title: str(j['title']).trim(),
    total: intOf(j['total']),
    sections: mapList(j['sections'], AgentResultSection.fromJson).where((s) => s.items.isNotEmpty).toList(),
  );

  final String actionId;
  final String title;

  /// Topilganlarning umumiy soni (ro'yxatda ko'pi bilan 10 tasi).
  final int total;
  final List<AgentResultSection> sections;

  int get shown => sections.fold(0, (n, s) => n + s.items.length);
}

/// Chatdagi taklif tugmasi (`confirm_ui`, "Ekranda ochaymi?"): bosilsa [message] yangi savol bo'lib ketadi.
@immutable
class AgentSuggestion {
  const AgentSuggestion({required this.label, required this.message});

  factory AgentSuggestion.fromJson(Map<String, dynamic> j) =>
      AgentSuggestion(label: str(j['label']).trim(), message: str(j['message']).trim());

  final String label;
  final String message;
}

/// Javobdagi ekran qismi (`ui_mode`, `ui_status`, `ui_actions`, `ui_render.mobile`, `cards`, `suggestions`). Eski
/// backendda yoki bayroq o'chiq bo'lsa — yo'q ([AgentUi.fromJson] null).
@immutable
class AgentUi {
  const AgentUi({
    this.mode = AgentUiMode.chat,
    this.status = '',
    this.steps = const [],
    this.cards = const [],
    this.results = const [],
    this.suggestions = const [],
    this.actionIds = const [],
    this.actionTypes = const {},
  });

  /// Suhbat javobi yoki ish tafsiloti (`GET /agent/runs/{id}` — `ui_render` siz: u faqat suhbat javobida).
  static AgentUi? fromJson(Map<String, dynamic> j) {
    const keys = ['ui_mode', 'ui_status', 'ui_actions', 'ui_render', 'cards', 'suggestions'];
    if (!keys.any(j.containsKey)) return null;
    return _of(
      mode: j['ui_mode'],
      status: j['ui_status'],
      actions: j['ui_actions'],
      render: j['ui_render'],
      cards: j['cards'],
      suggestions: j['suggestions'],
    );
  }

  /// Ovozli seansdagi `ui_action` hodisasi (`render.mobile` — javob ovozi boshlanishidan oldin bajariladi).
  static AgentUi fromVoiceEvent(Map<String, dynamic> j) => _of(
    mode: j['ui_mode'],
    status: 'ok',
    actions: j['actions'],
    render: j['render'],
    cards: j['cards'],
    suggestions: j['suggestions'],
  );

  static AgentUi _of({
    Object? mode,
    Object? status,
    Object? actions,
    Object? render,
    Object? cards,
    Object? suggestions,
  }) {
    final canonical = [for (final a in listOf(actions).whereType<Map>()) dict(a)];
    return AgentUi(
      mode: switch (str(mode).trim()) {
        'screen' => AgentUiMode.screen,
        'ask' => AgentUiMode.ask,
        _ => AgentUiMode.chat,
      },
      status: str(status).trim(),
      steps: mapList(
        dict(render)['mobile'],
        AgentUiStep.fromJson,
      ).where((s) => s.actionId.isNotEmpty && s.kind != AgentStepKind.unknown).toList(),
      cards: [for (final c in listOf(cards).whereType<Map>()) AgentCard.fromJson(dict(c))]
          .where((c) => c.usable)
          .toList(),
      results: [
        for (final a in canonical)
          if (str(a['type']) == 'show_results') AgentResults.fromJson(a),
      ].where((r) => r.sections.isNotEmpty).toList(),
      suggestions: mapList(
        suggestions,
        AgentSuggestion.fromJson,
      ).where((s) => s.label.isNotEmpty && s.message.isNotEmpty).toList(),
      actionIds: [for (final a in canonical) str(a['id']).trim()].where((id) => id.isNotEmpty).toList(),
      actionTypes: {
        for (final a in canonical)
          if (str(a['id']).trim().isNotEmpty) str(a['id']).trim(): str(a['type']).trim(),
      },
    );
  }

  final AgentUiMode mode;

  /// `ok`; aks holda (`no_capabilities`, `invalid`, `unsupported_version`, `no_screens`) — faqat matn va kartalar.
  final String status;

  /// Telefonda bajariladigan qadamlar (tartibi bilan: avval sahifa, keyin filtr va yoritish).
  final List<AgentUiStep> steps;

  /// Chatdagi kartalar (takrorsiz; ko'p natija bo'lsa — [results] ham).
  final List<AgentCard> cards;
  final List<AgentResults> results;
  final List<AgentSuggestion> suggestions;

  /// Kanonik amallar id'lari (`a1`…).
  final List<String> actionIds;

  /// Kanonik amal turi id bo'yicha (`navigate`, `focus`, …): bajarilmagan yoritish o'z amali bilan aytiladi.
  final Map<String, String> actionTypes;

  /// [step] ichidagi yoritish amali (`focus`, `open_detail`, `highlight`); yo'q — qadamning o'zi.
  String focusActionOf(AgentUiStep step) {
    for (final id in step.actionIds) {
      if (const {'focus', 'open_detail', 'highlight'}.contains(actionTypes[id])) return id;
    }
    return step.actionId;
  }

  bool get ok => status == 'ok';

  /// Backend so'rayapti: "Ekranda ochaymi?" (`ui_mode: ask` va `confirm_ui` taklifi — gap ekran so'zisiz aytildi,
  /// masalan «Kamronning hujjatlari»). Advokat ochishni so'ragan — ilova taklifni o'zi yuboradi. Yo'q — null.
  AgentSuggestion? get screenConfirm {
    if (mode != AgentUiMode.ask || !ok || steps.isNotEmpty || suggestions.isEmpty) return null;
    for (final s in suggestions) {
      if (confirmPrefixes.any(s.message.startsWith)) return s;
    }
    return suggestions.length == 1 ? suggestions.first : null;
  }

  /// Backend tasdiq taklifi matnining boshi (`session.py` `CONFIRM_PREFIX`).
  static const confirmPrefixes = ['Ekranda ochib ber:', 'Открой на экране:', 'Open on screen:'];

  /// Ekran so'ralgan, lekin sahifa ochadigan qadam yo'q va javobda bitta karta (masalan, bitta mijoz topildi):
  /// ilova o'sha kartani o'zi ochadi. Yo'q — null.
  AgentCard? get soleCard =>
      mode == AgentUiMode.screen && ok && steps.isEmpty && cards.length == 1 ? cards.first : null;

  /// Ekranni boshqaradigan qadamlar bor (faqat `ok` holatda bajariladi).
  bool get drives => ok && steps.isNotEmpty;

  /// Chatda ko'rsatiladigan narsa bor.
  bool get hasContent => cards.isNotEmpty || results.isNotEmpty || suggestions.isNotEmpty;

  /// Ro'yxatda bo'lmagan kartalar (natijalar ro'yxatidagilari takrorlanmasin).
  List<AgentCard> get looseCards {
    if (results.isEmpty) return cards;
    final listed = {
      for (final r in results)
        for (final s in r.sections)
          for (final c in s.items) '${c.kind.name}:${c.id}',
    };
    return [
      for (final c in cards)
        if (!listed.contains('${c.kind.name}:${c.id}')) c,
    ];
  }
}

/// Ekran amali bajarilmagach serverning izohi (`POST /agent/ui/results` → `followup`): chatga yordamchi xabari
/// bo'lib qo'shiladi ("Ekranni ochib bo'lmadi, fayl chatda").
@immutable
class AgentUiFollowup {
  const AgentUiFollowup({this.text = '', this.cards = const []});

  static AgentUiFollowup? fromJson(Object? raw) {
    final j = dict(raw);
    if (j.isEmpty) return null;
    final f = AgentUiFollowup(
      text: str(j['text']).trim(),
      cards: [for (final c in listOf(j['cards']).whereType<Map>()) AgentCard.fromJson(dict(c))]
          .where((c) => c.usable)
          .toList(),
    );
    return f.text.isEmpty && f.cards.isEmpty ? null : f;
  }

  final String text;
  final List<AgentCard> cards;
}

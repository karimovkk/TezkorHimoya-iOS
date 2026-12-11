import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform, immutable, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/config/env.dart';
import 'package:tezkor_himoya_app/core/session/app_user.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import 'agent_ui_screens.dart';

/// Ilova bajara oladigan ekran amallari (`ui.features`). Server bilmaganlarini o'zi tashlaydi.
const agentUiFeatures = ['navigate', 'filters', 'focus', 'cards', 'prefill', 'tour', 'back', 'toast'];

/// `ui` — ilova imkoniyatlari (backend `UiCapabilities`, qat'iy: ortiqcha maydon — 422). [locale] — ilova tili
/// (`uz`, `uz_Cyrl`, `uz_Latn`, `ru`, `en`; server birinchi ikki harfini oladi).
Map<String, Object> agentUiCaps({required SessionState session, required String locale, String? platform}) {
  final role = session.user?.appRole;
  final version = RegExp(r'^[0-9][0-9A-Za-z.\-+]{0,31}$').hasMatch(Env.appVersion) ? Env.appVersion : '1.0.0';
  return {
    'platform': platform ?? (defaultTargetPlatform == TargetPlatform.android ? 'android' : 'ios'),
    'app_version': version,
    'contract': 1,
    if (role == AppRole.advocate) 'role_tree': 'advocate',
    if (role == AppRole.lawyer) 'role_tree': 'lawyer',
    'screens': agentUiScreensFor(session),
    'features': agentUiFeatures,
    'locale': RegExp(r'^[A-Za-z]{2,3}([_\-][A-Za-z0-9]{2,8})?$').hasMatch(locale) ? locale : 'uz',
  };
}

/// Sahifa o'zi aytadigan holat: tanlangan obyekt va faol filtrlar ("shu buyurtma", "bu nima?").
@immutable
class AgentScreenReport {
  const AgentScreenReport({required this.screen, this.selectedType = '', this.selectedId = '', this.filters = const {}});

  final String screen;
  final String selectedType;
  final String selectedId;
  final Map<String, Object> filters;
}

/// Ochiq sahifa o'z holatini shu yerga yozadi (ekrandan chiqqanda — o'chiradi). Agentga faqat hozirgi ekranniki
/// yuboriladi ([agentUiContext]).
final agentScreenReportProvider = NotifierProvider<AgentScreenReports, AgentScreenReport?>(AgentScreenReports.new);

class AgentScreenReports extends Notifier<AgentScreenReport?> {
  @override
  AgentScreenReport? build() => null;

  void report(AgentScreenReport r) => state = r;

  /// Faqat o'zi yozganini o'chiradi (keyingi sahifa allaqachon yozgan bo'lishi mumkin).
  void clear(String screen) {
    if (state?.screen == screen) state = null;
  }

  /// Aynan shu yozuv hali turgan bo'lsa o'chiradi (bir xil ekrandan ikki sahifa — masalan, ichma-ich papkalar —
  /// bir-birinikini o'chirmasin).
  void clearIf(AgentScreenReport? r) {
    if (r != null && identical(state, r)) state = null;
  }
}

/// `ui_context` — advokat hozir nimaga qarab turibdi (backend `UiContext`; noto'g'ri id — 422, shuning uchun
/// tekshirilmagan qiymat yuborilmaydi).
Map<String, Object> agentUiContext({required Uri location, required bool canGoBack, AgentScreenReport? report}) {
  final place = AgentPlace.of(location);
  final own = report != null && report.screen == place.screen && place.screen.isNotEmpty;
  var type = place.selectedType;
  var id = place.selectedId;
  if (own && report.selectedId.isNotEmpty && AgentPlace.validId(report.selectedId)) {
    type = report.selectedType;
    id = report.selectedId;
  }
  const types = {'file', 'folder', 'client', 'order', 'task', 'case', 'room', 'doc_request', 'event', 'notification', 'meeting'};
  final filters = <String, Object>{};
  if (own) {
    for (final e in report.filters.entries) {
      if (filters.length >= 16) break;
      final key = e.key.trim();
      if (key.isEmpty || key.length > 32) continue;
      final v = e.value;
      if (v is bool || v is int) {
        filters[key] = v;
      } else {
        final text = '$v'.trim();
        if (text.isEmpty) continue;
        filters[key] = text.length > 64 ? text.substring(0, 64) : text;
      }
    }
  }
  final hasSelection = id.isNotEmpty && types.contains(type);
  return {
    if (place.screen.isNotEmpty) 'current_screen': place.screen,
    if (hasSelection) 'selected': {'type': type, 'id': id},
    if (filters.isNotEmpty) 'filters': filters,
    if (place.folderId.isNotEmpty) 'open_folder_id': place.folderId,
    if (hasSelection && type == 'order') 'order_id': id,
    if (hasSelection && type == 'client') 'client_id': id,
    if (hasSelection && type == 'case') 'case_id': id,
    if (hasSelection && type == 'task') 'task_id': id,
    if (hasSelection && type == 'file') 'file_id': id,
    'can_go_back': canGoBack,
  };
}

/// Agent yoritmoqchi bo'lgan qator topildimi — sahifa aytadi, ijrochi kutadi (topilmasa server `target_not_found`
/// bilan xabardor qilinadi va chatga izoh tushadi).
class AgentFocusHub {
  final _reports = StreamController<({String id, bool found})>.broadcast();

  /// Kutilayotgan id'lar: sahifa faqat ular haqida "topilmadi" xabarini ko'rsatadi (oddiy havoladagi focus jim).
  final _awaited = <String>{};

  bool awaited(String id) => _awaited.contains(id);

  /// Sahifa: [id] qatori ekranda topildi yoki yo'q. Hub yopilgandan keyin (hisobdan chiqildi) kelgan kech xabar — jim.
  void report(String id, {required bool found}) {
    if (id.isEmpty || _reports.isClosed) return;
    _reports.add((id: id, found: found));
  }

  /// Ijrochi: [id] haqida xabar kutadi; vaqt tugasa — null (sahifa javob bermadi).
  Future<bool?> wait(String id, {Duration within = const Duration(seconds: 8)}) async {
    _awaited.add(id);
    try {
      final r = await _reports.stream.firstWhere((r) => r.id == id).timeout(within);
      return r.found;
    } on TimeoutException {
      return null;
    } on StateError {
      return null;
    } finally {
      _awaited.remove(id);
    }
  }

  void dispose() => _reports.close();
}

final agentFocusHubProvider = Provider<AgentFocusHub>((ref) {
  final hub = AgentFocusHub();
  ref.onDispose(hub.dispose);
  return hub;
});

/// Agent tayyorlagan forma (`prefill`): sahifa uni BIR marta oladi, maydonlarni to'ldiradi, "Agent tayyorladi,
/// tekshirib saqlang" deydi va HECH QACHON o'zi saqlamaydi.
@immutable
class AgentPrefill {
  const AgentPrefill({required this.form, this.fields = const {}, this.runId = '', this.actionId = ''});

  /// `task`, `reminder`, `client_message`, `document_request`.
  final String form;
  final Map<String, String> fields;
  final String runId;
  final String actionId;

  String field(String key) => (fields[key] ?? '').trim();

  /// Forma maydonlarni olgani haqidagi xabar kaliti ([AgentFocusHub]).
  String get hubKey => keyOf(actionId);
  static String keyOf(String actionId) => 'prefill:$actionId';
}

/// Forma agent tayyorlagan maydonlarni oladi: qurilish paytida faqat o'qiladi ([peek]), keyingi kadrda — olinadi
/// (navbatdan o'chadi) va ijrochiga "forma ochildi" deyiladi. Bir marta.
AgentPrefill? agentPrefillPeek(WidgetRef ref, String form) {
  final p = ref.read(agentPrefillProvider);
  if (p == null || p.form != form) return null;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final notifier = ref.read(agentPrefillProvider.notifier);
    if (identical(ref.read(agentPrefillProvider), p)) notifier.take(form);
    ref.read(agentFocusHubProvider).report(p.hubKey, found: true);
  });
  return p;
}

final agentPrefillProvider = NotifierProvider<AgentPrefills, AgentPrefill?>(AgentPrefills.new);

class AgentPrefills extends Notifier<AgentPrefill?> {
  @override
  AgentPrefill? build() {
    ref.watch(sessionProvider.select((s) => s.user?.id));
    return null;
  }

  void put(AgentPrefill p) => state = p;

  /// [form] uchun kutayotgan forma (bir marta: olingach o'chadi).
  AgentPrefill? take(String form) {
    final p = state;
    if (p == null || p.form != form) return null;
    state = null;
    return p;
  }

  /// Forma ochilmasdan qoldi — keyingi sahifaga o'tib ketmasin.
  void drop() => state = null;
}

/// Yo'riqnoma (`tour`) yoritadigan joylar: vidjet o'z nomini (web `data-ai-id` bilan bir xil) shu yerga yozadi.
abstract final class AgentTargets {
  static final _keys = <String, List<GlobalKey>>{};

  static void register(String id, GlobalKey key) => (_keys[id] ??= []).add(key);

  static void unregister(String id, GlobalKey key) {
    final list = _keys[id];
    if (list == null) return;
    list.remove(key);
    if (list.isEmpty) _keys.remove(id);
  }

  /// Ekranda ko'rinib turgan oxirgi ro'yxatdan o'tgan joy (bir nechta bo'lsa — eng yangisi).
  static BuildContext? contextOf(String id) {
    final list = _keys[id];
    if (list == null) return null;
    for (final k in list.reversed) {
      final c = k.currentContext;
      if (c != null && c.mounted) return c;
    }
    return null;
  }

  @visibleForTesting
  static void reset() => _keys.clear();
}

/// [id] nomli yo'riqnoma joyi (`advocate.tasks.add`…): bolasi o'zgarmaydi.
class AgentTarget extends StatefulWidget {
  const AgentTarget({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  State<AgentTarget> createState() => _AgentTargetState();
}

class _AgentTargetState extends State<AgentTarget> {
  final _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    AgentTargets.register(widget.id, _key);
  }

  @override
  void didUpdateWidget(AgentTarget old) {
    super.didUpdateWidget(old);
    if (old.id == widget.id) return;
    AgentTargets.unregister(old.id, _key);
    AgentTargets.register(widget.id, _key);
  }

  @override
  void dispose() {
    AgentTargets.unregister(widget.id, _key);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(key: _key, child: widget.child);
}

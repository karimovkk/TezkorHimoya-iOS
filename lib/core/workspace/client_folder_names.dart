/// Mijoz papkalari — nomlar va moslik qoidalari (sof funksiyalar, Flutter'siz
/// sinovdan o'tadi).
///
/// "Fayllarim"da eng yuqori darajada «Mijozlar» papkasi, ichida har mijozga
/// bitta papka: `<Ism Familiya> · <ID>` (2026-11-24, egasi: "yangi mijoz
/// tushsa, Fayllarim ichida «Mijozlar» papkasida o'sha mijoz ismi va ID'si
/// bilan papka ochilsin"). Papka nomi — server ma'lumoti (web va boshqa
/// telefonlar ham ko'radi), shuning uchun ilova tiliga bog'liq emas.
library;

import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/utils/person_name.dart';
import 'package:tezkor_himoya_app/core/utils/uz_translit.dart';

/// Papka egasi bo'lgan mijoz (`/lawyers/me/clients` qatori yoki mijoz kartasi).
@immutable
class ClientFolderTarget {
  const ClientFolderTarget({required this.id, required this.name, this.userId = '', this.code = ''});

  /// Mijozlar bazasidagi id (karta yo'li `/s/clients/<id>`).
  final String id;

  /// Ism (oxiridagi ID bo'lagisiz); bo'sh bo'lishi mumkin.
  final String name;

  /// Platforma foydalanuvchisi id'si ('' — qo'lda qo'shilgan mijoz).
  final String userId;

  /// Tezkor Himoya ID'si (`lexgo_id` / `public_id`); '' — server bermagan.
  final String code;

  /// Xotiradagi kalit (bir mijoz — bitta papka).
  String get key => id;

  /// Papka nomidagi ID: Tezkor Himoya ID'si, bo'lmasa qisqa id (web kabi —
  /// id ning boshidagi 8 belgi).
  String get label => code.isNotEmpty ? code : ClientFolderNames.shortId(userId.isNotEmpty ? userId : id);

  /// Yaratiladigan papka nomi: "Karimova Dilfuza · TH-200118".
  String get folderName => ClientFolderNames.folderName(name, label);

  /// Mavjud papkani taniydigan bo'laklar (kichik harflarda, lotinda): ID,
  /// qisqa id va to'liq id — server keyin `lexgo_id` bera boshlasa ham
  /// avvalgi (qisqa id li) papka takror yaratilmaydi.
  Set<String> get tokens => {
    for (final t in [code, ClientFolderNames.shortId(userId), ClientFolderNames.shortId(id), userId, id])
      if (t.trim().isNotEmpty) ClientFolderNames.norm(t),
  };

  /// `GET /lawyers/me/clients` qatori (web `getLawyerClients` shakli). Id siz — null.
  static ClientFolderTarget? fromRow(Map<String, dynamic> j) {
    final inner = dict(j['client']);
    final id = str(pick(j, const ['id', 'client_id', 'user_id', 'client_user_id']) ?? inner['id']).trim();
    if (id.isEmpty) return null;
    final type = str(pick(j, const ['type', 'client_type', 'source']) ?? inner['type']).trim().toLowerCase();
    final manual = type == 'manual' || (type.isEmpty && j['is_manual'] == true);
    return ClientFolderTarget(
      id: id,
      name: personName(
        str(pick(j, const ['name', 'full_name', 'client_name']) ?? pick(inner, const ['name', 'full_name'])),
      ),
      userId: manual ? '' : str(pick(j, const ['user_id', 'client_user_id']) ?? id).trim(),
      code: str(
        pick(j, const ['lexgo_id', 'public_id', 'client_lexgo_id']) ?? pick(inner, const ['lexgo_id', 'public_id']),
      ).trim(),
    );
  }

  /// Ro'yxat (`items`, `data`, `clients` yoki massiv): id siz qatorlar
  /// tashlanadi, takrorlanganlari bir marta.
  static List<ClientFolderTarget> rowsOf(Object? body) {
    final seen = <String>{};
    return [
      for (final row in listFrom(body, const ['items', 'data', 'clients']).whereType<Map>())
        if (fromRow(dict(row)) case final t? when seen.add(t.key)) t,
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is ClientFolderTarget &&
      other.id == id &&
      other.name == name &&
      other.userId == userId &&
      other.code == code;

  @override
  int get hashCode => Object.hash(id, name, userId, code);
}

/// Daraxtdagi papka (`GET /workspace/tree` → `folders[]`): faqat moslik
/// uchun kerakli maydonlar. [clientId] — server papkani mijozga bog'lasa
/// (hozir bermaydi; berilsa — nomdan ustun).
typedef ClientFolderRef = ({String id, String name, String parentId, String clientId});

/// Papka nomlari va moslik.
abstract final class ClientFolderNames {
  /// «Mijozlar» — eng yuqori darajadagi umumiy papka nomi (o'zgarmaydi).
  static const root = 'Mijozlar';

  /// Umumiy papkaning boshqa nomlari: Tezkor Himoya qo'ng'iroq yozuvlarini «Fayllarim → Mijozlarim → mijoz» ga
  /// qo'yadi (MD 2026-12-03 §3) — u ham o'sha papka, ikkinchisi yaratilmaydi.
  static const rootAliases = ['Mijozlarim'];

  /// Ismi yo'q mijoz papkasi: `Mijoz · <ID>`.
  static const unnamed = 'Mijoz';

  /// Ism va ID orasidagi ajratgich.
  static const sep = ' · ';

  /// Papka nomi uzunligi chegarasi (Fayllarimdagi nomlar bilan bir xil).
  static const maxLength = 120;

  /// Nom: boshqaruv belgilari va `/ \` olib tashlanadi, bo'shliqlar yig'iladi.
  static String clean(String raw) =>
      raw.replaceAll(RegExp(r'[\u0000-\u001F\u007F/\\]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

  /// Qisqa id: harf va raqamlardan birinchi 8 tasi, katta harflarda
  /// (`3f2a9c1e-…` → `3F2A9C1E`); bo'sh — ''.
  static String shortId(String id) {
    final s = id.replaceAll(RegExp('[^A-Za-z0-9]'), '');
    return (s.length > 8 ? s.substring(0, 8) : s).toUpperCase();
  }

  /// `<Ism> · <ID>` (ism bo'lmasa — `Mijoz · <ID>`); [maxLength] dan
  /// oshsa ism qisqartiriladi, ID doim to'liq qoladi.
  static String folderName(String name, String label) {
    final id = clean(label);
    var person = clean(name);
    if (person.isEmpty) person = unnamed;
    if (id.isEmpty) return person.length > maxLength ? person.substring(0, maxLength).trim() : person;
    final room = maxLength - sep.length - id.length;
    if (room < 1) return id.length > maxLength ? id.substring(0, maxLength) : id;
    if (person.length > room) person = person.substring(0, room).trim();
    return '$person$sep$id';
  }

  /// Solishtirish uchun ko'rinish: lotin yozuvida, kichik harflarda, tutuq
  /// belgilari va bo'shliqlar bir xil.
  static String norm(String s) =>
      UzTranslit.cyrToLat(s.trim().replaceAll(RegExp('[‘’ʻʼ`´]'), "'")).toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// Faqat ism bo'yicha solishtirish kaliti ('' — ism yo'q): Tezkor Himoya qo'ng'iroq yozuvi uchun ochgan
  /// papka nomi — mijozning ismi, ID siz (MD 2026-12-03 §3).
  static String nameKey(String name) => norm(clean(name));

  /// «Mijozlar» (yoki «Mijozlarim») papkasining nomimi (kirill yozuvida yozilgan bo'lsa ham).
  static bool isRoot(String name) {
    final n = norm(name);
    return n == norm(root) || rootAliases.any((a) => n == norm(a));
  }

  /// [folder] nomi [t] mijozning papkasimi: kutilgan nomning o'zi, `· <ID>`
  /// bilan tugaydi yoki ichida uzun ID bo'lagi bor (≥ 6 belgi — tasodifiy
  /// moslik bo'lmasin).
  static bool matches(String folder, ClientFolderTarget t) {
    final n = norm(folder);
    if (n.isEmpty) return false;
    if (n == norm(t.folderName)) return true;
    for (final token in t.tokens) {
      if (n.endsWith(norm('$sep$token'))) return true;
      if (token.length >= 6 && n.contains(token)) return true;
    }
    return false;
  }

  /// `GET /workspace/tree` (yoki `{data: {...}}`) dagi papkalar: o'chirilgan
  /// va id siz yozuvlar tashlanadi.
  static List<ClientFolderRef> foldersOf(Object? body) {
    final d = dict(body);
    final data = d['folders'] == null && d['data'] is Map ? dict(d['data']) : d;
    return [
      for (final f in listOf(data['folders']).whereType<Map>().map(dict))
        if (str(f['id']).trim().isNotEmpty && str(f['status']).trim().toLowerCase() != 'deleted')
          (
            id: str(f['id']).trim(),
            name: str(pick(f, const ['name', 'title'])).trim(),
            parentId: str(f['parent_id']).trim(),
            clientId: str(pick(f, const ['client_id', 'client_user_id'])).trim(),
          ),
    ];
  }

  /// `GET /workspace/tree` (yoki `{data: {...}}`) dagi qo'ng'iroq yozuvlari: papka id → yozuvdagi mijozning
  /// platforma id'si (`files[].call_recording.client_user_id` — backend `entry_summary`; zaxira `client_id`,
  /// `client.id`). O'chirilgan, papkasiz yoki mijozi aytilmagan yozuvlar tashlanadi.
  static Map<String, Set<String>> recordingClientsOf(Object? body) {
    final d = dict(body);
    final data = d['files'] == null && d['data'] is Map ? dict(d['data']) : d;
    final out = <String, Set<String>>{};
    for (final f in listOf(data['files']).whereType<Map>().map(dict)) {
      if (str(f['status']).trim().toLowerCase() == 'deleted') continue;
      final rec = dict(f['call_recording']);
      final folder = str(f['folder_id']).trim();
      final client = str(pick(rec, const ['client_user_id', 'client_id']) ?? pick(dict(rec['client']), const ['id']))
          .trim();
      if (folder.isNotEmpty && client.isNotEmpty) (out[folder] ??= <String>{}).add(client);
    }
    return out;
  }

  /// Yaratilgan papka javobidagi id (`{…}` yoki `{folder: {…}}`); '' — yo'q.
  static String createdId(Object? body) {
    final d = dict(body);
    final inner = dict(d['folder']);
    return str(pick(inner.isNotEmpty ? inner : d, const ['id', 'folder_id'])).trim();
  }
}

/// Telefonda saqlanadigan yozuv (bir advokat uchun): «Mijozlar» papkasi va
/// mijoz → papka. Kalitlar — mijoz id'sining xeshi (asl id saqlanmaydi):
/// foydalanuvchi papka nomini o'zgartirsa ham u tanilib turadi, o'chirsa —
/// qayta yaratilmaydi.
@immutable
class ClientFolderRecord {
  const ClientFolderRecord({this.rootId = '', this.clients = const {}});

  static const empty = ClientFolderRecord();

  final String rootId;

  /// Mijoz xeshi ([ClientFolderMemoryKeys.client]) → papka id.
  final Map<String, String> clients;

  bool get isEmpty => rootId.isEmpty && clients.isEmpty;

  ClientFolderRecord copyWith({String? rootId, Map<String, String>? clients}) =>
      ClientFolderRecord(rootId: rootId ?? this.rootId, clients: clients ?? this.clients);

  Map<String, dynamic> toJson() => {'root': rootId, 'clients': clients};

  factory ClientFolderRecord.fromJson(Object? v) {
    final d = dict(v);
    return ClientFolderRecord(
      rootId: str(d['root']).trim(),
      clients: {
        for (final e in dict(d['clients']).entries)
          if (e.key.isNotEmpty && str(e.value).trim().isNotEmpty) e.key: str(e.value).trim(),
      },
    );
  }
}

/// Bir yurishning rejasi ([ClientFolderPlan.of]): qaysi mijozning papkasi
/// bor, qaysiniki foydalanuvchi o'chirgan (qayta yaratilmaydi) va qaysiniki
/// yaratiladi.
@immutable
class ClientFolderPlan {
  const ClientFolderPlan({
    required this.rootId,
    required this.found,
    required this.gone,
    required this.missing,
    required this.roots,
    this.named = const {},
    this.unsure = const {},
  });

  /// Yangi papkalar qo'yiladigan «Mijozlar» ('' — hali yo'q, yaratiladi).
  final String rootId;

  /// Mijoz kaliti → mavjud papka id.
  final Map<String, String> found;

  /// Esdagi papkasi daraxtda yo'q mijozlar (foydalanuvchi o'chirgan).
  final Set<String> gone;

  /// Papkasi yo'q mijozlar (yaratiladi).
  final List<ClientFolderTarget> missing;

  /// Daraxtdagi hamma «Mijozlar» papkalari (eng yuqori darajada).
  final Set<String> roots;

  /// [found] ichida faqat ismning yagonaligi bilan topilganlar (qo'ng'iroq yozuvi dalilisiz; mijoz kaliti) —
  /// shu ismli boshqa mijoz yo'qligi butun mijozlar ro'yxati bilan tekshirilishi kerak ([_byName]).
  final Set<String> named;

  /// Yozuvlar noma'lum ([ClientFolderPlan.of] ga `recordings: null` — daraxt sahifadan kelgan) bo'lgani uchun
  /// ism bilan tekshirilmagan mijozlar (kalit; «Mijozlar» ichida shu ismli papka bor): papka yaratishdan oldin
  /// daraxtni yozuvlari bilan o'qib, reja qayta tuziladi — aks holda server papkasining yoniga ikkinchisi ochilardi.
  final Set<String> unsure;

  /// [named] siz (ular na topilgan, na yaratiladigan — keyingi yurishga qoladi).
  ClientFolderPlan withoutNamed() => ClientFolderPlan(
    rootId: rootId,
    found: {
      for (final e in found.entries)
        if (!named.contains(e.key)) e.key: e.value,
    },
    gone: gone,
    missing: missing,
    roots: roots,
    unsure: unsure,
  );

  /// [targets] ni daraxt ([folders]) va xotira ([record]) bilan solishtiradi.
  /// [hash] — mijoz kalitining xotiradagi ko'rinishi.
  ///
  /// Faqat ism bilan nomlangan papka (Tezkor Himoya qo'ng'iroq yozuvlarini «Mijozlarim → mijoz ismi» ga qo'yadi,
  /// MD 2026-12-03 §3) — ID bo'yicha topilmagan mijozga, oxirida va faqat bir ma'noli bo'lsa ([_byName]).
  /// [peers] — rejada yo'q, lekin ma'lum boshqa mijozlar (bir xil ismni aniqlash uchun); [recordings] — papkadagi
  /// qo'ng'iroq yozuvlarining mijozlari ([ClientFolderNames.recordingClientsOf]); null — noma'lum (daraxt sahifadan
  /// kelgan, faqat papkalar): ism bilan hech narsa olinmaydi, bunday mijozlar [ClientFolderPlan.unsure] da.
  static ClientFolderPlan of(
    List<ClientFolderTarget> targets,
    List<ClientFolderRef> folders,
    ClientFolderRecord record, {
    required String Function(String key) hash,
    Iterable<ClientFolderTarget> peers = const [],
    Map<String, Set<String>>? recordings = const {},
  }) {
    final byId = {for (final f in folders) f.id: f};
    bool top(ClientFolderRef f) => f.parentId.isEmpty || f.parentId == f.id || !byId.containsKey(f.parentId);
    final roots = {
      for (final f in folders)
        if (top(f) && ClientFolderNames.isRoot(f.name)) f.id,
    };
    // Esdagi «Mijozlar» (nomi o'zgartirilgan bo'lsa ham) — birinchi.
    final rootId = byId.containsKey(record.rootId) ? record.rootId : (roots.isEmpty ? '' : roots.first);
    final parents = {...roots, if (rootId.isNotEmpty) rootId};
    final found = <String, String>{};
    final gone = <String>{};
    final missing = <ClientFolderTarget>[];
    final used = <String>{};
    // ID bo'yicha topilmaganlar (4-qadamga).
    final rest = <ClientFolderTarget>[];
    for (final t in targets) {
      // 1) Server papkani mijozga bog'lagan.
      final tagged = folders.where(
        (f) => f.clientId.isNotEmpty && (f.clientId == t.id || (t.userId.isNotEmpty && f.clientId == t.userId)),
      );
      if (tagged.isNotEmpty) {
        found[t.key] = tagged.first.id;
        used.add(tagged.first.id);
        continue;
      }
      // 2) Xotirada bor: daraxtda bo'lsa — o'sha (nomi o'zgargan bo'lsa ham), yo'q — o'chirilgan.
      final remembered = record.clients[hash(t.key)];
      if (remembered != null) {
        if (byId.containsKey(remembered)) {
          found[t.key] = remembered;
          used.add(remembered);
        } else {
          gone.add(t.key);
        }
        continue;
      }
      // 3) «Mijozlar» ichida nomi bo'yicha.
      final named = folders.where(
        (f) => parents.contains(f.parentId) && !used.contains(f.id) && ClientFolderNames.matches(f.name, t),
      );
      if (named.isNotEmpty) {
        found[t.key] = named.first.id;
        used.add(named.first.id);
        continue;
      }
      rest.add(t);
    }
    // 4) Faqat ism bilan — hamma ID mosligidan keyin (ID bilan topilgan papka ism bilan olinmaydi). Xotirada
    // boshqa mijozga bog'langan yoki server bog'lagan papka — boshqa mijozniki.
    final claimed = record.clients.values.toSet();
    final (byName, unique, unsure) = _byName(
      rest,
      everyone: {for (final t in peers) t.key: t, for (final t in targets) t.key: t}.values,
      candidates: [
        for (final f in folders)
          if (parents.contains(f.parentId) && !used.contains(f.id) && f.clientId.isEmpty && !claimed.contains(f.id)) f,
      ],
      recordings: recordings,
    );
    for (final t in rest) {
      if (byName[t.key] case final id?) {
        found[t.key] = id;
      } else {
        missing.add(t);
      }
    }
    return ClientFolderPlan(
      rootId: rootId,
      found: found,
      gone: gone,
      missing: missing,
      roots: roots,
      named: unique,
      unsure: unsure,
    );
  }

  /// Faqat ism bilan nomlangan papka (mijoz kaliti → papka id), ulardan qaysilari faqat ismning yagonaligi bilan
  /// olingani va qaysilari yozuvlar noma'lumligi uchun tekshirilmagani. Backend bu papkalarni mijozga bog'lagan
  /// holda chiqarmaydi (`WorkspaceFolderOut` da `client_user_id` yo'q), shuning uchun papkaning o'zi dalil bo'lishi
  /// kerak (2026-12-04 tekshiruvi: ro'yxatda yo'q ismdoshning papkasi mijozga bog'lanib, uning hujjatlari o'sha
  /// papkaga tushardi):
  ///
  /// - papkada qo'ng'iroq yozuvlari bor va hammasi shu mijozniki — o'sha (ismdoshi bo'lsa ham);
  /// - papkada boshqa birovning yozuvi bor (ro'yxatda yo'q odamniki ham) — hech kimga berilmaydi;
  /// - papkada yozuv yo'q — faqat bir ma'noli bo'lsa: shu ismli mijoz bitta ([everyone] ichida) va shu ismli papka
  ///   bitta. Ikkilansa — taxmin qilinmaydi: mijozga yangi papka ochiladi.
  ///
  /// [recordings] null (noma'lum) — ism bilan hech narsa olinmaydi; shu ismli papkasi bor mijozlar — uchinchi
  /// to'plamda (daraxt yozuvlari bilan qayta o'qiladi).
  static (Map<String, String>, Set<String>, Set<String>) _byName(
    List<ClientFolderTarget> rest, {
    required Iterable<ClientFolderTarget> everyone,
    required List<ClientFolderRef> candidates,
    required Map<String, Set<String>>? recordings,
  }) {
    if (rest.isEmpty || candidates.isEmpty) return (const {}, const {}, const {});
    if (recordings == null) {
      final keys = {for (final f in candidates) ClientFolderNames.nameKey(f.name)}..remove('');
      return (
        const {},
        const {},
        {
          for (final t in rest)
            if (keys.contains(ClientFolderNames.nameKey(t.name))) t.key,
        },
      );
    }
    Set<String> idsOf(ClientFolderTarget t) => {
      for (final id in [t.id, t.userId])
        if (id.isNotEmpty) id,
    };
    Set<String> ownersOf(ClientFolderRef f) => recordings[f.id] ?? const <String>{};
    final namesakes = <String, int>{};
    for (final t in everyone) {
      final k = ClientFolderNames.nameKey(t.name);
      if (k.isNotEmpty) namesakes[k] = (namesakes[k] ?? 0) + 1;
    }
    final out = <String, String>{};
    final unique = <String>{};
    for (final t in rest) {
      final key = ClientFolderNames.nameKey(t.name);
      if (key.isEmpty) continue;
      final mine = idsOf(t);
      final same = [
        for (final f in candidates)
          if (!out.containsValue(f.id) && ClientFolderNames.nameKey(f.name) == key) f,
      ];
      final own = same.where((f) => ownersOf(f).isNotEmpty && ownersOf(f).every(mine.contains));
      if (own.isNotEmpty) {
        out[t.key] = own.first.id;
      } else if (namesakes[key] == 1 && same.length == 1 && ownersOf(same.single).isEmpty) {
        out[t.key] = same.single.id;
        unique.add(t.key);
      }
    }
    return (out, unique, const <String>{});
  }
}

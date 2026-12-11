import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

/// «Faoliyat jurnali» yozuvi (2026-12-03 MD §4.2): sarlavha va izoh backend matni (o'zgartirilmaydi), bo'lim
/// kaliti va nomi, obyekt, kim qilgani, o'zgarishlar ("Nom: avval → keyin"), qurilma, natija, mahalliy vaqt.
/// IP hech qachon kelmaydi.
class ActivityRecord {
  const ActivityRecord({
    required this.id,
    required this.action,
    required this.title,
    required this.description,
    required this.section,
    required this.sectionLabel,
    required this.objectType,
    required this.objectId,
    required this.objectLabel,
    required this.objectTypeLabel,
    required this.subjectName,
    required this.subjectRole,
    required this.changes,
    required this.device,
    required this.outcome,
    required this.outcomeLabel,
    required this.createdAt,
    required this.createdLocal,
  });

  final String id;
  final String action;
  final String title;
  final String description;

  /// Bo'lim kaliti (`buyurtmalar`) va nomi (`Buyurtmalar`).
  final String section;
  final String sectionLabel;
  final String objectType;
  final String objectId;
  final String objectLabel;
  final String objectTypeLabel;

  /// Kim bilan (masalan, mijoz): ism va rol nomi.
  final String subjectName;
  final String subjectRole;
  final List<({String label, String before, String after})> changes;
  final String device;
  final String outcome;
  final String outcomeLabel;
  final DateTime? createdAt;
  final String createdLocal;

  bool get failed => const {'failure', 'failed', 'error', 'denied'}.contains(outcome.toLowerCase());

  static String _plain(Object? v) {
    if (v == null) return '';
    if (v is bool) return v ? '✓' : '—';
    if (v is List) return v.map(_plain).where((s) => s.isNotEmpty).join(', ');
    if (v is Map) return v.entries.map((e) => '${e.key}: ${_plain(e.value)}').join(', ');
    return v.toString().replaceAll(RegExp(r'<[^>]*>'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  factory ActivityRecord.fromJson(Object? v) {
    final d = dict(v);
    final o = dict(d['object']);
    final s = dict(d['subject']);
    final dev = d['device'];
    final device = dev is Map
        ? [str(dev['name']).trim(), str(dev['type_label']).trim()].where((x) => x.isNotEmpty).join(' · ')
        : str(dev ?? d['device_name']).trim();
    return ActivityRecord(
      id: str(d['id']).trim(),
      action: str(d['action']).trim(),
      title: str(d['title']).trim(),
      description: str(d['description']).trim(),
      section: str(d['section']).trim(),
      sectionLabel: str(d['section_label'] ?? d['detail']).trim(),
      objectType: str(o['type']).trim(),
      objectId: str(o['id']).trim(),
      objectLabel: str(o['label']).trim(),
      objectTypeLabel: str(o['type_label']).trim(),
      subjectName: str(s['name']).trim(),
      subjectRole: str(s['role_label']).trim(),
      changes: [
        for (final c in listOf(d['changes']))
          if (dict(c) case final m when m.isNotEmpty)
            (label: str(m['label'] ?? m['field']).trim(), before: _plain(m['before']), after: _plain(m['after'])),
      ],
      device: device,
      outcome: str(d['outcome']).trim(),
      outcomeLabel: str(d['outcome_label']).trim(),
      createdAt: dateOf(d['created_at']),
      createdLocal: str(d['created_at_local']).trim(),
    );
  }
}

/// Jurnal sahifasi (`has_more`, `next_offset`).
class ActivityPage {
  const ActivityPage({required this.items, required this.hasMore, required this.nextOffset});

  final List<ActivityRecord> items;
  final bool hasMore;
  final int nextOffset;

  factory ActivityPage.fromJson(Object? v, {required int offset}) {
    final d = dict(v);
    final items = [
      for (final x in listFrom(v, const ['items', 'data'])) ActivityRecord.fromJson(x),
    ];
    final next = intOf(d['next_offset']);
    return ActivityPage(
      items: items,
      hasMore: d['has_more'] == true && items.isNotEmpty,
      nextOffset: next > offset ? next : offset + items.length,
    );
  }
}

/// Bo'lim filtri (`/users/me/activity/sections`).
typedef ActivitySection = ({String key, String label, int count});

/// Jurnal manbasi: o'zim yoki tashkilot egasi uchun a'zo (`/organizations/{org}/members/{user}/activity`).
class ActivityScope {
  const ActivityScope.me() : base = '/users/me/activity';
  const ActivityScope.member(String orgId, String userId) : base = '/organizations/$orgId/members/$userId/activity';

  final String base;
}

class ActivityJournalRepository {
  const ActivityJournalRepository(this._api);

  final ApiClient _api;

  static const pageSize = 50;

  Map<String, dynamic> _filters(String section) => {if (section.isNotEmpty) 'section': section};

  Future<ActivityPage> page(ActivityScope scope, {String section = '', int offset = 0}) async => ActivityPage.fromJson(
    await _api.get(scope.base, query: {..._filters(section), 'limit': pageSize, 'offset': offset}),
    offset: offset,
  );

  /// Bo'limlar va jami son; o'qib bo'lmasa — bo'sh (faqat «Hammasi»).
  Future<({List<ActivitySection> items, int total})> sections() async {
    final d = await _api.get('/users/me/activity/sections');
    final items = <ActivitySection>[
      for (final x in listFrom(d, const ['items']))
        if (dict(x) case final m when str(m['key']).trim().isNotEmpty)
          (key: str(m['key']).trim(), label: str(m['label']).trim(), count: intOf(m['count'])),
    ];
    return (items: items, total: intOf(dict(d)['total']));
  }

  /// Bitta obyekt tarixi (eskisidan yangisiga).
  Future<List<ActivityRecord>> objectHistory(String type, String id) async {
    final d = await _api.get('/users/me/activity/objects/${Uri.encodeComponent(type)}/${Uri.encodeComponent(id)}');
    return [
      for (final x in listFrom(d, const ['items', 'data'])) ActivityRecord.fromJson(x),
    ];
  }

  /// Excel (shu filtrlar bilan) — Bearer bilan.
  Future<DownloadedFile> export(ActivityScope scope, {String section = ''}) =>
      _api.download('${scope.base}/export.xlsx', query: _filters(section));
}

final activityJournalRepositoryProvider = Provider<ActivityJournalRepository>(
  (ref) => ActivityJournalRepository(ref.watch(apiClientProvider)),
);

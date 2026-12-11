import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/recording/rec_meta_text.dart';
import 'package:tezkor_himoya_app/core/activity/activity_journal.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/file_opener.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/capsule_filter_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart' show FormHeadCard;
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

/// «Faoliyat jurnali» sahifasini ochadi (ildiz navigatorida; 2026-12-03 MD §4). [scope] — o'zim yoki tashkilot a'zosi.
Future<void> openActivityJournal(
  BuildContext context, {
  ActivityScope scope = const ActivityScope.me(),
  String title = '',
}) => Navigator.of(context, rootNavigator: true).push(
  MaterialPageRoute<void>(
    builder: (_) => ActivityJournalScreen(scope: scope, title: title),
  ),
);

/// Bitta obyekt tarixi («Tarix»: buyurtma, fayl, xizmat) — `GET /users/me/activity/objects/{type}/{id}`.
Future<void> openObjectHistory(BuildContext context, {required String type, required String id, String label = ''}) =>
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => ObjectHistoryScreen(type: type, id: id, label: label),
      ),
    );

/// «Faoliyat jurnali»: tepada bo'lim kapsulalari («Hammasi» birinchi va tanlangan, sonlari bilan), yozuvlar
/// (sarlavha va izoh — backend matni, o'zgarishlar "Nom: avval → keyin", vaqt, qurilma, kim bilan), oxirida
/// «Yana ko'rsatish». Sarlavhada «Excel yuklab olish» — shu filtr bilan.
class ActivityJournalScreen extends ConsumerStatefulWidget {
  const ActivityJournalScreen({super.key, this.scope = const ActivityScope.me(), this.title = ''});

  final ActivityScope scope;
  final String title;

  @override
  ConsumerState<ActivityJournalScreen> createState() => _ActivityJournalScreenState();
}

class _ActivityJournalScreenState extends ConsumerState<ActivityJournalScreen> {
  String _section = '';
  List<ActivitySection> _sections = const [];
  int _total = 0;
  List<ActivityRecord> _items = const [];
  bool _hasMore = false;
  int _next = 0;
  bool _loading = true;
  bool _more = false;
  bool _exporting = false;
  Object? _error;
  int _seq = 0;

  ActivityJournalRepository get _repo => ref.read(activityJournalRepositoryProvider);

  bool get _me => widget.scope.base == const ActivityScope.me().base;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    if (_me) unawaited(_loadSections());
  }

  Future<void> _loadSections() async {
    try {
      final s = await _repo.sections();
      if (!mounted) return;
      setState(() {
        _sections = s.items;
        _total = s.total;
      });
    } catch (_) {
      // Bo'limlar o'qilmasa — faqat «Hammasi».
    }
  }

  Future<void> _load() async {
    final seq = ++_seq;
    setState(() {
      _loading = true;
      _error = null;
      _more = false;
    });
    try {
      final p = await _repo.page(widget.scope, section: _section);
      if (!mounted || seq != _seq) return;
      setState(() {
        _items = p.items;
        _hasMore = p.hasMore;
        _next = p.nextOffset;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_more || !_hasMore) return;
    final seq = _seq;
    setState(() => _more = true);
    try {
      final p = await _repo.page(widget.scope, section: _section, offset: _next);
      if (!mounted || seq != _seq) return;
      // Sahifalar orasida yangi yozuv qo'shilsa, siljish takror beradi — id bo'yicha bir marta.
      final seen = {for (final x in _items) x.id};
      setState(() {
        _items = [
          ..._items,
          for (final x in p.items)
            if (x.id.isEmpty || seen.add(x.id)) x,
        ];
        _hasMore = p.hasMore;
        _next = p.nextOffset;
      });
    } catch (e) {
      if (mounted && seq == _seq) showErrorSnack(context, e);
    } finally {
      // Filtr almashgan bo'lsa — yangi ro'yxatning «Yana ko'rsatish» holatiga tegilmaydi.
      if (mounted && seq == _seq) setState(() => _more = false);
    }
  }

  Future<void> _export() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final f = await _repo.export(widget.scope, section: _section);
      if (mounted) await FileOpener.share(f, fallbackName: 'faoliyat_jurnali.xlsx');
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _pick(String key) {
    if (key == _section) return;
    setState(() => _section = key);
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottom = 24 + MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title.isNotEmpty ? widget.title : l.activityJournalTitle),
        actions: [
          IconButton(
            key: const ValueKey('activity-export'),
            tooltip: l.activityJournalExport,
            onPressed: _exporting ? null : _export,
            icon: _exporting
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator.adaptive(strokeWidth: 2))
                : const Icon(AppIcons.download),
          ),
        ],
      ),
      body: RefreshIndicator.adaptive(
        onRefresh: () async {
          if (_me) unawaited(_loadSections());
          await _load();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 8, 16, bottom),
          children: [
            FormHeadCard(icon: AppIcons.duoClock, title: '', subtitle: l.activityJournalLead),
            const SizedBox(height: 12),
            if (_sections.isNotEmpty) ...[
              CapsuleFilterBar<String>(
                key: const ValueKey('activity-sections'),
                value: _section,
                semanticLabel: l.activityJournalTitle,
                onChanged: _pick,
                items: [
                  CapsuleFilter(value: '', label: l.commonAll, count: _total > 0 ? _total : null),
                  for (final s in _sections)
                    CapsuleFilter(value: s.key, label: serverText(context, s.label), count: s.count),
                ],
              ),
              const SizedBox(height: 12),
            ],
            FilterSwitcher(
              filterKey: _section,
              child: _loading
                  ? const _ListSkeleton()
                  : _error != null
                  ? ErrorView(error: _error!, onRetry: _load)
                  : _items.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: EmptyView(icon: AppIcons.duoClock, message: l.activityJournalEmpty),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ActivityRecordList(items: _items),
                        if (_hasMore) ...[
                          const SizedBox(height: 12),
                          OutlinedButton(
                            key: const ValueKey('activity-more'),
                            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                            onPressed: _more ? null : _loadMore,
                            child: _more
                                ? const SizedBox.square(
                                    dimension: 20,
                                    child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                                  )
                                : Text(l.activityJournalMore),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Obyekt tarixi («Tarix»): eskisidan yangisiga.
class ObjectHistoryScreen extends ConsumerStatefulWidget {
  const ObjectHistoryScreen({super.key, required this.type, required this.id, this.label = ''});

  final String type;
  final String id;
  final String label;

  @override
  ConsumerState<ObjectHistoryScreen> createState() => _ObjectHistoryScreenState();
}

class _ObjectHistoryScreenState extends ConsumerState<ObjectHistoryScreen> {
  late Future<List<ActivityRecord>> _future = _fetch();

  Future<List<ActivityRecord>> _fetch() =>
      ref.read(activityJournalRepositoryProvider).objectHistory(widget.type, widget.id);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottom = 24 + MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(title: Text(l.activityHistoryTitle)),
      body: FutureBuilder<List<ActivityRecord>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Padding(padding: EdgeInsets.all(16), child: _ListSkeleton());
          }
          if (snap.hasError) {
            return ErrorView(error: snap.error!, onRetry: () => setState(() => _future = _fetch()));
          }
          final items = snap.data ?? const [];
          final label = widget.label.isNotEmpty
              ? widget.label
              : items.map((e) => e.objectLabel).firstWhere((s) => s.isNotEmpty, orElse: () => '');
          return RefreshIndicator.adaptive(
            onRefresh: () async {
              final f = _fetch();
              setState(() => _future = f);
              await f.then((_) {}, onError: (_) {});
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 8, 16, bottom),
              children: [
                if (label.isNotEmpty) ...[
                  FormHeadCard(icon: AppIcons.duoClock, title: '', subtitle: serverText(context, label)),
                  const SizedBox(height: 12),
                ],
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: EmptyView(icon: AppIcons.duoClock, message: l.activityJournalEmpty),
                  )
                else
                  ActivityRecordList(items: items),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Yozuvlar bitta oq kartada, orasida ingichka chiziq.
class ActivityRecordList extends StatelessWidget {
  const ActivityRecordList({super.key, required this.items});

  final List<ActivityRecord> items;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, a) in items.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: 16, color: cs.outlineVariant.withValues(alpha: 0.6)),
            ActivityRecordTile(record: a),
          ],
        ],
      ),
    );
  }
}

/// Bitta yozuv: sarlavha, izoh, o'zgarishlar, ostida "vaqt · bo'lim · qurilma", kim bilan; muvaffaqiyatsiz — qizil.
class ActivityRecordTile extends StatelessWidget {
  const ActivityRecordTile({super.key, required this.record});

  final ActivityRecord record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final a = record;
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final when = a.createdLocal.isNotEmpty ? a.createdLocal : (a.createdAt == null ? '' : formatDateTime(a.createdAt));
    // Bo'laklar sig'masa — keyingi qatordan (yolg'iz "·" va bo'lingan "iPhone 15 · Telefon" qolmaydi).
    final meta = [
      when,
      if (a.sectionLabel.isNotEmpty) serverText(context, a.sectionLabel),
      // Qurilma — bitta bo'lak ("iPhone 15 · Telefon" bo'linmaydi, yolg'iz "Telefon" qolmaydi).
      if (a.device.isNotEmpty) serverText(context, a.device).replaceAll(' · ', '\u00A0·\u00A0'),
    ];
    final who = [a.subjectName, if (a.subjectRole.isNotEmpty) serverText(context, a.subjectRole)];
    return Semantics(
      container: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (a.failed) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: TintedGlyph(icon: AppIcons.warning, size: 16, color: cs.error),
                  ),
                  const SizedBox(width: 6),
                ],
                // Backend matnidagi eng uzun so'z sig'masa (320 pt, katta matn, kirill) — shrift kichrayadi, so'z
                // bo'linmaydi.
                Expanded(
                  child: FitText(
                    serverText(context, a.title.isNotEmpty ? a.title : a.action),
                    style: theme.textTheme.bodyLarge!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: a.failed ? cs.error : cs.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            if (a.description.isNotEmpty) ...[
              const SizedBox(height: 2),
              FitText(serverText(context, a.description), style: theme.textTheme.bodyMedium!.copyWith(height: 1.35)),
            ],
            for (final c in a.changes) ...[
              const SizedBox(height: 2),
              FitText(
                // Strelka keyingi qiymatga yopishgan — qator oxirida osilib qolmaydi.
                '${serverText(context, c.label)}: ${serverText(context, c.before.isEmpty ? '—' : c.before)} →\u00A0${serverText(context, c.after.isEmpty ? '—' : c.after)}',
                style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurface, height: 1.35),
              ),
            ],
            if (who.any((w) => w.trim().isNotEmpty)) ...[const SizedBox(height: 4), RecMetaText(who, style: muted)],
            if (a.failed && a.outcomeLabel.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(serverText(context, a.outcomeLabel), style: muted.copyWith(color: cs.error)),
            ],
            if (meta.any((m) => m.trim().isNotEmpty)) ...[const SizedBox(height: 4), RecMetaText(meta, style: muted)],
          ],
        ),
      ),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Skeleton(height: 72, radius: 16),
      SizedBox(height: 10),
      Skeleton(height: 72, radius: 16),
      SizedBox(height: 10),
      Skeleton(height: 72, radius: 16),
    ],
  );
}

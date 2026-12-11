import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/app_text_field.dart';
import 'package:tezkor_himoya_app/core/widgets/capsule_filter_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import '../lawyer_assist_models.dart';
import '../lawyer_assist_providers.dart';
import 'recording_page.dart';
import 'recording_tile.dart';
import 'recording_upload_page.dart';

/// Ro'yxat bo'limlari: tayyor, jarayonda, xato, harakat kutayotgan (taklif yoki rozilik).
enum RecordingGroup {
  all,
  ready,
  working,
  failed,
  offered;

  static RecordingGroup of(String v) =>
      RecordingGroup.values.firstWhere((g) => g.name == v && g != all, orElse: () => RecordingGroup.all);

  bool has(RecordingStatus s) => switch (this) {
    all => true,
    ready => s.hasText,
    working => s.working,
    failed => s == RecordingStatus.failed,
    offered => s == RecordingStatus.offered || s == RecordingStatus.consentRequired,
  };
}

/// «Yozuv matnlari» (MD §3): kirishda «Hammasi» (havola — `?filter=offered` — oldindan tanlashi mumkin), faqat
/// yozuvi bor bo'limlar; matn ichidan qidiruv (≥ 2 belgi); pastda «Yozuv yuklash». [clientId] — bitta mijozniki.
class LawyerRecordingsScreen extends ConsumerStatefulWidget {
  const LawyerRecordingsScreen({super.key, this.clientId = '', this.clientName = '', this.filter = ''});

  final String clientId;
  final String clientName;
  final String filter;

  @override
  ConsumerState<LawyerRecordingsScreen> createState() => _LawyerRecordingsScreenState();
}

class _LawyerRecordingsScreenState extends ConsumerState<LawyerRecordingsScreen> {
  late RecordingGroup _group = RecordingGroup.of(widget.filter);
  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';
  AsyncValue<List<RecordingHit>>? _hits;
  int _searchGen = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    final q = v.trim();
    if (q.length < 2) {
      _searchGen++;
      setState(() {
        _query = '';
        _hits = null;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () => unawaited(_runSearch(q)));
  }

  Future<void> _runSearch(String q) async {
    final gen = ++_searchGen;
    setState(() {
      _query = q;
      _hits = const AsyncLoading();
    });
    try {
      final hits = await ref.read(lawyerAssistApiProvider).search(q, clientId: widget.clientId);
      if (!mounted || gen != _searchGen) return;
      setState(() => _hits = AsyncData(hits));
    } catch (e, st) {
      if (!mounted || gen != _searchGen) return;
      setState(() => _hits = AsyncError(e, st));
    }
  }

  Future<void> _open(String id) =>
      Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => LawyerRecordingPage(id: id)));

  Future<void> _upload() async {
    final r = await openFormPage<LawyerRecording>(
      context,
      builder: (_) => RecordingUploadPage(clientId: widget.clientId, clientName: widget.clientName),
    );
    if (r == null || !mounted) return;
    showSnack(context, AppLocalizations.of(context).lawyerAssistRecUploaded);
    unawaited(ref.read(lawyerRecordingsProvider(widget.clientId).notifier).refresh().catchError((_) {}));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(lawyerRecordingsProvider(widget.clientId));
    final page = value.value;
    final items = page?.items ?? const <LawyerRecording>[];
    final present = {
      for (final g in RecordingGroup.values)
        if (g != RecordingGroup.all && items.any((r) => g.has(r.status))) g,
    };
    final group = present.contains(_group) ? _group : RecordingGroup.all;
    final shown = [
      for (final r in items)
        if (group.has(r.status)) r,
    ];
    final label = <RecordingGroup, String>{
      RecordingGroup.ready: l.lawyerAssistRecFilterReady,
      RecordingGroup.working: l.lawyerAssistRecFilterWorking,
      RecordingGroup.failed: l.lawyerAssistRecFilterFailed,
      RecordingGroup.offered: l.lawyerAssistRecFilterOffered,
    };

    Widget body;
    if (_hits != null) {
      body = _Hits(query: _query, hits: _hits!, onOpen: _open, onRetry: () => unawaited(_runSearch(_query)));
    } else if (value.hasError && page == null) {
      body = ErrorView(error: value.error!, onRetry: () => ref.invalidate(lawyerRecordingsProvider(widget.clientId)));
    } else if (page == null) {
      body = Column(
        children: [
          for (var i = 0; i < 4; i++)
            const Padding(padding: EdgeInsets.only(bottom: 12), child: Skeleton(height: 84, radius: 20)),
        ],
      );
    } else if (shown.isEmpty) {
      body = EmptyView(
        key: const ValueKey('recordings-empty'),
        icon: AppIcons.duoPhone,
        title: l.lawyerAssistRecEmpty,
        message: l.lawyerAssistRecEmptyText,
      );
    } else {
      final ctl = ref.read(lawyerRecordingsProvider(widget.clientId).notifier);
      body = Column(
        children: [
          for (var i = 0; i < shown.length; i++)
            FadeSlideIn(
              delay: Duration(milliseconds: 24 * (i < 10 ? i : 10)),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RecordingTile(recording: shown[i], onTap: () => unawaited(_open(shown[i].id))),
              ),
            ),
          if (items.length < page.total)
            TextButton(
              key: const ValueKey('recordings-more'),
              onPressed: () => unawaited(ctl.more().then((_) => setState(() {}), onError: (_) {})),
              child: Text(l.commonLoadMore),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: FormBarTitle(widget.clientName.isEmpty ? l.lawyerAssistRecTitle : widget.clientName)),
      body: RefreshIndicator.adaptive(
        onRefresh: () async {
          try {
            await ref.read(lawyerRecordingsProvider(widget.clientId).notifier).refresh();
          } catch (e) {
            if (context.mounted) showErrorSnack(context, e);
          }
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            AppTextField(
              key: const ValueKey('recordings-search'),
              controller: _search,
              hint: l.lawyerAssistRecSearch,
              prefix: const Icon(AppIcons.search, size: 20),
              textInputAction: TextInputAction.search,
              onChanged: _onSearch,
            ),
            if (_hits == null && page != null) ...[
              const SizedBox(height: 10),
              CapsuleFilterBar<RecordingGroup>(
                key: const ValueKey('recordings-filter'),
                items: [
                  CapsuleFilter(value: RecordingGroup.all, label: l.commonAll),
                  for (final g in present) CapsuleFilter(value: g, label: label[g]!),
                ],
                value: group,
                onChanged: (g) => setState(() => _group = g),
              ),
            ],
            const SizedBox(height: 14),
            FilterSwitcher(filterKey: _hits != null ? 'search' : group, child: body),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: WideButton(
          key: const ValueKey('recordings-upload'),
          label: l.lawyerAssistRecUpload,
          icon: AppIcons.upload,
          onPressed: () => unawaited(_upload()),
        ),
      ),
    );
  }
}

class _Hits extends StatelessWidget {
  const _Hits({required this.query, required this.hits, required this.onOpen, required this.onRetry});

  final String query;
  final AsyncValue<List<RecordingHit>> hits;
  final Future<void> Function(String id) onOpen;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (hits.hasError) return ErrorView(error: hits.error!, onRetry: onRetry);
    final list = hits.value;
    if (list == null) {
      return const Column(
        children: [
          Padding(padding: EdgeInsets.only(bottom: 12), child: Skeleton(height: 84, radius: 20)),
          Skeleton(height: 84, radius: 20),
        ],
      );
    }
    if (list.isEmpty) {
      return EmptyView(
        key: const ValueKey('recordings-search-empty'),
        icon: AppIcons.duoSearch,
        title: l.lawyerAssistRecSearchEmpty,
      );
    }
    return Column(
      children: [
        for (final h in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              key: ValueKey('recording-hit-${h.recordingId}'),
              onTap: () => unawaited(onOpen(h.recordingId)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(h.name, style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700)),
                  if (h.when != null)
                    Text(
                      formatDateTime(h.when),
                      style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant),
                    ),
                  if (h.snippet.isNotEmpty) ...[const SizedBox(height: 8), _Snippet(text: h.snippet, query: query)],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Topilgan bo'lak: qidirilgan so'z ko'k fonda.
class _Snippet extends StatelessWidget {
  const _Snippet({required this.text, required this.query});

  final String text;
  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final base = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.4);
    final low = text.toLowerCase();
    final q = query.toLowerCase();
    final spans = <TextSpan>[];
    var at = 0;
    while (q.isNotEmpty) {
      final i = low.indexOf(q, at);
      if (i < 0) break;
      if (i > at) spans.add(TextSpan(text: text.substring(at, i)));
      spans.add(
        TextSpan(
          text: text.substring(i, i + q.length),
          style: TextStyle(
            color: cs.primary,
            fontWeight: FontWeight.w700,
            background: Paint()..color = cs.primary.withValues(alpha: 0.10),
          ),
        ),
      );
      at = i + q.length;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    return Text.rich(
      TextSpan(style: base, children: spans),
      maxLines: 4,
      overflow: TextOverflow.fade,
    );
  }
}

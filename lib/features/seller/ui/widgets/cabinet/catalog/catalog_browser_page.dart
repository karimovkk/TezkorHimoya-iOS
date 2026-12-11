import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/app_text_field.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/service_grid.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_category.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_item.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/catalog_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/catalog_state.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_glyph_keys.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/catalog/catalog_category_page.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/catalog/catalog_flow.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/catalog/catalog_service_page.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/catalog/catalog_service_row.dart';

/// Katalogning birinchi sahifasi: glifli bosh, qidiruv va kategoriya kartalari (mijozning «Xizmatlar» sahifasidagi
/// to'r va belgilar). Karta — kategoriya sahifasi. Qidiruv yozilsa — butun katalogdan xizmatlar ro'yxati. Kategoriyalar
/// o'qilmasa yoki yo'q bo'lsa — butun katalog ro'yxati (xizmat qo'shish to'xtamasin).
class CatalogBrowserPage extends ConsumerStatefulWidget {
  const CatalogBrowserPage({super.key, required this.flow});

  final CatalogFlow<Object?> flow;

  @override
  ConsumerState<CatalogBrowserPage> createState() => _CatalogBrowserPageState();
}

class _CatalogBrowserPageState extends ConsumerState<CatalogBrowserPage> {
  Timer? _debounce;
  String _query = '';
  Object? _moreError;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQuery(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() {
        _query = q.trim();
        _moreError = null;
      });
    });
  }

  Future<void> _more() async {
    if (_moreError != null) setState(() => _moreError = null);
    try {
      await ref.read(catalogSearchProvider((widget.flow.scope, _query)).notifier).loadMore();
    } catch (e) {
      if (mounted) setState(() => _moreError = e);
    }
  }

  void _openCategory(CatalogCategory c) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CatalogCategoryPage(flow: widget.flow, category: c),
    ),
  );

  void _openService(CatalogItem item) => openCatalogService(context, flow: widget.flow, item: item);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final cats = ref.watch(catalogCategoriesProviderFor(widget.flow.scope));
    final roots = [
      for (final c in cats.value ?? const <CatalogCategory>[])
        if (c.count > 0) c,
    ];
    // Kartalar — qidiruv bo'sh va kategoriyalar bor bo'lsa; aks holda butun katalog ro'yxati.
    final grid = _query.isEmpty && (cats.isLoading || roots.isNotEmpty);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final safe = keyboard > 0 ? 0.0 : MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(title: Text(l.sellerCabinetServiceAddTitle)),
      body: ListView(
        key: const ValueKey('catalog-browser'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + safe),
        children: [
          FadeSlideIn(
            child: Row(
              children: [
                const TintedGlyph(icon: AppIcons.store, size: 40),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    l.sellerServicesV3CatalogLead,
                    style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppTextField(
            key: const ValueKey('catalog-search'),
            hint: l.commonSearch,
            prefix: const Icon(AppIcons.search, size: 20),
            textInputAction: TextInputAction.search,
            onChanged: _onQuery,
          ),
          const SizedBox(height: 16),
          FilterSwitcher(filterKey: grid, child: grid ? _categories(l, cats, roots) : _list(l)),
        ],
      ),
    );
  }

  Widget _categories(AppLocalizations l, AsyncValue<List<CatalogCategory>> cats, List<CatalogCategory> roots) {
    if (cats.isLoading && roots.isEmpty) return const _GridSkeleton();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l.sellerServicesV3CatalogPickArea,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 12),
        ServiceGrid(
          labelLines: 3,
          maxLabelLines: 4,
          items: [
            for (final c in roots)
              ServiceItem(
                key: ValueKey('catalog-category-${c.id}'),
                label: serverTextIn(l, c.title),
                image: switch (ServiceGlyphKeys.of(slug: c.slug, title: c.title)) {
                  final k? => ServiceGlyphKeys.asset(k),
                  null => null,
                },
                icon: AppIcons.store,
                onTap: () => _openCategory(c),
              ),
          ],
        ),
      ],
    );
  }

  Widget _list(AppLocalizations l) {
    final provider = catalogSearchProvider((widget.flow.scope, _query));
    final async = ref.watch(provider);
    return async.when(
      skipLoadingOnRefresh: false,
      skipLoadingOnReload: false,
      loading: () => const CatalogListSkeleton(),
      error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(provider)),
      data: (s) => CatalogServiceList(
        state: s,
        lawyer: widget.flow.lawyer,
        empty: s.query.isNotEmpty ? l.sellerServicesV3SearchEmpty : l.sellerCabinetCatalogEmpty,
        moreError: _moreError,
        onMore: _more,
        onOpen: _openService,
      ),
    );
  }
}

/// Xizmatlar ro'yxati (bitta oq kartada) va «Ko'proq yuklash»; bo'sh — glifli bo'sh holat.
class CatalogServiceList extends StatelessWidget {
  const CatalogServiceList({
    super.key,
    required this.state,
    required this.lawyer,
    required this.empty,
    required this.moreError,
    required this.onMore,
    required this.onOpen,
  });

  final CatalogState state;
  final bool lawyer;
  final String empty;
  final Object? moreError;
  final VoidCallback onMore;
  final ValueChanged<CatalogItem> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (state.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: EmptyView(icon: AppIcons.duoSearch, message: empty),
      );
    }
    final error = moreError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CatalogRowsCard(
          children: [
            for (final item in state.items) CatalogServiceRow(item: item, lawyer: lawyer, onTap: () => onOpen(item)),
          ],
        ),
        if (state.hasMore) ...[
          const SizedBox(height: 16),
          WideButton(
            label: l.commonLoadMore,
            kind: WideButtonKind.secondary,
            height: 48,
            busy: state.loadingMore,
            onPressed: state.loadingMore ? null : onMore,
          ),
          if (error != null && !state.loadingMore) ...[
            const SizedBox(height: 8),
            Text(
              errorText(context, error),
              key: const ValueKey('catalog-more-error'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: cs.error, height: 1.35),
            ),
          ],
        ],
      ],
    );
  }
}

/// Ro'yxat yuklanmoqda: olti qator shaklida.
class CatalogListSkeleton extends StatelessWidget {
  const CatalogListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < 6; i++)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Skeleton(width: 44, height: 36, radius: 10),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Skeleton(width: 200), SizedBox(height: 8), Skeleton(width: 110, height: 12)],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// Kartalar yuklanmoqda: 3 × 3 kvadrat.
class _GridSkeleton extends StatelessWidget {
  const _GridSkeleton();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var r = 0; r < 3; r++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              for (var c = 0; c < 3; c++) ...[
                if (c > 0) const SizedBox(width: 12),
                const Expanded(child: AspectRatio(aspectRatio: 1, child: Skeleton(radius: 20))),
              ],
            ],
          ),
        ),
    ],
  );
}

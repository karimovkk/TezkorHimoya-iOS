import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/widgets/capsule_filter_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_category.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/catalog_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/catalog/catalog_browser_page.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/catalog/catalog_flow.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/catalog/catalog_service_page.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/catalog/catalog_service_row.dart';

/// Kategoriya ichi: bosh (belgi, nom, xizmatlar soni), ichki toifalar bo'lsa — kapsulalar («Hammasi» birinchi va
/// tanlangan, 1-qoida) va xizmatlar ro'yxati. Xizmat bosilsa — uning sahifasi.
class CatalogCategoryPage extends ConsumerStatefulWidget {
  const CatalogCategoryPage({super.key, required this.flow, required this.category});

  final CatalogFlow<Object?> flow;
  final CatalogCategory category;

  @override
  ConsumerState<CatalogCategoryPage> createState() => _CatalogCategoryPageState();
}

class _CatalogCategoryPageState extends ConsumerState<CatalogCategoryPage> {
  /// Tanlangan ichki toifa; '' — «Hammasi».
  String _sub = '';
  Object? _moreError;

  void _pick(String sub) {
    if (sub == _sub) return;
    setState(() {
      _sub = sub;
      _moreError = null;
    });
    ref
        .read(catalogCategoryProvider((widget.flow.scope, widget.category.id)).notifier)
        .setCategory(sub.isEmpty ? widget.category.id : sub);
  }

  Future<void> _more() async {
    if (_moreError != null) setState(() => _moreError = null);
    try {
      await ref.read(catalogCategoryProvider((widget.flow.scope, widget.category.id)).notifier).loadMore();
    } catch (e) {
      if (mounted) setState(() => _moreError = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final c = widget.category;
    final title = serverTextIn(l, c.title);
    final subs = [
      for (final s in c.children)
        if (s.count > 0) s,
    ];
    final provider = catalogCategoryProvider((widget.flow.scope, c.id));
    final async = ref.watch(provider);
    final safe = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        key: ValueKey('catalog-category-page-${c.id}'),
        padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + safe),
        children: [
          FadeSlideIn(
            child: Row(
              children: [
                CatalogCategoryGlyph(slug: c.slug, title: c.title),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: LineFitText(
                          title,
                          maxLines: 3,
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
                        ),
                      ),
                      if (c.count > 0) ...[
                        const SizedBox(height: 2),
                        Text(
                          l.sellerServicesV3CatalogCount(c.count),
                          style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (subs.isNotEmpty) ...[
            CapsuleFilterBar<String>(
              key: const ValueKey('catalog-subcategories'),
              value: _sub,
              onChanged: _pick,
              items: [
                CapsuleFilter(value: '', label: l.commonAll),
                for (final s in subs) CapsuleFilter(value: s.id, label: serverTextIn(l, s.title)),
              ],
            ),
            const SizedBox(height: 14),
          ],
          FilterSwitcher(
            filterKey: _sub,
            child: async.when(
              skipLoadingOnRefresh: false,
              skipLoadingOnReload: false,
              loading: () => const CatalogListSkeleton(),
              error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(provider)),
              data: (s) => CatalogServiceList(
                state: s,
                lawyer: widget.flow.lawyer,
                empty: l.sellerCabinetCatalogEmpty,
                moreError: _moreError,
                onMore: _more,
                onOpen: (item) => openCatalogService(context, flow: widget.flow, item: item),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

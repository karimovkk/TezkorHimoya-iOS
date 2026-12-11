import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_item.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/catalog_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/catalog/catalog_flow.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/catalog/catalog_service_row.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/category_names.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/digit_groups.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_glyph.dart';

/// Katalogdagi xizmat sahifasini ochadi (katalog sahifalari ustida).
Future<void> openCatalogService(
  BuildContext context, {
  required CatalogFlow<Object?> flow,
  required CatalogItem item,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => CatalogServicePage(flow: flow, item: item),
  ),
);

/// Katalogdagi xizmat (2026-12-08): bosh (belgi, nom, kategoriya), narx va muddat kartasi, kerakli hujjatlar va tavsif
/// (`GET /services/{id}/passport`; o'qilmasa — usiz), pastda bitta asosiy tugma «Xizmatni qo'shish» — xizmat formasi
/// shu sahifa ustida ochiladi. Xizmatlarimda bor yoki yopiq bo'lsa — tugma o'rnida sababi.
class CatalogServicePage extends ConsumerStatefulWidget {
  const CatalogServicePage({super.key, required this.flow, required this.item});

  final CatalogFlow<Object?> flow;
  final CatalogItem item;

  @override
  ConsumerState<CatalogServicePage> createState() => _CatalogServicePageState();
}

class _CatalogServicePageState extends ConsumerState<CatalogServicePage> {
  bool _busy = false;

  Future<void> _add() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.flow.add(context, widget.item);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final item = widget.item;
    final svc = item.service;
    final lawyer = widget.flow.lawyer;
    final passport = ref.watch(catalogPassportProvider(svc.id));
    final p = passport.value;
    final category = svc.categoryTitle.isEmpty ? '' : serverTextIn(l, svc.categoryTitle);
    final money = keepDigitGroups;

    final facts = <(IconData, String, String)>[
      if (item.systemPrice > 0) ...[
        (AppIcons.coins, l.sellerServicesCfgLimitsMine, money(formatSom(item.systemPrice, lang))),
        if ((item.pricing?.minimum ?? 0) > 0)
          (AppIcons.wallet, l.sellerServicesCfgLimitsMin, money(formatSom(item.pricing!.minimum, lang))),
      ] else if (item.shownPrice > 0)
        (
          AppIcons.coins,
          l.sellerServicesV3CatalogPrice,
          money(l.sellerCabinetFromPrice(formatSom(item.shownPrice, lang))),
        ),
      if (p != null && p.duration.isNotEmpty)
        (AppIcons.hourglass, l.sellerServicesV3CatalogTerm, l.sellerServicesV3CatalogTermDays(p.duration)),
      if (p != null && p.format.isNotEmpty) (AppIcons.monitor, l.sellerServicesV3CatalogFormat, _format(l, p.format)),
      if (svc.advocateOnly) (AppIcons.scales, l.sellerServicesV3CatalogWho, l.sellerCabinetCatalogAdvocateOnly),
    ];
    final about = (p?.description.isNotEmpty ?? false) ? p!.description : svc.description;

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        key: ValueKey('catalog-service-page-${svc.id}'),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          FadeSlideIn(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ServiceGlyph(service: svc, width: 56),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: LineFitText(
                          catalogServiceName(l, svc),
                          maxLines: 5,
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
                        ),
                      ),
                      if (category.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        LineFitText(
                          category,
                          maxLines: 3,
                          style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (facts.isNotEmpty) ...[
            const SizedBox(height: 18),
            FadeSlideIn(
              delay: const Duration(milliseconds: 60),
              child: _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, (icon, label, value)) in facts.indexed) ...[
                      if (i > 0) Divider(height: 1, indent: 50, color: cs.outlineVariant.withValues(alpha: 0.6)),
                      _Fact(icon: icon, label: label, value: value),
                    ],
                  ],
                ),
              ),
            ),
          ],
          if (passport.isLoading && p == null) ...[
            const SizedBox(height: 12),
            const _Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Skeleton(width: 160), SizedBox(height: 10), Skeleton(), SizedBox(height: 8), Skeleton()],
                ),
              ),
            ),
          ],
          if (p != null && p.documentsListed) ...[
            const SizedBox(height: 12),
            FadeSlideIn(
              delay: const Duration(milliseconds: 120),
              child: _Section(
                key: const ValueKey('catalog-service-docs'),
                icon: AppIcons.document,
                title: l.sellerServicesV3CatalogDocs,
                child: p.requiredDocuments.isEmpty
                    ? Text(
                        l.sellerServicesV3CatalogNoDocs,
                        style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final d in p.requiredDocuments)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8, right: 10),
                                    child: Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      serverTextIn(l, d),
                                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ],
          if (about.isNotEmpty) ...[
            const SizedBox(height: 12),
            FadeSlideIn(
              delay: const Duration(milliseconds: 180),
              child: _Section(
                key: const ValueKey('catalog-service-about'),
                icon: AppIcons.info,
                title: l.sellerServicesV3CatalogAbout,
                child: Text(serverTextIn(l, about), style: theme.textTheme.bodyMedium?.copyWith(height: 1.45)),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: _Bottom(item: item, lawyer: lawyer, busy: _busy, onAdd: _add),
    );
  }

  static String _format(AppLocalizations l, String raw) => switch (raw.toLowerCase()) {
    'online' || 'onlayn' => l.sellerServicesV3CatalogOnline,
    'offline' || 'oflayn' => l.sellerServicesV3CatalogOffline,
    'hybrid' || 'mixed' => l.sellerServicesV3CatalogHybrid,
    _ => serverTextIn(l, raw),
  };
}

/// Pastki panel: «Xizmatni qo'shish» yoki (qo'shib bo'lmasa) sababi.
class _Bottom extends StatelessWidget {
  const _Bottom({required this.item, required this.lawyer, required this.busy, required this.onAdd});

  final CatalogItem item;
  final bool lawyer;
  final bool busy;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final Widget child;
    if (item.canAdd(lawyer)) {
      child = WideButton(
        key: const ValueKey('catalog-service-add'),
        label: l.sellerServicesV3CatalogAdd,
        busy: busy,
        onPressed: busy ? null : onAdd,
      );
    } else {
      final selected = item.selected;
      child = Row(
        key: const ValueKey('catalog-service-closed'),
        children: [
          Icon(selected ? AppIcons.check : AppIcons.lock, size: 20, color: cs.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              selected ? l.sellerServicesV3CatalogInList : item.lockText(l, lawyer),
              style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.35),
            ),
          ),
        ],
      );
    }
    return SafeArea(
      top: false,
      child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: child),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: dark ? cs.surfaceContainerHigh : cs.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// Karta qatori: belgi, kulrang nom va ostida qalin qiymat (qiymat o'raladi — kesilmaydi).
class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Icon(icon, size: 22, color: cs.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 2),
                  Text(value, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sarlavhali karta (belgi va qalin nom, ostida mazmun).
class _Section extends StatelessWidget {
  const _Section({super.key, required this.icon, required this.title, required this.child});

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return _Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: cs.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            child,
          ],
        ),
      ),
    );
  }
}

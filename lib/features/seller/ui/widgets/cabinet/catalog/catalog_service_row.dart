import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_item.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_glyph_keys.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/category_names.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/digit_groups.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_glyph.dart';

/// Katalog elementining holati: qo'shib bo'ladi, allaqachon Xizmatlarimda yoki yopiq (sababi bilan).
extension CatalogItemState on CatalogItem {
  /// Faqat advokatga xos xizmat va hisob — yurist.
  bool advocateOnlyFor(bool lawyer) => lawyer && service.advocateOnly;

  /// «Xizmatni qo'shish» mumkin.
  bool canAdd(bool lawyer) => selectable && !selected && !advocateOnlyFor(lawyer);

  /// Yopiq bo'lsa — sababi (ilova yozuvida), aks holda ''.
  String lockText(AppLocalizations l, bool lawyer) {
    if (advocateOnlyFor(lawyer)) return l.sellerCabinetCatalogAdvocateOnly;
    if (selectable) return '';
    return lockReason.isNotEmpty ? serverTextIn(l, lockReason) : l.sellerCabinetCatalogLocked;
  }

  /// Tizim narxi (`max_allowed`); yo'q — 0.
  int get systemPrice => pricing?.maximum ?? 0;

  /// Ko'rsatiladigan narx: tizim narxi, bo'lmasa tavsiya yoki katalog narxi; yo'q — 0.
  int get shownPrice {
    final system = systemPrice;
    if (system > 0) return system;
    final recommended = pricing?.recommended ?? 0;
    return recommended > 0 ? recommended : (service.price ?? 0);
  }
}

/// Kategoriya belgisi (mijozning «Xizmatlar» sahifasidagi rasm, tema ko'kiga bo'yaladi); rasmi yo'q — do'kon belgisi.
class CatalogCategoryGlyph extends StatelessWidget {
  const CatalogCategoryGlyph({super.key, required this.slug, required this.title, this.width = 56});

  final String slug;
  final String title;
  final double width;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final height = width * 0.8;
    final key = ServiceGlyphKeys.of(slug: slug, title: title);
    final fallback = Center(
      child: TintedGlyph(icon: AppIcons.store, size: height, color: color),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: key == null
            ? fallback
            : Image.asset(
                ServiceGlyphKeys.asset(key),
                width: width,
                height: height,
                fit: BoxFit.contain,
                color: color,
                colorBlendMode: BlendMode.srcIn,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}

/// Katalogdagi xizmat qatori: kategoriya belgisi, nom (kesilmaydi), narx va (bo'lsa) yopiqlik sababi; o'ngda «›»,
/// «✓ Qo'shilgan» yoki qulf. Har qator bosiladi — xizmat sahifasi ochiladi (yopiq va qo'shilgani ham ko'rib chiqiladi).
class CatalogServiceRow extends StatelessWidget {
  const CatalogServiceRow({super.key, required this.item, required this.lawyer, required this.onTap});

  final CatalogItem item;
  final bool lawyer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final svc = item.service;
    final open = item.canAdd(lawyer);
    final lock = item.lockText(l, lawyer);
    final price = item.shownPrice;
    final dim = !open && !item.selected;
    // O'ngda faqat belgi (nomga joy qolsin — 320 pt, katta matnda so'z bo'linmasin); «Qo'shilgan» — nom ostida.
    final trailing = Icon(
      item.selected ? AppIcons.check : (lock.isNotEmpty ? AppIcons.lock : AppIcons.chevronRight),
      size: 18,
      color: cs.onSurfaceVariant,
    );
    return Semantics(
      button: true,
      child: InkWell(
        key: ValueKey('catalog-service-${svc.id}'),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
            child: Row(
              children: [
                ServiceGlyph(service: svc, width: 44, muted: dim),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LineFitText(
                        catalogServiceName(l, svc),
                        maxLines: 3,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: dim ? cs.onSurfaceVariant : cs.onSurface,
                        ),
                      ),
                      if (price > 0) ...[
                        const SizedBox(height: 2),
                        CatalogPriceLine(
                          labelled: keepDigitGroups(
                            item.systemPrice > 0
                                ? l.sellerServicesCfgSystemPriceValue(formatSom(price, lang))
                                : l.sellerCabinetFromPrice(formatSom(price, lang)),
                          ),
                          plain: keepDigitGroups(formatSom(price, lang)),
                          style: theme.textTheme.labelMedium!.copyWith(
                            color: dim ? cs.onSurfaceVariant : cs.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (item.selected) ...[
                        const SizedBox(height: 2),
                        Text(
                          l.sellerCabinetCatalogAdded,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (lock.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          lock,
                          style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Narx qatori: "Tizim narxi: …" — juda tor joyda (320 pt, katta matn) eng uzun so'z kichraytirilgan shriftda ham
/// sig'masa, faqat summa ([plain]). So'z o'rtasidan bo'linmaydi.
class CatalogPriceLine extends StatelessWidget {
  const CatalogPriceLine({super.key, required this.labelled, required this.plain, required this.style});

  final String labelled;
  final String plain;
  final TextStyle style;

  static const _minScale = 0.6;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final painter = TextPainter(
        text: TextSpan(text: labelled, style: FitText.scaled(style, _minScale)),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final fits = painter.minIntrinsicWidth <= c.maxWidth;
      painter.dispose();
      return FitText(fits ? labelled : plain, minScale: _minScale, style: style);
    },
  );
}

/// Xizmat qatorlari bitta oq kartada, orasida ingichka chiziq (Xizmatlarim ro'yxatidagidek).
class CatalogRowsCard extends StatelessWidget {
  const CatalogRowsCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: dark ? cs.surfaceContainerHigh : cs.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in children.indexed) ...[
            if (i > 0) Divider(height: 1, indent: 70, endIndent: 14, color: cs.outlineVariant.withValues(alpha: 0.6)),
            row,
          ],
        ],
      ),
    );
  }
}

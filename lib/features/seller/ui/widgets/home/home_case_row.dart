import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';

import 'package:tezkor_himoya_app/features/seller/logic/work/seller_order_case.dart';

/// Bosh sahifadagi "Jarayondagi ishlar" qatori (2026-12-02, egasi namunasi `design/references/2026-12-02/4.png`:
/// "xizmat nomining tagida mijoz ismi tursin, ishlar chiziqlar bilan ajralib tursin"): qalin xizmat nomi, ostida
/// kulrang mijoz ismi, o'ngda narx — ingichka chegarali kapsulada, oxirida "›". Avatar, holat va yo'l chizig'i yo'q
/// (holat va amallar — buyurtma sahifasida). Bosilsa — buyurtma sahifasi.
///
/// Qatorlar bitta oq karta ichida ([first] / [last] — burchaklar faqat chetlarda), orasida ingichka chiziq. Joy
/// kam bo'lsa (tor ekran, katta matn) narx kapsulasi mijoz ismi ostiga tushadi — nom "…" bilan kesilmaydi.
class SellerHomeCaseRow extends StatelessWidget {
  const SellerHomeCaseRow({super.key, required this.c, required this.onTap, this.first = true, this.last = true});

  final SellerOrderCase c;
  final VoidCallback onTap;
  final bool first;
  final bool last;

  static const radius = 18.0;

  /// Nom uchun eng kam joy (undan torroq bo'lsa narx pastga tushadi).
  static const minTitle = 150.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final o = c.order;
    final lang = Localizations.localeOf(context).languageCode;
    final title = o.title.isNotEmpty ? serverText(context, o.title) : l.sellerWorkOrderTitle;
    final client = o.clientName.isNotEmpty ? o.clientName : l.sellerWorkFactClient;
    final price = o.price > 0 ? formatSom(o.price, lang).replaceAll(' ', ' ') : '';
    final corners = BorderRadius.vertical(
      top: Radius.circular(first ? radius : 0),
      bottom: Radius.circular(last ? radius : 0),
    );
    final titleText = LineFitText(
      title,
      maxLines: 3,
      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.3),
    );
    final clientText = Text(
      client,
      style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.3),
    );
    final row = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 10, 14),
      child: LayoutBuilder(
        builder: (context, box) {
          final pill = price.isEmpty ? null : _PricePill(text: price);
          final pillWidth = pill == null ? 0.0 : _PricePill.widthOf(context, price);
          final stacked = pill != null && box.maxWidth - pillWidth - 12 - 26 < minTitle;
          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    titleText,
                    const SizedBox(height: 3),
                    clientText,
                    if (stacked) ...[
                      const SizedBox(height: 8),
                      FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: pill),
                    ],
                  ],
                ),
              ),
              if (pill != null && !stacked) ...[const SizedBox(width: 12), pill],
              const SizedBox(width: 6),
              Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
            ],
          );
        },
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? cs.surfaceContainerLow : cs.surface,
        borderRadius: corners,
        border: dark ? Border.all(color: cs.outlineVariant) : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: corners,
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!first) Divider(height: 1, thickness: 0.6, indent: 16, endIndent: 16, color: cs.outlineVariant),
            Semantics(
              button: true,
              label: [title, client, if (price.isNotEmpty) price].join(', '),
              excludeSemantics: true,
              child: InkWell(onTap: onTap, child: row),
            ),
          ],
        ),
      ),
    );
  }
}

/// Narx — ingichka chegarali kapsula (namunadagidek), raqamlar teng enli.
class _PricePill extends StatelessWidget {
  const _PricePill({required this.text});

  final String text;

  static TextStyle styleOf(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!
          .copyWith(fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()]);

  static const padding = EdgeInsets.symmetric(horizontal: 12, vertical: 6);

  /// Kapsula eni (chegarasi bilan).
  static double widthOf(BuildContext context, String text) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(styleOf(context))),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w + padding.horizontal + 2;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey('seller-home-case-price'),
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Text(text, maxLines: 1, softWrap: false, style: styleOf(context)),
    );
  }
}

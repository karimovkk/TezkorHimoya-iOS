import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/features/sos/data/models/sos_category.dart';
import 'package:tezkor_himoya_app/features/sos/ui/sos_labels.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_category_tile.dart';

/// Oltita vaziyat turi — bittasi tanlanadi (ixtiyoriy: tanlanmasa `other`).
///
/// Odatda 3 ustun; tor ekran yoki katta matnda eng uzun so'z karta ichiga
/// sig'masa — 2 ustun (so'z bo'linmaydi, shrift haddan tashqari kichraymaydi).
class SosCategoryGrid extends StatelessWidget {
  const SosCategoryGrid({super.key, required this.selected, required this.onPick});

  /// Tanlangan kalit ('' — hech biri).
  final String selected;

  /// null — tanlab bo'lmaydi.
  final ValueChanged<String>? onPick;

  static const gap = 10.0;

  /// Uch ustunda so'z shu nisbatgacha kichraysa ham mayli.
  static const _threeColumnScale = 0.85;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final style = SosCategoryTile.labelStyle(Theme.of(context));
    final items = [for (final k in SosCategory.all) (k, sosCategoryLabel(l, k))];
    return LayoutBuilder(
      builder: (context, c) {
        final longest = items.map((e) => SosCategoryTile.longestWord(context, e.$2, style)).reduce(math.max);
        final inner = (c.maxWidth - 2 * gap) / 3 - SosCategoryTile.padding.horizontal;
        final columns = longest * _threeColumnScale <= inner ? 3 : 2;
        final pick = onPick;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i += columns) ...[
              if (i > 0) const SizedBox(height: gap),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var col = 0; col < columns; col++) ...[
                    if (col > 0) const SizedBox(width: gap),
                    Expanded(
                      child: i + col < items.length
                          ? SosCategoryTile(
                              key: ValueKey('sos-cat-${items[i + col].$1}'),
                              label: items[i + col].$2,
                              icon: sosCategoryIcon(items[i + col].$1),
                              selected: selected == items[i + col].$1,
                              dimmed: selected.isNotEmpty && selected != items[i + col].$1,
                              onTap: pick == null ? null : () => pick(items[i + col].$1),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/grid_rows.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/urgent_areas.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_area_tile.dart';

/// To'r rejasi: ustunlar soni, hamma karta uchun bitta shrift ulushi va nom
/// qatorlari.
typedef UrgentAreaPlan = ({int columns, double scale, int lines});

/// Bitta soha kartasi: daraxt kaliti, nom va glif.
typedef UrgentAreaItem = ({String key, String label, String glyph});

/// "Muammo qaysi sohaga tegishli?" kartalari ([UrgentAreaTile]) — SOS
/// sahifasidagi vaziyat kartalari kabi to'r: odatda 3 ustun; tor ekran yoki
/// katta matnda — 2 ustun; juda katta matnda (320 pt va ×1,3 ruscha,
/// "Административные"; ×2) — 1 ustun, karta yotiq qator ([UrgentAreaTile.row]).
/// BITTA soha tanlanadi (2026-12-06: yo'nalishlar daraxti — `direction_path`); ichki tanlov — forma ostida.
///
/// Shrift hamma kartada BITTA ([planOf]: eng uzun so'z sig'adigan eng kichik
/// ulush) — bitta karta qo'shnilaridan kichik ko'rinmaydi; 3 ustunda
/// [threeColumnScale], 2 ustunda [twoColumnScale] dan ko'proq kichrayishi kerak
/// bo'lsa — ustunlar kamayadi (katta matn tanlagan foydalanuvchi uchun shrift
/// haddan tashqari kichraymaydi). Nom qatorlari ham hamma kartada bir xil
/// (eng ko'p qatorlisiga teng) — kartalar bir xil balandlikda, hech narsa
/// kesilmaydi. Oxirgi to'lmagan qator o'rtada (3 + 3 + 1 — yettinchisi o'rtada).
class UrgentAreaGrid extends StatelessWidget {
  const UrgentAreaGrid({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    this.error = false,
  });

  /// Kartalar (daraxtning yuqori bo'limlari, backend tartibida).
  final List<UrgentAreaItem> items;

  /// Tanlangan kalit (bo'sh — hech biri).
  final String selected;

  /// null — tanlab bo'lmaydi.
  final ValueChanged<String>? onSelect;
  final bool error;

  static const gap = 10.0;

  /// Uch ustunda nomlar shu ulushgacha kichraysa ham mayli.
  static const threeColumnScale = 0.85;

  /// Ikki ustunda — shu ulushgacha; ko'proq kerak bo'lsa — bitta ustun.
  static const twoColumnScale = 0.8;

  /// Ustunlar va umumiy shrift: [labels] — kartalar nomlari, [width] — to'r eni.
  static UrgentAreaPlan planOf(
    List<String> labels,
    TextStyle style,
    double width,
    TextScaler scaler,
    TextDirection direction,
  ) {
    UrgentAreaPlan at(int columns) {
      final row = columns == 1;
      final inner = UrgentAreaTile.innerWidth((width - gap * (columns - 1)) / columns, row: row);
      var k = 1.0;
      for (final label in labels) {
        k = math.min(k, UrgentAreaTile.scaleFor(label, style, inner, scaler, direction));
      }
      // Kartada nom kamida ikki qator joy oladi (qisqa nomli karta ham bir xil
      // balandlikda); yotiq qatorda — kamida bitta.
      var lines = row ? 1 : 2;
      for (final label in labels) {
        lines = math.max(
          lines,
          UrgentAreaTile.linesAt(
            label,
            style,
            k,
            inner,
            scaler,
            direction,
            align: row ? TextAlign.start : TextAlign.center,
          ),
        );
      }
      return (columns: columns, scale: k, lines: lines);
    }

    final three = at(3);
    if (three.scale >= threeColumnScale) return three;
    final two = at(2);
    if (two.scale >= twoColumnScale) return two;
    return at(1);
  }

  @override
  Widget build(BuildContext context) {
    final style = UrgentAreaTile.labelStyle(Theme.of(context));
    final pick = onSelect;
    return LayoutBuilder(
      builder: (context, c) {
        final plan = planOf(
          [for (final it in items) it.label],
          style,
          c.maxWidth,
          MediaQuery.textScalerOf(context),
          Directionality.of(context),
        );
        final columns = plan.columns;
        Widget tile(int i) {
          final it = items[i];
          return UrgentAreaTile(
            key: UrgentAreas.tileKey(it.key),
            label: it.label,
            glyph: it.glyph,
            selected: selected == it.key,
            error: error,
            scale: plan.scale,
            lines: plan.lines,
            row: columns == 1,
            onTap: pick == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    pick(it.key);
                  },
          );
        }

        // Qatorlar doim to'la (2026-12-02, egasi: yetim element yo'q): 10 ta 3 ustunda — 3 + 3 + 2 + 2, oxirgi
        // qatordagilar qatorni teng bo'lib oladi; 2 ustunda yolg'iz qolgani — butun qator ([gridRows]).
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final row in gridRowSpans(items.length, columns)) ...[
              if (row.start > 0) const SizedBox(height: gap),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var j = row.start; j < row.start + row.count; j++) ...[
                    if (j > row.start) const SizedBox(width: gap),
                    Expanded(child: tile(j)),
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

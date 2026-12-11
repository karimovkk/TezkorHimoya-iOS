import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_area_tile.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_glyphs.dart';

/// Aloqa turining bitta varianti (ikkinchi fikr: video yoki chat).
class UrgentChannelOption {
  const UrgentChannelOption({
    required this.value,
    required this.glyph,
    required this.title,
    required this.detail,
    required this.price,
  });

  /// `video` | `chat`.
  final String value;

  /// [UrgentGlyphs.channel] dagi rasm.
  final String glyph;
  final String title;

  /// Qisqa shart ("30 daqiqa", "Yozma muloqot").
  final String detail;

  /// Shu tanlov bilan jami narx ('' — narx yo'q).
  final String price;
}

/// Aloqa turi kartasi — "Muammo qaysi sohaga tegishli?" kartalari va SOS
/// vaziyat kartalari uslubida (2026-11-21): oq karta, tepada fonsiz glif,
/// ostida nom, qisqa shart va narx (hammasi o'rtada). Tanlangani — ko'k
/// chegara, och ko'k fon, nomi ko'k va burchakda ✓.
///
/// [scale] — matnlar shu ko'paytuvchida (eng uzun so'z sig'sin; [UrgentChannelCards]
/// hisoblaydi). Ichida `LayoutBuilder` yo'q — yonma-yon kartalar
/// `IntrinsicHeight` bilan bir xil balandlikda.
class UrgentChannelCard extends StatelessWidget {
  const UrgentChannelCard({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
    this.scale = 1,
  });

  final UrgentChannelOption option;
  final bool selected;
  final VoidCallback onTap;
  final double scale;

  static const padding = EdgeInsets.fromLTRB(12, 14, 12, 12);
  static const glyphWidth = 46.0;
  static const glyphHeight = 37.0;

  static TextStyle titleStyle(ThemeData theme) => theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700);

  static TextStyle detailStyle(ThemeData theme) =>
      theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.3);

  static TextStyle priceStyle(ThemeData theme) => theme.textTheme.titleSmall!.copyWith(
    fontWeight: FontWeight.w700,
    color: theme.colorScheme.onSurface,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final duration = motionDurationOf(context, const Duration(milliseconds: 180));
    final shape = BorderRadius.circular(UrgentAreaTile.radius);
    final card = dark ? cs.surfaceContainerLow : cs.surface;
    final fill = selected ? Color.alphaBlend(cs.primary.withValues(alpha: dark ? 0.16 : 0.08), card) : card;
    final edge = selected ? cs.primary : (dark ? cs.outlineVariant : cs.outlineVariant.withValues(alpha: 0));
    final o = option;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: [o.title, o.detail, o.price].where((s) => s.isNotEmpty).join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: PressScale(
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: shape,
            border: Border.all(color: edge, width: UrgentAreaTile.border),
            boxShadow: dark
                ? null
                : [
                    BoxShadow(color: cs.shadow.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 6)),
                    BoxShadow(color: cs.shadow.withValues(alpha: 0.03), blurRadius: 3, offset: const Offset(0, 1)),
                  ],
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                children: [
                  Padding(
                    padding: padding,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: UrgentGlyph(o.glyph, width: glyphWidth, height: glyphHeight),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          o.title,
                          textAlign: TextAlign.center,
                          style: FitText.scaled(titleStyle(theme).copyWith(color: selected ? cs.primary : null), scale),
                        ),
                        if (o.detail.isNotEmpty)
                          Text(o.detail, textAlign: TextAlign.center, style: FitText.scaled(detailStyle(theme), scale)),
                        if (o.price.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(o.price, textAlign: TextAlign.center, style: FitText.scaled(priceStyle(theme), scale)),
                        ],
                      ],
                    ),
                  ),
                  PositionedDirectional(
                    top: 8,
                    end: 8,
                    child: UrgentCheckMark(on: selected, duration: duration),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Aloqa turlari (bittasi tanlanadi): hamma matnning eng uzun so'zi yarim
/// enga sig'sa — yonma-yon, bir xil balandlikda; sig'masa (tor ekran, katta
/// matn) — ustma-ust, to'liq enda.
class UrgentChannelCards extends StatelessWidget {
  const UrgentChannelCards({super.key, required this.options, required this.selected, required this.onSelect});

  final List<UrgentChannelOption> options;

  /// Tanlangan [UrgentChannelOption.value].
  final String selected;
  final ValueChanged<String> onSelect;

  static const gap = 10.0;

  /// Yonma-yon joylashuvda matn shu nisbatgacha kichraysa ham mayli.
  static const _sideBySideScale = 0.85;

  /// Matn eng ko'pi bilan shu nisbatgacha kichrayadi.
  static const _minScale = 0.6;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final painter = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        );
        double word(String text, TextStyle style) {
          if (text.isEmpty) return 0;
          painter
            ..text = TextSpan(text: text, style: style)
            ..layout();
          return painter.minIntrinsicWidth;
        }

        // Kartadagi eng uzun so'z (✓ glif yonida, matnlar undan pastda — joy olmaydi).
        double widest(UrgentChannelOption o) => [
          word(o.title, UrgentChannelCard.titleStyle(theme)),
          word(o.detail, UrgentChannelCard.detailStyle(theme)),
          word(o.price, UrgentChannelCard.priceStyle(theme)),
        ].reduce(math.max);

        final need = [for (final o in options) widest(o)];
        painter.dispose();
        double inner(int columns) =>
            (c.maxWidth - gap * (columns - 1)) / columns -
            UrgentChannelCard.padding.horizontal -
            UrgentAreaTile.border * 2;
        final n = options.length;
        final side = n > 1 && c.maxWidth.isFinite && need.every((w) => w * _sideBySideScale <= inner(n));
        final room = inner(side ? n : 1);
        double scaleOf(int i) => need[i] <= room ? 1 : math.max(_minScale, room / need[i] * 0.99);
        Widget card(int i) => UrgentChannelCard(
          key: ValueKey('urgent-channel-${options[i].value}'),
          option: options[i],
          selected: options[i].value == selected,
          scale: scaleOf(i),
          onTap: () {
            if (options[i].value == selected) return;
            HapticFeedback.selectionClick();
            onSelect(options[i].value);
          },
        );
        if (side) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < n; i++) ...[if (i > 0) const SizedBox(width: gap), Expanded(child: card(i))],
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < n; i++) ...[if (i > 0) const SizedBox(height: gap), card(i)],
          ],
        );
      },
    );
  }
}

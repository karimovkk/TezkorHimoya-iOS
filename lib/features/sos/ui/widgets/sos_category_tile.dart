import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';

/// Bitta vaziyat turi (tanlov kartasi): tepada fonsiz belgi, ostida nomi.
///
/// Tanlangani — ko'k chegara, och ko'k fon va burchakda ✓ (faqat rang bilan
/// emas). Boshqa tur tanlangan bo'lsa belgi biroz xiraroq ([dimmed]).
/// Nom uchun joy hamma kartada ikki qator; uzun so'z sig'masa shrift
/// kichrayadi — so'z o'rtasidan bo'linmaydi.
class SosCategoryTile extends StatelessWidget {
  const SosCategoryTile({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.dimmed = false,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool dimmed;

  /// null — tanlab bo'lmaydi (so'rov ketyapti).
  final VoidCallback? onTap;

  static const padding = EdgeInsets.fromLTRB(6, 14, 6, 10);
  static const iconSize = 40.0;
  static const fontSize = 13.0;
  static const lineHeight = 1.2;

  /// Uzun so'z shu nisbatgacha kichrayadi.
  static const minScale = 0.6;
  static const _radius = 18.0;

  static TextStyle? labelStyle(ThemeData theme) =>
      theme.textTheme.labelLarge?.copyWith(fontSize: fontSize, height: lineHeight, letterSpacing: 0);

  /// Matndagi eng uzun so'zning kengligi (so'z bo'linmasligi uchun).
  static double longestWord(BuildContext context, String text, TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final w = painter.minIntrinsicWidth;
    painter.dispose();
    return w;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180);
    final shape = BorderRadius.circular(_radius);
    final base = labelStyle(theme)?.copyWith(color: selected ? cs.primary : cs.onSurface);
    final labelBox = MediaQuery.textScalerOf(context).scale(fontSize) * lineHeight * 2 + 2;
    // Fon shaffof emas: aks holda ostidagi soya ko'rinib, tanlangan karta kulrang tusga kiradi.
    final card = dark ? cs.surfaceContainerLow : cs.surface;
    final fill = selected ? Color.alphaBlend(cs.primary.withValues(alpha: dark ? 0.16 : 0.08), card) : card;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: PressScale(
        enabled: onTap != null,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: shape,
            border: Border.all(
              color: selected ? cs.primary : (dark ? cs.outlineVariant : cs.outlineVariant.withValues(alpha: 0)),
              width: 1.5,
            ),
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
                    child: LayoutBuilder(
                      builder: (context, c) {
                        // Eng uzun so'z sig'masa — shrift kichrayadi (harflar oralig'i
                        // kichraymaydi, shuning uchun qayta o'lchanadi).
                        var k = 1.0;
                        var width = longestWord(context, label, base);
                        for (var pass = 0; pass < 3 && width > c.maxWidth && k > minScale; pass++) {
                          k = (k * c.maxWidth / width * 0.99).clamp(minScale, 1.0);
                          width = longestWord(context, label, base?.copyWith(fontSize: fontSize * k));
                        }
                        // Karta bo'yi hamma kartada bir xil (nom joyi — 2 qator); belgi va nom bitta guruh bo'lib
                        // o'rtada (2026-12-04, egasi: bir qatorli nom ikki qatorlik joyning o'rtasiga tushib, belgi
                        // bilan nom orasida bo'shliq qolardi).
                        return SizedBox(
                          height: iconSize + 6 + labelBox,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconTile(icon: icon, size: iconSize, selected: dimmed ? false : null),
                              const SizedBox(height: 6),
                              ConstrainedBox(
                                constraints: BoxConstraints(maxHeight: labelBox),
                                child: Text(
                                  label,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: base?.copyWith(fontSize: fontSize * k),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  PositionedDirectional(
                    top: 8,
                    end: 8,
                    child: AnimatedScale(
                      scale: selected ? 1 : 0,
                      duration: duration,
                      curve: selected ? Curves.easeOutBack : Curves.easeIn,
                      child: DecoratedBox(
                        decoration: BoxDecoration(shape: BoxShape.circle, color: cs.primary),
                        child: SizedBox.square(
                          dimension: 18,
                          child: Icon(AppIcons.check, size: 12, color: cs.onPrimary),
                        ),
                      ),
                    ),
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

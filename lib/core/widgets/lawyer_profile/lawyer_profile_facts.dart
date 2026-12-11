import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';

/// Profil boshidagi bitta ko'rsatkich: katta qiymat ("4,8", "7 yil", "12") va
/// ostida nomi ("12 ta baho", "Advokatlik tajribasi").
class LawyerProfileFact {
  const LawyerProfileFact({
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
    this.accent = false,
    this.a11y,
  });

  final String value;
  final String label;

  /// Qiymat oldidagi kichik belgi (reytingda — oltin yulduz).
  final IconData? icon;
  final Color? iconColor;

  /// Qiymat brend ko'kida ("Yangi").
  final bool accent;

  /// Ekran o'quvchi matni (null — "nomi: qiymati").
  final String? a11y;
}

/// Ko'rsatkichlar qatori (mutaxassis profili): teng enli kataklar, orasida
/// ingichka chiziq. Karta o'lchami matn uzunligiga qarab o'zgarmaydi:
///
/// - qiymat bitta qatorda (sig'masa shrift kichrayadi, "…" yo'q);
/// - nom uchun hamma katakda bir xil — ikki qatorlik — joy; nom ikki qatorga
///   so'z bo'linmay sig'maguncha shrift biroz kichrayadi (hamma katakda bir xil
///   ulush, [minLabelScale] gacha);
/// - shunda ham sig'masa (tor ekran, katta matn) — kataklar ustma-ust
///   qatorlarga aylanadi (chapda nom, o'ngda qiymat).
class LawyerProfileFacts extends StatelessWidget {
  const LawyerProfileFacts({super.key, required this.facts});

  final List<LawyerProfileFact> facts;

  /// [i]-katakning kaliti (testlar: kataklar balandligi bir xil).
  static ValueKey<String> cellKey(int i) => ValueKey('lawyer-profile-fact-$i');

  static const minLabelScale = 0.78;
  static const minValueScale = 0.62;
  static const _cellPadding = EdgeInsets.fromLTRB(6, 14, 6, 12);
  static const _labelLines = 2;
  static const _gap = 4.0;

  static TextStyle valueStyleOf(ThemeData theme) =>
      theme.textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w700, fontSize: 20, height: 1.15);

  static TextStyle labelStyleOf(ThemeData theme) =>
      theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.25);

  /// Hamma nom [width] ga ikki qatorga so'z bo'linmay sig'adigan shrift ulushi
  /// (null — [minLabelScale] da ham sig'maydi).
  static double? labelScale(
    List<String> labels,
    TextStyle style,
    double width,
    TextScaler scaler,
    TextDirection direction,
  ) {
    if (width <= 0) return null;
    final painter = TextPainter(textDirection: direction, textScaler: scaler, textAlign: TextAlign.center);
    bool fits(double k) {
      final s = FitText.scaled(style, k);
      for (final label in labels) {
        painter
          ..text = TextSpan(text: label, style: s)
          ..layout();
        if (painter.minIntrinsicWidth > width) return false;
        painter.layout(maxWidth: width);
        if (painter.computeLineMetrics().length > _labelLines) return false;
      }
      return true;
    }

    double? out;
    for (var k = 1.0; k >= minLabelScale - 0.001; k -= 0.04) {
      if (fits(k)) {
        out = k;
        break;
      }
    }
    painter.dispose();
    return out;
  }

  /// Hamma qiymat [width] ga bitta qatorda [minValueScale] da sig'adimi.
  static bool valuesFit(
    List<LawyerProfileFact> facts,
    TextStyle style,
    double width,
    TextScaler scaler,
    TextDirection direction,
  ) {
    final painter = TextPainter(textDirection: direction, textScaler: scaler, maxLines: 1);
    var ok = true;
    for (final f in facts) {
      final room = width - (f.icon == null ? 0 : scaler.scale(18) + 4);
      painter
        ..text = TextSpan(text: f.value, style: FitText.scaled(style, minValueScale))
        ..layout();
      if (painter.width > room) {
        ok = false;
        break;
      }
    }
    painter.dispose();
    return ok;
  }

  @override
  Widget build(BuildContext context) {
    if (facts.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final valueStyle = valueStyleOf(theme);
    final labelStyle = labelStyleOf(theme);
    final line = cs.outlineVariant.withValues(alpha: dark ? 0.5 : 0.7);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? cs.surfaceContainer : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final n = facts.length;
          final cell = (box.maxWidth - (n - 1)) / n;
          final text = cell - _cellPadding.horizontal;
          final k = labelScale([for (final f in facts) f.label], labelStyle, text, scaler, direction);
          final inRow = k != null && valuesFit(facts, valueStyle, text, scaler, direction);
          if (!inRow) return _Stacked(facts: facts, valueStyle: valueStyle, labelStyle: labelStyle, line: line);
          final label = FitText.scaled(labelStyle, k);
          // Hamma katak bir xil balandlikda: qiymat — bitta qator joyi, nom —
          // ikki qator joyi (qisqa nom ham shu joyning o'rtasida).
          double heightOf(String sample, TextStyle style) {
            final probe = TextPainter(
              text: TextSpan(text: sample, style: style),
              textDirection: direction,
              textScaler: scaler,
            )..layout();
            final h = probe.height;
            probe.dispose();
            return h;
          }

          final valueBox = heightOf('A', valueStyle);
          final labelBox = heightOf('A\nA', label);
          final cellHeight = _cellPadding.vertical + valueBox + _gap + labelBox;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < n; i++) ...[
                if (i > 0)
                  SizedBox(
                    height: cellHeight,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: VerticalDivider(width: 1, thickness: 1, color: line),
                    ),
                  ),
                Expanded(
                  child: _Cell(
                    key: cellKey(i),
                    fact: facts[i],
                    valueStyle: valueStyle,
                    labelStyle: label,
                    valueBox: valueBox,
                    labelBox: labelBox,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    super.key,
    required this.fact,
    required this.valueStyle,
    required this.labelStyle,
    required this.valueBox,
    required this.labelBox,
  });

  final LawyerProfileFact fact;
  final TextStyle valueStyle;
  final TextStyle labelStyle;
  final double valueBox;
  final double labelBox;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final f = fact;
    final scaler = MediaQuery.textScalerOf(context);
    final value = valueStyle.copyWith(color: f.accent ? cs.primary : null);
    return Semantics(
      label: f.a11y ?? l.lawyerProfileFactA11y(f.label, f.value),
      excludeSemantics: true,
      child: Padding(
        padding: LawyerProfileFacts._cellPadding,
        child: Column(
          children: [
            SizedBox(
              height: valueBox,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (f.icon != null) ...[
                    Icon(f.icon, size: scaler.scale(18), color: f.iconColor ?? cs.primary),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: FitText(
                      f.value,
                      style: value,
                      minScale: LawyerProfileFacts.minValueScale,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: LawyerProfileFacts._gap),
            // Nom qiymat ostidan boshlanadi — hamma katakda bir chiziqdan (2026-12-04, egasi: bir qatorli nom ikki
            // qatorlik joyning o'rtasiga tushib, qo'shnilaridan pastda va qiymatdan uzoqda turardi).
            SizedBox(
              height: labelBox,
              child: Align(
                alignment: Alignment.topCenter,
                child: Text(f.label, textAlign: TextAlign.center, style: labelStyle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tor ekran / katta matn: har ko'rsatkich alohida qatorda — chapda nom
/// (o'raladi), o'ngda qiymat.
class _Stacked extends StatelessWidget {
  const _Stacked({required this.facts, required this.valueStyle, required this.labelStyle, required this.line});

  final List<LawyerProfileFact> facts;
  final TextStyle valueStyle;
  final TextStyle labelStyle;
  final Color line;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final scaler = MediaQuery.textScalerOf(context);
    final label = labelStyle.copyWith(color: cs.onSurface, fontSize: (labelStyle.fontSize ?? 12) + 1);
    return Column(
      children: [
        for (var i = 0; i < facts.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, indent: 14, endIndent: 14, color: line),
          Semantics(
            key: LawyerProfileFacts.cellKey(i),
            label: facts[i].a11y ?? l.lawyerProfileFactA11y(facts[i].label, facts[i].value),
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: LayoutBuilder(
                builder: (context, box) {
                  final f = facts[i];
                  final valueMax = math.max(48.0, box.maxWidth * 0.48);
                  final valueText = valueStyle.copyWith(color: f.accent ? cs.primary : null);
                  final iconRoom = f.icon == null ? 0.0 : scaler.scale(18) + 4;
                  Widget value() => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (f.icon != null) ...[
                        Icon(f.icon, size: scaler.scale(18), color: f.iconColor ?? cs.primary),
                        const SizedBox(width: 4),
                      ],
                      Flexible(child: FitText(f.value, style: valueText, minScale: 0.5)),
                    ],
                  );
                  // Qiymat o'z enida (ko'pi bilan [valueMax]); nomning eng uzun so'zi
                  // qolgan joyga (shrift 0,6 gacha kichrayib) sig'masa — qiymat nom ostida.
                  final direction = Directionality.of(context);
                  final probe = TextPainter(
                    text: TextSpan(text: f.value, style: valueText),
                    textDirection: direction,
                    textScaler: scaler,
                  )..layout();
                  final valueWidth = math.min(valueMax, probe.width + iconRoom);
                  probe
                    ..text = TextSpan(text: f.label, style: FitText.scaled(label, 0.6))
                    ..layout();
                  final labelWord = probe.minIntrinsicWidth;
                  probe.dispose();
                  if (labelWord > box.maxWidth - 12 - valueWidth) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FitText(f.label, style: label, minScale: 0.6),
                        const SizedBox(height: 4),
                        value(),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: FitText(f.label, style: label, minScale: 0.6)),
                      const SizedBox(width: 12),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: valueMax),
                        child: value(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}

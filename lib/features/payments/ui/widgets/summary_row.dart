import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';

/// "Nom — qiymat" qatori (to'lov xulosasi): qiymat o'ng chetda.
/// [emphasize] — asosiy summa (katta, qalin).
///
/// Tor ekran yoki katta matnda nom va qiymatning eng uzun so'zlari bir qatorga
/// sig'masa (masalan "Tezkor Himoya.AI Lite" 320 pt × 2 da) — qiymat nom ostiga
/// tushadi (o'ng chetda) va kerak bo'lsa shrifti kichrayadi: "…" yo'q, so'z
/// o'rtasidan bo'linmaydi.
class SummaryRow extends StatelessWidget {
  const SummaryRow({super.key, required this.label, required this.value, this.emphasize = false, this.trailing});

  final String label;

  /// '' — faqat [trailing] (masalan, holat belgisi).
  final String value;
  final bool emphasize;

  /// Qiymat oldidagi qo'shimcha (yuklanish belgisi yoki holat).
  final Widget? trailing;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final labelStyle = emphasize
        ? theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600)
        : theme.textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant);
    final valueStyle = emphasize
        ? theme.textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: emphasize ? 8 : 7),
      child: LayoutBuilder(
        builder: (context, c) {
          final row = Row(
            children: [
              Expanded(child: Text(label, style: labelStyle)),
              if (trailing != null) ...[const SizedBox(width: _gap), trailing!],
              if (value.isNotEmpty) ...[
                const SizedBox(width: _gap),
                Flexible(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(value, textAlign: TextAlign.end, style: valueStyle),
                  ),
                ),
              ],
            ],
          );
          // Faqat belgi (holat): sig'masa belgi keyingi qatorga o'tadi — nom siqilib bo'linmaydi.
          if (value.isEmpty && trailing != null) {
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: _gap,
              runSpacing: 4,
              children: [
                Text(label, style: labelStyle),
                trailing!,
              ],
            );
          }
          if (value.isEmpty || trailing != null || !c.hasBoundedWidth) return row;
          final scaler = MediaQuery.textScalerOf(context);
          final direction = Directionality.of(context);
          double longestWord(String text, TextStyle style) {
            final painter = TextPainter(
              text: TextSpan(text: text, style: style),
              textDirection: direction,
              textScaler: scaler,
            )..layout();
            final w = painter.minIntrinsicWidth;
            painter.dispose();
            return w;
          }

          // Ikkala tomonning eng uzun so'zi yonma-yon sig'adimi (Expanded / Flexible yarmi).
          final half = (c.maxWidth - _gap) / 2;
          final fits = longestWord(label, labelStyle) <= half && longestWord(value, valueStyle) <= half;
          if (fits) return row;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: labelStyle),
              const SizedBox(height: 2),
              FitText(value, style: valueStyle, textAlign: TextAlign.end),
            ],
          );
        },
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fit_text.dart';

/// Fayl nomi yoki papka yo'li: `_ . - , ; ) ] /` dan keyin ko'rinmas bo'linish joyi qo'yiladi — bo'shliqsiz uzun nom
/// ("ijara_shartnomasi_yunusobod_2026.pdf") so'z o'rtasidan emas, shu joylardan o'raladi. Eng uzun bo'lak (bo'shliq
/// yoki bo'linish joyigacha) ham sig'masa — shrift [minScale] gacha kichrayadi; "…" bilan hech qachon kesilmaydi.
///
/// `FitText` bu yerda yaramaydi: matn o'lchovi (`minIntrinsicWidth`) ko'rinmas bo'linish joyini hisobga olmaydi va
/// butun nomni bitta so'z deb kichraytirib yuborardi (qator esa o'sha joydan to'g'ri bo'linadi).
class FileNameText extends StatelessWidget {
  const FileNameText(this.name, {super.key, required this.style, this.minScale = 0.7, this.breaks = true});

  final String name;
  final TextStyle style;
  final double minScale;

  /// false — [name] da bo'linish joylari allaqachon qo'yilgan (masalan, "yo'l · hajm · sana" qatorida faqat yo'lga:
  /// "1,9 MB" dagi vergul bo'linish joyi bo'lmasin).
  final bool breaks;

  /// Ko'rinmas bo'linish joyi (U+200B).
  static const zwsp = '\u200B';

  /// [name] — ko'rinmas bo'linish joylari bilan.
  static String breakable(String name) =>
      name.replaceAllMapped(RegExp(r'([_.\-,;)\]/])(?=[^\s_.\-/])'), (m) => '${m.group(1)}$zwsp');

  /// Bo'shliq va ko'rinmas bo'linish joylari orasidagi eng uzun bo'lak eni.
  static double longestPart(String text, TextStyle style, TextScaler scaler, TextDirection direction) {
    final painter = TextPainter(textDirection: direction, textScaler: scaler, maxLines: 1);
    var max = 0.0;
    for (final part in text.split(RegExp('[\\s$zwsp]+'))) {
      if (part.isEmpty) continue;
      painter
        ..text = TextSpan(text: part, style: style)
        ..layout();
      max = math.max(max, painter.width);
    }
    painter.dispose();
    return max;
  }

  @override
  Widget build(BuildContext context) {
    final text = breaks ? breakable(name) : name;
    final effective = DefaultTextStyle.of(context).style.merge(style);
    return LayoutBuilder(
      builder: (context, c) {
        var k = 1.0;
        if (c.maxWidth.isFinite && c.maxWidth > 0) {
          final scaler = MediaQuery.textScalerOf(context);
          final direction = Directionality.of(context);
          // Harflar orasi va shrift chiziqli kichraymaydi — bir necha marta o'lchanadi.
          for (var pass = 0; pass < 4; pass++) {
            final w = longestPart(text, FitText.scaled(effective, k), scaler, direction);
            if (w <= c.maxWidth || k <= minScale) break;
            k = math.max(minScale, k * c.maxWidth / w * 0.99);
          }
        }
        return Text(text, style: FitText.scaled(effective, k));
      },
    );
  }
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Qatorlari teng bo'lingan matn (mutaxassis profili: ism, "Advokat ·
/// Toshkent shahri", xizmat nomi, izohlar).
///
/// - Eng uzun so'z sig'masa (tor ekran, katta matn) shrift u sig'guncha
///   kichrayadi ([minScale] gacha) — so'z o'rtasidan bo'linmaydi.
/// - Matn eni qatorlar soni o'zgarmaydigan eng tor kenglikkacha
///   toraytiriladi — qatorlar teng bo'ladi.
/// - Shunda ham oxirgi qatorda bitta so'z qolsa (matnda 3 va ko'p so'z
///   bo'lsa), oxirgi ikki so'z bo'linmas bo'shliq bilan bog'lanadi — ular
///   birga ko'chadi ("mutaxassisga ko'rinmaydi."); juftlik qatorga sig'masa
///   shrift biroz kichrayadi, baribir sig'masa — so'z yolg'iz qoladi (boshqa
///   iloji yo'q: ikki so'z bir qatorga sig'maydi).
///
/// `maxLines` yo'q — matn hech qachon "…" bilan kesilmaydi.
class BalancedText extends StatelessWidget {
  const BalancedText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign = TextAlign.center,
    this.minScale = 0.6,
  });

  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final double minScale;

  static const _nbsp = ' ';

  /// [width] da: shrift ulushi, qatorlari teng bo'lingan matn eni va
  /// ko'rsatiladigan matn (oxirgi ikki so'zi bog'langan bo'lishi mumkin).
  static ({double scale, double width, String text}) layout({
    required String text,
    required TextStyle style,
    required double width,
    required TextScaler scaler,
    required TextDirection direction,
    double minScale = 0.6,
  }) {
    final size = style.fontSize ?? 14;
    final painter = TextPainter(textDirection: direction, textScaler: scaler);
    TextStyle at(double k) => k == 1 ? style : style.copyWith(fontSize: size * k);

    double word(String t, double k) {
      painter
        ..text = TextSpan(text: t, style: at(k))
        ..layout();
      return painter.minIntrinsicWidth;
    }

    int lines(String t, double k, double w) {
      painter
        ..text = TextSpan(text: t, style: at(k))
        ..layout(maxWidth: w);
      return painter.computeLineMetrics().length;
    }

    // Qatorlar soni o'zgarmaydigan eng tor en (ikkilik qidiruv, 1 pt aniqlikda).
    double narrowest(String t, double k) {
      final n = lines(t, k, width);
      if (n <= 1) return width;
      var lo = math.min(word(t, k), width);
      var hi = width;
      while (hi - lo > 1) {
        final mid = (lo + hi) / 2;
        if (lines(t, k, mid) <= n) {
          hi = mid;
        } else {
          lo = mid;
        }
      }
      return math.min(width, hi + 1);
    }

    // [w] enda oxirgi qatorda bitta so'z yolg'iz qoladimi.
    bool orphan(String t, double k, double w) {
      painter
        ..text = TextSpan(text: t, style: at(k))
        ..layout(maxWidth: w);
      final metrics = painter.computeLineMetrics();
      if (metrics.length < 2) return false;
      final last = metrics.last;
      final start = painter.getPositionForOffset(Offset(last.left + 1, last.baseline - 2)).offset;
      return !t.substring(start).trim().contains(' ');
    }

    var k = 1.0;
    if (!width.isFinite || width <= 0) {
      painter.dispose();
      return (scale: k, width: width, text: text);
    }
    for (var pass = 0; pass < 4; pass++) {
      final w = word(text, k);
      if (w <= width || k <= minScale) break;
      k = math.max(minScale, k * width / w * 0.99);
    }
    var out = text;
    var best = narrowest(out, k);
    final trimmed = text.trimRight();
    final cut = trimmed.lastIndexOf(' ');
    final words = trimmed.split(' ').where((w) => w.isNotEmpty).length;
    if (words >= 3 && cut > 0 && orphan(out, k, best)) {
      final glued = '${trimmed.substring(0, cut)}$_nbsp${trimmed.substring(cut + 1)}';
      var pair = word(glued, k);
      // Juftlik sig'masa — shrift biroz (ko'pi bilan 12 %) kichrayadi.
      if (pair > width) {
        final k2 = math.max(math.max(minScale, k * 0.88), k * width / pair * 0.99);
        if (word(glued, k2) <= width) {
          k = k2;
          pair = word(glued, k);
        }
      }
      if (pair <= width) {
        out = glued;
        best = narrowest(out, k);
      }
    }
    painter.dispose();
    return (scale: k, width: best, text: out);
  }

  @override
  Widget build(BuildContext context) {
    final effective = DefaultTextStyle.of(context).style.merge(style);
    return LayoutBuilder(
      builder: (context, c) {
        final r = layout(
          text: text,
          style: effective,
          width: c.maxWidth,
          scaler: MediaQuery.textScalerOf(context),
          direction: Directionality.of(context),
          minScale: minScale,
        );
        final scaled = r.scale == 1 ? effective : effective.copyWith(fontSize: (effective.fontSize ?? 14) * r.scale);
        return Align(
          alignment: switch (textAlign) {
            TextAlign.left || TextAlign.start => AlignmentDirectional.centerStart,
            TextAlign.right || TextAlign.end => AlignmentDirectional.centerEnd,
            _ => Alignment.center,
          },
          widthFactor: 1,
          child: SizedBox(
            width: r.width.isFinite ? r.width : null,
            child: Text(r.text, textAlign: textAlign, style: scaled, semanticsLabel: r.text == text ? null : text),
          ),
        );
      },
    );
  }
}

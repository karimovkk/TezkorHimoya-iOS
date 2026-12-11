import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';

/// Tungi (qorong'i ko'k) sahifadagi segmentli tanlagich — tariflar
/// vitrinasi (2026-11-20): shaffof "shisha" kapsula, tanlangani — oq
/// tabletka va to'q yozuv. Ranglar temadan (`AppTheme.aiNight`).
///
/// - Har segment kamida [minHeight] (48 pt) — bosish maydoni.
/// - Yozuv bir qatorga sig'masa, avval shrift [lineScale] gacha kichrayib bir
///   qatorda qoladi (standart — kichraymaydi); u ham yetmasa so'z chegarasida
///   keyingi qatorga o'tadi; eng uzun so'z ham sig'masa shrift kichrayadi (eng
///   kami [minScale]) — "…" yo'q, so'z bo'linmaydi. Hamma segment bir xil
///   balandlikda.
/// - [badges] — yozuv yonidagi kichik ko'k belgi (masalan, "−10%"); yonida
///   joy bo'lmasa yozuv ostiga tushadi.
/// - Ekran o'quvchi: har segment — guruhdagi tanlanadigan tugma
///   ([semanticLabel] — guruh nomi).
class GlassSegments extends StatelessWidget {
  const GlassSegments({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.badges = const {},
    this.semanticLabel,
    this.lineScale = 1,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int>? onChanged;

  /// Segment indeksi → yonidagi belgi matni.
  final Map<int, String> badges;
  final String? semanticLabel;

  /// Yozuv bir qatorda qolishi uchun shrift shu ulushgacha kichrayishi mumkin
  /// (1 — kichraymaydi, darhol o'raladi). O'lchovlarga ham shu beriladi.
  final double lineScale;

  static const minHeight = 48.0;
  static const minScale = 0.7;

  /// Kapsula ichki chetlari, segment ichidagi chetlar, belgi oralig'i.
  static const _pad = 4.0;
  static const _hPad = 8.0;
  static const _vPad = 6.0;
  static const _badgeGap = 6.0;

  // Harf oralig'i va qator balandligi aniq — o'lchov qaysi `DefaultTextStyle` ostida bo'lmasin, chizilgani bilan bir xil.
  static const _labelStyle = TextStyle(
    fontFamily: AppText.display,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.25,
  );
  static const _badgeStyle = TextStyle(
    fontFamily: AppText.display,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.2,
  );

  /// [width] kenglikdagi tanlagich balandligi (sahifa tepasini oldindan
  /// o'lchash uchun — chizilgani bilan bir xil; [lineScale] — vidjetniki).
  static double heightOf(
    BuildContext context, {
    required List<String> labels,
    required double width,
    Map<int, String> badges = const {},
    double lineScale = 1,
  }) => _layouts(_Measure.of(context), labels, badges, width, lineScale).$2 + 2 * _pad;

  static (List<_SegmentLayout>, double) _layouts(
    _Measure m,
    List<String> labels,
    Map<int, String> badges,
    double width,
    double lineScale,
  ) {
    final content = math.max(0.0, (width - 2 * _pad) / labels.length - 2 * _hPad);
    final layouts = [for (var i = 0; i < labels.length; i++) m.layout(labels[i], badges[i], content, lineScale)];
    final inner = layouts.fold<double>(minHeight - 2 * _pad, (h, x) => math.max(h, x.height + 2 * _vPad));
    return (layouts, inner);
  }

  /// [width] kenglikdagi tanlagichda har yozuv (belgisi bilan) bitta qatorga
  /// sig'adimi — to'liq shriftda yoki [minScale] gacha kichrayib (vidjetning
  /// [lineScale] i bilan bir xil bering). Sig'masa sahifa tanlagichni alohida
  /// qatorga qo'yadi.
  static bool fitsOneLine(
    BuildContext context, {
    required List<String> labels,
    required double width,
    Map<int, String> badges = const {},
    double minScale = 1,
  }) {
    if (labels.isEmpty) return true;
    final (layouts, _) = _layouts(_Measure.of(context), labels, badges, width, minScale);
    return layouts.every((x) => x.inline);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final m = _Measure.of(context);
    // "Harakatni kamaytirish": Android `disableAnimations` yoki iOS `reduceMotion`.
    final still = MediaQuery.disableAnimationsOf(context) || MediaQuery.reduceMotionOf(context);
    final duration = still ? Duration.zero : const Duration(milliseconds: 220);
    return LayoutBuilder(
      builder: (context, c) {
        final (layouts, inner) = _layouts(m, labels, badges, c.maxWidth, lineScale);
        final height = inner + 2 * _pad;
        return Semantics(
          container: true,
          label: semanticLabel,
          explicitChildNodes: true,
          child: Container(
            height: height,
            padding: const EdgeInsets.all(_pad),
            decoration: BoxDecoration(
              color: cs.onSurface.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(math.min(height / 2, 24)),
              border: Border.all(color: cs.onSurface.withValues(alpha: 0.12)),
            ),
            child: Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(child: _segment(context, m, i, layouts[i], inner, duration)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _segment(BuildContext context, _Measure m, int i, _SegmentLayout layout, double height, Duration duration) {
    final cs = Theme.of(context).colorScheme;
    final on = i == selected;
    final text = Text(
      labels[i],
      textAlign: TextAlign.center,
      style: FitText.scaled(
        m.label,
        layout.scale,
      ).copyWith(color: on ? AppColors.brandInk : cs.onSurface.withValues(alpha: 0.8)),
    );
    final badge = badges[i];
    final pill = badge == null
        ? null
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: AppColors.brandBlue, borderRadius: BorderRadius.circular(99)),
            child: Text(badge, maxLines: 1, style: m.badgeStyle.copyWith(color: cs.onPrimary)),
          );
    final content = pill == null
        ? text
        : layout.inline
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: text),
              const SizedBox(width: _badgeGap),
              pill,
            ],
          )
        : Column(mainAxisSize: MainAxisSize.min, children: [text, const SizedBox(height: 2), pill]);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: on,
        inMutuallyExclusiveGroup: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onChanged == null || on
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onChanged!(i);
                },
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            height: height,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: _hPad),
            decoration: BoxDecoration(
              color: on ? cs.onPrimary : cs.onPrimary.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(math.min(height / 2, 20)),
              boxShadow: on
                  ? [BoxShadow(color: cs.shadow.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 3))]
                  : null,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

typedef _SegmentLayout = ({double scale, bool inline, double height});

/// O'lchovlar chizilgan uslubning o'zida (sahifaning `DefaultTextStyle` i
/// bilan qo'shilgan) — o'lchov va chizish bir xil chiqsin.
class _Measure {
  _Measure(this.label, this.badgeStyle, this.scaler, this.direction);

  factory _Measure.of(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    return _Measure(
      base.merge(GlassSegments._labelStyle),
      base.merge(GlassSegments._badgeStyle),
      MediaQuery.textScalerOf(context),
      Directionality.of(context),
    );
  }

  final TextStyle label;
  final TextStyle badgeStyle;
  final TextScaler scaler;
  final TextDirection direction;

  Size _size(String text, TextStyle style) {
    final p = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final size = p.size;
    p.dispose();
    return size;
  }

  /// Yozuv bitta qatorda ([k] — shrift ulushi).
  Size line(String text, [double k = 1]) => _size(text, FitText.scaled(label, k));

  /// Belgi kapsulasi (chetlari bilan).
  Size badge(String text) {
    final s = _size(text, badgeStyle);
    return Size(s.width + 12, s.height + 4);
  }

  /// Segment ichi: yozuv (kerak bo'lsa kichraygan) va belgi yonida yoki ostida.
  _SegmentLayout layout(String text, String? badgeText, double content, double lineScale) {
    final b = badgeText == null ? Size.zero : badge(badgeText);
    final extra = badgeText == null ? 0.0 : GlassSegments._badgeGap + b.width;
    // Kichik zaxira: o'lchov va chizishdagi yaxlitlash farqi yozuvni ikkinchi qatorga tushirmasin.
    final room = content - 4 - extra;
    final one = line(text);
    if (one.width <= room) {
      return (scale: 1, inline: true, height: math.max(one.height, b.height));
    }
    // Bir qatorda qolishi uchun [lineScale] gacha kichrayadi (shrift va en deyarli chiziqli — tekshirib olinadi).
    if (lineScale < 1 && one.width > 0 && room > 0) {
      var k = room / one.width;
      for (var pass = 0; pass < 3 && k >= lineScale; pass++) {
        final scaled = line(text, k);
        if (scaled.width <= room) return (scale: k, inline: true, height: math.max(scaled.height, b.height));
        k *= 0.98;
      }
    }
    final fit = FitText.fit(
      text,
      label,
      scaler: scaler,
      direction: direction,
      maxWidth: content,
      minScale: GlassSegments.minScale,
    );
    return (scale: fit.scale, inline: false, height: fit.height + (badgeText == null ? 0 : 2 + b.height));
  }
}

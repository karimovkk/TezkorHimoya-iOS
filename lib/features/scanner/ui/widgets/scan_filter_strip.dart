import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/doc_requests/doc_scanner.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/doc_viewer/doc_viewer.dart' show DocPalette;
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';
import 'package:tezkor_himoya_app/features/scanner/data/scan_filter.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/widgets/scan_page_image.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/widgets/scan_raw_image.dart';

/// Filtrlar qatori (2026-12-02, CamScanner'dagidek 1:1): sahifa ostida bitta suriladigan qator — 7 ta karta,
/// har biri shu sahifaning o'zi shu filtr bilan (jonli eskiz), nomi kartaning pastki tasmasida (rasm ustida).
/// Tanlangani — ko'k chegara va ko'k tasma, burchagida "sozlash" belgisi ([onAdjust]: yorqinlik, kontrast,
/// tiniqlik); boshqasi bosilsa tasma va chegara silliq o'tadi, qator tanlanganni ko'rinadigan joyga suradi.
/// Ko'p sahifali skanda oxirida «Hammasiga» kartasi. Eskiz hali tayyor bo'lmasa — sahifa rasmi rang
/// matritsasi bilan (taxminiy), keyin aniq eskiz silliq almashadi. Matn ×1,6 dan oshmaydi.
class ScanFilterStrip extends StatefulWidget {
  const ScanFilterStrip({
    super.key,
    required this.value,
    required this.page,
    required this.thumbOf,
    required this.onChanged,
    this.onApplyAll,
    this.showApplyAll = true,
    this.onAdjust,
    this.adjusted = false,
  });

  final ScanFilter value;

  /// Eskiz tayyor bo'lguncha ko'rsatiladigan sahifa rasmi.
  final DocScanPage page;
  final ui.Image? Function(ScanFilter filter) thumbOf;
  final ValueChanged<ScanFilter> onChanged;

  /// «Hammasiga» (null — nofaol: hamma sahifada shu filtr).
  final VoidCallback? onApplyAll;

  /// Bitta sahifali skanda «Hammasiga» yo'q.
  final bool showApplyAll;

  /// Tanlangan kartadagi "sozlash" belgisi (null — belgi yo'q).
  final VoidCallback? onAdjust;

  /// Sahifa qo'lda sozlangan (belgi to'ldirilgan).
  final bool adjusted;

  static const _gap = 8.0;
  static const _pad = 16.0;

  /// Karta o'lchami (pt): CamScanner'dagidek tik, nom rasm ustidagi tasmada.
  static const cardWidth = 66.0;
  static const cardHeight = 88.0;

  /// Nomlar uchun umumiy shrift koeffitsienti (hamma nom bir xil o'lchamda — biri kichik, biri katta
  /// bo'lmasin): eng uzuni ham karta eniga bir qatorda sig'adi; buning uchun juda kichrayish kerak bo'lsa
  /// (katta matn, uzun ruscha nom) — nom ikki qatorga o'tadi va eng uzun so'z sig'adi ([wrap]).
  static ({double scale, bool wrap}) _labelScale(BuildContext context, List<String> labels, double width) {
    final style = _labelStyle(Theme.of(context), selected: true);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    double fit(Iterable<String> parts) {
      var k = 1.0;
      for (final s in parts) {
        painter
          ..text = TextSpan(text: s, style: style)
          ..layout();
        if (painter.width > width) k = math.min(k, width / painter.width);
      }
      return k * 0.98;
    }

    final line = fit(labels);
    if (line >= 0.72) {
      painter.dispose();
      return (scale: line, wrap: false);
    }
    final word = fit([for (final s in labels) ...s.split(' ')]);
    painter.dispose();
    return (scale: math.max(0.55, math.min(word, 0.98)), wrap: true);
  }

  static TextStyle _labelStyle(ThemeData theme, {required bool selected}) =>
      theme.textTheme.labelSmall!.copyWith(fontWeight: selected ? FontWeight.w700 : FontWeight.w600);

  static String labelOf(AppLocalizations l, ScanFilter f) => switch (f) {
    ScanFilter.original => l.scannerFilterOriginal,
    ScanFilter.lighten => l.scannerFilterLighten,
    ScanFilter.auto => l.scannerFilterAuto,
    ScanFilter.bright => l.scannerFilterBright,
    ScanFilter.eco => l.scannerFilterEco,
    ScanFilter.gray => l.scannerFilterGray,
    ScanFilter.bw => l.scannerFilterBw,
  };

  @override
  State<ScanFilterStrip> createState() => _ScanFilterStripState();
}

class _ScanFilterStripState extends State<ScanFilterStrip> {
  final _keys = {for (final f in ScanFilter.values) f: GlobalKey()};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(animate: false));
  }

  @override
  void didUpdateWidget(ScanFilterStrip old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(animate: true));
  }

  /// Tanlangan karta ko'rinadigan joyga (faqat qator suriladi).
  void _reveal({required bool animate}) {
    final ctx = _keys[widget.value]?.currentContext;
    if (!mounted || ctx == null) return;
    unawaited(
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
        duration: animate && !reduceMotionOf(context) ? const Duration(milliseconds: 260) : Duration.zero,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = [for (final f in ScanFilter.values) ScanFilterStrip.labelOf(l, f)];
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.6,
      child: Builder(
        builder: (context) {
          final (:scale, :wrap) = ScanFilterStrip._labelScale(context, labels, ScanFilterStrip.cardWidth - 8);
          return SizedBox(
            height: ScanFilterStrip.cardHeight + 12,
            child: ListView(
              key: const ValueKey('scan-filter-strip'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(ScanFilterStrip._pad, 6, ScanFilterStrip._pad, 6),
              children: [
                for (final f in ScanFilter.values) ...[
                  if (f != ScanFilter.values.first) const SizedBox(width: ScanFilterStrip._gap),
                  _FilterCard(
                    key: _keys[f],
                    label: ScanFilterStrip.labelOf(l, f),
                    labelScale: scale,
                    labelWrap: wrap,
                    filter: f,
                    page: widget.page,
                    thumb: widget.thumbOf(f),
                    selected: f == widget.value,
                    adjusted: widget.adjusted,
                    onAdjust: widget.onAdjust,
                    onTap: () => widget.onChanged(f),
                  ),
                ],
                if (widget.showApplyAll) ...[
                  const SizedBox(width: ScanFilterStrip._gap),
                  _ApplyAllCard(label: l.scannerFilterAll, scale: scale, onTap: widget.onApplyAll),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// «Hammasiga»: filtrlar qatorining oxirida, karta o'lchamida (belgi va nom).
class _ApplyAllCard extends StatelessWidget {
  const _ApplyAllCard({required this.label, required this.scale, required this.onTap});

  final String label;
  final double scale;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final on = onTap != null;
    final color = on ? cs.primary : cs.onSurfaceVariant.withValues(alpha: 0.6);
    return Semantics(
      button: true,
      enabled: on,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        child: GestureDetector(
          key: const ValueKey('scan-filter-all'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: ScanFilterStrip.cardWidth,
            height: ScanFilterStrip.cardHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: cs.outlineVariant),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(AppIcons.layers, size: 24, color: color),
                const SizedBox(height: 6),
                // So'z o'rtasidan bo'linmaydi: sig'masa — yana kichrayadi.
                FitText(
                  label,
                  textAlign: TextAlign.center,
                  style: FitText.scaled(
                    ScanFilterStrip._labelStyle(theme, selected: false),
                    scale,
                  ).copyWith(color: color, height: 1.15),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterCard extends StatelessWidget {
  const _FilterCard({
    super.key,
    required this.label,
    required this.labelScale,
    required this.labelWrap,
    required this.filter,
    required this.page,
    required this.thumb,
    required this.selected,
    required this.adjusted,
    required this.onAdjust,
    required this.onTap,
  });

  final String label;

  /// Hamma kartada bir xil shrift koeffitsienti ([ScanFilterStrip._labelScale]).
  final double labelScale;

  /// Nom ikki qatorga o'tadimi (bir qatorga faqat juda kichrayib sig'adi).
  final bool labelWrap;
  final ScanFilter filter;
  final DocScanPage page;
  final ui.Image? thumb;
  final bool selected;
  final bool adjusted;
  final VoidCallback? onAdjust;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final reduce = reduceMotionOf(context);
    final motion = reduce ? Duration.zero : const Duration(milliseconds: 220);
    final t = thumb;
    final Widget picture = t != null
        ? ScanRawImage(key: ValueKey(t), image: t, alignment: Alignment.topCenter)
        : _Approx(key: ValueKey('approx-${page.path}'), page: page, filter: filter);
    final adjust = onAdjust;
    return SizedBox(
      width: ScanFilterStrip.cardWidth,
      height: ScanFilterStrip.cardHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Semantics(
              button: true,
              selected: selected,
              inMutuallyExclusiveGroup: true,
              label: label,
              excludeSemantics: true,
              child: PressScale(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTap,
                  child: AnimatedContainer(
                    duration: motion,
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.all(selected ? 2 : 0),
                    decoration: BoxDecoration(
                      color: selected ? cs.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(selected ? 7 : 9),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AnimatedSwitcher(
                            duration: motion,
                            layoutBuilder: (current, previous) =>
                                Stack(fit: StackFit.expand, children: [...previous, ?current]),
                            child: picture,
                          ),
                          // Nom tasmasi: tanlangan — ko'k, qolgani — xira qora (rasm ustida o'qiladi).
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: AnimatedContainer(
                              duration: motion,
                              curve: Curves.easeOutCubic,
                              color: selected ? cs.primary : Colors.black.withValues(alpha: 0.52),
                              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                maxLines: labelWrap ? 2 : 1,
                                softWrap: labelWrap,
                                overflow: TextOverflow.visible,
                                style: FitText.scaled(
                                  ScanFilterStrip._labelStyle(theme, selected: selected),
                                  labelScale,
                                ).copyWith(color: Colors.white, height: labelWrap ? 1.1 : null),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (adjust != null)
            PositionedDirectional(
              top: -6,
              end: -6,
              child: AnimatedScale(
                scale: selected ? 1 : 0,
                duration: motion,
                curve: Curves.easeOutBack,
                child: IgnorePointer(
                  ignoring: !selected,
                  child: Semantics(
                    button: true,
                    label: l.scannerEditorAdjust,
                    excludeSemantics: true,
                    child: GestureDetector(
                      key: ValueKey('scan-filter-adjust-${filter.name}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: adjust,
                      child: SizedBox.square(
                        dimension: 30,
                        child: Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: adjusted ? cs.primary : cs.surface,
                              shape: BoxShape.circle,
                              border: Border.all(color: adjusted ? cs.surface : cs.primary, width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(AppIcons.sliders, size: 13, color: adjusted ? cs.onPrimary : cs.primary),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Aniq eskiz tayyor bo'lguncha: sahifa rasmi filtrga yaqin rang matritsasi bilan.
class _Approx extends StatelessWidget {
  const _Approx({super.key, required this.page, required this.filter});

  final DocScanPage page;
  final ScanFilter filter;

  /// [s] — to'yinganlik, [c] — kontrast, [b] — yorug'lik qo'shimchasi (0…255), [pivot] — kontrast markazi.
  static List<double> _matrix(double s, double c, double b, {double pivot = 128}) {
    const lr = 0.299, lg = 0.587, lb = 0.114;
    final off = pivot * (1 - c) + b;
    List<double> row(double r, double g, double bl) => [r * c, g * c, bl * c, 0, off];
    return [
      ...row(lr * (1 - s) + s, lg * (1 - s), lb * (1 - s)),
      ...row(lr * (1 - s), lg * (1 - s) + s, lb * (1 - s)),
      ...row(lr * (1 - s), lg * (1 - s), lb * (1 - s) + s),
      0,
      0,
      0,
      1,
      0,
    ];
  }

  static List<double>? matrixOf(ScanFilter f) => switch (f) {
    ScanFilter.original => null,
    ScanFilter.lighten => _matrix(1.05, 1, 18),
    ScanFilter.auto => _matrix(1.1, 1.12, 8),
    ScanFilter.bright => _matrix(1.35, 1.35, 26),
    ScanFilter.eco => _matrix(0, 1.6, 40, pivot: 150),
    ScanFilter.gray => _matrix(0, 1.12, 4),
    ScanFilter.bw => _matrix(0, 3.2, 0, pivot: 150),
  };

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final m = matrixOf(filter);
    final image = Image(
      image: ScanPageImage.providerOf(page, ScanPageImage.decodeSide(const Size(80, 107), dpr, page)),
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const ColoredBox(color: DocPalette.paper),
    );
    return m == null ? image : ColorFiltered(colorFilter: ColorFilter.matrix(m), child: image);
  }
}

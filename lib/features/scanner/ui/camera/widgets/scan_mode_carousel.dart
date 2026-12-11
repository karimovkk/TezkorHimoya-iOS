import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';

/// Rejimlar karuseli (CamScanner'dagidek): matnli yorliqlar bir qatorda, tanlangani doim o'rtada — oq, qalin,
/// ostida kichik brend nuqtasi; boshqasi bosilsa yoki chapga/o'ngga surilsa — qator silliq suriladi.
/// [enabled] = false — tanlab bo'lmaydi (sahifa olinib bo'lgan), yorliqlar xiraroq.
class ScanModeCarousel extends StatelessWidget {
  const ScanModeCarousel({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.enabled = true,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  final bool enabled;

  /// Yorliqlar orasidagi joy.
  static const gap = 26.0;

  /// Qatorning eng kam balandligi (bosiladigan joy).
  static const minHeight = 48.0;

  static TextStyle styleOf(BuildContext context) => const TextStyle(
    fontFamily: AppText.display,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    height: 1.2,
  );

  void _swipe(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (!enabled || v.abs() < 150) return;
    final next = (selected + (v < 0 ? 1 : -1)).clamp(0, labels.length - 1);
    if (next != selected) onSelect(next);
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final base = styleOf(context);
    final dot = Theme.of(context).colorScheme.primary;
    return LayoutBuilder(
      builder: (context, c) {
        // Hamma yorliq qalin shriftda o'lchanadi — tanlov almashganda eni o'zgarmaydi.
        final widths = <double>[];
        var textHeight = 0.0;
        for (final label in labels) {
          final p = TextPainter(
            text: TextSpan(text: label, style: base),
            textDirection: direction,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          widths.add(p.width.ceilToDouble());
          textHeight = math.max(textHeight, p.height);
          p.dispose();
        }
        final lefts = <double>[];
        var x = 0.0;
        for (final w in widths) {
          lefts.add(x);
          x += w + gap;
        }
        final center = lefts[selected] + widths[selected] / 2;
        final shift = c.maxWidth / 2 - center;
        final height = math.max(minHeight, textHeight + 18);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: _swipe,
          child: SizedBox(
            height: height,
            width: c.maxWidth,
            child: ClipRect(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: shift),
                duration: motionDurationOf(context, const Duration(milliseconds: 280)),
                curve: Curves.easeOutCubic,
                builder: (context, dx, _) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < labels.length; i++)
                      Positioned(
                        left: lefts[i] + dx - gap / 2,
                        top: 0,
                        bottom: 0,
                        width: widths[i] + gap,
                        child: _Label(
                          text: labels[i],
                          style: base,
                          selected: i == selected,
                          enabled: enabled,
                          textHeight: textHeight,
                          onTap: enabled && i != selected ? () => onSelect(i) : null,
                        ),
                      ),
                    // Tanlangan yorliq ostidagi nuqta — doim o'rtada.
                    Positioned(
                      left: c.maxWidth / 2 - 2.5,
                      top: (height - textHeight) / 2 + textHeight + 4,
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          opacity: enabled ? 1 : 0.4,
                          duration: motionDurationOf(context, const Duration(milliseconds: 180)),
                          child: Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({
    required this.text,
    required this.style,
    required this.selected,
    required this.enabled,
    required this.textHeight,
    required this.onTap,
  });

  final String text;
  final TextStyle style;
  final bool selected;
  final bool enabled;
  final double textHeight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final alpha = selected ? (enabled ? 1.0 : 0.7) : (enabled ? 0.6 : 0.3);
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: text,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: motionDurationOf(context, const Duration(milliseconds: 200)),
            style: style.copyWith(
              color: Colors.white.withValues(alpha: alpha),
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
            child: Text(text, maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/grid_rows.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';

/// Amal tugmasini chizadi ([busy] — aylana, [onTap] — null bo'lsa bosilmaydi).
typedef SellerOrderCircle = Widget Function({required bool busy, required VoidCallback? onTap});

/// Amallar qatoridagi bitta amal: [id] — kalit (`order-action-<id>`), [icon] (chiziqli belgi) va [label]; bosilganda —
/// [onTap]. [custom] — o'z holati bor amal (qo'ng'iroq: ulanayotganda aylana, ikkala tur bo'lsa — tanlov oynasi):
/// berilgan tugma chizgichi bilan o'zi chizadi.
typedef SellerOrderAction = ({
  String id,
  IconData icon,
  String label,
  VoidCallback? onTap,
  Widget Function(SellerOrderCircle circle)? custom,
});

/// Advokat buyurtma sahifasining amallar qatori (2026-12-03, egasi namunasi — "Buy · Sell · Deposit · Pay": "mana
/// shunaqa bo'lsin, tugma dumaloq, shunaqa ko'rinishda, ichidagi iconini to'g'irlab qo'yasan"). Bosh kartadan keyin,
/// kartasiz:
///
/// - har amal — oq doira ([circle] pt; kartalar rangida va soyasida, qorong'ida — kartalar foni va chegarasi) va
///   uning o'rtasida chiziqli ko'k belgi ([icon] pt), ostida qalin nom (ko'pi bilan 2 qator, so'z bo'linmaydi,
///   "…" yo'q). 3D rasmli, doirasiz belgilar rad etilgan (2026-12-03: "bunaqa g'alati bo'lsin demadim");
/// - ustunlar teng, bir qatorda 4 tagacha; 5 ta — [gridRows] (3 + 2, yetim yo'q); nomning eng uzun so'zi ustunga
///   sig'masa yoki nom 2 qatorga sig'masa (tor ekran, katta matn) — qatorda kamroq tugma ([rowsFor]); nom
///   tizim matni bilan ×[maxTextScale] gacha o'sadi;
/// - bosiladigan joy ≥ 48 pt (doira va nom birga), ekran o'quvchida — nomli tugma, bosilganda yengil kichrayadi;
/// - mumkin bo'lmagan amal umuman chizilmaydi (xira tugma va "hali yo'q" yozuvi yo'q); amal yo'q — qator ham yo'q.
class SellerOrderActions extends StatelessWidget {
  const SellerOrderActions({super.key, required this.actions});

  final List<SellerOrderAction> actions;

  static const circle = 56.0;
  static const icon = 24.0;
  static const gap = 8.0;
  static const maxPerRow = 4;

  /// Nomlarning eng katta matn kattaligi (yo'l nomlaridagidek — [SellerCaseCard.trackMaxTextScale]): 320 pt ekranda
  /// tizim matni ×2 bo'lganda ham qatorda ikkitadan tugma sig'adi (bittadan ustma-ust uzun ustun bo'lmaydi).
  static const maxTextScale = 1.8;

  /// Nom uslubi.
  static TextStyle labelStyle(ThemeData theme) => theme.textTheme.labelMedium!.copyWith(
    fontWeight: FontWeight.w600,
    height: 1.25,
    color: theme.colorScheme.onSurface,
  );

  /// Qatorlardagi tugmalar soni: qatorda eng ko'pi [maxPerRow] dan boshlab, har nom ustuniga sig'guncha kamaytiriladi
  /// (eng uzun so'z ustun enidan oshmaydi, nom ≤ 2 qator, ustun doiradan tor emas).
  static List<int> rowsFor(
    List<String> labels,
    TextStyle style,
    double width,
    TextScaler scaler,
    TextDirection direction,
  ) {
    final n = labels.length;
    if (n == 0) return const [];
    final painter = TextPainter(textDirection: direction, textScaler: scaler, textAlign: TextAlign.center);
    bool fits(String label, double column) {
      if (column < circle) return false;
      painter
        ..text = TextSpan(text: label, style: style)
        ..layout();
      if (painter.minIntrinsicWidth > column) return false;
      painter.layout(maxWidth: column);
      return painter.computeLineMetrics().length <= 2;
    }

    try {
      for (var columns = math.min(n, maxPerRow); columns > 1; columns--) {
        final rows = gridRows(n, columns);
        var start = 0;
        var ok = true;
        for (final count in rows) {
          final column = (width - gap * (count - 1)) / count;
          for (var i = start; i < start + count && ok; i++) {
            ok = fits(labels[i], column);
          }
          start += count;
          if (!ok) break;
        }
        if (ok) return rows;
      }
      return gridRows(n, 1);
    } finally {
      painter.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final style = labelStyle(theme);
    final direction = Directionality.of(context);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxTextScale,
      child: LayoutBuilder(
        builder: (context, c) {
          final scaler = MediaQuery.textScalerOf(context);
          final spans = rowsFor([for (final a in actions) a.label], style, c.maxWidth, scaler, direction);
          final rows = <Widget>[];
          var start = 0;
          for (final count in spans) {
            rows.add(
              Padding(
                padding: EdgeInsets.only(top: rows.isEmpty ? 0 : 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = start; i < start + count; i++) ...[
                      if (i > start) const SizedBox(width: gap),
                      Expanded(child: _cell(actions[i], style)),
                    ],
                  ],
                ),
              ),
            );
            start += count;
          }
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
        },
      ),
    );
  }

  Widget _cell(SellerOrderAction a, TextStyle style) {
    Widget circle({required bool busy, required VoidCallback? onTap}) =>
        _ActionButton(icon: a.icon, label: a.label, style: style, busy: busy, onTap: onTap);
    return KeyedSubtree(
      key: ValueKey('order-action-${a.id}'),
      child: a.custom?.call(circle) ?? circle(busy: false, onTap: a.onTap),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.style,
    required this.busy,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final TextStyle style;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    const size = SellerOrderActions.circle;
    return Semantics(
      button: true,
      enabled: onTap != null && !busy,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        scale: 0.94,
        enabled: onTap != null && !busy,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: busy ? null : onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Kartalar bilan bir xil: oq (qorong'ida — kartalar foni va chegarasi), yumshoq soya.
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dark ? cs.surfaceContainerLow : cs.surface,
                        border: dark ? Border.all(color: cs.outlineVariant) : null,
                        boxShadow: dark
                            ? null
                            : [
                                BoxShadow(
                                  color: cs.shadow.withValues(alpha: 0.07),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                ),
                                BoxShadow(
                                  color: cs.shadow.withValues(alpha: 0.04),
                                  blurRadius: 2,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                      ),
                      child: SizedBox.square(
                        dimension: size,
                        child: Center(
                          child: busy
                              ? SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.4, color: ink),
                                )
                              : Icon(icon, size: SellerOrderActions.icon, color: ink),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(label, textAlign: TextAlign.center, style: style),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';
import 'package:tezkor_himoya_app/features/scanner/logic/scan_review_state.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/widgets/scan_page_image.dart';

/// Hujjat ko'rinishidagi sahifalar (2026-12-02, CamScanner'dagi hujjat sahifasidek): ketma-ket ([grid] false —
/// har sahifa ekran eniga, oq varaq va soya, burchagida "1/3") yoki to'r (2–3 ustun). Bosilsa — tahrir
/// ([onOpen]), bosib turilsa — tanlash rejimi ([onSelect]). Tanlash rejimida bosish tanlaydi, sahifa ustida
/// ko'k ✓. Oxirida uzuq chiziqli «Sahifa qo'shishda davom etish». Kirishda sahifalar navbat bilan ko'tariladi.
class ScanDocPages extends StatelessWidget {
  const ScanDocPages({
    super.key,
    required this.pages,
    required this.pending,
    required this.grid,
    required this.selecting,
    required this.picked,
    required this.onOpen,
    required this.onSelect,
    required this.onAdd,
    this.controller,
  });

  final List<ReviewPage> pages;

  /// Hali kelmagan varaqlar (skelet).
  final int pending;
  final bool grid;
  final bool selecting;
  final Set<int> picked;
  final ValueChanged<ReviewPage> onOpen;
  final ValueChanged<ReviewPage> onSelect;

  /// «Sahifa qo'shishda davom etish» (null — chegara to'ldi yoki qo'shib bo'lmaydi).
  final VoidCallback? onAdd;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final total = pages.length + pending;
    final items = <Widget>[
      for (var i = 0; i < pages.length; i++)
        _Rise(
          key: ValueKey('rise-${pages[i].key}'),
          index: i,
          child: ScanDocPage(
            key: ValueKey('scan-doc-page-${pages[i].key}'),
            page: pages[i],
            number: i + 1,
            total: total,
            selecting: selecting,
            selected: picked.contains(pages[i].key),
            onTap: () => selecting ? onSelect(pages[i]) : onOpen(pages[i]),
            onLongPress: () => onSelect(pages[i]),
          ),
        ),
      for (var i = 0; i < pending; i++) const _PendingPage(),
    ];
    final add = onAdd == null || selecting
        ? null
        : _ContinueButton(key: const ValueKey('scan-doc-continue'), label: l.scannerDocContinue, onTap: onAdd!);
    return LayoutBuilder(
      builder: (context, c) {
        final bottom = MediaQuery.paddingOf(context).bottom;
        if (!grid) {
          final w = math.min(c.maxWidth - 40, 560.0);
          return ListView(
            key: const ValueKey('scan-doc-list'),
            controller: controller,
            padding: EdgeInsets.fromLTRB((c.maxWidth - w) / 2, 16, (c.maxWidth - w) / 2, 24 + bottom),
            children: [
              for (final it in items) Padding(padding: const EdgeInsets.only(bottom: 18), child: it),
              ?add,
            ],
          );
        }
        final cols = c.maxWidth >= 600 ? 4 : (c.maxWidth >= 360 ? 3 : 2);
        return CustomScrollView(
          key: const ValueKey('scan-doc-grid'),
          controller: controller,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.72,
                ),
                delegate: SliverChildListDelegate(items),
              ),
            ),
            if (add != null)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + bottom),
                sliver: SliverToBoxAdapter(child: add),
              ),
          ],
        );
      },
    );
  }
}

/// Bitta varaq: tayyor rasm (burilishi bilan), oq varaq va soya, burchagida raqam; tanlash rejimida — doira
/// (tanlangani ko'k ✓ va ko'k ramka). Tayyorlanayotgan sahifada kichik aylana.
class ScanDocPage extends StatelessWidget {
  const ScanDocPage({
    super.key,
    required this.page,
    required this.number,
    required this.total,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final ReviewPage page;
  final int number;
  final int total;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  static double aspectOf(ReviewPage p) {
    final img = p.image;
    if (img.width <= 0 || img.height <= 0) return 0.72;
    return p.turns.isOdd ? img.height / img.width : img.width / img.height;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final motion = motionDurationOf(context, const Duration(milliseconds: 180));
    return Semantics(
      button: true,
      selected: selecting ? selected : null,
      label: l.scannerDocPageLabel(number, total),
      excludeSemantics: true,
      child: PressScale(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Center(
            child: AspectRatio(
              aspectRatio: aspectOf(page),
              child: AnimatedContainer(
                duration: motion,
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.all(selected ? 3 : 0),
                decoration: BoxDecoration(
                  color: selected ? cs.primary : Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 14, offset: const Offset(0, 5)),
                  ],
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ScanPageImage(page: page.image, turns: page.turns),
                    if (page.pending)
                      const Positioned(
                        left: 8,
                        top: 8,
                        child: SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                    PositionedDirectional(
                      end: 6,
                      bottom: 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          child: Text(
                            l.scannerDocPageBadge(number, total),
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                    if (selecting)
                      PositionedDirectional(
                        top: 6,
                        end: 6,
                        child: AnimatedSwitcher(
                          duration: motion,
                          transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                          child: DecoratedBox(
                            key: ValueKey(selected),
                            decoration: BoxDecoration(
                              color: selected ? cs.primary : Colors.white.withValues(alpha: 0.85),
                              shape: BoxShape.circle,
                              border: Border.all(color: selected ? Colors.white : cs.outline, width: 1.6),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(3),
                              child: Icon(
                                AppIcons.check,
                                size: 16,
                                color: selected ? cs.onPrimary : Colors.transparent,
                              ),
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
      ),
    );
  }
}

/// Kelayotgan varaq: oq varaq va aylana.
class _PendingPage extends StatelessWidget {
  const _PendingPage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: 0.72,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: const Center(
            child: SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.2)),
          ),
        ),
      ),
    );
  }
}

/// «＋ Sahifa qo'shishda davom etish» — uzuq chiziqli keng tugma.
class _ContinueButton extends StatelessWidget {
  const _ContinueButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: CustomPaint(
            painter: _DashedBorder(cs.primary.withValues(alpha: 0.6)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(AppIcons.add, size: 22, color: cs.primary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(color: cs.primary, fontWeight: FontWeight.w700),
                      ),
                    ),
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

class _DashedBorder extends CustomPainter {
  _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)));
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 12) {
        canvas.drawPath(m.extractPath(d, math.min(d + 6, m.length)), p);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

/// Kirishda navbat bilan ko'tarilish (bir marta; "Harakatni kamaytirish"da — darhol).
class _Rise extends StatefulWidget {
  const _Rise({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_Rise> createState() => _RiseState();
}

class _RiseState extends State<_Rise> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      Future<void>.delayed(Duration(milliseconds: 50 * math.min(widget.index, 6)), () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_c.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, (1 - t) * 18), child: child),
        );
      },
    );
  }
}

/// Hujjat ko'rinishining pastki paneli (CamScanner'dagidek 5 ta: Qo'shish · Tahrirlash · Ulashish · Word'ga ·
/// Imzolash; tanlash rejimida — Burish · O'chirish). Belgi va nom, teng enli; band amalda aylana.
class ScanDocBar extends StatelessWidget {
  const ScanDocBar({super.key, required this.items});

  final List<ScanDocBarItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? cs.surfaceContainerLow : cs.surface,
        boxShadow: [BoxShadow(color: cs.shadow.withValues(alpha: 0.07), blurRadius: 14, offset: const Offset(0, -3))],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (final it in items)
                Expanded(
                  child: _BarButton(key: ValueKey('scan-doc-${it.id}'), item: it),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ScanDocBarItem {
  const ScanDocBarItem({
    required this.id,
    required this.icon,
    required this.label,
    required this.onTap,
    this.busy = false,
    this.danger = false,
  });

  final String id;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool busy;
  final bool danger;
}

class _BarButton extends StatelessWidget {
  const _BarButton({super.key, required this.item});

  final ScanDocBarItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final on = item.onTap != null && !item.busy;
    final color = !on && !item.busy
        ? cs.onSurfaceVariant.withValues(alpha: 0.4)
        : (item.danger ? cs.error : cs.onSurface);
    return Semantics(
      button: true,
      enabled: on,
      label: item.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: on ? item.onTap : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox.square(
              dimension: 24,
              child: item.busy
                  ? Padding(
                      padding: const EdgeInsets.all(3),
                      child: CircularProgressIndicator(strokeWidth: 2, color: cs.primary),
                    )
                  : Icon(item.icon, size: 24, color: color),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  maxLines: 1,
                  style: theme.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../utils/reduce_motion.dart';

/// Ro'yxatdagi bitta qatorni topadi, ko'rinadigan joyga suradi va qisqa yoritadi (agent "ekranda ko'rsat",
/// bildirishnoma havolasi). Hujjat so'rovlaridagi `_focusOnce` naqshidan umumlashtirilgan.
///
/// Qatorlar [focusKey] kaliti bilan chiziladi (`ValueKey('<prefix>-<id>')`) va ro'yxat ildizi [focusRoot] ostida
/// turadi. Ro'yxat kech quriladigan (`ListView.builder`) bo'lsa, qator ko'ringuncha pastga qadamlab suriladi.
mixin FocusHighlight<T extends StatefulWidget> on State<T> {
  /// Yoritish davomiyligi (MD: ~2,5 s).
  static const litFor = Duration(milliseconds: 2500);

  /// Ro'yxat ildizi: qator faqat shu ostidan qidiriladi (filtr almashganda eski va yangi ro'yxat birga turadi).
  final focusRoot = GlobalKey(debugLabel: 'focus-root');

  String _lit = '';
  Timer? _litTimer;
  int _seq = 0;

  /// Qator kaliti (sahifa o'z prefiksini beradi).
  static ValueKey<String> focusKey(String prefix, String id) => ValueKey('focus:$prefix:$id');

  bool isLit(String id) => id.isNotEmpty && _lit == id;

  /// [id] qatorini topib suradi va yoritadi. Qator ro'yxatda yo'q yoki chizilmagan bo'lsa — false.
  Future<bool> focusRow(String prefix, String id) async {
    if (id.isEmpty || !mounted) return false;
    final seq = ++_seq;
    await _frame();
    if (!mounted || seq != _seq) return false;
    var ctx = _rowOf(prefix, id);
    // Kech quriladigan ro'yxat: qator hali chizilmagan — pastga qadamlab.
    for (var step = 0; ctx == null && step < 40; step++) {
      final scroll = _scrollableUnderRoot();
      if (scroll == null) break;
      final pos = scroll.position;
      if (pos.pixels >= pos.maxScrollExtent - 0.5) break;
      pos.jumpTo((pos.pixels + pos.viewportDimension * 0.8).clamp(pos.minScrollExtent, pos.maxScrollExtent));
      await _frame();
      if (!mounted || seq != _seq) return false;
      ctx = _rowOf(prefix, id);
    }
    if (ctx == null || !ctx.mounted) return false;
    final reduce = reduceMotionOf(context);
    await Scrollable.ensureVisible(
      ctx,
      alignment: 0.08,
      duration: reduce ? Duration.zero : const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
    if (!mounted || seq != _seq) return true;
    _litTimer?.cancel();
    setState(() => _lit = id);
    _litTimer = Timer(litFor, () {
      if (mounted && _lit == id) setState(() => _lit = '');
    });
    return true;
  }

  /// Yoritishni darhol o'chiradi.
  void clearFocus() {
    _seq++;
    _litTimer?.cancel();
    if (_lit.isNotEmpty && mounted) setState(() => _lit = '');
  }

  void disposeFocus() {
    _seq++;
    _litTimer?.cancel();
  }

  Future<void> _frame() {
    final done = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) => done.complete());
    WidgetsBinding.instance.scheduleFrame();
    return done.future;
  }

  BuildContext? _rowOf(String prefix, String id) {
    final root = focusRoot.currentContext;
    if (root == null) return null;
    final key = focusKey(prefix, id);
    // Oxirgi topilgani: filtr almashayotganda eski ro'yxat (so'nayotgan) oldin, yangisi keyin turadi.
    Element? found;
    void visit(Element e) {
      if (e.widget.key == key) {
        found = e;
        return;
      }
      e.visitChildElements(visit);
    }

    root.visitChildElements(visit);
    return found;
  }

  ScrollableState? _scrollableUnderRoot() {
    final root = focusRoot.currentContext;
    if (root == null) return null;
    ScrollableState? found;
    void visit(Element e) {
      if (e is StatefulElement && e.state is ScrollableState) {
        final s = e.state as ScrollableState;
        if (s.position.axis == Axis.vertical) {
          found = s;
          return;
        }
      }
      e.visitChildElements(visit);
    }

    root.visitChildElements(visit);
    return found ?? Scrollable.maybeOf(root);
  }
}

/// Yoritilgan qator: ustidan brend rangidagi yumshoq qatlam va chegara, so'ng so'nadi. Qator ichiga tegmaydi.
class FocusGlow extends StatelessWidget {
  const FocusGlow({super.key, required this.lit, required this.child, this.radius = 16});

  final bool lit;
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: cs.primary.withValues(alpha: lit ? 0.85 : 0), width: 2),
    );
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedContainer(
              duration: motionDurationOf(context, Duration(milliseconds: lit ? 220 : 700)),
              curve: Curves.easeOutCubic,
              decoration: ShapeDecoration(color: cs.primary.withValues(alpha: lit ? 0.10 : 0), shape: shape),
            ),
          ),
        ),
      ],
    );
  }
}

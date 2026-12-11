import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';

/// Bitta tab ([FolderTabs]).
class FolderTab<T> {
  const FolderTab({required this.value, required this.label});

  final T value;
  final String label;
}

/// Papka tablari ostidagi ro'yxat (2026-12-04, egasi namunasi — oq kartaning kulrang boshida matnli tablar,
/// tanlangani oq "papka quloqchasi" bo'lib pastdagi oq mazmunga qo'shilib ketadi; "faqat icon qo'yma, filtr
/// tablari matn bo'lsin"):
///
/// - bitta karta: tepada och kulrang tasma — tablar (faqat nom, son va belgi yo'q), ostida oq mazmun ([child]);
/// - tanlangan tab — oq, tepa burchaklari dumaloq, pastki burchaklari ichkariga egilib mazmunga qo'shiladi; tab
///   almashganda oq quloqcha yangi joyga sirpanadi (260 ms), nom rangi silliq almashadi ("Harakatni
///   kamaytirish"da — darhol);
/// - tablar doim BITTA qatorda: sig'masa qator yonga suriladi, chetlari so'nadi (davomi borligi bilinadi),
///   tanlangan tab ko'rinadigan joyga suriladi; nomlar "…" bilan kesilmaydi va bo'linmaydi;
/// - har tab — tugma (≥ 48 pt), ekran o'quvchi "tanlangan" deb o'qiydi.
///
/// Tanlangan tab nomi qalin bo'lgani uchun eni qalin yozuv bo'yicha o'lchanadi — tanlanganda tab kengaymaydi.
class FolderTabs<T> extends StatefulWidget {
  const FolderTabs({
    super.key,
    required this.tabs,
    required this.value,
    required this.onChanged,
    required this.child,
    this.semanticLabel,
    this.keyPrefix = 'folder-tab',
    this.bandKey,
  });

  final List<FolderTab<T>> tabs;
  final T value;
  final ValueChanged<T> onChanged;

  /// Oq mazmun (ro'yxat).
  final Widget child;

  /// Tablar guruhining nomi (ekran o'quvchi uchun).
  final String? semanticLabel;

  /// Tab kaliti: `ValueKey('$keyPrefix-<i>')` (testlar uchun).
  final String keyPrefix;

  /// Tablar tasmasining kaliti (masalan, tanishtiruv ko'rsatkichi nishoni).
  final Key? bandKey;

  /// Tab ichidagi yon bo'shliq va tablar orasi.
  static const tabPadding = 16.0;
  static const gap = 2.0;

  /// Tasma chetidagi bo'shliq (quloqchaning egilgan pastki burchagi sig'sin).
  static const edge = 10.0;

  /// Quloqcha: tepa burchak va ichkariga egilgan pastki burchak radiusi.
  static const topRadius = 12.0;
  static const flare = 10.0;

  /// Kartaning burchagi.
  static const radius = 20.0;

  /// So'nuvchi chet.
  static const fadeWidth = 22.0;

  /// Tab bo'yi — bosish joyi ≥ 48 pt (tasmada quloqcha ustida [topGap]).
  static const minTabHeight = 48.0;
  static const topGap = 6.0;

  /// Tasma rangi: oq kartadan biroz to'qroq (yorug'), qorong'ida — kartadan to'qroq.
  static Color bandOf(ThemeData theme) {
    final cs = theme.colorScheme;
    return theme.brightness == Brightness.dark ? cs.surfaceContainerLowest : cs.surfaceContainerHigh;
  }

  /// Mazmun (va tanlangan tab) rangi — ilova kartalari bilan bir xil.
  static Color bodyOf(ThemeData theme) {
    final cs = theme.colorScheme;
    return theme.brightness == Brightness.dark ? cs.surfaceContainerLow : cs.surface;
  }

  /// Tab nomi uslubi (o'lchash va chizish uchun bitta).
  static TextStyle labelStyleOf(ThemeData theme) =>
      (theme.textTheme.titleSmall ?? const TextStyle(fontSize: 14)).copyWith(fontWeight: FontWeight.w700, height: 1.2);

  @override
  State<FolderTabs<T>> createState() => _FolderTabsState<T>();
}

class _FolderTabsState<T> extends State<FolderTabs<T>> with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  late final AnimationController _move = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));

  /// Quloqcha qayerdan sirpanadi (oldingi tab o'rni).
  Rect? _from;

  /// Oxirgi chizilgan tab o'rinlari (tanlov almashganda eski o'rin shundan olinadi).
  List<Rect> _rects = const [];

  bool _canLeft = false;
  bool _canRight = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_edges);
    _move.value = 1;
  }

  @override
  void didUpdateWidget(FolderTabs<T> old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value) return;
    final was = old.tabs.indexWhere((t) => t.value == old.value);
    _from = was >= 0 && was < _rects.length ? _rects[was] : null;
    if (reduceMotionOf(context) || _from == null) {
      _move.value = 1;
    } else {
      _move.forward(from: 0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  @override
  void dispose() {
    _scroll.dispose();
    _move.dispose();
    super.dispose();
  }

  void _edges() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    final left = p.pixels > p.minScrollExtent + 1;
    final right = p.pixels < p.maxScrollExtent - 1;
    if (left != _canLeft || right != _canRight) {
      setState(() {
        _canLeft = left;
        _canRight = right;
      });
    }
  }

  /// Tanlangan tab ko'rinadigan joyga (faqat shu qator suriladi).
  void _reveal() {
    if (!mounted || !_scroll.hasClients) return;
    final i = widget.tabs.indexWhere((t) => t.value == widget.value);
    if (i < 0 || i >= _rects.length) return;
    final r = _rects[i];
    final p = _scroll.position;
    const margin = FolderTabs.fadeWidth + 8;
    var to = p.pixels;
    if (r.left - margin < p.pixels) to = r.left - margin;
    if (r.right + margin > p.pixels + p.viewportDimension) to = r.right + margin - p.viewportDimension;
    to = to.clamp(p.minScrollExtent, p.maxScrollExtent).toDouble();
    if ((to - p.pixels).abs() < 1) return;
    final d = motionDurationOf(context, const Duration(milliseconds: 280));
    if (d == Duration.zero) {
      p.jumpTo(to);
    } else {
      _scroll.animateTo(to, duration: d, curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final band = FolderTabs.bandOf(theme);
    final body = FolderTabs.bodyOf(theme);
    final style = FolderTabs.labelStyleOf(theme);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);

    final strip = LayoutBuilder(
      builder: (context, c) {
        final maxWidth = c.maxWidth;
        // O'lchov: har tab eni qalin nom bo'yicha; bo'yi — eng baland nom bo'yicha (katta matnda o'sadi).
        // Bitta tab butun tasmadan keng bo'lsa (tor ekran, katta matn) — faqat shu tab nomi kichrayadi (0,6 gacha),
        // so'z kesilmaydi va bo'linmaydi.
        var height = FolderTabs.minTabHeight;
        final widths = <double>[];
        final scales = <double>[];
        final fit = maxWidth - 2 * FolderTabs.edge - 2 * FolderTabs.tabPadding;
        for (final t in widget.tabs) {
          final p = TextPainter(
            text: TextSpan(text: t.label, style: style),
            textDirection: direction,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final k = p.width > fit && fit > 0 ? math.max(0.6, fit / p.width * 0.99) : 1.0;
          scales.add(k);
          widths.add((p.width * k).ceilToDouble() + 2 * FolderTabs.tabPadding);
          height = math.max(height, p.height * k + 22);
          p.dispose();
        }
        final bandHeight = height + FolderTabs.topGap;
        var x = FolderTabs.edge;
        final rects = <Rect>[];
        for (final w in widths) {
          rects.add(Rect.fromLTWH(x, FolderTabs.topGap, w, height));
          x += w + FolderTabs.gap;
        }
        final total = x - FolderTabs.gap + FolderTabs.edge;
        _rects = rects;
        final selected = widget.tabs.indexWhere((t) => t.value == widget.value);

        final row = SizedBox(
          width: total,
          height: bandHeight,
          child: Stack(
            children: [
              if (selected >= 0)
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _move,
                    builder: (context, _) {
                      final to = rects[selected];
                      final from = _from ?? to;
                      final t = Curves.easeOutCubic.transform(_move.value);
                      return CustomPaint(
                        painter: _EarPainter(rect: Rect.lerp(from, to, t)!, color: body),
                      );
                    },
                  ),
                ),
              for (final (i, tab) in widget.tabs.indexed)
                Positioned.fromRect(
                  rect: rects[i],
                  child: _Tab(
                    key: ValueKey('${widget.keyPrefix}-$i'),
                    label: tab.label,
                    selected: i == selected,
                    style: scales[i] == 1 ? style : style.copyWith(fontSize: (style.fontSize ?? 14) * scales[i]),
                    color: i == selected
                        ? (dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary)
                        : cs.onSurface.withValues(alpha: 0.72),
                    onTap: () {
                      if (tab.value != widget.value) widget.onChanged(tab.value);
                    },
                  ),
                ),
            ],
          ),
        );
        final scrolls = total > c.maxWidth + 0.5;
        if (scrolls) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _edges();
          });
        }
        Widget content = SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          physics: scrolls ? const BouncingScrollPhysics() : const NeverScrollableScrollPhysics(),
          child: row,
        );
        if (scrolls && (_canLeft || _canRight)) {
          // Chetlar so'nadi — davomi borligi bilinadi (oq quloqcha ham so'nadi, tasma rangi qoladi).
          final f = FolderTabs.fadeWidth / c.maxWidth;
          content = ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) => LinearGradient(
              colors: [
                _canLeft ? Colors.transparent : Colors.black,
                Colors.black,
                Colors.black,
                _canRight ? Colors.transparent : Colors.black,
              ],
              stops: [0, f, 1 - f, 1],
            ).createShader(r),
            child: content,
          );
        }
        return SizedBox(height: bandHeight, child: content);
      },
    );

    final shape = BorderRadius.circular(FolderTabs.radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        border: dark ? Border.all(color: cs.outlineVariant) : null,
        boxShadow: dark
            ? null
            : [
                BoxShadow(color: cs.shadow.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 6)),
                BoxShadow(color: cs.shadow.withValues(alpha: 0.03), blurRadius: 3, offset: const Offset(0, 1)),
              ],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KeyedSubtree(
              key: widget.bandKey,
              child: Semantics(
                container: true,
                label: widget.semanticLabel,
                child: ColoredBox(color: band, child: strip),
              ),
            ),
            ColoredBox(color: body, child: widget.child),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    super.key,
    required this.label,
    required this.selected,
    required this.style,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final TextStyle style;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final d = motionDurationOf(context, const Duration(milliseconds: 200));
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(FolderTabs.topRadius)),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: d,
            curve: Curves.easeOut,
            style: style.copyWith(color: color, fontWeight: selected ? FontWeight.w700 : FontWeight.w600),
            child: Text(label, maxLines: 1, softWrap: false),
          ),
        ),
      ),
    );
  }
}

/// Tanlangan tabning oq quloqchasi: tepa burchaklari dumaloq, pastki burchaklari tashqariga ichkari egilib
/// pastdagi oq mazmunga qo'shiladi.
class _EarPainter extends CustomPainter {
  const _EarPainter({required this.rect, required this.color});

  final Rect rect;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const r1 = FolderTabs.topRadius;
    const r2 = FolderTabs.flare;
    final l = rect.left;
    final r = rect.right;
    final t = rect.top;
    // Pastki chet — tasmaning pastki cheti (mazmun aynan shu yerdan boshlanadi).
    final b = size.height;
    final path = Path()
      ..moveTo(l - r2, b)
      ..arcToPoint(Offset(l, b - r2), radius: const Radius.circular(r2), clockwise: false)
      ..lineTo(l, t + r1)
      ..arcToPoint(Offset(l + r1, t), radius: const Radius.circular(r1))
      ..lineTo(r - r1, t)
      ..arcToPoint(Offset(r, t + r1), radius: const Radius.circular(r1))
      ..lineTo(r, b - r2)
      ..arcToPoint(Offset(r + r2, b), radius: const Radius.circular(r2), clockwise: false)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_EarPainter old) => old.rect != rect || old.color != color;
}

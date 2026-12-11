import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Tarif kartalari gorizontal qatori (tariflar vitrinasi, 2026-11-20): karta
/// ekran enida, keyingisi o'ngdan [peek] pt ko'rinib turadi; surilganda
/// kartaga "yopishadi". Hamma karta eng balandiga tenglashadi
/// (`IntrinsicHeight`). Ko'rinib turgan karta o'zgarsa — [onVisible] (sahifa
/// "nimalar kiradi" bo'limi va pastki panelni shunga moslaydi).
class PlanCardsPager extends StatefulWidget {
  const PlanCardsPager({super.key, required this.count, required this.itemBuilder, required this.onVisible});

  final int count;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final ValueChanged<int> onVisible;

  static const gap = 12.0;
  static const peek = 26.0;
  static const side = 16.0;

  /// Planshetda karta shundan kengaymaydi.
  static const maxCardWidth = 420.0;

  static double cardWidthOf(double width) => math.max(0, math.min(width - 2 * side - peek, maxCardWidth));

  @override
  State<PlanCardsPager> createState() => _PlanCardsPagerState();
}

class _PlanCardsPagerState extends State<PlanCardsPager> {
  final _scroll = ScrollController();
  double _extent = 1;
  int _visible = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients || widget.count == 0) return;
    final position = _scroll.position;
    // Oxirgi karta chap chetga yetib bormaydi (o'ngda 16 pt qoladi) — oxirida u ko'rinib turgan hisoblanadi.
    final atEnd = position.hasContentDimensions && position.pixels >= position.maxScrollExtent - 1 && widget.count > 1;
    final i = atEnd ? widget.count - 1 : (position.pixels / _extent).round().clamp(0, widget.count - 1);
    if (i == _visible) return;
    _visible = i;
    widget.onVisible(i);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cardWidth = PlanCardsPager.cardWidthOf(c.maxWidth);
        _extent = math.max(1, cardWidth + PlanCardsPager.gap);
        return SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: PlanCardsPager.side),
          physics: const _SnapPhysics(),
          clipBehavior: Clip.none,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < widget.count; i++) ...[
                  if (i > 0) const SizedBox(width: PlanCardsPager.gap),
                  SizedBox(width: cardWidth, child: widget.itemBuilder(context, i)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Kartaga yopishuvchi surish: qo'yib yuborilganda eng yaqin (tez surilsa —
/// keyingi) kartaning chetiga boradi. Karta qadami har safar o'lchovdan
/// olinadi (ko'rinish eni = qator eni) — telefon burilsa ham eskirmaydi.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({super.parent});

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) => _SnapPhysics(parent: buildParent(ancestor));

  static double _extentOf(ScrollMetrics position) =>
      math.max(1, PlanCardsPager.cardWidthOf(position.viewportDimension) + PlanCardsPager.gap);

  double _target(ScrollMetrics position, Tolerance tolerance, double velocity) {
    final extent = _extentOf(position);
    var page = position.pixels / extent;
    if (velocity < -tolerance.velocity) {
      page -= 0.5;
    } else if (velocity > tolerance.velocity) {
      page += 0.5;
    }
    return (page.roundToDouble() * extent).clamp(position.minScrollExtent, position.maxScrollExtent);
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    final target = _target(position, tolerance, velocity);
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: tolerance);
  }

  @override
  bool get allowImplicitScrolling => false;
}

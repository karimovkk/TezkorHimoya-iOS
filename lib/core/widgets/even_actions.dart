import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/grid_rows.dart';

/// Bir nechta amal (tugma) — doim to'la qatorlar (2026-12-02, egasi: "umuman yetim element bo'lib qolib ketishi
/// kerak emas"): [children] [perRow] tadan teng kataklarda, oxirgi to'lmagan qatordagilar qatorni teng bo'lib oladi
/// ([gridRows]: 2 + 1 — uchinchisi butun qator). `Wrap` dagidek tor ekranda bittasi yolg'iz pastga tushib qolmaydi.
///
/// Katak tor bo'lsa (320 pt, katta matn, ruscha uzun so'z) — tugma nomi so'z o'rtasidan bo'linmaydi va shrift ham
/// kichraymaydi: shu qatordagi har tugma butun qatorni egallab, ustma-ust turadi (eng uzun so'z — tugmaning eng kichik
/// eni — katakka sig'masa). Bolalar ichida `LayoutBuilder` (masalan, `FitText`) bo'lmasin — o'lchash shu bo'yicha.
class EvenActions extends StatelessWidget {
  const EvenActions({super.key, required this.children, this.perRow = 2, this.gap = 8});

  final List<Widget> children;
  final int perRow;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in gridRowSpans(children.length, perRow)) ...[
          if (row.start > 0) SizedBox(height: gap),
          _EvenRow(gap: gap, children: children.sublist(row.start, row.start + row.count)),
        ],
      ],
    );
  }
}

/// [RowOrStack] ning qator holatidagi joylashuvi.
enum RowOrStackMode {
  /// [RowOrStack] ning birinchi bolasi chapda, ikkinchisi o'ng chetda.
  spaceBetween,

  /// Ikkalasi yonma-yon, chapda.
  start,

  /// Ikkalasi yonma-yon, o'rtada.
  center,

  /// Ikkalasi yonma-yon, o'ngda.
  end,
}

/// "Matn + amal" juftligi (2026-12-03): sig'sa bitta qatorda — ikkinchisi (`trail`) o'z enida, birinchisi (`lead`)
/// qolgan joyda (o'raladi); `lead` ning eng uzun so'zi qolgan joyga sig'masa — ikkalasi ustma-ust ([stackAlign]
/// bo'yicha; `trail` uchun alohida — [trailStackAlign]). Shu bilan `Wrap` dagidek ikkinchisi tasodifan yolg'iz pastga
/// tushmaydi va `Row` + `Flexible` dagidek so'z o'rtasidan bo'linmaydi. [shrink] — eni mazmun enida (kapsula ichida).
/// Bolalarda `LayoutBuilder` (masalan, `FitText`) bo'lmasin.
class RowOrStack extends MultiChildRenderObjectWidget {
  RowOrStack({
    super.key,
    required Widget lead,
    required Widget trail,
    this.gap = 8,
    this.mode = RowOrStackMode.spaceBetween,
    this.stackAlign = CrossAxisAlignment.start,
    this.trailStackAlign,
    this.stackGap = 2,
    this.shrink = false,
  }) : super(children: [lead, trail]);

  final double gap;
  final RowOrStackMode mode;
  final CrossAxisAlignment stackAlign;
  final CrossAxisAlignment? trailStackAlign;
  final double stackGap;
  final bool shrink;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRowOrStack(
    gap: gap,
    mode: mode,
    stackAlign: stackAlign,
    trailStackAlign: trailStackAlign ?? stackAlign,
    stackGap: stackGap,
    shrink: shrink,
    rtl: Directionality.of(context) == TextDirection.rtl,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) => (renderObject as _RenderRowOrStack)
    ..gap = gap
    ..mode = mode
    ..stackAlign = stackAlign
    ..trailStackAlign = trailStackAlign ?? stackAlign
    ..stackGap = stackGap
    ..shrink = shrink
    ..rtl = Directionality.of(context) == TextDirection.rtl;
}

class _EvenRow extends MultiChildRenderObjectWidget {
  const _EvenRow({required this.gap, required super.children});

  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEvenRow(gap: gap, rtl: Directionality.of(context) == TextDirection.rtl);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) => (renderObject as _RenderEvenRow)
    ..gap = gap
    ..rtl = Directionality.of(context) == TextDirection.rtl;
}

class _SlotData extends ContainerBoxParentData<RenderBox> {}

/// Umumiy qism: bolalar ro'yxati, chizish va bosish.
abstract class _RenderSlots extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _SlotData>, RenderBoxContainerDefaultsMixin<RenderBox, _SlotData> {
  List<RenderBox> get kids {
    final out = <RenderBox>[];
    var c = firstChild;
    while (c != null) {
      out.add(c);
      c = childAfter(c);
    }
    return out;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SlotData) child.parentData = _SlotData();
  }

  void place(RenderBox child, double x, double y) => (child.parentData! as _SlotData).offset = Offset(x, y);

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);
}

/// Teng kataklar; bitta bolaning eng kichik eni katakdan katta bo'lsa — hammasi ustma-ust, butun enda.
class _RenderEvenRow extends _RenderSlots {
  _RenderEvenRow({required this._gap, required this._rtl});

  double _gap;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsLayout();
  }

  bool _rtl;
  set rtl(bool v) {
    if (v == _rtl) return;
    _rtl = v;
    markNeedsLayout();
  }

  double _cell(double width, int n) => (width - _gap * (n - 1)) / n;

  bool _fits(double width) {
    final list = kids;
    if (list.length <= 1 || !width.isFinite) return true;
    final cell = _cell(width, list.length);
    return list.every((c) => c.getMinIntrinsicWidth(double.infinity) <= cell + 0.01);
  }

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final list = kids;
    final width = constraints.maxWidth.isFinite ? constraints.maxWidth : computeMaxIntrinsicWidth(double.infinity);
    if (list.isEmpty) return constraints.constrain(Size(width, 0));
    Size measure(RenderBox c, BoxConstraints bc) {
      if (dry) return c.getDryLayout(bc);
      c.layout(bc, parentUsesSize: true);
      return c.size;
    }

    if (_fits(width)) {
      final n = list.length;
      final cell = _cell(width, n);
      var height = 0.0;
      for (final c in list) {
        height = math.max(height, measure(c, BoxConstraints.tightFor(width: cell)).height);
      }
      for (var i = 0; i < n; i++) {
        // Bir qatordagi tugmalar bir xil balandlikda.
        measure(list[i], BoxConstraints.tightFor(width: cell, height: height));
        if (!dry) place(list[i], _rtl ? width - cell - i * (cell + _gap) : i * (cell + _gap), 0);
      }
      return constraints.constrain(Size(width, height));
    }
    var y = 0.0;
    for (var i = 0; i < list.length; i++) {
      if (i > 0) y += _gap;
      final s = measure(list[i], BoxConstraints.tightFor(width: width));
      if (!dry) place(list[i], 0, y);
      y += s.height;
    }
    return constraints.constrain(Size(width, y));
  }

  @override
  void performLayout() => size = _layout(constraints, dry: false);

  @override
  Size computeDryLayout(BoxConstraints constraints) => _layout(constraints, dry: true);

  @override
  double computeMinIntrinsicWidth(double height) =>
      kids.fold(0.0, (m, c) => math.max(m, c.getMinIntrinsicWidth(double.infinity)));

  @override
  double computeMaxIntrinsicWidth(double height) {
    final list = kids;
    final widest = list.fold(0.0, (m, c) => math.max(m, c.getMaxIntrinsicWidth(double.infinity)));
    return list.isEmpty ? 0 : widest * list.length + _gap * (list.length - 1);
  }

  double _height(double width, double Function(RenderBox c, double w) of) {
    final list = kids;
    if (list.isEmpty) return 0;
    if (_fits(width)) {
      final cell = _cell(width, list.length);
      return list.fold(0.0, (m, c) => math.max(m, of(c, cell)));
    }
    return list.fold(0.0, (s, c) => s + of(c, width)) + _gap * (list.length - 1);
  }

  @override
  double computeMinIntrinsicHeight(double width) => _height(width, (c, w) => c.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) => _height(width, (c, w) => c.getMaxIntrinsicHeight(w));
}

class _RenderRowOrStack extends _RenderSlots {
  _RenderRowOrStack({
    required this._gap,
    required this._mode,
    required this._stackAlign,
    required this._trailStackAlign,
    required this._stackGap,
    required this._shrink,
    required this._rtl,
  });

  double _gap;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsLayout();
  }

  RowOrStackMode _mode;
  set mode(RowOrStackMode v) {
    if (v == _mode) return;
    _mode = v;
    markNeedsLayout();
  }

  CrossAxisAlignment _stackAlign;
  set stackAlign(CrossAxisAlignment v) {
    if (v == _stackAlign) return;
    _stackAlign = v;
    markNeedsLayout();
  }

  CrossAxisAlignment _trailStackAlign;
  set trailStackAlign(CrossAxisAlignment v) {
    if (v == _trailStackAlign) return;
    _trailStackAlign = v;
    markNeedsLayout();
  }

  double _stackGap;
  set stackGap(double v) {
    if (v == _stackGap) return;
    _stackGap = v;
    markNeedsLayout();
  }

  bool _shrink;
  set shrink(bool v) {
    if (v == _shrink) return;
    _shrink = v;
    markNeedsLayout();
  }

  bool _rtl;
  set rtl(bool v) {
    if (v == _rtl) return;
    _rtl = v;
    markNeedsLayout();
  }

  RenderBox get _lead => firstChild!;
  RenderBox get _trail => lastChild!;

  /// Qator holatida ikkinchi bolaning eni; null — qatorga sig'maydi (ustma-ust).
  double? _rowTrail(double width) {
    final trail = math.min(_trail.getMaxIntrinsicWidth(double.infinity), width);
    if (!width.isFinite) return trail;
    return _lead.getMinIntrinsicWidth(double.infinity) + _gap + trail <= width + 0.01 ? trail : null;
  }

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    Size measure(RenderBox c, BoxConstraints bc) {
      if (dry) return c.getDryLayout(bc);
      c.layout(bc, parentUsesSize: true);
      return c.size;
    }

    final width = constraints.maxWidth;
    final trailW = _rowTrail(width);
    if (trailW != null) {
      final leadMax = width.isFinite ? width - _gap - trailW : double.infinity;
      final lead = measure(_lead, BoxConstraints(maxWidth: math.max(0, leadMax)));
      final trail = measure(_trail, BoxConstraints(maxWidth: trailW));
      final height = math.max(lead.height, trail.height);
      final content = lead.width + _gap + trail.width;
      final box = constraints.constrain(Size(_shrink || !width.isFinite ? content : width, height));
      if (!dry) {
        final (leadX, trailX) = switch (_mode) {
          RowOrStackMode.spaceBetween => (0.0, box.width - trail.width),
          RowOrStackMode.start => (0.0, lead.width + _gap),
          RowOrStackMode.center => ((box.width - content) / 2, (box.width - content) / 2 + lead.width + _gap),
          RowOrStackMode.end => (box.width - content, box.width - trail.width),
        };
        double mirror(double x, double w) => _rtl ? box.width - x - w : x;
        place(_lead, mirror(leadX, lead.width), (height - lead.height) / 2);
        place(_trail, mirror(trailX, trail.width), (height - trail.height) / 2);
      }
      return box;
    }
    final lead = measure(_lead, BoxConstraints(maxWidth: width));
    final trail = measure(_trail, BoxConstraints(maxWidth: width));
    final box = constraints.constrain(
      Size(_shrink ? math.max(lead.width, trail.width) : width, lead.height + _stackGap + trail.height),
    );
    if (!dry) {
      double x(CrossAxisAlignment a, double w) => switch (a) {
        CrossAxisAlignment.center => (box.width - w) / 2,
        CrossAxisAlignment.end => _rtl ? 0 : box.width - w,
        _ => _rtl ? box.width - w : 0,
      };
      place(_lead, x(_stackAlign, lead.width), 0);
      place(_trail, x(_trailStackAlign, trail.width), lead.height + _stackGap);
    }
    return box;
  }

  @override
  void performLayout() => size = _layout(constraints, dry: false);

  @override
  Size computeDryLayout(BoxConstraints constraints) => _layout(constraints, dry: true);

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(_lead.getMinIntrinsicWidth(double.infinity), _trail.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _lead.getMaxIntrinsicWidth(double.infinity) + _gap + _trail.getMaxIntrinsicWidth(double.infinity);

  double _height(double width, double Function(RenderBox c, double w) of) {
    final trailW = _rowTrail(width);
    if (trailW != null) {
      final leadW = width.isFinite ? math.max(0.0, width - _gap - trailW) : double.infinity;
      return math.max(of(_lead, leadW), of(_trail, trailW));
    }
    return of(_lead, width) + _stackGap + of(_trail, width);
  }

  @override
  double computeMinIntrinsicHeight(double width) => _height(width, (c, w) => c.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) => _height(width, (c, w) => c.getMaxIntrinsicHeight(w));
}

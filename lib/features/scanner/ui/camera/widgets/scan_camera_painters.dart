import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/features/scanner/data/camera/scan_quad_math.dart';

/// Jonli topilgan hujjat: brend ko'ki shaffof to'ldirish (~0,18) va 2,5 pt chegara, burchaklarda oq nuqta.
/// [quad] — tik kadrda (0…1), [image] — kadr o'lchami; ko'rinishga BoxFit.cover bilan joylanadi.
/// [opacity] — paydo bo'lish / yo'qolish (0…1).
class ScanQuadPainter extends CustomPainter {
  ScanQuadPainter({
    required this.quad,
    required this.image,
    required this.opacity,
    required this.line,
    required this.fill,
  });

  final List<double>? quad;
  final Size image;
  final double opacity;
  final Color line;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final q = quad;
    if (q == null || opacity <= 0 || size.isEmpty) return;
    final pts = ScanQuadMath.quadToView(q, image, size);
    final path = Path()..addPolygon(pts, true);
    canvas.drawPath(path, Paint()..color = fill.withValues(alpha: 0.18 * opacity));
    canvas.drawPath(
      path,
      Paint()
        ..color = line.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    final dot = Paint()..color = Colors.white.withValues(alpha: opacity);
    final ring = Paint()
      ..color = line.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final p in pts) {
      canvas
        ..drawCircle(p, 4.5, dot)
        ..drawCircle(p, 4.5, ring);
    }
  }

  @override
  bool shouldRepaint(ScanQuadPainter old) =>
      old.opacity != opacity || old.image != image || old.line != line || old.fill != fill || !_same(old.quad, quad);

  static bool _same(List<double>? a, List<double>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// To'r chiziqlari (uchdan bir bo'yicha).
class ScanGridPainter extends CustomPainter {
  const ScanGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..strokeWidth = 0.8;
    for (var i = 1; i < 3; i++) {
      final x = size.width * i / 3;
      final y = size.height * i / 3;
      canvas
        ..drawLine(Offset(x, 0), Offset(x, size.height), p)
        ..drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(ScanGridPainter old) => false;
}

/// Kitob rejimi: o'rtadagi uzuq chiziq (kitob o'rtasi shunga to'g'rilanadi — sahifalar shu yerdan bo'linadi).
class ScanBookGuidePainter extends CustomPainter {
  const ScanBookGuidePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final x = size.width / 2;
    const dash = 10.0, gap = 8.0;
    final top = size.height * 0.12;
    final bottom = size.height * 0.88;
    for (var y = top; y < bottom; y += dash + gap) {
      canvas.drawLine(Offset(x, y), Offset(x, (y + dash).clamp(top, bottom)), p);
    }
  }

  @override
  bool shouldRepaint(ScanBookGuidePainter old) => old.color != color;
}

/// Yuqoridan pastga o'tuvchi brend chizig'i (skanerlanmoqda): ostida yumshoq nur, o'zi och ko'k.
/// [t] — 0…1 (0 — chizilmaydi).
class ScanSweepPainter extends CustomPainter {
  ScanSweepPainter(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final y = Curves.easeInOut.transform(t) * size.height;
    // Chiziq ortidagi iz (yuqoriga so'nadi).
    final trail = Rect.fromLTRB(0, (y - 64).clamp(0, size.height), size.width, y);
    if (trail.height > 0) {
      canvas.drawRect(
        trail,
        Paint()
          ..shader = ui.Gradient.linear(trail.topCenter, trail.bottomCenter, [
            color.withValues(alpha: 0),
            color.withValues(alpha: 0.28),
          ]),
      );
    }
    canvas.drawRect(
      Rect.fromLTRB(0, y - 8, size.width, y + 8),
      Paint()
        ..color = color.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      Paint()
        ..color = Color.lerp(color, Colors.white, 0.45)!
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(ScanSweepPainter old) => old.t != t || old.color != color;
}

/// Suratga olish tugmasi atrofidagi avtomatik suratga olish yoyi (0…1).
class ScanHoldArcPainter extends CustomPainter {
  ScanHoldArcPainter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final rect = Offset.zero & size;
    canvas.drawArc(
      rect.deflate(2),
      -1.5707963267948966,
      6.283185307179586 * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(ScanHoldArcPainter old) => old.progress != progress || old.color != color;
}

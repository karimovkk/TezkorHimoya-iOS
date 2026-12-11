import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';

/// Oyna ostidagi nur holati.
enum AgentAuraMode {
  /// Tinch: pastda xira nur, kadr yo'q.
  idle,

  /// Mikrofon ochiq: nur yorqinroq.
  listening,

  /// Yordamchi o'ylayapti: pastdagi yorug' ellipsdan zarralar yuqoriga ko'tariladi (egasi namunasi, 2026-12-08).
  thinking,
}

/// Agent oynasi ostidagi nur va "o'ylash" effekti: pastda yorug' ellips, undan qo'ng'iroq shaklida tepaga
/// so'nib ko'tariladigan mayda zarralar (oq, lavanda, och ko'k). Faqat [AgentAuraMode.thinking] da harakatlanadi;
/// boshqa paytda — harakatsiz nur. "Harakatni kamaytirish"da zarralar yo'q.
class AgentAura extends StatefulWidget {
  const AgentAura({super.key, required this.mode});

  final AgentAuraMode mode;

  @override
  State<AgentAura> createState() => _AgentAuraState();
}

class _AgentAuraState extends State<AgentAura> with TickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  late final AnimationController _strength = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final AnimationController _glow = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
  final _time = ValueNotifier<double>(0);
  Duration _last = Duration.zero;
  bool _reduce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = reduceMotionOf(context);
    _apply();
  }

  @override
  void didUpdateWidget(AgentAura old) {
    super.didUpdateWidget(old);
    if (old.mode != widget.mode) _apply();
  }

  void _apply() {
    final glow = switch (widget.mode) {
      AgentAuraMode.idle => 0.0,
      AgentAuraMode.listening => 0.7,
      AgentAuraMode.thinking => 1.0,
    };
    final thinking = widget.mode == AgentAuraMode.thinking && !_reduce;
    if (_reduce) {
      _glow.value = glow;
      _strength.value = 0;
    } else {
      _glow.animateTo(glow, curve: Curves.easeOutCubic);
      if (thinking) {
        _strength.forward();
      } else {
        _strength.reverse();
      }
    }
    if (thinking && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _time.value += dt.clamp(0, 0.1);
    // Zarralar so'nib bo'ldi — kadr so'ralmaydi.
    if (_strength.value == 0 && _strength.status == AnimationStatus.dismissed) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _strength.dispose();
    _glow.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          key: const ValueKey('agent-aura'),
          painter: _AuraPainter(
            time: _time,
            strength: _strength,
            glow: _glow,
            blue: Color.lerp(cs.primary, cs.onPrimary, 0.35)!,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// Zarralar: joyi vaqtning funksiyasi (holat saqlanmaydi, kadr ichida obyekt yaratilmaydi).
class _AuraPainter extends CustomPainter {
  _AuraPainter({required this.time, required this.strength, required this.glow, required this.blue})
    : super(repaint: Listenable.merge([time, strength, glow]));

  final ValueNotifier<double> time;
  final Animation<double> strength;
  final Animation<double> glow;
  final Color blue;

  static const _count = 1500;

  /// Rang guruhlari × yorqinlik pog'onalari.
  static const _tones = 3;
  static const _levels = 4;

  static final _u = Float32List(_count);
  static final _speed = Float32List(_count);
  static final _phase = Float32List(_count);
  static final _rise = Float32List(_count);
  static final _alpha = Float32List(_count);
  static final _tone = Uint8List(_count);
  static final _buckets = [for (var i = 0; i < _tones * _levels; i++) Float32List(_count * 2)];
  static final _fill = List<int>.filled(_tones * _levels, 0);
  static var _seeded = false;

  static void _seed() {
    if (_seeded) return;
    _seeded = true;
    final r = math.Random(7);
    for (var i = 0; i < _count; i++) {
      // Chetlarda zichroq (qo'ng'iroq devorlari yorqinroq).
      final a = r.nextDouble() * 2 - 1;
      _u[i] = (a.sign * math.pow(a.abs(), 0.6)).toDouble();
      _speed[i] = 0.18 + r.nextDouble() * 0.32;
      _phase[i] = r.nextDouble();
      _rise[i] = 0.55 + r.nextDouble() * 0.45;
      _alpha[i] = 0.35 + r.nextDouble() * 0.65;
      _tone[i] = r.nextInt(_tones);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;
    final g = glow.value;
    final s = strength.value;
    final cx = w / 2;
    final baseY = h - 8;
    final rx = w * 0.46;
    const lavender = Color(0xFFC9C2FF);
    const white = Color(0xFFFFFFFF);

    // Doimiy yumshoq nur (tinch holatda ham bir oz bor) — cho'zilgan doira: cheti keskin emas.
    final baseGlow = 0.35 + 0.65 * math.max(g, s);
    _soft(
      canvas,
      Offset(cx, baseY + 10),
      w * 0.62,
      0.32,
      [lavender.withValues(alpha: 0.50 * baseGlow), blue.withValues(alpha: 0.26 * baseGlow), blue.withValues(alpha: 0)],
      const [0, 0.45, 1],
    );
    if (s <= 0.01) return;

    // Tuman ustuni (qo'ng'iroq shakli).
    _soft(
      canvas,
      Offset(cx, baseY),
      w * 0.44,
      2.3,
      [lavender.withValues(alpha: 0.26 * s), blue.withValues(alpha: 0.12 * s), blue.withValues(alpha: 0)],
      const [0, 0.55, 1],
    );

    // Yorug' ellips (zarralar manbai).
    _soft(
      canvas,
      Offset(cx, baseY),
      rx,
      0.11,
      [white.withValues(alpha: 0.85 * s), lavender.withValues(alpha: 0.5 * s), lavender.withValues(alpha: 0)],
      const [0, 0.55, 1],
    );

    _seed();
    for (var b = 0; b < _fill.length; b++) {
      _fill[b] = 0;
    }
    final t = time.value;
    final height = h * 0.92;
    for (var i = 0; i < _count; i++) {
      final p = (t * _speed[i] + _phase[i]) % 1.0;
      // Tepaga qarab devorlar ichkariga egiladi (qo'ng'iroq).
      final narrow = 1 - 0.42 * (1 - (1 - p) * (1 - p));
      final x = cx + _u[i] * rx * narrow + math.sin((t * 1.3 + _phase[i] * 6.28)) * 3 * p;
      final y = baseY - p * height * _rise[i];
      final a = _alpha[i] * math.pow(1 - p, 1.4) * s;
      if (a < 0.03) continue;
      final level = math.min(_levels - 1, (a * _levels).floor());
      final bucket = _tone[i] * _levels + level;
      final list = _buckets[bucket];
      final n = _fill[bucket];
      list[n * 2] = x;
      list[n * 2 + 1] = y;
      _fill[bucket] = n + 1;
    }
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.5;
    for (var tone = 0; tone < _tones; tone++) {
      final color = switch (tone) {
        0 => white,
        1 => lavender,
        _ => blue,
      };
      for (var level = 0; level < _levels; level++) {
        final bucket = tone * _levels + level;
        final n = _fill[bucket];
        if (n == 0) continue;
        paint.color = color.withValues(alpha: (level + 1) / _levels * 0.75);
        canvas.drawRawPoints(ui.PointMode.points, Float32List.sublistView(_buckets[bucket], 0, n * 2), paint);
      }
    }
  }

  /// Markazdan so'nadigan cho'zilgan doira ([squash] — bo'yi/eni).
  static void _soft(Canvas canvas, Offset c, double r, double squash, List<Color> colors, List<double> stops) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(1, squash);
    canvas.drawCircle(Offset.zero, r, Paint()..shader = ui.Gradient.radial(Offset.zero, r, colors, stops));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AuraPainter old) => old.blue != blue;
}

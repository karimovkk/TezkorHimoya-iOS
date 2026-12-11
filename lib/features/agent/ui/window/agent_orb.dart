import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';

/// Yordamchi holati — shar shunga qarab "tirik" bo'ladi.
enum AgentOrbMood {
  /// Tinch: harakatsiz (kadr so'ralmaydi).
  idle,

  /// Javob tayyorlanmoqda: halqa aylanadi.
  thinking,

  /// Ekranni boshqaryapti: halqa tezroq aylanadi, nur kuchliroq.
  acting,

  /// Tinglayapti: shar sekin nafas oladi.
  listening,

  /// Gapiryapti: shar tez "tebranadi".
  speaking,
}

/// AI shari: chuqur ko'k yadro, yorug' halqa va o'rtada uchqun. Suzuvchi tugma va ovozli suhbat shu. Faqat faol
/// holatda harakatlanadi; "Harakatni kamaytirish"da — harakatsiz.
class AgentOrb extends StatefulWidget {
  const AgentOrb({super.key, required this.size, this.mood = AgentOrbMood.idle, this.icon, this.muted = false});

  final double size;
  final AgentOrbMood mood;

  /// O'rtadagi belgi (null — uchqun).
  final IconData? icon;

  /// Ovoz o'chiq: yadro xiraroq.
  final bool muted;

  @override
  State<AgentOrb> createState() => _AgentOrbState();
}

class _AgentOrbState extends State<AgentOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: _period(widget.mood));
  bool _reduce = false;

  static Duration _period(AgentOrbMood m) => switch (m) {
    AgentOrbMood.thinking => const Duration(milliseconds: 1400),
    AgentOrbMood.acting => const Duration(milliseconds: 900),
    AgentOrbMood.listening => const Duration(milliseconds: 1900),
    AgentOrbMood.speaking => const Duration(milliseconds: 650),
    AgentOrbMood.idle => const Duration(milliseconds: 1600),
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = reduceMotionOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(AgentOrb old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) _sync();
  }

  void _sync() {
    if (_reduce || widget.mood == AgentOrbMood.idle) {
      if (_c.isAnimating) _c.stop();
      return;
    }
    final period = _period(widget.mood);
    if (_c.duration != period) _c.duration = period;
    if (!_c.isAnimating) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final size = widget.size;
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) => CustomPaint(
            painter: _OrbPainter(
              t: _c.value,
              mood: _reduce ? AgentOrbMood.idle : widget.mood,
              primary: cs.primary,
              light: Color.lerp(cs.primary, Colors.white, 0.55)!,
              deep: AppColors.aiNight(cs).last,
              muted: widget.muted,
            ),
            child: child,
          ),
          child: Center(
            child: Icon(
              widget.icon ?? AppIcons.aiFill,
              size: size * 0.36,
              color: Colors.white.withValues(alpha: widget.muted ? 0.6 : 1),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({
    required this.t,
    required this.mood,
    required this.primary,
    required this.light,
    required this.deep,
    required this.muted,
  });

  final double t;
  final AgentOrbMood mood;
  final Color primary;
  final Color light;
  final Color deep;
  final bool muted;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final full = size.shortestSide / 2;
    final wave = math.sin(t * 2 * math.pi);
    final scale = switch (mood) {
      AgentOrbMood.listening => 1 + 0.035 * (wave + 1) / 2,
      AgentOrbMood.speaking => 1 + 0.07 * (wave + 1) / 2,
      _ => 1.0,
    };
    final r = full * 0.82 * scale;

    // Tashqi nur.
    final glow = switch (mood) {
      AgentOrbMood.acting => 0.55,
      AgentOrbMood.thinking => 0.42 + 0.08 * wave,
      AgentOrbMood.speaking => 0.4 + 0.12 * (wave + 1) / 2,
      _ => 0.34,
    };
    canvas.drawCircle(
      c,
      full,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primary.withValues(alpha: glow),
            primary.withValues(alpha: 0),
          ],
          stops: const [0.62, 1],
        ).createShader(Rect.fromCircle(center: c, radius: full)),
    );

    // Yadro: chap tepadan yorug'lik tushgan shar.
    final core = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 1.05,
          colors: [
            light.withValues(alpha: muted ? 0.55 : 1),
            primary.withValues(alpha: muted ? 0.7 : 1),
            deep,
          ],
          stops: const [0, 0.48, 1],
        ).createShader(core),
    );

    // Halqa: tinch holatda — yupqa, faol holatda aylanuvchi yorug' yoy.
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, full * 0.06);
    if (mood == AgentOrbMood.idle) {
      ring.color = Colors.white.withValues(alpha: 0.22);
      canvas.drawCircle(c, r, ring);
    } else {
      ring.shader = SweepGradient(
        transform: GradientRotation(t * 2 * math.pi),
        colors: [
          Colors.white.withValues(alpha: 0),
          light.withValues(alpha: 0.4),
          Colors.white.withValues(alpha: 0.95),
          light.withValues(alpha: 0.4),
          Colors.white.withValues(alpha: 0),
        ],
        stops: const [0, 0.32, 0.5, 0.68, 1],
      ).createShader(core);
      canvas.drawCircle(c, r, ring);
    }

    // Yaltirash.
    canvas.drawCircle(
      c.translate(-r * 0.32, -r * 0.4),
      r * 0.28,
      Paint()
        ..shader = RadialGradient(colors: [Colors.white.withValues(alpha: 0.32), Colors.white.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: c.translate(-r * 0.32, -r * 0.4), radius: r * 0.28)),
    );
  }

  @override
  bool shouldRepaint(_OrbPainter old) =>
      old.t != t ||
      old.mood != mood ||
      old.primary != primary ||
      old.light != light ||
      old.deep != deep ||
      old.muted != muted;
}

/// Agent ekranni boshqarayotganda ekran chetida aylanuvchi ko'k nur ("agent ishlayapti"). Faqat [active] paytida va
/// so'nishida chiziladi; "Harakatni kamaytirish"da — aylanmaydi.
class AgentDriveGlow extends StatefulWidget {
  const AgentDriveGlow({super.key, required this.active});

  final bool active;

  @override
  State<AgentDriveGlow> createState() => _AgentDriveGlowState();
}

class _AgentDriveGlowState extends State<AgentDriveGlow> with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    reverseDuration: const Duration(milliseconds: 520),
  )..addStatusListener(_onFade);

  bool _reduce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = reduceMotionOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(AgentDriveGlow old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _sync();
  }

  void _sync() {
    if (widget.active) {
      if (_reduce) {
        _fade.value = 1;
      } else {
        _fade.forward();
        if (!_spin.isAnimating) _spin.repeat();
      }
    } else {
      if (_reduce) {
        _fade.value = 0;
        _spin.stop();
      } else {
        _fade.reverse();
      }
    }
  }

  void _onFade(AnimationStatus s) {
    if (s == AnimationStatus.dismissed && _spin.isAnimating) _spin.stop();
  }

  @override
  void dispose() {
    _spin.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_spin, _fade]),
          builder: (context, _) {
            final o = Curves.easeOut.transform(_fade.value);
            if (o <= 0) return const SizedBox.expand();
            return CustomPaint(
              size: Size.infinite,
              painter: _GlowPainter(
                t: _spin.value,
                opacity: o,
                primary: cs.primary,
                light: Color.lerp(cs.primary, Colors.white, 0.5)!,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter({required this.t, required this.opacity, required this.primary, required this.light});

  final double t;
  final double opacity;
  final Color primary;
  final Color light;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1.5);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(42));
    Shader shader(double a) => SweepGradient(
      transform: GradientRotation(t * 2 * math.pi),
      colors: [
        for (final c in [primary, light, Colors.white, light, primary, primary.withValues(alpha: 0.35), primary])
          c.withValues(alpha: c.a * a),
      ],
      stops: const [0, 0.12, 0.2, 0.28, 0.45, 0.75, 1],
    ).createShader(rect);
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = shader(0.6 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = shader(opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.t != t || old.opacity != opacity || old.primary != primary;
}

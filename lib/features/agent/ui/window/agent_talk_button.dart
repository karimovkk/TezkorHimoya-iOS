import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';

/// Agent oynasidagi yagona tugma — bosib turib gapirish (egasi 2026-12-08: "bitta tugma o'rtada, bosib turib
/// gapiradi, qo'yib yuborsa AI eshitmaydi"; ko'rinishi — egasi namunasi: halqalar ichida yorug' doira). Barmoq
/// bosilishi va ko'tarilishi to'g'ridan-to'g'ri ([Listener]): bosish tanlovini kutmaydi, surilganda ham yo'qolmaydi.
///
/// [holding] — mikrofon ochiq: tugma kattalashadi, halqalar tashqariga to'lqinlanadi, ovoz balandligi ([level],
/// 0..1) bilan kengayadi. [busy] — yordamchi bajaryapti: tugma xira, bosilmaydi. Tinch turganda kadr yo'q.
class AgentTalkButton extends StatefulWidget {
  const AgentTalkButton({
    super.key,
    required this.holding,
    required this.level,
    required this.busy,
    required this.label,
    required this.onDown,
    required this.onUp,
  });

  static const size = 84.0;

  /// Halqalar uchun joy (tugma markazidan).
  static const area = size * 2.3;

  final bool holding;
  final double level;
  final bool busy;

  /// Ekran o'quvchiga nomi.
  final String label;
  final VoidCallback onDown;
  final VoidCallback onUp;

  @override
  State<AgentTalkButton> createState() => _AgentTalkButtonState();
}

class _AgentTalkButtonState extends State<AgentTalkButton> with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(AgentTalkButton old) {
    super.didUpdateWidget(old);
    if (old.holding != widget.holding) _sync();
  }

  void _sync() {
    if (widget.holding && !reduceMotionOf(context)) {
      if (!_wave.isAnimating) _wave.repeat();
    } else if (_wave.isAnimating) {
      _wave.stop();
      _wave.value = 0;
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final reduce = reduceMotionOf(context);
    final on = !widget.busy;
    const size = AgentTalkButton.size;
    final light = Color.lerp(cs.primary, cs.onPrimary, 0.42)!;
    const violet = Color(0xFF5B4BFF);
    return Semantics(
      button: true,
      enabled: on,
      label: widget.label,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AgentTalkButton.area,
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: on ? (_) => widget.onDown() : null,
          onPointerUp: (_) => widget.onUp(),
          onPointerCancel: (_) => widget.onUp(),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Halqalar: tinch turganda xira, gapirilganda tashqariga to'lqinlanadi.
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _wave,
                  builder: (context, _) => CustomPaint(
                    key: const ValueKey('agent-talk-ring'),
                    size: const Size.square(AgentTalkButton.area),
                    painter: _RingsPainter(
                      wave: _wave.value,
                      holding: widget.holding,
                      level: widget.level.clamp(0.0, 1.0),
                      color: cs.onPrimary,
                      glow: light,
                    ),
                  ),
                ),
              ),
              AnimatedScale(
                duration: reduce ? Duration.zero : const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                scale: widget.holding ? 1.08 + 0.06 * widget.level.clamp(0.0, 1.0) : 1,
                child: AnimatedOpacity(
                  duration: reduce ? Duration.zero : const Duration(milliseconds: 220),
                  opacity: on ? 1 : 0.5,
                  child: Container(
                    key: const ValueKey('agent-talk'),
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [light, Color.lerp(cs.primary, violet, 0.35)!],
                      ),
                      border: Border.all(color: cs.onPrimary.withValues(alpha: 0.28), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: light.withValues(alpha: widget.holding ? 0.7 : 0.45),
                          blurRadius: widget.holding ? 34 : 22,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Pastdan ichki yorug'lik.
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: const Alignment(0, 1.1),
                                  radius: 0.9,
                                  colors: [cs.onPrimary.withValues(alpha: 0.55), cs.onPrimary.withValues(alpha: 0)],
                                ),
                              ),
                            ),
                          ),
                          Icon(AppIcons.micFill, size: 34, color: cs.onPrimary),
                          Positioned(top: 22, right: 22, child: Icon(AppIcons.sparkle, size: 13, color: cs.onPrimary)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  _RingsPainter({
    required this.wave,
    required this.holding,
    required this.level,
    required this.color,
    required this.glow,
  });

  final double wave;
  final bool holding;
  final double level;
  final Color color;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    const r = AgentTalkButton.size / 2;
    final max = size.shortestSide / 2;
    if (!holding) {
      // Tinch: uchta xira halqa.
      for (final (k, a) in const [(1.32, 0.10), (1.62, 0.065), (1.94, 0.04)]) {
        final rr = math.min(max, r * k);
        canvas.drawCircle(c, rr, Paint()..color = color.withValues(alpha: a * 0.6));
        canvas.drawCircle(
          c,
          rr,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = color.withValues(alpha: a),
        );
      }
      return;
    }
    // Gapirilmoqda: halqalar tashqariga oqadi, ovoz bilan kengayadi.
    canvas.drawCircle(
      c,
      math.min(max, r * (1.35 + 0.35 * level)),
      Paint()..color = glow.withValues(alpha: 0.22 + 0.18 * level),
    );
    for (var i = 0; i < 3; i++) {
      final p = (wave + i / 3) % 1.0;
      final rr = r * (1.1 + (max / r - 1.1) * p);
      final a = (1 - p) * (0.30 + 0.25 * level);
      canvas.drawCircle(c, rr, Paint()..color = color.withValues(alpha: a * 0.35));
      canvas.drawCircle(
        c,
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color.withValues(alpha: a),
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) =>
      old.wave != wave || old.holding != holding || old.level != level || old.color != color || old.glow != glow;
}

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/ui/agent_ui.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_runtime.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_screens.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_theme.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'agent_orb.dart';

/// Yordamchi yo'riqnomasi (`tour`, MD §H.1): har qadamda kerakli sahifa ochiladi, joyi yoritiladi (web `data-ai-id`
/// nomi bilan ro'yxatdan o'tgan vidjet — [AgentTargets]), pastda qadam matni va Orqaga · Keyingisi, tepada yopish.
/// Joyi topilmagan qadam — yoritishsiz, faqat matn.
class AgentTourOverlay extends StatefulWidget {
  const AgentTourOverlay({
    super.key,
    required this.tour,
    required this.open,
    required this.where,
    required this.onDone,
  });

  final AgentUiStep tour;

  /// Sahifani ochadi (agent qoidalari bilan).
  final Future<bool> Function(String route) open;

  /// Hozirgi sahifa manzili.
  final Uri Function() where;
  final VoidCallback onDone;

  @override
  State<AgentTourOverlay> createState() => _AgentTourOverlayState();
}

class _AgentTourOverlayState extends State<AgentTourOverlay> {
  final _self = GlobalKey();
  int _i = 0;
  Rect? _hole;

  /// Oxirgi yoritilgan joy: keyingi qadamda joy topilmasa teshik o'sha yerda yig'iladi (burchakka sakramaydi).
  Rect? _lastHole;
  bool _moving = true;
  int _gen = 0;

  List<AgentTourStep> get _steps => widget.tour.steps;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_show(0)));
  }

  Future<void> _show(int i) async {
    final gen = ++_gen;
    final reduce = reduceMotionOf(context);
    setState(() {
      _i = i;
      _moving = true;
    });
    final step = _steps[i];
    var ctx = AgentTargets.contextOf(step.target);
    final here = AgentPlace.of(widget.where()).screen;
    final route = step.route;
    final routeOk = route.isNotEmpty && !route.contains('//') && !route.endsWith('/');
    if (ctx == null && routeOk && here != step.screen) {
      await widget.open(route);
      if (!mounted || gen != _gen) return;
      await _frames(3);
      await Future<void>.delayed(const Duration(milliseconds: 280));
      if (!mounted || gen != _gen) return;
      ctx = AgentTargets.contextOf(step.target);
    }
    Rect? hole;
    if (ctx != null && ctx.mounted) {
      await Scrollable.ensureVisible(
        ctx,
        alignment: 0.3,
        duration: reduce ? Duration.zero : const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
      if (!mounted || gen != _gen) return;
      await _frames(1);
      if (ctx.mounted) hole = _rectOf(ctx);
    }
    if (!mounted || gen != _gen) return;
    setState(() {
      if (hole != null) _lastHole = hole;
      _hole = hole;
      _moving = false;
    });
  }

  /// Xira qatlam va teshik. Joy topilmagan qadamda teshik oxirgi joyida yig'iladi; hech qachon yoritilmagan bo'lsa —
  /// teshiksiz (animatsiyaga bo'sh oxirgi qiymat berilmaydi).
  Widget _scrim(bool reduce, ColorScheme cs) {
    final color = Colors.black.withValues(alpha: 0.62);
    final last = _lastHole;
    final end = _hole ?? (last == null ? null : Rect.fromCenter(center: last.center, width: 0, height: 0));
    if (end == null) {
      return CustomPaint(
        painter: _ScrimPainter(hole: null, color: color, ring: cs.primary),
      );
    }
    return TweenAnimationBuilder<Rect?>(
      tween: RectTween(end: end),
      duration: reduce ? Duration.zero : const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, hole, _) => CustomPaint(
        painter: _ScrimPainter(hole: hole, color: color, ring: cs.primary),
      ),
    );
  }

  Rect? _rectOf(BuildContext ctx) {
    final box = ctx.findRenderObject();
    final me = _self.currentContext?.findRenderObject();
    if (box is! RenderBox || me is! RenderBox || !box.hasSize || !box.attached) return null;
    final topLeft = me.globalToLocal(box.localToGlobal(Offset.zero));
    final r = (topLeft & box.size).inflate(6);
    final bounds = Offset.zero & me.size;
    if (!bounds.overlaps(r)) return null;
    return r.intersect(bounds);
  }

  Future<void> _frames(int n) async {
    for (var k = 0; k < n; k++) {
      final done = Completer<void>();
      WidgetsBinding.instance.addPostFrameCallback((_) => done.complete());
      WidgetsBinding.instance.scheduleFrame();
      await done.future;
    }
  }

  void _next() {
    if (_i + 1 >= _steps.length) {
      widget.onDone();
    } else {
      unawaited(_show(_i + 1));
    }
  }

  void _back() {
    if (_i > 0) unawaited(_show(_i - 1));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final reduce = reduceMotionOf(context);
    final last = _i + 1 >= _steps.length;
    final step = _steps[_i];
    return Theme(
      data: AppTheme.aiNight(),
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final cs = theme.colorScheme;
          final media = MediaQuery.of(context);
          return SizedBox.expand(
            key: _self,
            child: Stack(
              children: [
                // Ostidagi sahifa bosilmaydi (yo'riqnoma tugmalari bilan boshqariladi).
                Positioned.fill(
                  child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () {}, child: _scrim(reduce, cs)),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: media.padding.bottom + 16,
                  child: AnimatedSwitcher(
                    duration: reduce ? Duration.zero : const Duration(milliseconds: 240),
                    child: Material(
                      key: ValueKey('agent-tour-card-$_i'),
                      color: cs.surfaceContainerHigh,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                        side: BorderSide(color: cs.primary.withValues(alpha: 0.6)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                AgentOrb(size: 34, mood: _moving ? AgentOrbMood.acting : AgentOrbMood.idle),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FitText(
                                    l.agentTourStep(_i + 1, _steps.length),
                                    style: theme.textTheme.labelLarge!.copyWith(color: cs.onSurfaceVariant),
                                  ),
                                ),
                                // Qatlam ilova Overlay'idan tashqarida — maslahat (tooltip) yo'q, nomi belgida.
                                IconButton(
                                  key: const ValueKey('agent-tour-close'),
                                  icon: Icon(AppIcons.close, color: cs.onSurface, semanticLabel: l.agentTourClose),
                                  onPressed: widget.onDone,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FitText(
                                serverText(context, step.text),
                                key: const ValueKey('agent-tour-text'),
                                style: theme.textTheme.bodyLarge!.copyWith(height: 1.4),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _TourActions(
                                back: _i > 0
                                    ? WideButton(
                                        key: const ValueKey('agent-tour-back'),
                                        label: l.agentTourBack,
                                        kind: WideButtonKind.tonal,
                                        onPressed: _back,
                                      )
                                    : null,
                                next: WideButton(
                                  key: const ValueKey('agent-tour-next'),
                                  label: last ? l.agentTourDone : l.agentTourNext,
                                  onPressed: _next,
                                ),
                                labels: [if (_i > 0) l.agentTourBack, last ? l.agentTourDone : l.agentTourNext],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Orqaga · Keyingisi: ikkalasi yarim enga sig'sa — yonma-yon, aks holda ustma-ust (so'z bo'linmaydi).
class _TourActions extends StatelessWidget {
  const _TourActions({required this.back, required this.next, required this.labels});

  final Widget? back;
  final Widget next;
  final List<String> labels;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final b = back;
    if (b == null) return next;
    return LayoutBuilder(
      builder: (context, c) {
        final theme = Theme.of(context);
        final style =
            theme.filledButtonTheme.style?.textStyle?.resolve(const <WidgetState>{}) ?? theme.textTheme.labelLarge;
        final half = (c.maxWidth - _gap) / 2;
        var fits = true;
        for (final label in labels) {
          final p = TextPainter(
            text: TextSpan(text: label, style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          if (p.width + 40 > half) fits = false;
          p.dispose();
        }
        if (!fits) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              next,
              const SizedBox(height: _gap),
              b,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: b),
            const SizedBox(width: _gap),
            Expanded(child: next),
          ],
        );
      },
    );
  }
}

class _ScrimPainter extends CustomPainter {
  _ScrimPainter({required this.hole, required this.color, required this.ring});

  final Rect? hole;
  final Color color;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    final h = hole;
    // Yig'ilgan teshik (joy topilmadi) — teshiksiz.
    if (h == null || h.width < 1 || h.height < 1) {
      canvas.drawRect(all, Paint()..color = color);
      return;
    }
    final r = RRect.fromRectAndRadius(h, Radius.circular(math.min(18, h.shortestSide / 2)));
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(all)
      ..addRRect(r);
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = ring.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_ScrimPainter old) => old.hole != hole || old.color != color || old.ring != ring;
}

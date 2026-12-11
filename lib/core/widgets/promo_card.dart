import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/app_lock/pin_panel.dart' show balancedTextWidth;
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';

/// Obuna reklamasi kartasi (2026-11-28, egasi namunasi — "Upgrade to Pro").
///
/// 2026-12-03 (egasi, namuna bilan: "mana bunaqa bo'lsin degandim, ancha premium ko'rinar edi"): namunadagi
/// tuzilma — to'q (deyarli qora) kartada chapda nurli ko'k yulduzcha (doirasiz), o'rtada qalin oq sarlavha va
/// kulrang izoh, o'ngda shisha kapsula "Tanlash ›" (tik o'rtada). Sarlavha va izoh qatorlari teng bo'linadi —
/// oxirgi qatorda bitta so'z qolmaydi. Matn ustuni tor bo'lib qolsa (320 pt, katta matn) kapsula izoh ostiga
/// tushadi — matn siqilmaydi.
///
/// Karta ustidan diagonal yorug' nur o'tadi va yulduzcha yarqiraydi: kirishda uch marta (3,4 s oraliq), so'ng
/// tinch — kadr so'ralmaydi; sahifa qayta ko'ringanda (tab almashsa) yana uch marta. "Harakatni kamaytirish"da
/// nur yo'q. Butun karta bosiladi (≥ 48 pt); ikkala temada bir xil. Hech narsa kesilmaydi, so'z bo'linmaydi.
class PromoCard extends StatefulWidget {
  const PromoCard({
    super.key,
    required this.title,
    required this.text,
    required this.action,
    required this.onTap,
    this.icon = AppIcons.aiFill,
  });

  final String title;
  final String text;

  /// Kapsula tugmadagi yozuv ("Tanlash").
  final String action;
  final VoidCallback onTap;
  final IconData icon;

  /// Karta foni (ikkala temada bir xil): namunadagidek deyarli qora, o'ngga biroz ochroq.
  static const _from = Color(0xFF141418);
  static const _to = Color(0xFF2A2B33);
  static const _glow = Color(0xFF3D7BFF);

  /// Matn ustuni shundan tor bo'lsa — kapsula izoh ostiga tushadi.
  static const minTextColumn = 150.0;

  /// Nurning bir o'tishi va o'tishlar soni.
  static const sweep = Duration(milliseconds: 3400);
  static const sweeps = 3;

  @override
  State<PromoCard> createState() => _PromoCardState();
}

class _PromoCardState extends State<PromoCard> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: PromoCard.sweep);
  int _left = 0;
  bool _still = false;
  bool _ticking = true;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s != AnimationStatus.completed || !mounted) return;
      if (--_left > 0) _c.forward(from: 0);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = reduceMotionOf(context);
    final ticking = TickerMode.valuesOf(context).enabled;
    // Birinchi ko'rinish yoki sahifa qayta ko'rindi — uch o'tish.
    if (!_still && ticking && (!_ticking || (_left == 0 && _c.value == 0))) _start();
    _ticking = ticking;
  }

  void _start() {
    _left = PromoCard.sweeps;
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const on = Colors.white;
    final radius = BorderRadius.circular(22);
    final titleStyle = theme.textTheme.titleMedium!.copyWith(color: on, fontWeight: FontWeight.w700, height: 1.25);
    final textStyle = theme.textTheme.bodySmall!.copyWith(color: on.withValues(alpha: 0.66), height: 1.4);
    final star = _GlowStar(icon: widget.icon, t: _still ? null : _c);
    final pill = _Pill(label: widget.action);
    Widget texts({required bool pillBelow}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Balanced(text: widget.title, style: titleStyle),
        const SizedBox(height: 4),
        _Balanced(text: widget.text, style: textStyle),
        if (pillBelow) ...[const SizedBox(height: 12), pill],
      ],
    );
    return Semantics(
      button: true,
      child: PressScale(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [PromoCard._from, PromoCard._to],
            ),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 18, offset: const Offset(0, 8)),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // Bezak: yulduzcha atrofidagi yumshoq ko'k nur (statik) va o'ng tomondagi xira yaltiroq.
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(-0.92, -0.75),
                          radius: 0.9,
                          colors: [PromoCard._glow.withValues(alpha: 0.20), PromoCard._glow.withValues(alpha: 0)],
                        ),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: widget.onTap,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 16, 18),
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final pillWidth = _Pill.widthOf(context, widget.action);
                        // Yulduzcha (28) + oraliq (12) + kapsula + oraliq (12) dan keyin qolgan joy.
                        final column = c.maxWidth - _GlowStar.size - 12 - pillWidth - 12;
                        final pillBelow = column < PromoCard.minTextColumn;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(padding: const EdgeInsets.only(top: 1), child: star),
                                  const SizedBox(width: 12),
                                  Expanded(child: texts(pillBelow: pillBelow)),
                                ],
                              ),
                            ),
                            if (!pillBelow) ...[const SizedBox(width: 12), pill],
                          ],
                        );
                      },
                    ),
                  ),
                ),
                if (!_still)
                  Positioned.fill(
                    child: IgnorePointer(child: _Sweep(t: _c)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sarlavha yoki izoh: chapga tekislangan, qatorlari teng (oxirgi qatorda bitta so'z qolmaydi).
class _Balanced extends StatelessWidget {
  const _Balanced({required this.text, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final width = balancedTextWidth(
          text,
          style,
          scaler: MediaQuery.textScalerOf(context),
          direction: Directionality.of(context),
          maxWidth: c.maxWidth,
        );
        return SizedBox(
          width: math.min(c.maxWidth, width),
          child: Text(text, style: style),
        );
      },
    );
  }
}

/// Ko'k yulduzcha (doirasiz, namunadagidek) — atrofida yumshoq nur; nur o'tayotganda biroz kattalashib yarqiraydi.
class _GlowStar extends StatelessWidget {
  const _GlowStar({required this.icon, required this.t});

  final IconData icon;

  /// Nur jarayoni (0..1); null — harakatsiz.
  final Animation<double>? t;

  static const size = 28.0;

  @override
  Widget build(BuildContext context) {
    Widget star(double pulse) => SizedBox.square(
      dimension: size,
      child: Center(
        child: Transform.scale(
          scale: 1 + 0.16 * pulse,
          child: Icon(
            icon,
            size: size,
            color: Color.lerp(const Color(0xFF2F6BFF), const Color(0xFF6FA0FF), pulse),
            shadows: [
              Shadow(
                color: PromoCard._glow.withValues(alpha: 0.55 + 0.35 * pulse),
                blurRadius: 12 + 10 * pulse,
              ),
            ],
          ),
        ),
      ),
    );
    final a = t;
    if (a == null) return ExcludeSemantics(child: star(0));
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: a,
        // Yulduzcha nur kartaning chap qismidan o'tayotganda (o'tishning boshida) yarqiraydi.
        builder: (context, _) => star(math.sin(math.pi * ((a.value - 0.08) / 0.34).clamp(0.0, 1.0))),
      ),
    );
  }
}

/// Karta ustidan o'tuvchi diagonal yorug' tasma (o'tishning birinchi yarmida; ikkinchi yarmi — dam).
class _Sweep extends StatelessWidget {
  const _Sweep({required this.t});

  final Animation<double> t;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: t,
      builder: (context, _) {
        final v = Curves.easeInOutCubic.transform((t.value / 0.5).clamp(0.0, 1.0));
        if (v <= 0 || v >= 1) return const SizedBox.shrink();
        final x = -1.6 + 3.2 * v;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(x - 0.5, -1),
              end: Alignment(x + 0.5, 1),
              colors: [
                Colors.white.withValues(alpha: 0),
                Colors.white.withValues(alpha: 0.16),
                Colors.white.withValues(alpha: 0),
              ],
              stops: const [0.3, 0.5, 0.7],
            ),
          ),
        );
      },
    );
  }
}

/// Shisha kapsula: oq-shaffof fon, ingichka oq chegara, "Tanlash ›" (bir qatorda).
class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  static TextStyle _style(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.w600);

  /// Kapsula eni (matn kattaligi bilan): ichki chetlar 14 + 10, belgi 16 + oraliq 4, chegara 2.
  static double widthOf(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: _style(context)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w + 14 + 10 + 16 + 4 + 2;
  }

  @override
  Widget build(BuildContext context) {
    const on = Colors.white;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: on.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: on.withValues(alpha: 0.26)),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 9, 10, 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(label, style: _style(context), maxLines: 1, softWrap: false)),
              const SizedBox(width: 4),
              Icon(AppIcons.chevronRight, size: 16, color: on.withValues(alpha: 0.9)),
            ],
          ),
        ),
      ),
    );
  }
}

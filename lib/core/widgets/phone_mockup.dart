import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';

/// Kod bilan chiziladigan telefon (tariflar vitrinasi, 2026-11-20 —
/// foydalanuvchi namunasi `design/references/image copy 43.png`): titan
/// ramka, qora hoshiya, Dynamic Island, status bar (9:41, signal, Wi-Fi,
/// batareya), ekran shishasining yaltirashi; [tilt] > 0 — perspektivali 3D
/// burilish va yon qirra (qalinlik qatlam-qatlam ko'rinadi).
///
/// [screen] — ekran ichidagi kontent (odatda ilova ekranining rasmi; status
/// barni maket o'zi chizadi). Telefon o'lchami [width] dan: ekran nisbati
/// 393 × 852 (iPhone Pro). Ekran o'quvchidan yashirin — mazmunni yonidagi
/// matn aytadi.
class PhoneMockup extends StatelessWidget {
  const PhoneMockup({super.key, required this.screen, this.width = 160, this.tilt = 0, this.lightStatus = false});

  final Widget screen;

  /// Korpus eni (pt).
  final double width;

  /// 0 — to'g'ri; 1 — namunadagidek burilgan (chapga qaragan, tepasi biroz
  /// orqaga). Oraliq qiymatlar — burilishning bir qismi (nafas olish uchun).
  final double tilt;

  /// Status bar yozuvlari oq (qorong'i ekran).
  final bool lightStatus;

  /// Ekran nisbati (balandlik / en).
  static const screenAspect = 852 / 393;

  /// Yon qirra qatlamlari soni.
  static const _edgeLayers = 9;

  /// Hoshiya qalinligi (korpus enining ulushi).
  static double bezelOf(double width) => width * 0.036;

  /// Korpus balandligi.
  static double heightOf(double width) => (width - 2 * bezelOf(width)) * screenAspect + 2 * bezelOf(width);

  double get _bezel => bezelOf(width);
  double get _height => heightOf(width);
  double get _radius => width * 0.17;

  /// Burilish matritsasi ([tilt] = 1 — namunadagi holat).
  static Matrix4 matrix(double tilt) => Matrix4.identity()
    ..setEntry(3, 2, 0.0012)
    ..rotateX(0.16 * tilt)
    ..rotateY(0.50 * tilt)
    ..rotateZ(-0.10 * tilt);

  @override
  Widget build(BuildContext context) {
    final body = ExcludeSemantics(child: _body());
    if (tilt == 0) return body;
    final m = matrix(tilt);
    return SizedBox(
      width: width,
      height: _height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Yon qirra: korpus silueti orqaga (z bo'yicha) qatlam-qatlam — burilganda qalinlik ko'rinadi.
          for (var i = _edgeLayers; i >= 1; i--)
            Positioned.fill(
              child: Transform(
                alignment: Alignment.center,
                transform: m.clone()..translateByDouble(0, 0, i * width * 0.0085, 1),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_radius),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.lerp(AppColors.deviceEdgeNear[0], AppColors.deviceEdgeFar[0], i / _edgeLayers)!,
                        Color.lerp(AppColors.deviceEdgeNear[1], AppColors.deviceEdgeFar[1], i / _edgeLayers)!,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: Transform(alignment: Alignment.center, transform: m, child: body),
          ),
        ],
      ),
    );
  }

  Widget _body() {
    final frame = width * 0.013;
    final screenRadius = _radius - _bezel;
    return SizedBox(
      width: width,
      height: _height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Yon tugmalar (korpus chetidan biroz chiqib turadi): chapda — ovoz, o'ngda — quvvat.
          for (final (left, top, h) in const [
            (true, 0.17, 0.045),
            (true, 0.25, 0.085),
            (true, 0.35, 0.085),
            (false, 0.27, 0.13),
          ])
            Positioned(
              left: left ? -width * 0.012 : null,
              right: left ? null : -width * 0.012,
              top: _height * top,
              child: Container(
                width: width * 0.022,
                height: _height * h,
                decoration: BoxDecoration(
                  color: AppColors.deviceButton,
                  borderRadius: BorderRadius.circular(width * 0.01),
                ),
              ),
            ),
          // Titan ramka.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_radius),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppColors.deviceFrame,
                  stops: [0, 0.35, 0.7, 1],
                ),
                boxShadow: const [BoxShadow(color: AppColors.deviceShadow, blurRadius: 30, offset: Offset(0, 18))],
              ),
            ),
          ),
          // Qora hoshiya.
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(frame),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.deviceBezel,
                  borderRadius: BorderRadius.circular(_radius - frame),
                ),
              ),
            ),
          ),
          // Ekran.
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(_bezel),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(screenRadius),
                child: LayoutBuilder(
                  builder: (context, c) {
                    final k = c.maxWidth / 393;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        const ColoredBox(color: AppColors.deviceScreen),
                        RepaintBoundary(child: screen),
                        // Status bar — haqiqiy telefondagidek.
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          height: 59 * k,
                          child: CustomPaint(painter: _StatusBarPainter(light: lightStatus)),
                        ),
                        // Dynamic Island.
                        Positioned(
                          top: 11 * k,
                          left: (393 - 124) / 2 * k,
                          width: 124 * k,
                          height: 36 * k,
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.deviceIsland,
                              borderRadius: BorderRadius.all(Radius.circular(99)),
                            ),
                          ),
                        ),
                        // Shisha yaltirashi.
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: AppColors.deviceGlare,
                              stops: [0, 0.38, 0.75, 1],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          // Ramkaning nozik yorug' qirrasi.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_radius),
                  border: Border.all(color: AppColors.deviceRim, width: 0.8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Status bar: vaqt (chapda), signal, Wi-Fi va batareya (o'ngda) — 393 pt
/// enli ekran o'lchamida chiziladi va ekranga mutanosib kichrayadi.
class _StatusBarPainter extends CustomPainter {
  const _StatusBarPainter({required this.light});

  final bool light;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 393;
    final color = light ? AppColors.deviceStatusOnDark : AppColors.deviceStatusOnLight;
    final cy = size.height * 0.5 + 1 * k;
    final time = TextPainter(
      text: TextSpan(
        text: '9:41',
        style: TextStyle(fontFamily: AppText.body, fontSize: 17 * k, fontWeight: FontWeight.w600, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    time.paint(canvas, Offset(size.width * 0.125 + (54 * k - time.width) / 2, cy - time.height / 2));
    time.dispose();
    final fill = Paint()..color = color;
    // Signal (4 ustun).
    var x = size.width - 108 * k;
    for (var i = 0; i < 4; i++) {
      final h = (4 + i * 2.6) * k;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x + i * 5 * k, cy + 5 * k - h, 3.2 * k, h), Radius.circular(1 * k)),
        fill,
      );
    }
    // Wi-Fi (uch yoy).
    x += 26 * k;
    final wifi = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1 * k
      ..strokeCap = StrokeCap.round;
    final c = Offset(x + 8 * k, cy + 5 * k);
    for (final r in const [3.5, 7.5, 11.5]) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: r * k), -math.pi * 0.78, math.pi * 0.56, false, wifi);
    }
    canvas.drawCircle(c, 1.4 * k, fill);
    // Batareya.
    x += 24 * k;
    final faint = color.withValues(alpha: 0.4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, cy - 6 * k, 25 * k, 12 * k), Radius.circular(3.5 * k)),
      Paint()
        ..color = faint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1 * k,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x + 2 * k, cy - 4 * k, 19 * k, 8 * k), Radius.circular(2 * k)),
      fill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x + 26.2 * k, cy - 2 * k, 1.6 * k, 4 * k), Radius.circular(1 * k)),
      Paint()..color = faint,
    );
  }

  @override
  bool shouldRepaint(_StatusBarPainter old) => old.light != light;
}

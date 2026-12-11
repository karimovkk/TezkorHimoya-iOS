import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_colors.dart';

/// Mijozning standart avatari (2026-12-02, egasi namunasi `design/references/2026-12-02/8.png` — "rangini bizning
/// ko'k rangga moslab"): ko'k gradient doira va ichida oq odam belgisi (bosh va yelkalar). Rasm o'rnida — mijozlar
/// ro'yxati, mijoz kartasi, vazifa kartasidagi mijoz.
///
/// Kod bilan chiziladi (rasm fayli yo'q): har o'lchamda tiniq; tizim matni kattaligi bilan o'smaydi. Qorong'i
/// temada — brendning asl ko'kidan to'qroqqa (oq belgi bilan kontrast saqlanadi).
class ClientAvatar extends StatelessWidget {
  const ClientAvatar({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final colors = theme.brightness == Brightness.dark
        ? [AppColors.brandBlue, Color.lerp(AppColors.brandBlue, AppColors.brandInk, 0.45)!]
        : AppColors.menuGradient(cs);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        ),
        child: CustomPaint(painter: ClientAvatarPainter(color: cs.onPrimary)),
      ),
    );
  }
}

/// Odam belgisi: dumaloq bosh va yuqorisi yoysimon yelkalar (namunadagi nisbatlarda).
class ClientAvatarPainter extends CustomPainter {
  ClientAvatarPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    canvas.drawCircle(Offset(w * 0.5, h * 0.385), w * 0.135, paint);
    final body = Rect.fromLTRB(w * 0.285, h * 0.555, w * 0.715, h * 0.735);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        body,
        topLeft: Radius.elliptical(w * 0.215, h * 0.17),
        topRight: Radius.elliptical(w * 0.215, h * 0.17),
        bottomLeft: Radius.circular(w * 0.035),
        bottomRight: Radius.circular(w * 0.035),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(ClientAvatarPainter old) => old.color != color;
}

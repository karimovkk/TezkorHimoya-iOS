import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_glyphs.dart';

/// Tungi sahifadagi bir rangli belgi (fonsiz): rasm varianti ([AppGlyphs])
/// bo'lsa — o'sha, bo'lmasa Phosphor; [color] ga bo'yaladi (odatda oq).
class PlanGlyph extends StatelessWidget {
  const PlanGlyph(this.icon, {super.key, required this.size, required this.color});

  final IconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final image = AppGlyphs.of(icon);
    if (image == null) return Icon(icon, size: size, color: color);
    return Image.asset(
      image,
      width: size,
      height: size,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}

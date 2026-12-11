import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_text.dart';

/// Tariflar sahifasidagi kichik yorliq (tavsiya, joriy tarif, chegirma):
/// kapsula, ixtiyoriy belgi va qalin yozuv. Yozuv bitta qatorda; joy
/// yetmasa kichrayadi — "…" yo'q, so'z bo'linmaydi. Karta balandligi
/// tenglashtiriladi (`IntrinsicHeight`), shuning uchun ichida `LayoutBuilder` yo'q.
class PlanPill extends StatelessWidget {
  const PlanPill({
    super.key,
    required this.label,
    required this.fill,
    required this.foreground,
    this.icon,
    this.border,
  });

  final String label;
  final Color fill;
  final Color foreground;
  final IconData? icon;
  final Color? border;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(99),
      border: border == null ? null : Border.all(color: border!),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 13, color: foreground), const SizedBox(width: 5)],
        // Bitta qatorda; sig'masa (tor karta, katta matn) — kichrayadi, so'z bo'linmaydi.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontFamily: AppText.display,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
                color: foreground,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

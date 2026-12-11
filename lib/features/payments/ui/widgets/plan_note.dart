import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_glyph.dart';

/// Tungi sahifadagi izoh: shisha quti, oq belgi (fonsiz) va matn — masalan,
/// "«Shaxsiy advokat» tarifi bilan shoshilinch yordam ham ochiladi".
class PlanNote extends StatelessWidget {
  const PlanNote({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final white = Theme.of(context).colorScheme.onPrimary;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: white.withValues(alpha: 0.1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PlanGlyph(icon, size: 24, color: white),
          const SizedBox(width: 12),
          Expanded(
            child: FitText(
              text,
              style: TextStyle(
                fontFamily: AppText.body,
                fontSize: 14,
                height: 1.4,
                color: white.withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

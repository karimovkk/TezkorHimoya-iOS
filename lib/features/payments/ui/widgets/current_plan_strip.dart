import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_glyph.dart';

/// Joriy tarif boshqa oilada bo'lsa (masalan, "TH AI" ochilgan, obuna —
/// "Shaxsiy advokat Standard"): tepada ixcham qator "Joriy tarifingiz: … ›";
/// bosilsa — o'sha oila ochiladi.
class CurrentPlanStrip extends StatelessWidget {
  const CurrentPlanStrip({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final white = Theme.of(context).colorScheme.onPrimary;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: white.withValues(alpha: 0.1)),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
              child: Row(
                children: [
                  PlanGlyph(AppIcons.premium, size: 22, color: white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FitText(
                      text,
                      style: TextStyle(
                        fontFamily: AppText.body,
                        fontSize: 13.5,
                        height: 1.35,
                        color: white.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(AppIcons.chevronRight, size: 18, color: white.withValues(alpha: 0.6)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

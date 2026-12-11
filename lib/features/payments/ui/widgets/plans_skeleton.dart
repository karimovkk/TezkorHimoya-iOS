import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_cards_pager.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_showcase.dart';

/// Tariflar yuklanayotganda (tungi): telefon, slayd matni, muddat tanlagichi
/// va tarif kartasi shakli — sahifa o'lchamida, keyin ma'lumot o'sha joyga
/// tushadi. Tepadagi qator ([top], status bar bilan) haqiqiy — "orqaga"
/// ishlaydi; oila tanlagichi qatorga sig'masa, uning o'rni ([switcher]) ostida
/// — sahifadagi bilan bir xil balandlikda.
class PlansSkeleton extends StatelessWidget {
  const PlansSkeleton({super.key, required this.top, this.switcher});

  final Widget top;
  final Widget? switcher;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final media = MediaQuery.of(context);
    final stage = PlanShowcase.stageOf(media.size, media.padding);
    final card = PlanCardsPager.cardWidthOf(media.size.width);
    final switcher = this.switcher;
    // Tungi fonda skelet sezilsin: sirtlar biroz oqroq.
    final night = theme.copyWith(
      colorScheme: cs.copyWith(
        surfaceContainerHigh: Color.lerp(cs.surfaceContainerHigh, cs.onSurface, 0.07),
        surfaceContainerHighest: Color.lerp(cs.surfaceContainerHighest, cs.onSurface, 0.14),
      ),
    );
    return Theme(
      data: night,
      child: Column(
        children: [
          top,
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                children: [
                  if (switcher != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: SizedBox(width: double.infinity, child: switcher),
                    ),
                  const SizedBox(height: 20),
                  Skeleton(width: PlanShowcase.phoneWidthOf(stage), height: stage * 0.86, radius: 30),
                  const SizedBox(height: 18),
                  const Skeleton(width: 210, height: 20),
                  const SizedBox(height: 10),
                  const Skeleton(width: 270, height: 12),
                  const SizedBox(height: 26),
                  const Skeleton(width: 236, height: 48, radius: 24),
                  const SizedBox(height: 16),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: PlanCardsPager.side),
                      child: Skeleton(width: card, height: 236, radius: 26),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

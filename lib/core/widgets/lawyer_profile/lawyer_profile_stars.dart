import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';

/// 5 ta yulduz (to'liq / yarim / bo'sh), oltin — ilovadagi yagona baho rangi.
/// Ekran o'quvchiga — raqam bilan.
class LawyerProfileStars extends StatelessWidget {
  const LawyerProfileStars({super.key, required this.rating, this.size = 16});

  final num rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final gold = AppColors.rating(cs);
    final r = rating.clamp(0, 5).toDouble();
    return Semantics(
      label: r.toStringAsFixed(1),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              r >= i - 0.25
                  ? AppIcons.starFill
                  : r >= i - 0.75
                  ? AppIcons.starHalf
                  : AppIcons.star,
              size: size,
              color: r >= i - 0.75 ? gold : cs.outline,
            ),
        ],
      ),
    );
  }
}

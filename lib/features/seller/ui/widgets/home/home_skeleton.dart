import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/ai_ask_field.dart';
import 'package:tezkor_himoya_app/core/widgets/home_top_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';

import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/balance_card.dart';

/// Bosh sahifa yuklanmoqda (kabinet hali o'qilmagan) — sahifaning o'z
/// shaklida va oraliqlarida:
///
/// - tasdiqlangan hisob: ko'k bosh (sarlavha belgilari, balans, AI tasmasi), "Bo'limlar" sarlavhasi
///   va to'ri (2 qator), "Jarayondagi ishlar" sarlavhasi va ish kartasi;
/// - tasdiqlanmagan ([limited]): "Tasdiqdan o'tish" kartasi va "Bo'limlar".
class SellerHomeSkeleton extends StatelessWidget {
  const SellerHomeSkeleton({super.key, this.limited = false});

  final bool limited;

  @override
  Widget build(BuildContext context) {
    final rest = <Widget>[
      const SizedBox(height: 26),
      const Skeleton(width: 110, height: 18),
      const SizedBox(height: 16),
      for (var row = 0; row < 2; row++) ...[
        if (row > 0) const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(child: Skeleton(height: 104, radius: 20)),
            SizedBox(width: 12),
            Expanded(child: Skeleton(height: 104, radius: 20)),
            SizedBox(width: 12),
            Expanded(child: Skeleton(height: 104, radius: 20)),
          ],
        ),
      ],
      if (!limited) ...[
        const SizedBox(height: 30),
        const Skeleton(width: 170, height: 18),
        const SizedBox(height: 16),
        const Skeleton(height: 210, radius: 20),
      ],
    ];
    if (limited) {
      return ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [const Skeleton(height: 250, radius: 20), ...rest],
      );
    }
    // Tasdiqlangan hisob: sahifa boshi — o'sha ko'k bosh (sarlavha belgilari bilan), summa o'rnida xira chiziq
    // (2026-12-03); o'qilgach sahifa sakramaydi.
    final on = Theme.of(context).colorScheme.onPrimary;
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        SellerBalanceCard(
          finance: null,
          loading: true,
          header: const HomeTopBar(onBlue: true),
          ai: Container(
            height: AiAskField.height,
            decoration: BoxDecoration(color: on.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(999)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rest),
        ),
      ],
    );
  }
}

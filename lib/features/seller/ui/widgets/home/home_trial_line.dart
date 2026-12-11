import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/inline_action.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/session/cabinet_trial.dart';

/// TH AI bepul davri tugagani (MD 2026-11-26 §6) — bosh sahifada AI maydoni ostida oq karta:
/// "TH AI bepul davri tugadi", bitta gap (faol pullik obuna kerak) va "Tarifni tanlash" (TH AI tariflari).
/// Davom etayotgan davr bu yerda yozilmaydi (2026-11-28, egasi: "g'alati yozuv") — TH AI sarlavhasidagi tojda
/// «N kun» kapsulasi. Qolgan vaqt faqat server bergan `ends_at` dan.
class SellerHomeTrial extends StatelessWidget {
  const SellerHomeTrial({super.key, required this.trial, this.now});

  final CabinetTrial trial;

  /// Testlar uchun soat.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Davom etayotgan davr bosh sahifada yozilmaydi (2026-11-28, egasi: g'alati yozuv) — TH AI sarlavhasidagi
    // tojda «N kun» (lawyer_ai). Bu yerda faqat tugagani: amal talab qiladi.
    if (trial.runningAt(now ?? DateTime.now())) return const SizedBox.shrink();
    void open() => openRoute(context, Routes.plansAi);
    return AppCard(
      key: const ValueKey('seller-home-trial-ended'),
      padding: const EdgeInsets.all(12),
      onTap: open,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StateBar(icon: AppIcons.sparkle, title: l.sellerHomeTrialEndedTitle, text: l.sellerHomeTrialEndedText),
          const SizedBox(height: 10),
          InlineAction(label: l.sellerHomeTrialEndedAction, icon: AppIcons.premium, expand: true, onPressed: open),
        ],
      ),
    );
  }
}

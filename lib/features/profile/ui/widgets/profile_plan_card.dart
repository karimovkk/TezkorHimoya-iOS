import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/widgets/promo_card.dart';

import 'package:tezkor_himoya_app/features/profile/logic/account_controller.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/subscription_strip.dart';

/// Profil tepasidagi tarif kartasi (2026-11-28, egasi namunasi — "Upgrade to Pro"): obuna bo'lsa — joriy tarif
/// ([SubscriptionStrip]), bo'lmasa — «Shaxsiy advokat» reklamasi ([PromoCard], "Tanlash ›" → shaxsiy advokat
/// tariflari). Hisob hali o'qilmagan bo'lsa — hech narsa (obunasi bor mijozga reklama bir zum ham chiqmasin).
class ProfilePlanCard extends ConsumerWidget {
  const ProfilePlanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    final a = account.value;
    if (a == null) return const SizedBox.shrink();
    final sub = a.subscription;
    if (sub != null && sub.planName.isNotEmpty) return const SubscriptionStrip();
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: PromoCard(
        key: const ValueKey('profile-promo'),
        title: l.profilePromoTitle,
        text: l.profilePromoText,
        action: l.profilePromoAction,
        onTap: () => context.push(Routes.plansPersonal),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/duo_icon.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';

import 'package:tezkor_himoya_app/features/profile/logic/account_controller.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/subscription_status_label.dart';

/// Faol tarif kartasi (ko'k gradient): toj belgisi, "Joriy tarif", tarif
/// nomi, holati va muddati. Bosilsa — tariflar. Obuna bo'lmasa hech narsa
/// ko'rsatilmaydi.
class SubscriptionStrip extends ConsumerWidget {
  const SubscriptionStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = ref.watch(accountProvider.select((a) => a.value?.subscription));
    if (sub == null || sub.planName.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final on = cs.onPrimary;
    final until = sub.renewsAt == null ? '' : l.profilePlanUntil(formatDate(sub.renewsAt));
    const radius = BorderRadius.all(Radius.circular(20));
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: PressScale(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppColors.heroGradient(cs),
            ),
            boxShadow: [
              BoxShadow(
                color: cs.primary.withValues(alpha: theme.brightness == Brightness.dark ? 0.12 : 0.22),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: () => context.push(Routes.plans),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 10, 12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: on.withValues(alpha: 0.18)),
                      child: Center(child: DuoIcon(AppIcons.duoCrown, size: 24, color: on, layerOpacity: 0.4)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.profilePlanCurrent,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(color: on.withValues(alpha: 0.82)),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            serverText(context, sub.planName),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(color: on, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              // Ko'k kartada bir rangli (foydalanuvchi talabi: statuslar
                              // rang-barang bo'lmasin) — oq-shaffof yorliq, oq matn.
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: on.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  child: Text(
                                    subscriptionStatusLabel(l, sub.status),
                                    style: theme.textTheme.labelMedium?.copyWith(color: on, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                              if (until.isNotEmpty)
                                Text(
                                  until,
                                  style: theme.textTheme.labelMedium?.copyWith(color: on.withValues(alpha: 0.82)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(AppIcons.chevronRight, size: 18, color: on.withValues(alpha: 0.9)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/section_header.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/referral_info.dart';
import 'package:tezkor_himoya_app/features/profile/logic/referral_controller.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/qr_image.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/profile_page_title.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/referral_code_card.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/referral_commission_card.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/referral_invite_tile.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/referral_numbers_card.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/referral_stats_card.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/referral_steps_card.dart';

/// Do'stni taklif qilish (`GET /referrals/me`): taklif kartasi (kod, havola,
/// ulashish), statistika va chegirma jarayoni, QR, "qanday ishlaydi" va
/// takliflar ro'yxati.
///
/// Rol sessiyadan o'qiladi (2026-11-23, web `ReferralProgress`): advokat va
/// yuristda — hamkasblarni taklif qilish matnlari, komissiya zinapoyasi
/// (18% → 16 / 15 / 13%) va natijalar oddiy qatorlarda (raqamli plitkalarsiz,
/// faqat ko'k va kulrang). Mijozda — avvalgidek (chegirma maqsadi).
class ReferralsScreen extends ConsumerWidget {
  const ReferralsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final seller = ref.watch(sessionProvider.select((s) => s.user?.isSeller ?? false));
    return Scaffold(
      appBar: AppBar(
        actions: const [HelpAction()],
        title: ProfilePageTitle(seller ? l.profileReferralsSellerTitle : l.profileMenuReferrals),
      ),
      body: RefreshIndicator.adaptive(
        // Xato ekranda ko'rsatiladi.
        onRefresh: () => ref.refresh(referralProvider.future).then<void>((_) {}, onError: (_) {}),
        child: AsyncView<ReferralInfo>(
          value: ref.watch(referralProvider),
          onRetry: () => ref.invalidate(referralProvider),
          loading: const _Skeleton(),
          data: (info) => _Body(info: info, seller: seller),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.info, required this.seller});

  final ReferralInfo info;

  /// Advokat/yurist ko'rinishi.
  final bool seller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    Widget item(int i, Widget child) => FadeSlideIn(
      delay: Duration(milliseconds: 40 * i),
      child: child,
    );
    final invites = info.items;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        item(
          0,
          seller
              ? ReferralCodeCard(
                  info: info,
                  title: l.profileReferralsSellerBanner,
                  subtitle: l.profileReferralsSellerSubtitle,
                  shareText: l.profileReferralsSellerShareText,
                )
              : ReferralCodeCard(info: info),
        ),
        const SizedBox(height: 16),
        if (seller) ...[
          item(1, ReferralCommissionCard(joined: info.joined, invited: info.invited)),
          const SizedBox(height: 12),
          item(1, ReferralNumbersCard(info: info)),
        ] else
          item(1, ReferralStatsCard(info: info)),
        if (info.qrUrl.isNotEmpty) ...[
          const SizedBox(height: 12),
          item(
            2,
            AppCard(
              child: Center(
                child: QrImage(
                  source: info.qrUrl,
                  size: 148,
                  semanticLabel: l.profileReferralsCode,
                  fallback: const SizedBox.shrink(),
                  // QR har doim oq fonda (qorong'i temada ham skanerlansin).
                  frame: (qr) => DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.light.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Padding(padding: const EdgeInsets.all(10), child: qr),
                  ),
                  caption: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l.profileReferralsQrHint,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 22),
        item(
          3,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(title: l.profileReferralsHowTitle),
              seller
                  ? ReferralStepsCard(
                      sub: l.profileReferralsSellerHowSub,
                      steps: [
                        l.profileReferralsSellerStep1,
                        l.profileReferralsSellerStep2,
                        l.profileReferralsSellerStep3,
                      ],
                      oneTone: true,
                    )
                  : const ReferralStepsCard(),
            ],
          ),
        ),
        const SizedBox(height: 22),
        item(
          4,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: invites.isEmpty
                    ? l.profileReferralsInvitesTitle
                    : '${l.profileReferralsInvitesTitle} · ${invites.length}',
              ),
              if (invites.isEmpty)
                AppCard(
                  child: Row(
                    children: [
                      const IconBadge(icon: AppIcons.personAdd, size: 48),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.profileReferralsEmptyTitle, style: theme.textTheme.titleSmall),
                            const SizedBox(height: 2),
                            Text(
                              seller ? l.profileReferralsSellerEmptyText : l.profileReferralsEmptyText,
                              style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (i, it) in invites.indexed) ...[
                        if (i > 0)
                          Divider(height: 1, thickness: 1, indent: 68, color: cs.outlineVariant.withValues(alpha: 0.6)),
                        ReferralInviteTile(invite: it, oneTone: seller),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Yuklanish: asosiy karta va statistika shaklida skelet.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
    children: const [
      Skeleton(height: 290, radius: 24),
      SizedBox(height: 16),
      Skeleton(height: 84, radius: 20),
      SizedBox(height: 12),
      Skeleton(height: 120, radius: 20),
    ],
  );
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

import 'package:tezkor_himoya_app/features/seller/data/proposals/contribution_policy.dart';
import 'package:tezkor_himoya_app/features/seller/logic/proposals/proposals_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/order_money_section.dart' show moneyPercent;

/// «Bu sizga nima beradi» — «O'z xizmatimni yaratish» formasidagi ma'lumotnoma (2026-12-05, egasi: "o'z xizmatni
/// yaratishda advokatga bu nima foyda berishi haqida ma'lumotnoma chiqarish kerak").
///
/// Uch glifli qator, faqat backend qoidalari (`service_proposals.py`, `staged_payouts.py`):
/// 1. tasdiqlansa xizmat katalogga qo'shiladi va advokatning Xizmatlarimida o'zi yoqiladi;
/// 2. muallif ulushi — xizmatning har buyurtmasidan foiz;
/// 3. ulush qachon boshlanadi — xizmatni yoqqan hamkasblar va sotuvlar soni.
///
/// Foiz va shartlar — `GET /marketplace/me/service-contributions` → `policy` ([contributionPolicyProvider]); kelmasa
/// (yuklanmoqda, eski backend, xato) — o'sha gaplar raqamsiz.
class ProposalBenefitsCard extends ConsumerWidget {
  const ProposalBenefitsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final policy = ref.watch(contributionPolicyProvider).value;
    return FormCard(
      key: const ValueKey('proposal-benefits'),
      title: l.sellerProposalsBenefitsTitle,
      gap: 16,
      children: [
        _BenefitRow(
          icon: AppIcons.store,
          title: l.sellerProposalsBenefitCatalogTitle,
          text: l.sellerProposalsBenefitCatalogText,
        ),
        _BenefitRow(icon: AppIcons.coins, title: l.sellerProposalsBenefitShareTitle, text: shareText(l, policy)),
        _BenefitRow(icon: AppIcons.trendingUp, title: l.sellerProposalsBenefitStartTitle, text: startText(l, policy)),
      ],
    );
  }

  /// Muallif ulushi gapi: foiz ma'lum bo'lsa — u bilan.
  static String shareText(AppLocalizations l, ContributionPolicy? p) => switch (p?.authorSharePercent) {
    final percent? => l.sellerProposalsBenefitShareText(moneyPercent(percent)),
    null => l.sellerProposalsBenefitShareTextPlain,
  };

  /// Ulush boshlanishi: ikkala shart ma'lum bo'lsa — sonlar bilan.
  static String startText(AppLocalizations l, ContributionPolicy? p) => p != null && p.hasThresholds
      ? l.sellerProposalsBenefitStartText(p.minEnabledSellers!, p.minSales!)
      : l.sellerProposalsBenefitStartTextPlain;
}

/// Glif, qalin nom va kulrang izoh (glif fonsiz, tepaga tekislangan).
class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: TintedGlyph(icon: icon, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FitText(
                  title,
                  style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700, height: 1.3),
                  minScale: 0.6,
                ),
                const SizedBox(height: 2),
                FitText(
                  text,
                  style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.4),
                  minScale: 0.6,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

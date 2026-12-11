import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/lawyer_profile.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_seller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/display_names.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_labels.dart';

/// Profil boshi (2026-12-02, egasi: to'liq qayta dizayn — professional,
/// yetim matn va karta o'lchami o'zgarishi yo'q): yadrodagi
/// [LawyerProfileHero] — avatar (muhr, onlayn nuqta), ism, "Advokat · Hudud",
/// holat qatorlari (onlayn, "Top"), uch teng ko'rsatkich va "Tasdiqlangan"
/// tasmasi (bosilsa — tushuntirish).
///
/// Ko'rsatkichlar: reyting ("4,8" va "12 ta baho"; baholanmagan — "Yangi"),
/// tajriba ("7 yil" — advokatda "Advokatlik tajribasi"; 0 bo'lsa katak yo'q)
/// va Tezkor Himoya'da bajargan buyurtmalari (`completed_orders`).
/// "Yuritgan ishlari" (`total_cases`) va muvaffaqiyat foizi ko'rsatilmaydi —
/// ular advokat qo'lda yozadigan sonlar edi (egasi, 2026-11-28: profil
/// tahririda "Ishlar soni" olib tashlangan — "mantiqsiz raqam").
///
/// Litsenziya raqami, ma'lumoti va tekshiruv holati KO'RSATILMAYDI —
/// faqat "Tasdiqlangan" belgisi.
class SellerHeader extends StatelessWidget {
  const SellerHeader({super.key, required this.seller});

  final MarketSeller seller;

  /// Ko'rsatkichlar (mijoz sahifasi va testlar uchun).
  static List<LawyerProfileFact> factsOf(AppLocalizations l, ColorScheme cs, String lang, MarketSeller s) => [
    if (s.rated)
      LawyerProfileFact(
        value: formatRating(s.rating, lang),
        label: l.lawyersCardReviews(s.reviewsCount.round()),
        icon: AppIcons.starFill,
        iconColor: AppColors.rating(cs),
        a11y: l.lawyerProfileRatingA11y(formatRating(s.rating, lang), l.lawyersCardReviews(s.reviewsCount.round())),
      )
    else
      LawyerProfileFact(value: l.lawyerProfileNew, label: l.lawyersCardNewSeller, accent: true),
    if (s.experienceYears > 0)
      LawyerProfileFact(
        value: l.lawyersStatYears(s.experienceYears.round()),
        label: s.sellerType == 'advokat' ? l.lawyersStatAdvocacy : l.lawyersStatExperience,
      ),
    LawyerProfileFact(value: '${s.completedOrders.round()}', label: l.lawyersStatCompleted),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final cs = Theme.of(context).colorScheme;
    final s = seller;
    final promoted = (s.promotion?.active ?? false) || s.isSponsored;
    final promoText = (s.promotion?.active ?? false) && (s.promotion?.serviceTitle.isNotEmpty ?? false)
        ? l.lawyersCardPromotedService(serverText(context, s.promotion!.serviceTitle))
        : l.lawyersCardPromoted;
    return LawyerProfileHero(
      name: personName(s.name),
      photoUrl: s.avatarUrl,
      roleLine: [sellerTypeLabel(l, s.sellerType), if (s.region.isNotEmpty) regionLabel(l, s.region)].join(' · '),
      verified: s.verified,
      verifiedLabel: s.badgeLabel.isEmpty ? '' : serverText(context, s.badgeLabel),
      online: s.onlineNow,
      status: [if (s.onlineNow) (AppIcons.dot, l.lawyersOnlineNow), if (promoted) (AppIcons.premium, promoText)],
      facts: factsOf(l, cs, lang, s),
    );
  }
}

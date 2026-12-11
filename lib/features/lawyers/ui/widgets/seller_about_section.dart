import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/lawyer_profile.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_seller.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_labels.dart';

/// "Mutaxassis haqida" (yadrodagi [LawyerProfileAbout]): matn (uzun bo'lsa —
/// «Batafsil»), ostida ma'lumot qatorlari — yo'nalishlar (nuqtali ro'yxat,
/// kapsulalar emas), hudud, tillar, tashkilot va advokatning oldingi tajribasi.
class SellerAboutSection extends StatelessWidget {
  const SellerAboutSection({super.key, required this.seller});

  final MarketSeller seller;

  /// Ma'lumot qatorlari (testlar uchun ham).
  static List<LawyerProfileInfo> infoOf(BuildContext context, MarketSeller s) {
    final l = AppLocalizations.of(context);
    final place = [
      if (s.region.isNotEmpty) regionLabel(l, s.region),
      if (s.district.isNotEmpty && s.district.toLowerCase() != 'demo') serverText(context, s.district),
    ].join(', ');
    final langs = {for (final x in s.languages) langLabel(l, x)}.join(', ');
    // Advokatlik tuzilmasi va hay'at — ikkalasi ham (bittasi yo'qolmasin).
    final org = [s.organizationName, s.barAssociation].where((x) => x.isNotEmpty).toSet().join(' · ');
    final areas = sellerTags(l, s).map((t) => serverText(context, t)).toSet().toList();
    return [
      if (areas.isNotEmpty) LawyerProfileInfo(icon: AppIcons.scales, label: l.lawyerProfileAreas, items: areas),
      if (place.isNotEmpty) LawyerProfileInfo(icon: AppIcons.place, label: l.lawyerProfilePlace, value: place),
      if (langs.isNotEmpty) LawyerProfileInfo(icon: AppIcons.translate, label: l.lawyerProfileLanguages, value: langs),
      if (org.isNotEmpty)
        LawyerProfileInfo(icon: AppIcons.organization, label: l.lawyerProfileOrganization, value: org),
      if (s.sellerType == 'advokat' && s.priorYears > 0)
        LawyerProfileInfo(
          icon: AppIcons.history,
          label: l.lawyersStatPrior,
          value: l.lawyersStatYears(s.priorYears.round()),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LawyerProfileHeading(title: l.lawyersAboutTitle),
        LawyerProfileAbout(bio: seller.bio, emptyBio: l.lawyersDetailNoBio, info: infoOf(context, seller)),
      ],
    );
  }
}

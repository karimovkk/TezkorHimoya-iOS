import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/lawyer_profile.dart';

/// Sharh hali yo'q (mutaxassis profili va xizmat sahifasi): jonli yulduz belgisi,
/// "Hali sharh yo'q" va izoh (yadrodagi [LawyerProfileEmptyCard]).
class ReviewsEmptyCard extends StatelessWidget {
  const ReviewsEmptyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return LawyerProfileEmptyCard(icon: AppIcons.star, title: l.lawyersReviewsEmpty, text: l.lawyersReviewsEmptyText);
  }
}

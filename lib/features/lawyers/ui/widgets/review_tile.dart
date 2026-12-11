import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/lawyer_profile.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_review.dart';

/// Mijoz sharhi — yadrodagi [LawyerProfileReviewCard] (advokatning
/// «Mijozlar sizni qanday ko'radi» sahifasi ham shu kartani ko'rsatadi).
class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review});

  final MarketReview review;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = review;
    return LawyerProfileReviewCard(
      author: r.author,
      anonymous: l.lawyersReviewAnonymous,
      rating: r.rating,
      date: r.createdAt == null ? '' : formatDate(r.createdAt),
      comment: r.comment,
      reply: r.reply,
      replyLabel: l.lawyersReviewSellerReply,
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/person_name.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/lawyer_profile_stars.dart';

/// Mijoz sharhi (mutaxassis profili, xizmat sahifasi va advokatning
/// ko'rinishi — bitta karta): muallif doirasi, ism va sana, o'ngda yulduzlar
/// (sig'masa — ism ostida), iqtibos belgisi bilan matn va mutaxassis javobi.
class LawyerProfileReviewCard extends StatelessWidget {
  const LawyerProfileReviewCard({
    super.key,
    required this.author,
    required this.anonymous,
    required this.rating,
    this.date = '',
    this.comment = '',
    this.reply = '',
    this.replyLabel = '',
  });

  /// Muallif ismi ('' — [anonymous]).
  final String author;

  /// Ism yo'q bo'lsa — "Mijoz".
  final String anonymous;
  final num rating;
  final String date;
  final String comment;
  final String reply;
  final String replyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final name = author.trim().isNotEmpty ? author.trim() : anonymous;
    final letters = author.trim().isEmpty ? '' : initials(author.trim());
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dark ? cs.surfaceContainerHigh : cs.surfaceContainer,
                  ),
                  child: letters.isNotEmpty
                      ? Text(
                          letters,
                          // Doira o'lchami o'zgarmaydi — harflar ham katta matnda kattalashmaydi.
                          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : Icon(AppIcons.person, size: 18, color: cs.onSurfaceVariant),
                ),
              ),
              const SizedBox(width: 10),
              // Ism va sana chapda, yulduzlar o'ngda; sig'masa yulduzlar ism ostiga
              // tushadi — ism ham, sana ham kesilmaydi (juda uzun so'z sig'masa
              // shrift kichrayadi).
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FitText(name, minScale: 0.6, style: theme.textTheme.titleSmall!),
                        if (date.isNotEmpty)
                          Text(date, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                      ],
                    ),
                    if (rating > 0) LawyerProfileStars(rating: rating, size: 15),
                  ],
                ),
              ),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(AppIcons.quote, size: 18, color: cs.primary.withValues(alpha: 0.45)),
                const SizedBox(width: 8),
                Expanded(child: Text(comment, style: theme.textTheme.bodyMedium?.copyWith(height: 1.45))),
              ],
            ),
          ],
          if (reply.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              decoration: BoxDecoration(
                color: dark ? cs.surfaceContainer : cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (replyLabel.isNotEmpty) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(AppIcons.reply, size: 15, color: cs.primary),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            replyLabel,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: cs.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(reply, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurface, height: 1.4)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

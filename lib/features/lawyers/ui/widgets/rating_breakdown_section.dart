import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/rating/rating_criteria.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/lawyer_profile.dart';
import 'package:tezkor_himoya_app/core/widgets/motion_size.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/seller_rating.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/lawyer_detail_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_labels.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_style.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/rating_stars.dart';

/// Reyting qanday hisoblangani (karta): ball va baholar soni (yoki
/// "baholanmagan"), ro'yxatdagi o'rin bali (halqa). "Batafsil" — omillar
/// (0..100, chiziqlar to'lib boradi), yakunlangan buyurtmalar, javob vaqti,
/// tasdiqlangan tajriba. Xato bo'lsa bo'lim ko'rsatilmaydi.
class RatingBreakdownSection extends ConsumerStatefulWidget {
  const RatingBreakdownSection({super.key, required this.sellerUserId, this.padding = EdgeInsets.zero});

  final String sellerUserId;

  /// Bo'lim ko'rinsagina qo'llanadigan tashqi oraliq.
  final EdgeInsetsGeometry padding;

  @override
  ConsumerState<RatingBreakdownSection> createState() => _RatingBreakdownSectionState();
}

class _RatingBreakdownSectionState extends ConsumerState<RatingBreakdownSection> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final r = ref.watch(lawyerRatingProvider(widget.sellerUserId)).value;
    if (r == null) return const SizedBox.shrink();
    final lang = Localizations.localeOf(context).languageCode;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);

    String wait(num sec) {
      final m = (sec / 60).round();
      if (m < 60) return l.lawyersRatingMinutes(m < 1 ? 1 : m);
      final hours = ((m / 60) * 10).round() / 10;
      final text = hours == hours.roundToDouble() ? '${hours.round()}' : formatRating(hours, lang);
      return l.lawyersRatingHours(text);
    }

    final facts = <(String, String)>[
      (l.lawyersRatingCompleted, '${r.completed.round()} / ${r.terminal.round()}'),
      if (r.responseSeconds != null) (l.lawyersRatingResponse, wait(r.responseSeconds!)),
      (
        l.lawyersRatingExperience,
        (r.experienceYears ?? 0) > 0 ? l.lawyersRatingYears(r.experienceYears!.round()) : l.lawyersRatingNoExperience,
      ),
    ];

    return Padding(
      padding: widget.padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LawyerProfileHeading(title: l.lawyersRatingTitle),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: _Summary(rating: r),
                      ),
                    ),
                    if (r.rankingScore != null) ...[
                      const SizedBox(width: 12),
                      _ScoreRing(score: r.rankingScore!, label: l.lawyersRatingRanking),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Text(r.criteria.isNotEmpty ? l.lawyersRatingLeadV4 : l.lawyersRatingLead, style: muted),
                MotionSize(
                  duration: const Duration(milliseconds: 260),
                  child: !_open
                      ? const SizedBox(width: double.infinity)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 14),
                            // v4: uch mezon (nom, ulush, ball 5 dan, tafsilotlar); eski backendda — omillar 0..100.
                            if (r.criteria.isNotEmpty)
                              for (final c in r.criteria)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: _CriterionBlock(criterion: c),
                                )
                            else
                              for (final c in r.components)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: _FactorBar(label: ratingFactorLabel(l, c.key), score: c.score),
                                ),
                            const SizedBox(height: 8),
                            Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.7)),
                            const SizedBox(height: 6),
                            for (final (label, value) in facts)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 5),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        label,
                                        style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      value,
                                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                            if (r.calculatedAt != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                l.lawyersRatingCalculatedAt(formatDateTime(r.calculatedAt)),
                                style: theme.textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                              ),
                            ],
                          ],
                        ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
                    onPressed: () => setState(() => _open = !_open),
                    icon: AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: motionOf(context),
                      child: const Icon(AppIcons.expand, size: 18),
                    ),
                    label: Text(_open ? l.lawyersReadLess : l.lawyersCardDetails),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ball va yulduzlar yoki "baholanmagan" matni.
class _Summary extends StatelessWidget {
  const _Summary({required this.rating});

  final SellerRating rating;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final r = rating;
    if (r.rated && r.publicRating != null) {
      return Row(
        children: [
          Text(
            formatRating(r.publicRating!, lang),
            style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, height: 1),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tor ekran va katta matnda yulduzlar joyga sig'adi (kichrayadi).
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: RatingStars(rating: r.publicRating!, size: 16),
                ),
                const SizedBox(height: 4),
                FitText(
                  l.lawyersRatingReviews(r.reviews.round()),
                  minScale: 0.6,
                  style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          r.unratedText.isNotEmpty ? serverText(context, r.unratedText) : l.lawyersCardNewSeller,
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(l.lawyersRatingUnratedWhy, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
      ],
    );
  }
}

/// Ro'yxatdagi o'rin bali: to'lib boradigan halqa ichida son.
class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.score, required this.label});

  final num score;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return SizedBox(
      width: 84,
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: (score / 100).clamp(0, 1).toDouble()),
            duration: motionOf(context, const Duration(milliseconds: 700)),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => SizedBox.square(
              dimension: 52,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: v,
                    strokeWidth: 5,
                    strokeCap: StrokeCap.round,
                    backgroundColor: cs.primary.withValues(alpha: 0.12),
                  ),
                  Center(
                    child: Text(
                      '${score.round()}',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Kesilmaydi: eng uzun so'z sig'guncha shrift kichrayadi, qatorlar o'raladi.
          FitText(
            label,
            textAlign: TextAlign.center,
            minScale: 0.6,
            style: theme.textTheme.labelSmall!.copyWith(color: cs.onSurfaceVariant, height: 1.2),
          ),
        ],
      ),
    );
  }
}

/// Bitta omil: nomi, to'lib boradigan chiziq va ball.
class _FactorBar extends StatelessWidget {
  const _FactorBar({required this.label, required this.score});

  final String label;
  final num score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurface)),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 110,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: (score / 100).clamp(0, 1).toDouble()),
            duration: motionOf(context, const Duration(milliseconds: 600)),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 6,
                backgroundColor: cs.primary.withValues(alpha: 0.12),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 34,
          child: Text(
            '${score.round()}',
            textAlign: TextAlign.end,
            style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// Reyting v4 mezoni: nomi va ulushi, o'ngda ball 5 dan, chiziq; ostida — mijoz baholarida yulduzlar taqsimoti
/// (baho bo'lsa), ish sifatida ishonchlilik va tezlik, hujjatlarda to'liqligi. Baho yoki tarix hali yo'q bo'lsa —
/// "boshlang'ich ball".
class _CriterionBlock extends StatelessWidget {
  const _CriterionBlock({required this.criterion});

  final RatingCriterion criterion;

  static String number(num v, String lang) {
    final r = (v * 10).round() / 10;
    return formatRating(r, lang);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final c = criterion;
    final own = c.labelIn(lang);
    final label = own.isNotEmpty ? serverText(context, own) : ratingFactorLabel(l, c.key);
    final w = c.weight;
    final score = c.score;
    final fill = c.score100 != null ? c.score100! / 100 : (score != null ? score / 5 : null);
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.3);
    final note = [
      if (w != null) l.lawyersRatingShare('${w == w.roundToDouble() ? w.round() : formatRating(w, lang)}%'),
      if (c.completeness != null) l.lawyersRatingCompleteness('${c.completeness!.round()}%'),
      if (c.initial) l.lawyersRatingInitial,
    ].join(' · ');
    final dist = c.distribution;
    final reviews = dist.values.fold<int>(0, (a, b) => a + b);
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Semantics(
                        label: score == null ? label : l.lawyersRatingCriterionA11y(label, number(score, lang)),
                        excludeSemantics: true,
                        child: FitText(
                          label,
                          minScale: 0.7,
                          style: theme.textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ExcludeSemantics(
                      child: Text(
                        score == null ? '—' : number(score, lang),
                        maxLines: 1,
                        softWrap: false,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                if (note.isNotEmpty) ...[const SizedBox(height: 2), FitText(note, minScale: 0.7, style: muted)],
              ],
            ),
          ),
          if (fill != null) ...[const SizedBox(height: 8), _Bar(value: fill.toDouble())],
          if (reviews > 0)
            for (var s = 5; s >= 1; s--)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Semantics(
                  label: l.lawyersRatingStarsA11y('$s', '${dist[s] ?? 0}'),
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: Row(
                          children: [
                            Text('$s', style: muted),
                            const SizedBox(width: 2),
                            Icon(AppIcons.starFill, size: 11, color: cs.onSurfaceVariant),
                          ],
                        ),
                      ),
                      Expanded(child: _Bar(value: (dist[s] ?? 0) / reviews, height: 4)),
                      SizedBox(
                        width: 32,
                        child: Text('${dist[s] ?? 0}', textAlign: TextAlign.end, style: muted),
                      ),
                    ],
                  ),
                ),
              ),
          for (final sub in c.subScores)
            if (sub.labelIn(lang).isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 6, start: 12),
                child: MergeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: FitText(
                          [
                            serverText(context, sub.labelIn(lang)),
                            if (sub.weight != null)
                              l.lawyersRatingShare(
                                '${sub.weight! == sub.weight!.roundToDouble() ? sub.weight!.round() : formatRating(sub.weight!, lang)}%',
                              ),
                            if (sub.initial) l.lawyersRatingInitial,
                          ].join(' · '),
                          minScale: 0.7,
                          style: muted,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        sub.score == null ? '—' : number(sub.score!, lang),
                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// To'lib boradigan ingichka chiziq.
class _Bar extends StatelessWidget {
  const _Bar({required this.value, this.height = 6});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1).toDouble()),
      duration: motionOf(context, const Duration(milliseconds: 600)),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: v,
          minHeight: height,
          backgroundColor: cs.primary.withValues(alpha: 0.12),
        ),
      ),
    );
  }
}

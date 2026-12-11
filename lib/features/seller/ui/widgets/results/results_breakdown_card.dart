import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/rating/rating_criteria.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/info_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/own_rating.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/results/results_bar.dart';

/// "Natijalarim" → Reyting → "Reyting tarkibi" (web `RatingBreakdown`,
/// `mine`): reyting qanday yig'ilgani — backend bergan omillar ([OwnRating.components]
/// tartibida): nomi, ulushi ("ulushi 30%"), nimadan iboratligi va bali 0–100
/// — ostida oddiy chiziq (bitta ko'k; "yaxshi/yomon" ranglari yo'q). Yangi
/// advokatda — "Mijoz baholari" ulushi boshqa omillardan hisoblanishi haqida
/// izoh; oxirida jarimalar (asosli shikoyatlar va pul qaytarishlar, olib
/// tashlangan ballar bilan) yoki "Jarima yo'q". Hech narsa hisoblanmaydi,
/// faqat o'qish; omil bo'lmasa (backend bermagan) — karta chizilmaydi.
class ResultsBreakdownCard extends StatelessWidget {
  const ResultsBreakdownCard({super.key, required this.rating});

  final OwnRating rating;

  /// Chizishga arziydimi: omil, yangi advokat izohi yoki jarima bor.
  static bool hasContent(OwnRating r) =>
      r.components.isNotEmpty || (r.coldStart && !r.rated) || r.penalties != null || r.rulesText.isNotEmpty;

  /// Omil nomi (web `factor.*`; noma'lumi — "Boshqa omil").
  static String factorLabel(AppLocalizations l, String key) => switch (key) {
    'client_reviews' => l.sellerStatsFactorClientReviews,
    'work_quality' => l.sellerStatsFactorWorkQuality,
    'documents' => l.sellerStatsFactorDocuments,
    'completion_rate' => l.sellerStatsFactorCompletion,
    'acceptance_rate' => l.sellerStatsFactorAcceptance,
    'response_score' => l.sellerStatsFactorResponse,
    'verified_experience' => l.sellerStatsFactorExperience,
    'verified_achievements' => l.sellerStatsFactorAchievements,
    'sla' => l.sellerStatsFactorSla,
    'complaints' => l.sellerStatsFactorComplaints,
    'cancellations' => l.sellerStatsFactorCancellations,
    _ => l.sellerStatsFactorOther,
  };

  /// Omil nimadan iborat (web `hint.*`; '' — izohsiz).
  static String factorHint(AppLocalizations l, String key) => switch (key) {
    'client_reviews' => l.sellerStatsHintClientReviews,
    'work_quality' => l.sellerStatsHintWorkQuality,
    'documents' => l.sellerStatsHintDocuments,
    'completion_rate' => l.sellerStatsHintCompletion,
    'acceptance_rate' => l.sellerStatsHintAcceptance,
    'response_score' => l.sellerStatsHintResponse,
    'verified_experience' => l.sellerStatsHintExperience,
    'verified_achievements' => l.sellerStatsHintAchievements,
    _ => '',
  };

  /// 5 ballik qiymat — doim o'ndan bir aniqlikda ("4,0", "3,8"; umumiy reyting kabi).
  static String score(num v, String lang) {
    final s = v.toStringAsFixed(1);
    return lang == 'en' ? s : s.replaceAll('.', ',');
  }

  /// Son ko'rinishi: butun bo'lsa — butun, aks holda o'ndan bir aniqlikda
  /// (o'zbek va rus tilida vergul bilan).
  static String number(num v, String lang) {
    final r = (v * 10).round() / 10;
    final s = r == r.roundToDouble() ? r.round().toString() : r.toStringAsFixed(1);
    return lang == 'en' ? s : s.replaceAll('.', ',');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final r = rating;
    final penalties = r.penalties;
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final children = <Widget>[
      FitText(l.sellerStatsBreakdownLead, style: muted, minScale: 0.7),
      for (final f in r.components) ...[
        const SizedBox(height: 16),
        _FactorRow(factor: f, weight: r.weightOf(f.key), criterion: r.criterion(f.key)),
      ],
      if (r.coldStart && !r.rated) ...[const SizedBox(height: 16), _Note(text: l.sellerStatsColdStart)],
      // Server tushuntirishi (MD 2026-11-26 §7, v4 — "Reyting qanday hisoblanadi") — alohida oynada.
      if (r.rulesText.isNotEmpty) ...[const SizedBox(height: 10), _RulesRow(text: serverText(context, r.rulesText))],
      if (penalties != null) ...[
        const SizedBox(height: 16),
        Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.6)),
        const SizedBox(height: 14),
        _Penalties(penalties: penalties),
      ],
    ];
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

/// Bitta omil: nomi va o'ngda bali, ostida "ulushi N% · izoh", keyin chiziq.
class _FactorRow extends StatelessWidget {
  const _FactorRow({required this.factor, required this.weight, this.criterion});

  final RatingFactor factor;

  /// v4 mezoni (ish sifati bo'laklari, hujjatlar to'liqligi); null — eski backend.
  final RatingCriterion? criterion;

  /// Ulush, foizda (null — backend bermagan, yozilmaydi).
  final num? weight;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    // Server nomi bo'lsa — u (MD 2026-11-26 §7), aks holda ilovaning o'zi.
    final label = factor.label.isNotEmpty
        ? serverText(context, factor.label)
        : ResultsBreakdownCard.factorLabel(l, factor.key);
    final hint = ResultsBreakdownCard.factorHint(l, factor.key);
    final w = weight;
    final c = criterion;
    final complete = c?.completeness;
    final note = [
      if (w != null) l.sellerStatsWeight('${ResultsBreakdownCard.number(w, lang)}%'),
      if (hint.isNotEmpty) hint,
      if (complete != null) l.sellerStatsDocsComplete('${ResultsBreakdownCard.number(complete, lang)}%'),
    ].join(' · ');
    final score = factor.score.round();
    final has = factor.hasValue;
    // v4: ball 5 dan (umumiy reyting bilan bir shkala); eski backendda — 0..100.
    final five = factor.score5;
    final shown = five != null ? ResultsBreakdownCard.score(five, lang) : '$score';
    final initial = factor.initial || (c?.initial ?? false)
        ? (factor.key == 'client_reviews' ? l.sellerStatsInitialReviews : l.sellerStatsInitialHistory)
        : '';
    final subs = c?.subScores ?? const <RatingSubScore>[];
    final scoreA11y = five != null ? l.sellerStatsFactorScoreA11y(label, shown) : l.sellerStatsFactorA11y(label, score);
    return Semantics(
      container: true,
      label: [
        has ? scoreA11y : label,
        note,
        initial,
        for (final s in subs) _SubRow.a11y(context, s),
      ].where((s) => s.isNotEmpty).join('. '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FitText(
                  label,
                  minScale: 0.7,
                  style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                has ? shown : '—',
                maxLines: 1,
                softWrap: false,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 2),
            FitText(
              note,
              minScale: 0.7,
              style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.3),
            ),
          ],
          // Qiymat yo'q (baholanmagan) — chiziq ham yo'q.
          if (has) ...[const SizedBox(height: 8), ResultsBar(value: factor.score / 100)],
          if (initial.isNotEmpty) ...[
            const SizedBox(height: 6),
            FitText(
              initial,
              minScale: 0.7,
              style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.3),
            ),
          ],
          for (final sub in subs) ...[const SizedBox(height: 8), _SubRow(sub: sub)],
        ],
      ),
    );
  }
}

/// Ish sifati bo'lagi (ishonchlilik, tezlik): chapda chiziqcha bilan nom va ulush, o'ngda ball 5 dan; baho
/// hali yo'q bo'lsa — "boshlang'ich".
class _SubRow extends StatelessWidget {
  const _SubRow({required this.sub});

  final RatingSubScore sub;

  static String _label(BuildContext context, RatingSubScore s) =>
      serverText(context, s.labelIn(Localizations.localeOf(context).languageCode));

  static String a11y(BuildContext context, RatingSubScore s) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final score = s.score;
    final label = _label(context, s);
    if (label.isEmpty) return '';
    return [
      score == null ? label : l.sellerStatsFactorScoreA11y(label, ResultsBreakdownCard.score(score, lang)),
      if (s.initial) l.sellerStatsSubInitial,
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final label = _label(context, sub);
    if (label.isEmpty) return const SizedBox.shrink();
    final w = sub.weight;
    final score = sub.score;
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.3);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: FitText(
              [
                label,
                if (w != null) l.sellerStatsWeight('${ResultsBreakdownCard.number(w, lang)}%'),
                if (sub.initial) l.sellerStatsSubInitial,
              ].join(' · '),
              minScale: 0.7,
              style: muted,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            score == null ? '—' : ResultsBreakdownCard.score(score, lang),
            maxLines: 1,
            softWrap: false,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Reyting qanday hisoblanadi ›" — bosilsa pastdan oyna, ichida backend qoidalari matni.
class _RulesRow extends StatelessWidget {
  const _RulesRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Semantics(
      button: true,
      label: l.sellerStatsRulesRow,
      excludeSemantics: true,
      child: PressScale(
        child: InkWell(
          key: const ValueKey('seller-results-rules'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => showActionSheet<void>(
            context,
            builder: (ctx) => InfoSheet(
              icon: AppIcons.info,
              title: l.sellerStatsRulesRow,
              child: Text(text, style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(height: 1.5)),
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                TintedGlyph(icon: AppIcons.info, size: 18, color: cs.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: FitText(
                    l.sellerStatsRulesRow,
                    minScale: 0.7,
                    style: theme.textTheme.bodyMedium!.copyWith(color: cs.primary, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(AppIcons.chevronRight, size: 18, color: cs.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Jarimalar: "Jarima yo'q …" yoki asosli shikoyatlar va pul qaytarishlar
/// soni, o'ngda olib tashlangan ballar ("−6"; qizil emas — xato emas).
class _Penalties extends StatelessWidget {
  const _Penalties({required this.penalties});

  final RatingPenalties penalties;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final p = penalties;
    final title = Text(
      l.sellerStatsPenalties,
      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    );
    if (p.clean) {
      return MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title,
            const SizedBox(height: 2),
            FitText(
              l.sellerStatsNoPenalties,
              minScale: 0.7,
              style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      );
    }
    Widget row(String label, num points) {
      final value = ResultsBreakdownCard.number(points, lang);
      return Semantics(
        container: true,
        label: '$label. ${l.sellerStatsPenPointsA11y(value)}',
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: FitText(label, minScale: 0.7, style: theme.textTheme.bodyMedium!)),
              const SizedBox(width: 12),
              Text(
                points == 0 ? value : '−$value',
                maxLines: 1,
                softWrap: false,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: title),
        row(l.sellerStatsPenComplaints(p.complaints), p.complaintPoints),
        row(l.sellerStatsPenRefunds(p.refunds), p.refundPoints),
      ],
    );
  }
}

/// Bir qator izoh: kulrang "i" glifi va matn (reyting kartasidagi izoh kabi).
class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: TintedGlyph(icon: AppIcons.lightbulb, size: 16, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FitText(text, minScale: 0.7, style: theme.textTheme.bodySmall!.copyWith(color: muted, height: 1.35)),
        ),
      ],
    );
  }
}

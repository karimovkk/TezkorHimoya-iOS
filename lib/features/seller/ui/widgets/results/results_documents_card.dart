import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/rating/rating_criteria.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/redirect.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/own_rating.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/results/results_breakdown_card.dart';

/// "Natijalarim" → Reyting: reytingni oshirish yo'li (reyting v4, MD 2026-12-05). Tepada — chegara ogohlantirishi
/// (`cap.applied`: majburiy hujjat yetishmaguncha reyting `cap.value` dan oshmaydi), ostida yetishmagan hujjatlar
/// ro'yxati (`criteria.documents.tips`): belgi, nom, "Majburiy", qisqa ko'rsatma va "›" — bosilsa tegishli sahifa
/// (shaxsni tasdiqlash, guvohnoma, diplom, tajriba, profil, xizmatlar). Hisob ocha olmaydigan sahifa bo'lsa — qator
/// bosilmaydi. Chegara ham, maslahat ham yo'q — karta chizilmaydi.
class ResultsDocumentsCard extends ConsumerWidget {
  const ResultsDocumentsCard({super.key, required this.rating});

  final OwnRating rating;

  /// Chizishga arziydimi.
  static bool hasContent(OwnRating r) => (r.cap?.applied ?? false) || r.tips.isNotEmpty;

  /// Maslahat qaysi sahifani ochadi (birinchi ochiladigani).
  static List<String> routesOf(String key) => switch (key) {
    'identity' || 'qualification' => const [Routes.onboarding],
    'license' => const [Routes.license, Routes.onboarding],
    'experience' => const [Routes.experience, Routes.onboarding],
    'profile' => const [Routes.sellerProfileEdit],
    'services' => const [Routes.services],
    _ => const [],
  };

  static IconData iconOf(String key) => switch (key) {
    'identity' => AppIcons.idCard,
    'license' => AppIcons.certificate,
    'qualification' => AppIcons.graduation,
    'experience' => AppIcons.work,
    'profile' => AppIcons.person,
    'services' => AppIcons.handshake,
    _ => AppIcons.documentAdd,
  };

  /// Ilovaning nomi va ko'rsatmasi (ma'lum kalitda); aks holda — backend matni.
  static (String, String) textOf(BuildContext context, RatingTip t) {
    final l = AppLocalizations.of(context);
    final own = switch (t.key) {
      'identity' => (l.sellerStatsTipIdentity, l.sellerStatsTipIdentityText),
      'license' => (l.sellerStatsTipLicense, l.sellerStatsTipLicenseText),
      'qualification' => (l.sellerStatsTipQualification, l.sellerStatsTipQualificationText),
      'experience' => (l.sellerStatsTipExperience, l.sellerStatsTipExperienceText),
      'profile' => (l.sellerStatsTipProfile, l.sellerStatsTipProfileText),
      'services' => (l.sellerStatsTipServices, l.sellerStatsTipServicesText),
      _ => null,
    };
    return own ?? (serverText(context, t.label), serverText(context, t.tip));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final session = ref.watch(sessionProvider);
    String? routeOf(String key) {
      for (final r in routesOf(key)) {
        if (appRedirect(session: session, consentRequired: false, path: r) == null) return r;
      }
      return null;
    }

    final cap = rating.cap;
    final capped = cap != null && cap.applied;
    final tips = rating.tips;
    final capValue = cap?.value;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (capped)
            MergeSemantics(
              key: const ValueKey('seller-results-cap'),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: TintedGlyph(icon: AppIcons.warning, size: 22, color: cs.primary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FitText(
                          capValue == null
                              ? l.sellerStatsTipsTitle
                              : l.sellerStatsCapTitle(ResultsBreakdownCard.score(capValue, lang)),
                          minScale: 0.7,
                          style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        FitText(
                          l.sellerStatsCapText,
                          minScale: 0.7,
                          style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            Semantics(
              header: true,
              child: FitText(
                l.sellerStatsTipsTitle,
                minScale: 0.7,
                style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          if (tips.isNotEmpty) const SizedBox(height: 6),
          for (final (i, t) in tips.indexed) ...[
            if (i > 0) Divider(height: 1, indent: 34, color: cs.outlineVariant.withValues(alpha: 0.6)),
            _TipRow(tip: t, route: routeOf(t.key)),
          ],
          if (tips.isEmpty) const SizedBox(height: 6),
        ],
      ),
    );
  }
}

/// Bitta yetishmagan hujjat: belgi, nom ("Majburiy" belgisi bilan), ko'rsatma va "›".
class _TipRow extends StatelessWidget {
  const _TipRow({required this.tip, required this.route});

  final RatingTip tip;

  /// Ochiladigan sahifa; null — qator bosilmaydi.
  final String? route;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final (title, text) = ResultsDocumentsCard.textOf(context, tip);
    final target = route;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: TintedGlyph(icon: ResultsDocumentsCard.iconOf(tip.key), size: 22, color: cs.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FitText(
                    title,
                    minScale: 0.7,
                    style: theme.textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (tip.required) ...[
                    const SizedBox(height: 4),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l.sellerStatsTipRequired,
                          style: theme.textTheme.labelSmall?.copyWith(color: cs.primary, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                  if (text.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    FitText(
                      text,
                      minScale: 0.7,
                      style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.3),
                    ),
                  ],
                ],
              ),
            ),
            if (target != null) ...[
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
    final label = [title, if (tip.required) l.sellerStatsTipRequired, text].where((s) => s.isNotEmpty).join('. ');
    if (target == null) {
      return Semantics(container: true, label: label, excludeSemantics: true, child: row);
    }
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('seller-results-tip-${tip.key}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => openRoute(context, target),
        child: row,
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/balanced_text.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/lawyer_profile_avatar.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/lawyer_profile_facts.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

/// Mutaxassis profilining boshi (mijozning mutaxassis sahifasi va advokatning
/// «Mijozlar sizni qanday ko'radi» sahifasi — bitta vidjet, 2026-12-02,
/// egasi: "klientga advokat profilini professional qilib qo'yish"):
///
/// - avatar (bosh harflar, tasdiq muhri, onlayn nuqta);
/// - ism va "Advokat · Toshkent shahri" — o'rtada, qatorlari teng
///   ([BalancedText]: oxirgi qatorda bitta so'z qolmaydi, "…" yo'q);
/// - [status] — onlayn / "Top" kabi qisqa qatorlar (ko'k, belgili);
/// - ko'rsatkichlar ([LawyerProfileFacts]: teng kataklar, karta balandligi
///   matn uzunligiga qarab o'zgarmaydi);
/// - tasdiqlangan bo'lsa — kartaning pastida yaxlit ko'k tasma: muhr, nomi va
///   "Tezkor Himoya 4 bosqichda tekshirgan"; bosilsa — tushuntirish oynasi.
class LawyerProfileHero extends StatelessWidget {
  const LawyerProfileHero({
    super.key,
    required this.name,
    required this.roleLine,
    this.photoUrl = '',
    this.facts = const [],
    this.verified = false,
    this.verifiedLabel = '',
    this.online = false,
    this.status = const [],
    this.onVerifiedTap,
  });

  final String name;

  /// Rasm (ommaviy javobdagi `avatar_url`); '' — bosh harflar.
  final String photoUrl;

  /// "Advokat · Toshkent shahri".
  final String roleLine;
  final List<LawyerProfileFact> facts;
  final bool verified;

  /// Tasma nomi ('' — "Tasdiqlangan").
  final String verifiedLabel;
  final bool online;

  /// Ism ostidagi qisqa holat qatorlari: belgi va matn.
  final List<(IconData, String)> status;

  /// null — tasma bosilmaydi (masalan, advokatning o'z ko'rinishida ham —
  /// standart: tushuntirish oynasi).
  final VoidCallback? onVerifiedTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final blue = theme.brightness == Brightness.dark ? cs.onPrimaryContainer : cs.primary;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: LawyerProfileAvatar(name: name, photoUrl: photoUrl, verified: verified, online: online),
          ),
          const SizedBox(height: 16),
          BalancedText(
            name,
            style: theme.textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w700, fontSize: 22, height: 1.2),
          ),
          if (roleLine.isNotEmpty) ...[
            const SizedBox(height: 4),
            BalancedText(roleLine, style: theme.textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant)),
          ],
          for (final (icon, text) in status) ...[
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 5),
                      child: Icon(icon, size: 14, color: blue),
                    ),
                  ),
                  TextSpan(text: text),
                ],
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(color: blue, fontWeight: FontWeight.w600),
            ),
          ],
          if (facts.isNotEmpty) ...[const SizedBox(height: 18), LawyerProfileFacts(facts: facts)],
          if (verified) ...[
            const SizedBox(height: 10),
            LawyerVerifiedBand(label: verifiedLabel, onTap: onVerifiedTap ?? () => showLawyerVerifiedSheet(context)),
          ],
        ],
      ),
    );
  }
}

/// "Tasdiqlangan" tasmasi: muhr, nomi va qisqa izoh (bitta yaxlit qator —
/// yolg'iz kapsula emas). Bosiladigan bo'lsa o'ngda "›".
class LawyerVerifiedBand extends StatelessWidget {
  const LawyerVerifiedBand({super.key, this.label = '', this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? cs.onPrimaryContainer : cs.primary;
    final title = label.isEmpty ? l.commonVerified : label;
    return Semantics(
      button: onTap != null,
      label: '$title. ${l.lawyerProfileVerifiedText}',
      excludeSemantics: true,
      child: Material(
        color: dark ? cs.primaryContainer.withValues(alpha: 0.55) : cs.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 10, 10),
              child: Row(
                children: [
                  Icon(AppIcons.sealCheckFill, size: 26, color: blue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FitText(
                          title,
                          minScale: 0.6,
                          style: theme.textTheme.labelLarge!.copyWith(color: blue, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 1),
                        BalancedText(
                          l.lawyerProfileVerifiedText,
                          textAlign: TextAlign.start,
                          minScale: 0.8,
                          style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  if (onTap != null) ...[const SizedBox(width: 6), Icon(AppIcons.chevronRight, size: 18, color: blue)],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Tasdiqlangan" belgisi nimani anglatadi — pastki oyna (ilova uslubida).
Future<void> showLawyerVerifiedSheet(BuildContext context) => showActionSheet<void>(
  context,
  builder: (ctx) {
    final l = AppLocalizations.of(ctx);
    final theme = Theme.of(ctx);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: IconBadge(icon: AppIcons.duoSealCheck, size: 76)),
          const SizedBox(height: 16),
          Text(
            l.lawyersVerifiedTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            l.lawyersVerifiedDescription,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 22),
          WideButton(label: l.commonOk, onPressed: () => Navigator.of(ctx).pop()),
        ],
      ),
    );
  },
);

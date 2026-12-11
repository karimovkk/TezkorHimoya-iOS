import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/seller/data/org/models/org_work_item.dart';
import 'package:tezkor_himoya_app/features/seller/ui/org/widgets/org_labels.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/digit_groups.dart';

/// A'zoning bitta ishi (web `WorkRow`, jadvalsiz): raqam (ko'k) · turi,
/// holati, nomi, "Mas'ul → Mijoz", summa va yangilangan vaqti. Bosilsa —
/// pastdan tafsilotlar ([showOrgWorkSheet]).
class OrgWorkRow extends StatelessWidget {
  const OrgWorkRow({super.key, required this.item});

  final OrgWorkItem item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final w = item;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final people = [w.memberName, w.clientName].where((s) => s.isNotEmpty).join('\u00a0→ ');
    return AppCard(
      onTap: () => showOrgWorkSheet(context, w),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 10,
            runSpacing: 2,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: w.shownId,
                      style: theme.textTheme.labelLarge?.copyWith(color: blue, fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: '\u00a0· ${orgWorkKindLabel(context, w.kindKey, w.kind)}', style: muted),
                  ],
                ),
              ),
              Text(
                orgWorkStatusLabel(context, w.status),
                style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Uzun so'z ("видеоконсультация") tor ekranda katta matnda sig'masa — shrift biroz kichrayadi.
          FitText(
            w.title.isNotEmpty ? serverText(context, w.title) : l.organizationWorkUntitled,
            minScale: 0.7,
            style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
          ),
          if (people.isNotEmpty) ...[const SizedBox(height: 2), Text(people, style: muted)],
          if (w.amount > 0 || w.updatedAt != null) ...[
            const SizedBox(height: 4),
            Text(
              joinFacts([
                if (w.amount > 0) keepDigitGroups(formatSom(w.amount, lang)),
                if (w.updatedAt != null) formatDateTime(w.updatedAt).replaceAll(', ', ',\u00a0'),
              ]),
              style: muted,
            ),
          ],
        ],
      ),
    );
  }
}

/// Ish tafsilotlari — pastki oyna (web `WorkDetail`): raqam, turi, holati,
/// mas'ul, mijoz, summa, yaratilgan va yangilangan vaqt.
Future<void> showOrgWorkSheet(BuildContext context, OrgWorkItem w) {
  final l = AppLocalizations.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final rows = <(String, String)>[
    (l.organizationDetailId, w.workId.isNotEmpty ? w.workId : w.id),
    (l.organizationDetailKind, orgWorkKindLabel(context, w.kindKey, w.kind)),
    (l.organizationDetailStatus, orgWorkStatusLabel(context, w.status)),
    if (w.memberName.isNotEmpty) (l.organizationDetailMember, w.memberName),
    if (w.clientName.isNotEmpty) (l.organizationDetailClient, w.clientName),
    if (w.amount > 0) (l.organizationDetailAmount, keepDigitGroups(formatSom(w.amount, lang))),
    if (w.createdAt != null) (l.organizationDetailCreated, formatDateTime(w.createdAt)),
    if (w.updatedAt != null) (l.organizationDetailUpdated, formatDateTime(w.updatedAt)),
  ];
  final title = w.title.isNotEmpty ? serverText(context, w.title) : l.organizationWorkUntitled;
  return showActionSheet<void>(
    context,
    builder: (sheet) {
      final theme = Theme.of(sheet);
      final cs = theme.colorScheme;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: IconBadge(icon: AppIcons.duoBriefcase, size: 56)),
            const SizedBox(height: 12),
            FitText(
              title,
              textAlign: TextAlign.center,
              minScale: 0.7,
              style: theme.textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            for (final (k, v) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  runSpacing: 2,
                  children: [
                    Text(k, style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                    Text(v, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            WideButton(
              label: l.commonClose,
              kind: WideButtonKind.secondary,
              onPressed: () => Navigator.of(sheet).maybePop(),
            ),
          ],
        ),
      );
    },
  );
}

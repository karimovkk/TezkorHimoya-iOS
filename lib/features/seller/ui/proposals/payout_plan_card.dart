import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_labels.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_tap_row.dart';

/// To'lov rejasi kartasi (MD §3.1): qabul qilinganda — 40 % (o'zgarmaydi), ostida bosqichlar (nom, foiz, qachon
/// to'lanadi) va «+ Bosqich qo'shish»; pastda jonli holat — "Yana 10 % taqsimlang" yoki "Jami 100 %". [onEdit] null —
/// faqat ko'rish (taklif sahifasi).
class PayoutPlanCard extends StatelessWidget {
  const PayoutPlanCard({
    super.key,
    required this.plan,
    this.enabled = true,
    this.onEdit,
    this.onAdd,
    this.itemCounts,
    this.error,
  });

  final PayoutPlan plan;
  final bool enabled;
  final ValueChanged<int>? onEdit;

  /// null — «+ Bosqich qo'shish» yo'q (masalan, 10 bosqich bo'lgan).
  final VoidCallback? onAdd;

  /// Bosqichdagi nazorat bandlari soni (konstruktorda): har bosqich ostida "2 ta band", bandsizi — qizil
  /// "Band biriktirilmagan" (backend har bosqichda kamida bitta band talab qiladi).
  final Map<String, int>? itemCounts;

  /// Saqlashdagi xato (jonli holat qatorlarida bo'lmasa — ostida qizil).
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final issues = plan.issues;
    final editable = onEdit != null;
    return FormCard(
      key: const ValueKey('proposal-payout'),
      title: l.sellerProposalsCardPayout,
      caption: editable ? l.sellerProposalsPayoutCaption : null,
      gap: 4,
      children: [
        ProposalTapRow(
          icon: AppIcons.wallet,
          title: l.sellerProposalsPayoutAcceptance,
          subtitle: l.sellerProposalsPayoutAcceptanceNote,
          trailing: '${PayoutPlan.acceptance}%',
        ),
        for (final (i, s) in plan.sections.indexed) ...[
          ProposalTapRow(
            key: ValueKey('proposal-section-${s.key}'),
            icon: s.delayed ? AppIcons.timer : AppIcons.checklist,
            title: s.title.isEmpty ? l.sellerProposalsSectionUntitled : s.title,
            subtitle: [
              s.delayed ? l.sellerProposalsReleaseDelayed : l.sellerProposalsReleaseOnComplete,
              if (itemCounts?[s.key] case final n? when n > 0) l.sellerProposalsSectionItems(n),
            ].join(' · '),
            trailing: '${s.percent}%',
            onTap: editable && enabled ? () => onEdit!(i) : null,
          ),
          // Bandsiz bosqich — shu qator ostida qizil (backend: har bosqichda kamida bitta band).
          if (itemCounts != null && (itemCounts![s.key] ?? 0) == 0)
            Padding(
              key: ValueKey('proposal-section-empty-${s.key}'),
              padding: const EdgeInsetsDirectional.only(start: 32, bottom: 6),
              child: Text(
                l.sellerProposalsSectionNoItemsShort,
                style: theme.textTheme.bodySmall?.copyWith(color: cs.error, fontWeight: FontWeight.w600),
              ),
            ),
        ],
        if (editable && onAdd != null)
          ProposalTapRow(
            key: const ValueKey('proposal-section-add'),
            icon: AppIcons.add,
            title: l.sellerProposalsSectionAdd,
            color: cs.primary,
            onTap: enabled ? onAdd : null,
          ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: issues.isEmpty
              ? Row(
                  children: [
                    Icon(AppIcons.check, size: 18, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.sellerProposalsPayoutOk,
                        key: const ValueKey('proposal-payout-status'),
                        style: theme.textTheme.bodyMedium?.copyWith(color: cs.primary, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                )
              : Column(
                  key: const ValueKey('proposal-payout-status'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final i in issues)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          payoutIssueText(l, i, plan),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: editable ? cs.error : cs.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        if (error case final e? when e.isNotEmpty && !issues.any((i) => payoutIssueText(l, i, plan) == e))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: FormErrorNote(e, key: const ValueKey('proposal-payout-error')),
          ),
      ],
    );
  }
}

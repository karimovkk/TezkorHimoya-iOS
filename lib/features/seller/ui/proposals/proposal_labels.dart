import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/application_card.dart';

import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';

/// Taklif holati nomi va kartadagi kapsula ohangi: qaytarilgan — navbat sizda (ko'k), ko'rib chiqilmoqda — och
/// ko'k, tasdiqlangan — to'q, rad etilgan — qizil, qoralama va qaytarib olingan — kulrang.
String proposalStatusLabel(AppLocalizations l, ProposalStatus s) => switch (s) {
  ProposalStatus.draft => l.sellerProposalsStatusDraft,
  ProposalStatus.submitted => l.sellerProposalsStatusSubmitted,
  ProposalStatus.changesRequested => l.sellerProposalsStatusChanges,
  ProposalStatus.rejected => l.sellerProposalsStatusRejected,
  ProposalStatus.approved => l.sellerProposalsStatusApproved,
  ProposalStatus.withdrawn => l.sellerProposalsStatusWithdrawn,
};

ApplicationStatus proposalPill(AppLocalizations l, ProposalStatus s) => ApplicationStatus(
  label: proposalStatusLabel(l, s),
  tone: switch (s) {
    ProposalStatus.changesRequested => ApplicationTone.action,
    ProposalStatus.submitted => ApplicationTone.active,
    ProposalStatus.approved => ApplicationTone.done,
    ProposalStatus.rejected => ApplicationTone.danger,
    ProposalStatus.draft || ProposalStatus.withdrawn => ApplicationTone.neutral,
  },
);

String proposalKindLabel(AppLocalizations l, ProposalKind k) =>
    k == ProposalKind.newService ? l.sellerProposalsKindNew : l.sellerProposalsKindImprove;

String durationUnitLabel(AppLocalizations l, DurationUnit u) => switch (u) {
  DurationUnit.minute => l.sellerProposalsUnitMinute,
  DurationUnit.hour => l.sellerProposalsUnitHour,
  DurationUnit.day => l.sellerProposalsUnitDay,
};

String executorLabel(AppLocalizations l, ExecutorChoice e) => switch (e) {
  ExecutorChoice.advokat => l.sellerProposalsExecAdvokat,
  ExecutorChoice.yurist => l.sellerProposalsExecYurist,
  ExecutorChoice.either => l.sellerProposalsExecEither,
};

String checkMethodLabel(AppLocalizations l, String m) => switch (m) {
  CheckMethods.comment => l.sellerProposalsMethodComment,
  CheckMethods.image => l.sellerProposalsMethodImage,
  CheckMethods.file => l.sellerProposalsMethodFile,
  _ => l.sellerProposalsMethodCheckbox,
};

/// To'lov rejasidagi muammo matni.
String payoutIssueText(AppLocalizations l, PayoutIssue i, PayoutPlan plan) => switch (i) {
  PayoutIssue.total =>
    plan.remaining > 0 ? l.sellerProposalsPayoutLeft(plan.remaining) : l.sellerProposalsPayoutOver(-plan.remaining),
  PayoutIssue.noDelayed => l.sellerProposalsPayoutNoDelayed,
  PayoutIssue.commission => l.sellerProposalsPayoutCommission(PayoutPlan.commission),
  PayoutIssue.emptySection => l.sellerProposalsPayoutEmpty,
};

/// Backend xato kodlari (MD §3.1) — tushunarli matn.
Map<String, String> proposalErrorCodes(AppLocalizations l) => {
  'service_proposal_open_limit': l.sellerProposalsErrLimit,
  'service_proposal_duplicate_open': l.sellerProposalsErrDuplicate,
  'service_title_exists': l.sellerProposalsErrTitle,
  'advokat_only_service': l.sellerProposalsErrAdvokatOnly,
  'proposal_base_outdated': l.sellerProposalsErrOutdated,
  'service_proposal_seller_required': l.sellerProposalsErrSeller,
  'service_proposal_version_conflict': l.sellerProposalsErrConflict,
};

/// Taklif turi belgisi: yangi xizmat — hujjat va «+» (qo'shish tugmasiga o'xshamasin), yaxshilash — lampochka.
IconData proposalKindIcon(ProposalKind kind) =>
    kind == ProposalKind.newService ? AppIcons.documentAdd : AppIcons.lightbulb;


import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';

import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';

/// Nega taklif qila olmaydi (MD §3.1 `reasons`) va qayerda tuzatiladi: tajriba (yoki advokatda guvohnoma),
/// profilni tasdiqlash yoki yordam. Faqat birinchi sabab aytiladi.
({String text, String action, String route})? eligibilityFix(
  AppLocalizations l,
  ProposalEligibility e, {
  required bool advocate,
}) {
  // "1,5" (uz/ru), "1.5" (en); butun son — kasrsiz.
  String years(double v) {
    final s = v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
    return l.localeName.startsWith('en') ? s : s.replaceAll('.', ',');
  }
  final reason = e.reasons.firstOrNull ?? (e.eligible ? null : 'verified_experience_insufficient');
  return switch (reason) {
    null => null,
    'profile_not_verified' => (
      text: l.sellerProposalsWhyProfile,
      action: l.sellerProposalsFixProfile,
      route: Routes.onboarding,
    ),
    'account_not_active' => (
      text: l.sellerProposalsWhyInactive,
      action: l.sellerProposalsFixSupport,
      route: Routes.support,
    ),
    'external_seller_required' => (
      text: l.sellerProposalsWhyExternal,
      action: l.sellerProposalsFixSupport,
      route: Routes.support,
    ),
    _ => (
      text: l.sellerProposalsWhyExperience(years(e.legalYears), '${e.minLegalYears}', '${e.minAdvokatYears}'),
      action: advocate ? l.sellerProposalsFixLicense : l.sellerProposalsFixExperience,
      route: advocate && e.advokatYears < e.minAdvokatYears && e.legalYears < e.minLegalYears
          ? Routes.license
          : Routes.experience,
    ),
  };
}

/// Pastki oyna: sabab va bitta asosiy amal (tegishli sahifa).
Future<void> showProposalEligibilitySheet(BuildContext context, ProposalEligibility e, {required bool advocate}) async {
  final l = AppLocalizations.of(context);
  final fix = eligibilityFix(l, e, advocate: advocate);
  if (fix == null) return;
  final go = await showActionSheet<bool>(
    context,
    builder: (sheet) => ActionSheet(
      icon: AppIcons.duoLock,
      title: l.sellerProposalsNotEligibleTitle,
      lead: fix.text,
      confirmLabel: fix.action,
      onConfirm: () => Navigator.of(sheet).pop(true),
      cancelLabel: l.commonClose,
      onCancel: () => Navigator.of(sheet).pop(false),
    ),
  );
  if (go == true && context.mounted) unawaited(context.push(fix.route));
}

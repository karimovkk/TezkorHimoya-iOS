import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';

import 'package:tezkor_himoya_app/features/seller/data/proposals/proposal_rules.dart';
import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_labels.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/form_rows.dart' show GroupedDigitsFormatter;

/// Taklif formasidagi maydon kalitlari — xato shu joy ostida chiqadi va sahifa unga suriladi.
abstract final class ProposalField {
  static const category = 'category';
  static const title = 'title';
  static const description = 'description';
  static const price = 'price';
  static const duration = 'duration';
  static const executor = 'executor';
  static const documents = 'documents';
  static const terms = 'terms';
  static const checklist = 'checklist';
  static const payout = 'payout';
  static const ai = 'ai';
  static const rationale = 'rationale';

  /// Sahifadagi tartib (tepadan pastga) — birinchi xatoga surish uchun.
  static const newService = [
    category,
    title,
    description,
    price,
    duration,
    executor,
    documents,
    terms,
    checklist,
    payout,
    ai,
  ];
  static const improvement = [rationale, description, documents, checklist, ai];

  /// Maydon nomi — pastdagi "Quyidagilarni to'g'irlang: …" uchun.
  static String label(AppLocalizations l, String key) => switch (key) {
    category => l.sellerProposalsCategory,
    title => l.sellerProposalsName,
    description => l.sellerProposalsDescription,
    price => l.sellerProposalsPrice,
    duration => l.sellerProposalsDuration,
    executor => l.sellerProposalsExecutor,
    documents => l.sellerProposalsCardDocuments,
    terms => l.sellerProposalsCardTerms,
    checklist => l.sellerProposalsCardChecklist,
    payout => l.sellerProposalsCardPayout,
    ai => l.sellerProposalsCardAi,
    rationale => l.sellerProposalsRationale,
    _ => key,
  };
}

/// Saqlash xatosi formada: maydonlar ([fields]), nazorat bandlari ([items] — indeks bo'yicha) va pastdagi umumiy
/// matn ([general] — hech bir maydonga tegishli bo'lmasa).
class ProposalFormErrors {
  const ProposalFormErrors({this.fields = const {}, this.items = const {}, this.general = ''});

  final Map<String, String> fields;
  final Map<int, String> items;
  final String general;
}

/// Backend xatosini forma joyiga bog'laydi. Backend 422 ni `{code, message, field, index, minimum, …}` bilan beradi
/// (`service_definition_invalid` — maydon, `payout_plan_*` — to'lov rejasi va bandlar); ilova `field` ni o'qimasa,
/// "Kamida 20 ta belgi kiriting" qaysi maydonga tegishli ekani ko'rinmasdi (egasi, 2026-12-04).
ProposalFormErrors proposalErrorsOf(
  AppLocalizations l,
  String lang,
  Object? error, {
  List<ChecklistDraft> checklist = const [],
  List<PayoutSectionDraft> sections = const [],
}) {
  final general = errorTextFor(l, lang, error, codes: proposalErrorCodes(l));
  if (error is! ApiError) return ProposalFormErrors(general: general);
  final d = dict(error.data['detail']);
  final server = localizeServerText(error.serverText, lang);
  final uz = lang.startsWith('uz');
  ProposalFormErrors field(String key, String text) => ProposalFormErrors(fields: {key: text});

  int? indexOfKey(Object? key) {
    final k = str(key).trim();
    if (k.isEmpty) return null;
    final i = checklist.indexWhere((c) => c.key == k);
    return i < 0 ? null : i;
  }

  final code = error.errorCode;
  switch (code) {
    case 'service_definition_invalid':
      return _definitionError(l, d, server, uz, checklist);
    case 'service_title_exists':
      return field(ProposalField.title, l.sellerProposalsErrTitle);
    case 'ai_assistance_note_required':
      return field(ProposalField.ai, l.commonRequired);
    case 'ai_assistance_note_too_long':
      return field(ProposalField.ai, server.isNotEmpty ? server : general);
    case 'improvement_rationale_required':
      return field(
        ProposalField.rationale,
        l.sellerProposalsRationaleShort(intOf(d['minimum'], ProposalRules.rationaleMin)),
      );
    case 'improvement_rationale_too_long':
      return field(ProposalField.rationale, server.isNotEmpty ? server : general);
    case 'improvement_changes_required' || 'improvement_no_changes' || 'service_proposal_no_changes':
      return ProposalFormErrors(general: l.sellerProposalsNoChanges);
    case 'payout_plan_section_empty':
      final keys = listOf(d['sections']).map((k) => str(k).trim().toLowerCase()).toSet();
      final names = [
        for (final s in sections)
          if (keys.contains(s.key.toLowerCase())) '«${s.title.isEmpty ? l.sellerProposalsSectionUntitled : s.title}»',
      ];
      return field(
        ProposalField.checklist,
        names.isEmpty ? (server.isNotEmpty ? server : general) : l.sellerProposalsSectionNoItems(names.join(', ')),
      );
    case 'payout_plan_checklist_section_unknown':
      final hits = <int>{?indexOfKey(d['item_key']), for (final id in listOf(d['item_ids'])) ?indexOfKey(id)};
      return ProposalFormErrors(
        fields: {ProposalField.checklist: l.sellerProposalsItemPickSection},
        items: {for (final i in hits) i: l.sellerProposalsItemPickSection},
      );
  }
  if (code.startsWith('payout_plan_')) {
    final plan = PayoutPlan(sections: sections);
    final text = switch (code) {
      'payout_plan_sections_total' when plan.used != PayoutPlan.sectionsTotal => payoutIssueText(
        l,
        PayoutIssue.total,
        plan,
      ),
      'payout_plan_final_required' => l.sellerProposalsPayoutNoDelayed,
      'payout_plan_final_below_commission' => l.sellerProposalsPayoutCommission(
        numOf(d['commission_percent'], PayoutPlan.commission).ceil(),
      ),
      'payout_plan_section_title_required' || 'payout_plan_section_percent_positive' => l.sellerProposalsPayoutEmpty,
      _ => server.isNotEmpty ? server : general,
    };
    return field(ProposalField.payout, text);
  }
  // Oddiy 422 ro'yxati (`detail: [{loc, msg}]`) — maydon nomi `loc` oxirida.
  final fields = fieldErrorsOf(error, lang);
  final mapped = <String, String>{
    for (final e in fields.entries) ?_keyOf(e.key): e.value,
    ProposalField.ai: ?fields['ai_assistance_note'],
    ProposalField.rationale: ?fields['improvement_rationale'],
  };
  if (mapped.isNotEmpty) return ProposalFormErrors(fields: mapped);
  return ProposalFormErrors(general: general);
}

ProposalFormErrors _definitionError(
  AppLocalizations l,
  Map<String, dynamic> d,
  String server,
  bool uz,
  List<ChecklistDraft> checklist,
) {
  final name = str(d['field']).trim();
  final key = _keyOf(name);
  final fallback = server.isNotEmpty ? server : l.commonServerError;
  final hasMin = d['minimum'] != null;
  final hasMax = d['maximum'] != null;
  final text = switch (key) {
    ProposalField.title ||
    ProposalField.description when hasMin && !hasMax => l.sellerProposalsRationaleShort(intOf(d['minimum'])),
    ProposalField.price when hasMax => l.sellerProposalsPriceMax(GroupedDigitsFormatter.format(intOf(d['maximum']))),
    ProposalField.category => l.sellerProposalsCategoryInactive,
    ProposalField.checklist when d['index'] == null && checklist.isEmpty => l.sellerProposalsChecklistEmpty,
    ProposalField.checklist when !uz => l.sellerProposalsItemFix,
    ProposalField.documents || ProposalField.terms when !uz => l.sellerProposalsListMax(ProposalRules.listMax),
    _ => fallback,
  };
  if (key == null) return ProposalFormErrors(general: fallback);
  if (key == ProposalField.checklist) {
    final index = d['index'];
    final i = index is num ? index.toInt() : -1;
    return ProposalFormErrors(fields: {key: text}, items: i >= 0 && i < checklist.length ? {i: text} : const {});
  }
  return ProposalFormErrors(fields: {key: text});
}

/// Backend maydon nomi → forma kaliti (`null` — formada bunday maydon yo'q: pastda umumiy matn).
String? _keyOf(String field) => switch (field) {
  'title' => ProposalField.title,
  'description' => ProposalField.description,
  'base_price' => ProposalField.price,
  'delivery_minutes' || 'duration_value' || 'duration_unit' || 'duration_calendar' => ProposalField.duration,
  'executor_types' => ProposalField.executor,
  'required_documents' => ProposalField.documents,
  'discovery_terms' => ProposalField.terms,
  'category_id' => ProposalField.category,
  'checklist' => ProposalField.checklist,
  'payout_plan' => ProposalField.payout,
  _ => null,
};

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

import 'package:tezkor_himoya_app/features/seller/data/proposals/proposal_rules.dart';
import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_labels.dart';

/// Nazorat bandi sahifasidan natija: yangilangan band yoki o'chirish.
sealed class ChecklistEdit {
  const ChecklistEdit();
}

final class ChecklistSaved extends ChecklistEdit {
  const ChecklistSaved(this.item);

  final ChecklistDraft item;
}

final class ChecklistRemoved extends ChecklistEdit {
  const ChecklistRemoved();
}

/// Nazorat bandini qo'shish yoki tahrirlash (to'liq sahifa). [sections] bo'sh bo'lsa (yaxshilash taklifi) —
/// bosqich tanlanmaydi.
Future<ChecklistEdit?> openChecklistItemPage(
  BuildContext context, {
  required ChecklistDraft item,
  required List<PayoutSectionDraft> sections,
  required bool isNew,
}) => openFormPage<ChecklistEdit>(
  context,
  builder: (_) => ChecklistItemPage(item: item, sections: sections, isNew: isNew),
);

class ChecklistItemPage extends StatefulWidget {
  const ChecklistItemPage({super.key, required this.item, required this.sections, required this.isNew});

  final ChecklistDraft item;
  final List<PayoutSectionDraft> sections;
  final bool isNew;

  @override
  State<ChecklistItemPage> createState() => _ChecklistItemPageState();
}

class _ChecklistItemPageState extends State<ChecklistItemPage> {
  late final _executor = TextEditingController(text: widget.item.executorTitle);
  late final _client = TextEditingController(text: widget.item.clientTitle);
  late bool _required = widget.item.required;
  late final Set<String> _methods = {...widget.item.methods};
  late String _section = widget.sections.any((s) => s.key == widget.item.sectionKey)
      ? widget.item.sectionKey
      : (widget.sections.firstOrNull?.key ?? '');
  String? _executorError;
  String? _clientError;

  @override
  void dispose() {
    _executor.dispose();
    _client.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _executor.text.trim() != widget.item.executorTitle ||
      _client.text.trim() != widget.item.clientTitle ||
      _required != widget.item.required ||
      _methods.length != widget.item.methods.length ||
      !_methods.containsAll(widget.item.methods);

  void _save() {
    final l = AppLocalizations.of(context);
    setState(() {
      // Backend: band nomi 2–300 belgi.
      final n = ProposalRules.length(_executor.text, newlines: true);
      _executorError = n == 0
          ? l.commonRequired
          : (n < ProposalRules.itemTitleMin ? l.sellerProposalsRationaleShort(ProposalRules.itemTitleMin) : null);
      _clientError = _client.text.trim().isEmpty ? l.commonRequired : null;
    });
    if (_executorError != null || _clientError != null) return;
    Navigator.of(context).pop(
      ChecklistSaved(
        widget.item.copyWith(
          executorTitle: _executor.text.trim(),
          clientTitle: _client.text.trim(),
          required: _required,
          methods: {CheckMethods.checkbox, ..._methods},
          sectionKey: _section,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FormPage(
      title: widget.isNew ? l.sellerProposalsItemNew : l.sellerProposalsItemEdit,
      icon: AppIcons.checklist,
      lead: l.sellerProposalsItemLead,
      dirty: _dirty,
      confirmLabel: l.commonSave,
      onConfirm: _save,
      actions: [
        if (!widget.isNew)
          IconButton(
            key: const ValueKey('proposal-item-remove'),
            tooltip: l.sellerProposalsItemRemove,
            onPressed: () => Navigator.of(context).pop(const ChecklistRemoved()),
            icon: Icon(AppIcons.delete, color: Theme.of(context).colorScheme.error),
          ),
      ],
      children: [
        FormInput(
          key: const ValueKey('proposal-item-executor'),
          controller: _executor,
          label: l.sellerProposalsItemExecutor,
          hint: l.sellerProposalsItemExecutorHint,
          required: true,
          error: _executorError,
          maxLength: 160,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          inputFormatters: [LengthLimitingTextInputFormatter(160)],
          onChanged: (_) => setState(() => _executorError = null),
        ),
        FormInput(
          key: const ValueKey('proposal-item-client'),
          controller: _client,
          label: l.sellerProposalsItemClient,
          hint: l.sellerProposalsItemClientHint,
          required: true,
          error: _clientError,
          maxLength: 160,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          inputFormatters: [LengthLimitingTextInputFormatter(160)],
          onChanged: (_) => setState(() => _clientError = null),
        ),
        FormSwitch(
          key: const ValueKey('proposal-item-required'),
          label: l.sellerProposalsItemRequired,
          icon: AppIcons.info,
          value: _required,
          onChanged: (v) => setState(() => _required = v),
        ),
        FormLabeled(
          label: l.sellerProposalsItemProof,
          helper: l.sellerProposalsItemProofHelper,
          child: Column(
            children: [
              for (final m in CheckMethods.extras)
                FormSwitch(
                  key: ValueKey('proposal-item-method-$m'),
                  label: checkMethodLabel(l, m),
                  icon: switch (m) {
                    CheckMethods.comment => AppIcons.chat,
                    CheckMethods.image => AppIcons.image,
                    _ => AppIcons.file,
                  },
                  value: _methods.contains(m),
                  onChanged: (v) => setState(() => v ? _methods.add(m) : _methods.remove(m)),
                ),
            ],
          ),
        ),
        if (widget.sections.isNotEmpty)
          FormSelect<String>(
            key: const ValueKey('proposal-item-section'),
            label: l.sellerProposalsItemSection,
            helper: l.sellerProposalsItemSectionHelper,
            value: _section.isEmpty ? null : _section,
            options: [
              for (final s in widget.sections)
                SelectOption(value: s.key, label: s.title.isEmpty ? s.key : s.title, trailing: '${s.percent}%'),
            ],
            onChanged: (v) => setState(() => _section = v),
          ),
      ],
    );
  }
}

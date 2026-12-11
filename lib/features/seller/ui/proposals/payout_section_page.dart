import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';

/// To'lov bosqichi sahifasidan natija.
sealed class SectionEdit {
  const SectionEdit();
}

final class SectionSaved extends SectionEdit {
  const SectionSaved(this.section);

  final PayoutSectionDraft section;
}

final class SectionRemoved extends SectionEdit {
  const SectionRemoved();
}

/// To'lov bosqichini qo'shish yoki tahrirlash: nom, foiz (boshqa bosqichlardan qolgan [free] foiz ko'rsatiladi) va
/// «Xizmat yakunlangach to'lansin».
Future<SectionEdit?> openPayoutSectionPage(
  BuildContext context, {
  required PayoutSectionDraft section,
  required int free,
  required bool isNew,
  required bool removable,
}) => openFormPage<SectionEdit>(
  context,
  builder: (_) => PayoutSectionPage(section: section, free: free, isNew: isNew, removable: removable),
);

class PayoutSectionPage extends StatefulWidget {
  const PayoutSectionPage({
    super.key,
    required this.section,
    required this.free,
    required this.isNew,
    required this.removable,
  });

  final PayoutSectionDraft section;

  /// Shu bosqichsiz bo'sh qolgan foiz (60 dan).
  final int free;
  final bool isNew;
  final bool removable;

  @override
  State<PayoutSectionPage> createState() => _PayoutSectionPageState();
}

class _PayoutSectionPageState extends State<PayoutSectionPage> {
  late final _title = TextEditingController(text: widget.section.title);
  late final _percent = TextEditingController(text: widget.section.percent > 0 ? '${widget.section.percent}' : '');
  late bool _delayed = widget.section.delayed;
  String? _titleError;
  String? _percentError;

  @override
  void dispose() {
    _title.dispose();
    _percent.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _title.text.trim() != widget.section.title ||
      _percent.text.trim() != (widget.section.percent > 0 ? '${widget.section.percent}' : '') ||
      _delayed != widget.section.delayed;

  void _save() {
    final l = AppLocalizations.of(context);
    final percent = int.tryParse(_percent.text.trim()) ?? 0;
    setState(() {
      _titleError = _title.text.trim().isEmpty ? l.commonRequired : null;
      _percentError = percent <= 0 || percent > PayoutPlan.sectionsTotal
          ? l.sellerProposalsSectionPercentRange(PayoutPlan.sectionsTotal)
          : null;
    });
    if (_titleError != null || _percentError != null) return;
    Navigator.of(context)
        .pop(SectionSaved(widget.section.copyWith(title: _title.text.trim(), percent: percent, delayed: _delayed)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FormPage(
      title: widget.isNew ? l.sellerProposalsSectionNew : l.sellerProposalsSectionEdit,
      icon: AppIcons.wallet,
      lead: l.sellerProposalsSectionLead,
      dirty: _dirty,
      confirmLabel: l.commonSave,
      onConfirm: _save,
      actions: [
        if (widget.removable)
          IconButton(
            key: const ValueKey('proposal-section-remove'),
            tooltip: l.sellerProposalsSectionRemove,
            onPressed: () => Navigator.of(context).pop(const SectionRemoved()),
            icon: Icon(AppIcons.delete, color: Theme.of(context).colorScheme.error),
          ),
      ],
      children: [
        FormInput(
          key: const ValueKey('proposal-section-title'),
          controller: _title,
          label: l.sellerProposalsSectionTitle,
          hint: l.sellerProposalsSectionTitleHint,
          required: true,
          error: _titleError,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          inputFormatters: [LengthLimitingTextInputFormatter(80)],
          onChanged: (_) => setState(() => _titleError = null),
        ),
        FormInput(
          key: const ValueKey('proposal-section-percent'),
          controller: _percent,
          label: l.sellerProposalsSectionPercent,
          helper: l.sellerProposalsSectionFree(widget.free),
          required: true,
          error: _percentError,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          suffixText: '%',
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
          onChanged: (_) => setState(() => _percentError = null),
        ),
        FormSwitch(
          key: const ValueKey('proposal-section-delayed'),
          label: l.sellerProposalsSectionDelayed,
          icon: AppIcons.timer,
          value: _delayed,
          onChanged: (v) => setState(() => _delayed = v),
        ),
        Text(
          l.sellerProposalsSectionDelayedHelper(PayoutPlan.commission),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

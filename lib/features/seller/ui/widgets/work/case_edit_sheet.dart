import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_case.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/case_rules.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/cases_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/case_job_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/work_labels.dart';

/// "Holat va bosqichni yangilash" natijasi.
enum CaseEditResult {
  /// Saqlandi.
  saved,

  /// Ruxsat yo'q (403) — ish endi faqat o'qish uchun.
  denied,
}

/// "Holat va bosqichni yangilash" sahifasini ochadi ([CaseEditSheet]; 2026-12-02 dan to'liq sahifa,
/// [openFormPage]). Natija: saqlandi yoki ruxsat yo'q (xabar matni bilan); orqaga — null.
Future<(CaseEditResult, String)?> showCaseEditSheet(BuildContext context, {required SellerCase item}) =>
    openFormPage<(CaseEditResult, String)>(context, builder: (_) => CaseEditSheet(item: item));

/// Ishni boshqarish sahifasi (2026-11-21, advokat v3 "A"; 2026-12-02 dan pastki oyna emas — to'liq sahifa):
/// tepada ish kartasi (nom va raqam), holat — tanlash maydoni ([FormSelect]: bosilsa pastdan ro'yxat ochiladi; egasi,
/// 2026-12-02: bir necha qatorga o'ralgan kapsulalar kerak emas), bosqich va keyingi qadam (erkin matn) →
/// `PATCH /cases/{id} {status, stage?, next_action?}`.
///
/// Xatolar: 403 — sahifa yopiladi (ish faqat o'qish uchun bo'ladi), 422 —
/// maydonlar ostida (`status`, `stage`, `next_action`), boshqasi — sahifada.
/// So'rov ketayotganda orqaga qaytilmaydi; o'zgartirilgan bo'lsa — chiqishdan oldin so'raladi.
///
/// Web: `components/portal/CaseManageModal.tsx`.
class CaseEditSheet extends ConsumerStatefulWidget {
  const CaseEditSheet({super.key, required this.item});

  final SellerCase item;

  @override
  ConsumerState<CaseEditSheet> createState() => _CaseEditSheetState();
}

class _CaseEditSheetState extends ConsumerState<CaseEditSheet> {
  late String _status = widget.item.status.isNotEmpty ? widget.item.status : 'active';
  late final _stage = TextEditingController(text: widget.item.stage);
  late final _next = TextEditingController(text: widget.item.nextAction);
  bool _busy = false;
  bool _done = false;
  (CaseEditResult, String)? _result;
  Map<String, String> _fieldErrors = const {};
  String _error = '';

  @override
  void dispose() {
    _stage.dispose();
    _next.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _status != (widget.item.status.isNotEmpty ? widget.item.status : 'active') ||
      _stage.text.trim() != widget.item.stage.trim() ||
      _next.text.trim() != widget.item.nextAction.trim();

  Future<void> _save() async {
    if (_busy || _done) return;
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    setState(() {
      _busy = true;
      _fieldErrors = const {};
      _error = '';
    });
    try {
      await ref
          .read(casesProvider.notifier)
          .save(widget.item.id, status: _status, stage: _stage.text, nextAction: _next.text);
      if (mounted) {
        setState(() {
          _busy = false;
          _done = true;
          _result = (CaseEditResult.saved, l.sellerWorkCaseSaved);
        });
      }
    } catch (e) {
      if (!mounted) return;
      final msg = errorText(context, e);
      if (e is ApiError && e.isForbidden) {
        Navigator.of(context).pop((CaseEditResult.denied, msg.isNotEmpty ? msg : l.sellerWorkCaseSaveFailed));
        return;
      }
      final fields = fieldErrorsOf(e, lang);
      setState(() {
        _busy = false;
        _fieldErrors = fields;
        _error = fields.isNotEmpty ? '' : (msg.isNotEmpty ? msg : l.sellerWorkCaseSaveFailed);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final statuses = {...CaseRules.statuses, if (_status.isNotEmpty) _status}.toList();
    final number = CaseJobCard.numberOf(widget.item);
    final locked = _busy || _done;
    return FormPage(
      title: l.sellerWorkV3CaseUpdate,
      head: FormHeadCard(
        icon: AppIcons.duoGavel,
        title: CaseJobCard.titleOf(l, widget.item),
        subtitle: number.isEmpty ? '' : '${l.sellerOrdersCase} $number',
      ),
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(_result),
      dirty: _dirty,
      error: _error,
      confirmLabel: l.commonSave,
      onConfirm: _save,
      children: [
        FormSelect<String>(
          key: const ValueKey('case-edit-status'),
          label: l.sellerWorkCaseStatus,
          required: true,
          value: _status,
          options: [for (final s in statuses) SelectOption(value: s, label: WorkLabels.status(l, s))],
          error: _fieldErrors['status'],
          onChanged: locked ? null : (s) => setState(() => _status = s),
        ),
        FormInput(
          controller: _stage,
          enabled: !locked,
          minLines: 1,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          label: l.sellerWorkCaseStage,
          hint: l.sellerWorkCaseStagePh,
          error: _fieldErrors['stage'],
          onChanged: (_) => setState(() {}),
        ),
        FormInput(
          controller: _next,
          enabled: !locked,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          label: l.sellerWorkV3NextStep,
          hint: l.sellerWorkCaseNextActionPh,
          error: _fieldErrors['next_action'],
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

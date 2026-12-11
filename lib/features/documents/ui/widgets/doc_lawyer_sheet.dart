import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

import 'package:tezkor_himoya_app/features/documents/data/models/doc_template.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_template_actions.dart';

/// Navbatchi advokatga yuborish formasi — to'liq sahifa (2026-12-02 dan pastki oyna emas, [openFormPage]): tepada
/// jonli belgi, sarlavha va navbat izohi kartasi, "Hujjat turi" (shablon nomi — oddiy qator, kerak bo'lsa
/// "Tahrirlash"), "Nima kerak" maydoni va qisqa yo'riqnoma, pastda doim ko'rinib turadigan "Yuborish" (klaviatura
/// ochilsa — uning ustida).
///
/// Natija ([show]):
/// - `DocLawyerSubmit` — so'rov yuborildi, to'lov darvozasida turibdi yoki
///   allaqachon bor (ekran so'rov sahifasini ochadi — qo'shimcha xabarsiz);
/// - `ApiError` 402 (tarif kerak) yoki 409 (so'rov bor) — ekran hal qiladi;
/// - null — yopildi.
///
/// Boshqa xatolar (422 maydon xatolari, internet yo'q va h.k.) sahifaning
/// o'zida ko'rinadi — yozilgan matn yo'qolmaydi. So'rov ketayotganda orqaga
/// qaytilmaydi; yozilgan matn bo'lsa — chiqishdan oldin so'raladi.
class DocLawyerSheet extends ConsumerStatefulWidget {
  const DocLawyerSheet({super.key, required this.template});

  final DocTemplate template;

  /// To'liq sahifa sifatida ochadi.
  static Future<Object?> show(BuildContext context, {required DocTemplate template}) =>
      openFormPage<Object?>(context, builder: (_) => DocLawyerSheet(template: template));

  @override
  ConsumerState<DocLawyerSheet> createState() => _DocLawyerSheetState();
}

class _DocLawyerSheetState extends ConsumerState<DocLawyerSheet> {
  final _need = TextEditingController();
  late final _type = TextEditingController(text: widget.template.card.title);
  bool _busy = false;
  Object? _sent;
  bool _needMissing = false;

  /// "Hujjat turi" tahrirlanmoqda (standart — shablon nomi, oddiy qator).
  bool _editType = false;
  Map<String, String> _fieldErrors = const {};
  String _error = '';

  @override
  void dispose() {
    _need.dispose();
    _type.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || _sent != null) return;
    if (_need.text.trim().isEmpty) {
      setState(() => _needMissing = true);
      return;
    }
    final lang = Localizations.localeOf(context).languageCode;
    setState(() {
      _busy = true;
      _fieldErrors = const {};
      _error = '';
    });
    try {
      final r = await ref
          .read(docTemplateActionsProvider(widget.template.id).notifier)
          .sendToLawyer(widget.template, need: _need.text, documentType: _type.text);
      if (!mounted) return;
      if (r == null) {
        // Sahifada boshqa amal bajarilmoqda — keyinroq qayta bosiladi.
        setState(() => _busy = false);
        return;
      }
      setState(() {
        _busy = false;
        _sent = r;
      });
    } catch (e) {
      if (!mounted) return;
      if (e is ApiError && (e.isPaymentRequired || e.isConflict)) {
        Navigator.of(context).pop(e);
        return;
      }
      final fields = fieldErrorsOf(e, lang);
      setState(() {
        _busy = false;
        _fieldErrors = fields;
        _error = fields.isNotEmpty || (e is ApiError && e.isAborted) ? '' : errorText(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locked = _busy || _sent != null;
    return FormPage(
      title: l.documentsLawyer,
      icon: AppIcons.duoSupport,
      lead: l.documentsPool,
      busy: _busy,
      done: _sent != null,
      onDone: () => Navigator.of(context).pop(_sent),
      dirty: _need.text.trim().isNotEmpty || _type.text != widget.template.card.title,
      error: _error,
      confirmLabel: _busy ? l.documentsSending : l.documentsLawyerSend,
      confirmIcon: AppIcons.send,
      onConfirm: _send,
      children: [
        if (_editType || _fieldErrors['requested_document_type'] != null)
          // Uzun nom to'liq ko'rinsin (bir qatorda kesilib qolmasin); limit — hisoblagichsiz.
          FormInput(
            controller: _type,
            label: l.documentsTypeLabel,
            required: true,
            minLines: 1,
            maxLines: 3,
            // Bir qatorli qiymat (o'raladi, lekin yangi qator yo'q): "Keyingi" — keyingi maydon.
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            inputFormatters: [LengthLimitingTextInputFormatter(200)],
            enabled: !locked,
            textCapitalization: TextCapitalization.sentences,
            error: _fieldErrors['requested_document_type'],
            onChanged: (_) => setState(() {}),
          )
        else
          _TypeRow(
            label: l.documentsTypeLabel,
            // Ko'rinishi — ilova yozuvida; yuboriladigani — asl nom.
            value: serverText(context, _type.text),
            edit: l.commonEdit,
            onEdit: locked ? null : () => setState(() => _editType = true),
          ),
        FormInput(
          controller: _need,
          label: l.documentsLawyerNeedLabel,
          required: true,
          hint: l.documentsNeedHint,
          // Uzun yo'riqnoma maydon ostida — to'liq o'raladi.
          helper: l.documentsNeedGuide,
          minLines: 5,
          maxLines: 10,
          inputFormatters: [LengthLimitingTextInputFormatter(4000)],
          enabled: !locked,
          textCapitalization: TextCapitalization.sentences,
          error: _needMissing ? l.documentsNeedRequired : _fieldErrors['need'],
          onChanged: (_) => setState(() => _needMissing = false),
        ),
      ],
    );
  }
}

/// "Hujjat turi" — oddiy qator: kichik yorliq, to'liq nom (butun enda,
/// o'raladi, "…" yo'q) va ostida "Tahrirlash" havolasi (bosilsa — maydon).
class _TypeRow extends StatelessWidget {
  const _TypeRow({required this.label, required this.value, required this.edit, required this.onEdit});

  final String label;
  final String value;
  final String edit;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          container: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FormLabel(label),
              const SizedBox(height: 6),
              FitText(
                value,
                minScale: 0.6,
                style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600, height: 1.3),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onEdit,
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 0),
            alignment: AlignmentDirectional.centerStart,
          ),
          child: Text(edit),
        ),
      ],
    );
  }
}

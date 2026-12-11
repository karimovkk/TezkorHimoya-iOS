import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

import '../lawyer_assist_models.dart';
import '../lawyer_assist_providers.dart';
import 'assist_labels.dart';

/// O'z shablonim: yangi yoki tahrir ([editing]). Nomi 2–120, matni 5–2000 belgi; joylar faqat backend
/// ro'yxatidan (`options.variables`) — «Qiymat joyini qo'shish» ularni kursor joyiga qo'yadi. Saqlangan shablon qaytadi.
class TemplateFormPage extends ConsumerStatefulWidget {
  const TemplateFormPage({super.key, required this.language, this.editing});

  final String language;
  final ReplyTemplate? editing;

  @override
  ConsumerState<TemplateFormPage> createState() => _TemplateFormPageState();
}

class _TemplateFormPageState extends ConsumerState<TemplateFormPage> {
  late final _title = TextEditingController(text: widget.editing?.title ?? '');
  late final _body = TextEditingController(text: widget.editing?.body ?? '');
  late String _category = widget.editing?.category ?? 'custom';
  late String _lang = widget.editing?.language ?? widget.language;
  bool _busy = false;
  bool _done = false;
  bool _tried = false;
  String _error = '';
  ReplyTemplate? _saved;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  String get _cleanTitle => _title.text.trim().replaceAll(RegExp(r'\s+'), ' ');

  bool get _dirty =>
      _cleanTitle != (widget.editing?.title ?? '') ||
      _body.text.trim() != (widget.editing?.body.trim() ?? '') ||
      _category != (widget.editing?.category ?? 'custom') ||
      _lang != (widget.editing?.language ?? widget.language);

  List<String> _unknown(List<String> allowed) => {
    for (final m in assistPlaceholder.allMatches(_body.text))
      if (!allowed.contains(m.group(1))) m.group(1)!,
  }.toList();

  Future<void> _insert(List<String> vars) async {
    final l = AppLocalizations.of(context);
    final v = await showSelectSheet<String>(
      context,
      title: l.lawyerAssistTemplateInsert,
      options: [for (final x in vars) SelectOption(value: x, label: AssistLabels.variable(l, x))],
    );
    if (v == null || !mounted) return;
    final token = '{$v}';
    final sel = _body.selection;
    final text = _body.text;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    setState(() {
      _body.value = TextEditingValue(
        text: text.replaceRange(start, end, token),
        selection: TextSelection.collapsed(offset: start + token.length),
      );
    });
  }

  Future<void> _save(List<String> allowed) async {
    setState(() => _tried = true);
    final title = _cleanTitle;
    final body = _body.text.trim();
    if (title.length < 2 || title.length > 120 || body.length < 5 || body.length > 2000) return;
    if (allowed.isNotEmpty && _unknown(allowed).isNotEmpty) return;
    setState(() {
      _busy = true;
      _error = '';
    });
    final api = ref.read(lawyerAssistApiProvider);
    try {
      final edit = widget.editing;
      final saved = edit == null
          ? await api.createTemplate(title: title, body: body, category: _category, language: _lang)
          : await api.updateTemplate(edit.id, title: title, body: body, category: _category, language: _lang);
      if (!mounted) return;
      _saved = saved;
      setState(() {
        _busy = false;
        _done = true;
      });
    } catch (e) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      setState(() {
        _busy = false;
        _error = e is ApiError && e.code == 'variable_unknown'
            ? l.lawyerAssistTemplateErrVariable(AssistLabels.variables(l, _unknown(allowed)))
            : assistErrorText(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final options = ref.watch(replyOptionsProvider).value ?? const ReplyOptions();
    final cats = [...options.categories.where((c) => c != 'custom'), 'custom'];
    if (!cats.contains(_category)) cats.add(_category);
    final title = _cleanTitle;
    final body = _body.text.trim();
    final unknown = options.variables.isEmpty ? const <String>[] : _unknown(options.variables);
    return FormPage(
      title: widget.editing == null ? l.lawyerAssistTemplatesNew : l.lawyerAssistTemplateEditTitle,
      icon: AppIcons.documentAdd,
      lead: l.lawyerAssistTemplateInsertNote,
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(_saved),
      error: _error,
      dirty: _dirty,
      confirmKey: const ValueKey('template-form-save'),
      confirmLabel: l.commonSave,
      onConfirm: () => unawaited(_save(options.variables)),
      children: [
        FormInput(
          key: const ValueKey('template-form-title'),
          label: l.lawyerAssistTemplateName,
          required: true,
          controller: _title,
          hint: l.lawyerAssistTemplateNameHint,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          error: _tried && (title.length < 2 || title.length > 120) ? l.lawyerAssistTemplateErrName : null,
          onChanged: (_) => setState(() {}),
        ),
        FormSelect<String>(
          key: const ValueKey('template-form-category'),
          label: l.lawyerAssistTemplateSection,
          value: _category,
          options: [for (final c in cats) SelectOption(value: c, label: AssistLabels.category(l, c))],
          onChanged: (v) => setState(() => _category = v),
        ),
        FormSelect<String>(
          key: const ValueKey('template-form-language'),
          label: l.lawyerAssistTemplateLanguage,
          value: _lang,
          options: [for (final c in options.languages) SelectOption(value: c, label: AssistLabels.language(l, c))],
          onChanged: (v) => setState(() => _lang = v),
        ),
        FormInput(
          key: const ValueKey('template-form-body'),
          label: l.lawyerAssistTemplateBody,
          required: true,
          controller: _body,
          hint: l.lawyerAssistTemplateBodyHint,
          minLines: 5,
          maxLines: 14,
          maxLength: 2000,
          textCapitalization: TextCapitalization.sentences,
          error: _tried && (body.length < 5 || body.length > 2000)
              ? l.lawyerAssistTemplateErrBody
              : (unknown.isNotEmpty ? l.lawyerAssistTemplateErrVariable(unknown.join(', ')) : null),
          onChanged: (_) => setState(() {}),
        ),
        if (options.variables.isNotEmpty)
          _InsertRow(
            key: const ValueKey('template-form-insert'),
            label: l.lawyerAssistTemplateInsert,
            onTap: () => unawaited(_insert(options.variables)),
          ),
      ],
    );
  }
}

/// «Qiymat joyini qo'shish»: kursor joyiga `{client_name}` kabi joy qo'yadigan qator (≥ 48 pt).
class _InsertRow extends StatelessWidget {
  const _InsertRow({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Icon(AppIcons.addCircle, size: 22, color: cs.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyLarge!.copyWith(color: cs.primary, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

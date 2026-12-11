import 'dart:async';

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

import '../lawyer_assist_models.dart';
import '../lawyer_assist_providers.dart';
import 'assist_labels.dart';
import 'assist_widgets.dart';
import 'template_form_page.dart';

/// Bitta shablon: matni (joylar ilova tilida ajralgan), har joy uchun qiymat maydoni, «Matnni tayyorlash»
/// (`POST /lawyer/ai/templates/render`) → tayyor matn, yetishmagan joylar va xavf izohlari. Tanlash rejimida
/// ([pickFor]) pastdagi tugma matnni chatga qaytaradi, aks holda — nusxa oladi. O'z shablonim — «⋮»: tahrirlash,
/// o'chirish.
class ReplyTemplatePage extends ConsumerStatefulWidget {
  const ReplyTemplatePage({super.key, required this.template, this.pickFor});

  final ReplyTemplate template;
  final AssistContext? pickFor;

  @override
  ConsumerState<ReplyTemplatePage> createState() => _ReplyTemplatePageState();
}

class _ReplyTemplatePageState extends ConsumerState<ReplyTemplatePage> {
  late ReplyTemplate _t = widget.template;
  final _values = <String, TextEditingController>{};
  TemplateRender? _render;
  String _renderedFor = '';
  bool _busy = false;
  String _error = '';

  List<String> get _vars {
    final found = {..._t.variables, for (final m in assistPlaceholder.allMatches(_t.body)) m.group(1)!};
    return found.toList();
  }

  TextEditingController _ctl(String v) => _values.putIfAbsent(v, TextEditingController.new);

  String get _signature => [for (final v in _vars) '$v=${_ctl(v).text.trim()}'].join('|');

  bool get _fresh => _render != null && _renderedFor == _signature;

  @override
  void dispose() {
    for (final c in _values.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _prepare() async {
    final sig = _signature;
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      final r = await ref
          .read(lawyerAssistApiProvider)
          .render(
            key: _t.key,
            language: _t.language,
            context: widget.pickFor,
            variables: {for (final v in _vars) v: _ctl(v).text},
          );
      if (!mounted) return;
      setState(() {
        _render = r;
        _renderedFor = sig;
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = assistErrorText(context, e);
      });
    }
  }

  Future<void> _finish() async {
    final text = _render!.text;
    if (widget.pickFor != null) {
      Navigator.of(context).pop(text);
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) showSnack(context, AppLocalizations.of(context).commonCopied);
  }

  Future<void> _menu() async {
    final l = AppLocalizations.of(context);
    final pick = await showSelectSheet<String>(
      context,
      title: _t.title,
      options: [
        SelectOption(value: 'edit', label: l.lawyerAssistTemplateEditTitle, icon: AppIcons.edit),
        SelectOption(value: 'delete', label: l.lawyerAssistTemplateDelete, icon: AppIcons.delete, destructive: true),
      ],
    );
    if (!mounted || pick == null) return;
    if (pick == 'edit') {
      final saved = await openFormPage<ReplyTemplate>(
        context,
        builder: (_) => TemplateFormPage(language: _t.language, editing: _t),
      );
      if (saved == null || !mounted) return;
      ref.invalidate(replyTemplatesProvider(_t.language));
      setState(() {
        _t = saved;
        _render = null;
      });
      return;
    }
    final ok = await confirmDialog(
      context,
      title: l.lawyerAssistTemplateDelete,
      message: l.lawyerAssistTemplateDeleteText,
      confirmLabel: l.commonDelete,
      danger: true,
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(lawyerAssistApiProvider).deleteTemplate(_t.id);
      ref.invalidate(replyTemplatesProvider(_t.language));
      if (!mounted) return;
      showSnack(context, l.lawyerAssistTemplateDeleted);
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showSnack(context, assistErrorText(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final r = _render;
    final vars = _vars;
    final missing = r == null ? const <String>[] : r.missingVariables;
    return FormPage(
      title: _t.title,
      framed: false,
      busy: _busy,
      error: _error,
      help: false,
      actions: [
        if (_t.custom && _t.id.isNotEmpty)
          IconButton(
            key: const ValueKey('template-menu'),
            tooltip: l.lawyerAssistTemplateEditTitle,
            icon: const Icon(AppIcons.moreVertical),
            onPressed: _busy ? null : () => unawaited(_menu()),
          ),
      ],
      confirmKey: const ValueKey('template-confirm'),
      confirmLabel: !_fresh
          ? l.lawyerAssistTemplatePrepare
          : (widget.pickFor != null ? l.lawyerAssistUseText : l.commonCopy),
      confirmIcon: !_fresh ? AppIcons.sparkle : (widget.pickFor != null ? AppIcons.arrowUpRight : AppIcons.copy),
      onConfirm: _busy ? null : () => unawaited(_fresh ? _finish() : _prepare()),
      children: [
        FormCard(
          title: l.lawyerAssistTemplateText,
          caption: _t.custom ? l.lawyerAssistTemplatesMine : AssistLabels.category(l, _t.category),
          children: [AssistRichText(_t.body)],
        ),
        if (vars.isNotEmpty) ...[
          const SizedBox(height: 12),
          FormCard(
            title: l.lawyerAssistTemplateValues,
            caption: widget.pickFor != null ? l.lawyerAssistTemplateValuesNote : null,
            children: [
              for (final v in vars)
                FormInput(
                  key: ValueKey('template-var-$v'),
                  label: AssistLabels.variable(l, v),
                  controller: _ctl(v),
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                ),
            ],
          ),
        ],
        if (r != null) ...[
          const SizedBox(height: 12),
          FormCard(
            key: const ValueKey('template-result'),
            title: l.lawyerAssistTemplateReady,
            children: [
              Opacity(opacity: _fresh ? 1 : 0.55, child: AssistRichText(r.text)),
              if (missing.isNotEmpty)
                Text(
                  l.lawyerAssistFillIn(AssistLabels.variables(l, missing)),
                  style: theme.textTheme.bodySmall!.copyWith(color: cs.primary, fontWeight: FontWeight.w600),
                ),
              if (r.riskNotes.isNotEmpty) AssistRiskBox(notes: r.riskNotes),
              const AssistNote(),
            ],
          ),
        ],
      ],
    );
  }
}

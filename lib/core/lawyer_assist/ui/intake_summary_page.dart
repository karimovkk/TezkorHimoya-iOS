import 'dart:async';

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

import '../lawyer_assist_providers.dart';
import 'assist_labels.dart';
import 'assist_widgets.dart';

/// Intake xulosasi: ochilishi bilan tayyorlanadi (`…/summary`), matn ko'rinadi. Mijoz bog'langan bo'lsa —
/// «Mijoz papkasiga saqlash» (`save: true`, Fayllarim → mijoz papkasi), aks holda — nusxa.
class IntakeSummaryPage extends ConsumerStatefulWidget {
  const IntakeSummaryPage({super.key, required this.sessionId, required this.language, required this.canSave});

  final String sessionId;
  final String language;
  final bool canSave;

  @override
  ConsumerState<IntakeSummaryPage> createState() => _IntakeSummaryPageState();
}

class _IntakeSummaryPageState extends ConsumerState<IntakeSummaryPage> {
  String _text = '';
  bool _busy = true;
  bool _saved = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load(save: false));
  }

  Future<void> _load({required bool save}) async {
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      final r = await ref
          .read(lawyerAssistApiProvider)
          .intakeSummary(widget.sessionId, language: widget.language, save: save);
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (r.text.isNotEmpty) _text = r.text;
        _saved = _saved || r.saved;
      });
      if (save && r.saved) showSnack(context, AppLocalizations.of(context).lawyerAssistIntakeSaved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = assistErrorText(context, e);
      });
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _text));
    if (mounted) showSnack(context, AppLocalizations.of(context).commonCopied);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final save = widget.canSave && !_saved;
    return FormPage(
      title: l.lawyerAssistIntakeSummary,
      framed: false,
      busy: _busy,
      error: _error,
      help: false,
      confirmKey: const ValueKey('intake-summary-confirm'),
      confirmLabel: _text.isEmpty ? l.commonRetry : (save ? l.lawyerAssistIntakeSaveToFolder : l.commonCopy),
      confirmIcon: _text.isEmpty ? AppIcons.refresh : (save ? AppIcons.folder : AppIcons.copy),
      onConfirm: _busy
          ? null
          : () => unawaited(_text.isEmpty ? _load(save: false) : (save ? _load(save: true) : _copy())),
      actions: [
        if (_text.isNotEmpty && save)
          IconButton(tooltip: l.commonCopy, icon: const Icon(AppIcons.copy), onPressed: () => unawaited(_copy())),
      ],
      children: [
        if (_busy && _text.isEmpty) AssistBusy(text: l.lawyerAssistIntakeSummaryWorking),
        if (_text.isNotEmpty)
          FormCard(
            key: const ValueKey('intake-summary-text'),
            children: [
              SelectableText(_text, style: Theme.of(context).textTheme.bodyMedium!.copyWith(height: 1.45)),
              const AssistNote(),
            ],
          ),
      ],
    );
  }
}

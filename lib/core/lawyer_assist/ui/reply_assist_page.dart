import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/menu_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

import '../lawyer_assist_models.dart';
import '../lawyer_assist_providers.dart';
import 'assist_labels.dart';
import 'assist_widgets.dart';
import 'templates_screen.dart';

/// «AI javob» (MD §1): maqsad, ohang, til va ixtiyoriy ko'rsatma → 3 ta variant (matn, qisqa sabab, xavf
/// izohlari). Bosilgan variant matni qaytadi — chat uni yozish maydoniga qo'yadi; hech narsa o'zi yuborilmaydi.
/// «Shablondan tanlash» — shablonlar sahifasi tanlash rejimida (tayyor matn ham qaytadi).
Future<String?> openReplyAssist(BuildContext context, {required AssistContext about, String instruction = ''}) =>
    openFormPage<String>(
      context,
      builder: (_) => ReplyAssistPage(about: about, instruction: instruction),
    );

class ReplyAssistPage extends ConsumerStatefulWidget {
  const ReplyAssistPage({super.key, required this.about, this.instruction = ''});

  final AssistContext about;

  /// Boshlang'ich ko'rsatma (masalan, javob berilayotgan xabar).
  final String instruction;

  @override
  ConsumerState<ReplyAssistPage> createState() => _ReplyAssistPageState();
}

class _ReplyAssistPageState extends ConsumerState<ReplyAssistPage> {
  late final _note = TextEditingController(text: widget.instruction);
  String _intent = '';
  String _tone = 'formal';
  late String _lang = assistLanguageOf(ref.read(langCodeProvider));
  bool _busy = false;
  String _error = '';
  ReplySuggestions? _result;
  CancelToken? _cancel;

  @override
  void dispose() {
    _cancel?.cancel();
    _note.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final l = AppLocalizations.of(context);
    _cancel?.cancel();
    final cancel = _cancel = CancelToken();
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      final r = await ref
          .read(lawyerAssistApiProvider)
          .suggest(
            context: widget.about,
            intent: _intent,
            tone: _tone,
            language: _lang,
            instruction: _note.text,
            cancel: cancel,
          );
      if (!mounted || cancel != _cancel) return;
      setState(() {
        _result = r;
        _busy = false;
        if (r.items.isEmpty) _error = l.lawyerAssistRecErrSummary;
      });
    } catch (e) {
      if (!mounted || cancel != _cancel) return;
      setState(() {
        _busy = false;
        _error = assistErrorText(context, e);
      });
    }
  }

  Future<void> _templates() async {
    final text = await Navigator.of(
      context,
      rootNavigator: true,
    ).push<String>(MaterialPageRoute(builder: (_) => ReplyTemplatesScreen(pickFor: widget.about)));
    if (text != null && text.trim().isNotEmpty && mounted) Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final options = ref.watch(replyOptionsProvider).value ?? const ReplyOptions();
    final intents = ['', ...options.intents.where((i) => i != 'greeting')];
    final result = _result;
    return FormPage(
      title: l.lawyerAssistReplyTitle,
      icon: AppIcons.sparkle,
      lead: l.lawyerAssistReplyLead,
      framed: false,
      busy: _busy,
      error: _error,
      confirmKey: const ValueKey('reply-assist-get'),
      confirmLabel: result == null ? l.lawyerAssistGet : l.lawyerAssistAgain,
      confirmIcon: AppIcons.sparkle,
      onConfirm: _busy ? null : () => unawaited(_ask()),
      children: [
        FormCard(
          children: [
            FormSelect<String>(
              key: const ValueKey('reply-assist-intent'),
              label: l.lawyerAssistIntent,
              value: _intent,
              options: [for (final i in intents) SelectOption(value: i, label: AssistLabels.intent(l, i))],
              onChanged: (v) => setState(() => _intent = v),
            ),
            FormSelect<String>(
              key: const ValueKey('reply-assist-tone'),
              label: l.lawyerAssistTone,
              value: _tone,
              options: [for (final t in options.tones) SelectOption(value: t, label: AssistLabels.tone(l, t))],
              onChanged: (v) => setState(() => _tone = v),
            ),
            FormSelect<String>(
              key: const ValueKey('reply-assist-language'),
              label: l.lawyerAssistLanguage,
              value: _lang,
              options: [for (final c in options.languages) SelectOption(value: c, label: AssistLabels.language(l, c))],
              onChanged: (v) => setState(() => _lang = v),
            ),
            FormInput(
              key: const ValueKey('reply-assist-instruction'),
              label: l.lawyerAssistInstruction,
              controller: _note,
              hint: l.lawyerAssistInstructionHint,
              minLines: 2,
              maxLines: 5,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
            ),
          ],
        ),
        const SizedBox(height: 12),
        MenuGroup(
          children: [
            MenuTile(
              key: const ValueKey('reply-assist-templates'),
              icon: AppIcons.documentAdd,
              title: l.lawyerAssistFromTemplate,
              subtitle: l.lawyerAssistFromTemplateNote,
              onTap: _busy ? null : _templates,
            ),
          ],
        ),
        if (_busy) AssistBusy(text: l.lawyerAssistWorking),
        if (!_busy && result != null && result.items.isNotEmpty) ...[
          const SizedBox(height: 20),
          for (var i = 0; i < result.items.length; i++)
            FadeSlideIn(
              delay: Duration(milliseconds: 60 * i),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _VariantCard(
                  key: ValueKey('reply-assist-variant-$i'),
                  number: i + 1,
                  item: result.items[i],
                  onUse: () => Navigator.of(context).pop(result.items[i].text),
                ),
              ),
            ),
          const AssistNote(),
        ],
      ],
    );
  }
}

class _VariantCard extends StatelessWidget {
  const _VariantCard({super.key, required this.number, required this.item, required this.onUse});

  final int number;
  final ReplySuggestion item;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final missing = {...item.missingVariables, for (final m in assistPlaceholder.allMatches(item.text)) m.group(1)!};
    return Semantics(
      button: true,
      label: l.lawyerAssistUseText,
      child: AppCard(
        onTap: onUse,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.lawyerAssistVariant(number),
                    style: theme.textTheme.labelLarge!.copyWith(color: cs.primary, fontWeight: FontWeight.w700),
                  ),
                ),
                Icon(AppIcons.arrowUpRight, size: 18, color: cs.primary),
              ],
            ),
            const SizedBox(height: 8),
            AssistRichText(item.text),
            if (item.rationale.isNotEmpty) ...[const SizedBox(height: 8), Text(item.rationale, style: muted)],
            if (missing.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                l.lawyerAssistFillIn(AssistLabels.variables(l, missing)),
                key: const ValueKey('reply-assist-missing'),
                style: muted.copyWith(color: cs.primary, fontWeight: FontWeight.w600),
              ),
            ],
            if (item.riskNotes.isNotEmpty) ...[const SizedBox(height: 10), AssistRiskBox(notes: item.riskNotes)],
          ],
        ),
      ),
    );
  }
}

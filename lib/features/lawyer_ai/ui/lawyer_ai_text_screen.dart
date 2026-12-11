import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/app_select_field.dart';
import 'package:tezkor_himoya_app/core/widgets/app_text_field.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/inline_action.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';
import 'package:tezkor_himoya_app/features/lawyer_ai/data/lawyer_ai_texts.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_chat/answer_blocks.dart';
import 'package:tezkor_himoya_app/features/lawyer_ai/logic/lawyer_ai_text_controller.dart';
import 'package:tezkor_himoya_app/features/lawyer_ai/ui/lawyer_ai_labels.dart';
import 'package:tezkor_himoya_app/features/lawyer_ai/ui/widgets/lawyer_ai_answer_view.dart' show LawyerAiMadeLabel;
import 'package:tezkor_himoya_app/features/lawyer_ai/ui/widgets/lawyer_ai_failure_view.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_chat/ai_chat_reply_frame.dart';
import 'package:tezkor_himoya_app/features/lawyer_ai/ui/widgets/lawyer_ai_share.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_chat/ai_chat_text.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_chat/ai_chat_thinking.dart';

/// "Matn bo'yicha tahlil" (2026-11-23, web `portal/AiAssistant.tsx`): advokat
/// ish materialini (holat, faktlar, hujjat matni) joylaydi, «Tahlil turi»
/// tanlash maydonidan 8 vositadan birini — qisqacha bayon, xronologiya,
/// solishtirish, ziddiyatlar, yetishmayotgan hujjatlar, muddatlar, savollar,
/// javob loyihasi — yoki «Erkin savol»ni tanlaydi va pastdagi bitta tugmani
/// bosadi (2026-12-02, egasi: o'ralgan kapsulalar emas — select). Tugma matn
/// kamida 8 belgi bo'lganda ishlaydi.
///
/// Tepada maxfiylik izohi: telefon, e-pochta, JShShIR va pasport raqamlarini
/// backend AI'ga yuborishdan oldin yashiradi. Javob — TH AI kartasida, "AI
/// tayyorlagan", "Nusxa olish" va "Ulashish"; xato — sababi va bitta amal.
/// Matn faqat xotirada (sahifa yopilsa yo'qoladi).
class LawyerAiTextScreen extends ConsumerStatefulWidget {
  const LawyerAiTextScreen({super.key});

  /// TH AI sahifasidan ochadi (ildiz navigatorida).
  static Future<void> open(BuildContext context) => Navigator.of(
    context,
    rootNavigator: true,
  ).push(MaterialPageRoute<void>(builder: (_) => const LawyerAiTextScreen()));

  @override
  ConsumerState<LawyerAiTextScreen> createState() => _LawyerAiTextScreenState();
}

class _LawyerAiTextScreenState extends ConsumerState<LawyerAiTextScreen> {
  final _text = TextEditingController();
  final _resultKey = GlobalKey();
  DateTime _since = DateTime.now();

  /// Tanlangan tahlil: vosita nomi yoki [_ask] — erkin savol.
  static const _ask = 'ask';
  String _mode = LawyerAiTextTool.summarize.name;

  LawyerAiTextTool? get _tool => _mode == _ask ? null : LawyerAiTextTool.values.byName(_mode);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  LawyerAiTextController get _ctl => ref.read(lawyerAiTextProvider.notifier);

  void _run(LawyerAiTextTool? tool) {
    FocusScope.of(context).unfocus();
    if (!_ctl.run(_text.text, tool: tool)) return;
    setState(() => _since = DateTime.now());
    // Natija joyi ko'rinsin.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _resultKey.currentContext;
      if (!mounted || ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.1,
        duration: motionDurationOf(context, const Duration(milliseconds: 300)),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final s = ref.watch(lawyerAiTextProvider);
    final ready = LawyerAiTextController.ready(_text.text);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4);
    return Scaffold(
      appBar: AppBar(
        actions: const [HelpAction()],
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(l.lawyerAiTextTitle, maxLines: 1)),
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(16, 8, 16, 28 + bottom),
        children: [
          FitText(l.lawyerAiTextLead, style: muted!, minScale: 0.6),
          const SizedBox(height: 14),
          // Maydon nomi ustida — tor ekranda katta matnda kesilmasin.
          FitText(
            l.lawyerAiTextLabel,
            minScale: 0.6,
            style: theme.textTheme.titleSmall!.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          AppTextField(
            controller: _text,
            minLines: 6,
            maxLines: 12,
            maxLength: LawyerAiTextController.maxLength,
            enabled: !s.busy,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
          ),
          if (!ready) ...[
            const SizedBox(height: 6),
            FitText(
              l.lawyerAiTextMin(LawyerAiTextController.minLength),
              minScale: 0.6,
              style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: 10),
          _Privacy(text: l.lawyerAiTextPrivacy),
          const SizedBox(height: 18),
          // Tahlil turi — tanlash maydoni (bosilsa pastdan ro'yxat), ostida bitta asosiy tugma.
          AppSelectField<String>(
            key: const ValueKey('lawyer-ai-text-tool'),
            label: l.lawyerAiTextTools,
            value: _mode,
            fitValue: true,
            searchable: false,
            options: [
              for (final t in LawyerAiTextTool.values) SelectOption(value: t.name, label: LawyerAiLabels.tool(l, t)),
              SelectOption(value: _ask, label: l.lawyerAiTextFree, subtitle: l.lawyerAiTextFreeNote),
            ],
            onChanged: s.busy ? null : (v) => setState(() => _mode = v ?? _mode),
          ),
          const SizedBox(height: 14),
          WideButton(
            key: const ValueKey('lawyer-ai-text-run'),
            label: _mode == _ask ? l.lawyerAiTextAsk : l.lawyerAiTextRun,
            icon: AppIcons.send,
            onPressed: ready && !s.busy ? () => _run(_tool) : null,
          ),
          const SizedBox(height: 20),
          KeyedSubtree(key: _resultKey, child: _result(context, s)),
        ],
      ),
    );
  }

  Widget _result(BuildContext context, LawyerAiTextState s) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (s.busy) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AiChatThinking(
            since: _since,
            name: l.lawyerAiTitle,
            label: l.lawyerAiThinking,
            elapsedLabel: l.lawyerAiElapsed,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: InlineAction(label: l.lawyerAiStop, icon: AppIcons.stop, chevron: false, onPressed: _ctl.stop),
          ),
        ],
      );
    }
    final failure = s.failure;
    if (failure != null) {
      return FadeSlideIn(
        key: ValueKey('fail-${s.tool}'),
        child: LawyerAiFailureView(failure: failure, onRetry: failure.canRetry ? () => _run(s.tool) : null),
      );
    }
    if (s.answer.isEmpty && !s.started) return const SizedBox.shrink();
    final tool = s.tool;
    final head = tool == null ? l.lawyerAiTextAnswer : LawyerAiLabels.tool(l, tool);
    final answer = s.answer;
    return FadeSlideIn(
      key: ValueKey('answer-${s.tool}-${answer.hashCode}'),
      child: AiChatReplyFrame(
        name: l.lawyerAiTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(head, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (answer.isEmpty)
              Text(
                l.lawyerAiEmptyAnswer,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              )
            else ...[
              AiChatText(answer),
              const SizedBox(height: 10),
              const LawyerAiMadeLabel(),
            ],
            const SizedBox(height: 2),
            if (answer.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: l.commonCopy,
                    icon: const Icon(AppIcons.copy, size: 19),
                    onPressed: () => copyLawyerAiText(context, answerPlain(answer)),
                  ),
                  Builder(
                    builder: (anchor) => IconButton(
                      tooltip: l.lawyerAiShare,
                      icon: const Icon(AppIcons.share, size: 19),
                      onPressed: () => shareLawyerAiText(anchor, answerPlain(answer)),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Maxfiylik izohi: qalqon va kulrang matn.
class _Privacy extends StatelessWidget {
  const _Privacy({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(AppIcons.shieldCheck, size: 16, color: cs.primary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FitText(
            text,
            minScale: 0.6,
            style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35),
          ),
        ),
      ],
    );
  }
}

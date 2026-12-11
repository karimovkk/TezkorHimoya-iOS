import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/time_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import '../lawyer_assist_models.dart';
import '../lawyer_assist_providers.dart';
import 'assist_labels.dart';
import 'assist_widgets.dart';
import 'intake_summary_page.dart';

/// «Mijozga savollar» (MD §2): vaziyat (matn yoki mijoz/buyurtma) → TH AI yetishmayotgan faktlarni topib,
/// savollarni birma-bir beradi (javob turi bo'yicha maydon, "nega" izohi). Har javobdan keyin keyingi qadam
/// (`answers_so_far`); yonida — ma'lum faktlar, yetishmayotganlari, diqqat talab qiladigan holatlar, so'raladigan
/// hujjatlar va jarayon. Yetarli bo'lsa — «Xulosa» (mijoz bo'lsa — uning papkasiga saqlash).
class IntakeScreen extends ConsumerStatefulWidget {
  const IntakeScreen({super.key, this.about = const AssistContext(), this.clientName = ''});

  final AssistContext about;
  final String clientName;

  @override
  ConsumerState<IntakeScreen> createState() => _IntakeScreenState();
}

class _IntakeScreenState extends ConsumerState<IntakeScreen> {
  final _case = TextEditingController();
  final _answer = TextEditingController();
  String _area = '';
  IntakeStep? _step;
  final _skipped = <String>[];
  DateTime? _date;
  String? _pick;
  bool _busy = false;
  bool _tried = false;
  String _error = '';
  CancelToken? _cancel;

  late final String _lang = assistLanguageOf(ref.read(langCodeProvider));

  @override
  void dispose() {
    _cancel?.cancel();
    _case.dispose();
    _answer.dispose();
    super.dispose();
  }

  /// Ko'rsatiladigan savol: o'tkazib yuborilmaganlar birinchi.
  IntakeQuestion? get _question {
    final qs = _step?.questions ?? const <IntakeQuestion>[];
    for (final q in qs) {
      if (!_skipped.contains(q.id)) return q;
    }
    return qs.isEmpty ? null : qs.first;
  }

  bool get _needsText => widget.about.isEmpty;

  Future<void> _run({List<IntakeAnswer> answers = const []}) async {
    _cancel?.cancel();
    final cancel = _cancel = CancelToken();
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      final step = await ref
          .read(lawyerAssistApiProvider)
          .intakeNext(
            sessionId: _step?.sessionId ?? '',
            context: widget.about.isEmpty ? null : widget.about,
            caseText: _case.text,
            area: _area,
            language: _lang,
            answers: answers,
            cancel: cancel,
          );
      if (!mounted || cancel != _cancel) return;
      setState(() {
        _step = step;
        _busy = false;
        _answer.clear();
        _date = null;
        _pick = null;
        _tried = false;
        if (_area.isEmpty && step.area.isNotEmpty) _area = step.area;
      });
    } catch (e) {
      if (!mounted || cancel != _cancel) return;
      setState(() {
        _busy = false;
        _error = assistErrorText(context, e);
      });
    }
  }

  String _answerText(IntakeQuestion q) => switch (q.type) {
    IntakeAnswerType.date => _date == null ? '' : formatDate(_date),
    IntakeAnswerType.yesNo || IntakeAnswerType.choice => _pick ?? '',
    _ => _answer.text.trim(),
  };

  void _start() {
    setState(() => _tried = true);
    if (_needsText && _case.text.trim().length < 10) return;
    unawaited(_run());
  }

  void _save(IntakeQuestion q) {
    setState(() => _tried = true);
    final text = _answerText(q);
    if (text.isEmpty) return;
    _skipped.remove(q.id);
    unawaited(
      _run(
        answers: [IntakeAnswer(questionId: q.id, question: q.question, answer: text)],
      ),
    );
  }

  void _skip(IntakeQuestion q) => setState(() {
    _skipped
      ..remove(q.id)
      ..add(q.id);
    _answer.clear();
    _date = null;
    _pick = null;
    _tried = false;
  });

  void _restart() {
    _cancel?.cancel();
    setState(() {
      _step = null;
      _skipped.clear();
      _case.clear();
      _answer.clear();
      _area = '';
      _busy = false;
      _tried = false;
      _error = '';
    });
  }

  Future<void> _summary() async {
    final step = _step;
    if (step == null) return;
    await openFormPage<void>(
      context,
      builder: (_) => IntakeSummaryPage(
        sessionId: step.sessionId,
        language: _lang,
        canSave:
            widget.about.clientId.isNotEmpty || widget.about.orderId.isNotEmpty || widget.about.chatRoomId.isNotEmpty,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final options = ref.watch(intakeOptionsProvider).value ?? const IntakeOptions();
    final step = _step;
    final q = _question;
    if (step == null) {
      final short = _tried && _needsText && _case.text.trim().length < 10;
      return FormPage(
        title: l.lawyerAssistIntakeTitle,
        icon: AppIcons.lightbulb,
        lead: _needsText ? l.lawyerAssistIntakeLead : l.lawyerAssistIntakeLeadContext,
        busy: _busy,
        error: _error,
        dirty: _case.text.trim().isNotEmpty,
        confirmKey: const ValueKey('intake-start'),
        confirmLabel: l.lawyerAssistIntakeStart,
        confirmIcon: AppIcons.sparkle,
        onConfirm: _busy ? null : _start,
        children: [
          if (options.areas.isNotEmpty)
            FormSelect<String>(
              key: const ValueKey('intake-area'),
              label: l.lawyerAssistIntakeArea,
              value: _area,
              options: [
                SelectOption(value: '', label: l.lawyerAssistIntakeAreaAuto),
                for (final a in options.areas) SelectOption(value: a.key, label: serverText(context, a.title)),
              ],
              onChanged: (v) => setState(() => _area = v),
            ),
          FormInput(
            key: const ValueKey('intake-case'),
            label: l.lawyerAssistIntakeCase,
            required: _needsText,
            controller: _case,
            hint: l.lawyerAssistIntakeCaseHint,
            minLines: 4,
            maxLines: 12,
            maxLength: 6000,
            textCapitalization: TextCapitalization.sentences,
            error: short ? l.lawyerAssistIntakeCaseShort : null,
            onChanged: (_) => setState(() {}),
          ),
          if (_busy) AssistBusy(text: l.lawyerAssistIntakeWorking),
        ],
      );
    }

    final answered = step.total <= 0 ? 0.0 : (step.answered / step.total).clamp(0.0, 1.0);
    final areaTitle = step.areaTitle.isNotEmpty
        ? step.areaTitle
        : options.areas.where((a) => a.key == _area).map((a) => a.title).firstOrNull ?? l.lawyerAssistIntakeAreaAuto;
    final confirm = q != null
        ? l.lawyerAssistIntakeSaveAnswer
        : (step.ready || step.answered > 0 ? l.lawyerAssistIntakeSummary : l.lawyerAssistIntakeStart);
    return FormPage(
      title: l.lawyerAssistIntakeTitle,
      framed: false,
      busy: _busy,
      error: _error,
      canLeave: true,
      help: false,
      actions: [
        IconButton(
          key: const ValueKey('intake-restart'),
          tooltip: l.lawyerAssistIntakeRestart,
          icon: const Icon(AppIcons.refresh),
          onPressed: _busy ? null : _restart,
        ),
      ],
      confirmKey: const ValueKey('intake-confirm'),
      confirmLabel: confirm,
      onConfirm: _busy
          ? null
          : (q != null ? () => _save(q) : (step.answered > 0 || step.ready ? () => unawaited(_summary()) : _start)),
      children: [
        FormCard(
          children: [
            if (options.areas.isNotEmpty)
              FormSelect<String>(
                key: const ValueKey('intake-area-step'),
                label: l.lawyerAssistIntakeArea,
                value: _area.isEmpty ? null : _area,
                placeholder: serverText(context, areaTitle),
                options: [
                  for (final a in options.areas) SelectOption(value: a.key, label: serverText(context, a.title)),
                ],
                onChanged: (v) {
                  if (v == _area) return;
                  setState(() => _area = v);
                  unawaited(_run());
                },
              ),
            if (step.total > 0)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.lawyerAssistIntakeProgress(step.answered, step.total),
                    key: const ValueKey('intake-progress'),
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(value: answered, minHeight: 6),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 12),
        FilterSwitcher(
          filterKey: q?.id ?? 'none-${step.answered}',
          child: _busy
              ? AssistBusy(text: l.lawyerAssistIntakeWorking)
              : (q == null
                    ? _DoneCard(ready: step.ready || step.answered > 0)
                    : _QuestionCard(
                        key: ValueKey('intake-question-${q.id}'),
                        number: step.answered + 1,
                        question: q,
                        answer: _answer,
                        date: _date,
                        pick: _pick,
                        error: _tried && _answerText(q).isEmpty,
                        onDate: (d) => setState(() => _date = d),
                        onPick: (v) => setState(() => _pick = v),
                        onChanged: () => setState(() {}),
                        onSkip: (step.questions.length > 1 || step.answered > 0) ? () => _skip(q) : null,
                      )),
        ),
        if (step.ready && q != null) ...[
          const SizedBox(height: 12),
          WideButton(
            key: const ValueKey('intake-summary'),
            label: l.lawyerAssistIntakeSummary,
            icon: AppIcons.document,
            kind: WideButtonKind.tonal,
            onPressed: _busy ? null : () => unawaited(_summary()),
          ),
        ],
        if (step.redFlags.isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoCard(
            key: const ValueKey('intake-flags'),
            title: l.lawyerAssistIntakeFlags,
            child: AssistRiskBox(notes: step.redFlags),
          ),
        ],
        if (step.facts.isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoCard(
            key: const ValueKey('intake-facts'),
            title: l.lawyerAssistIntakeFacts,
            child: _Facts(facts: step.facts),
          ),
        ],
        if (step.missing.isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoCard(
            key: const ValueKey('intake-missing'),
            title: l.lawyerAssistIntakeMissing,
            child: AssistBullets(items: step.missing),
          ),
        ],
        if (step.documents.isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoCard(
            key: const ValueKey('intake-docs'),
            title: l.lawyerAssistIntakeDocs,
            child: AssistBullets(items: step.documents, icon: AppIcons.document),
          ),
        ],
        const SizedBox(height: 14),
        const AssistNote(),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    super.key,
    required this.number,
    required this.question,
    required this.answer,
    required this.date,
    required this.pick,
    required this.error,
    required this.onDate,
    required this.onPick,
    required this.onChanged,
    required this.onSkip,
  });

  final int number;
  final IntakeQuestion question;
  final TextEditingController answer;
  final DateTime? date;
  final String? pick;
  final bool error;
  final ValueChanged<DateTime> onDate;
  final ValueChanged<String> onPick;
  final VoidCallback onChanged;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final q = question;
    final err = error ? l.commonRequired : null;
    final Widget field = switch (q.type) {
      IntakeAnswerType.yesNo || IntakeAnswerType.choice => FormSelect<String>(
        key: const ValueKey('intake-answer-pick'),
        label: l.lawyerAssistIntakeAnswer,
        value: pick,
        placeholder: l.lawyerAssistIntakeAnswerPick,
        error: err,
        options: q.type == IntakeAnswerType.yesNo
            ? [SelectOption(value: l.commonYes, label: l.commonYes), SelectOption(value: l.commonNo, label: l.commonNo)]
            : [for (final c in q.choices) SelectOption(value: c, label: serverText(context, c))],
        onChanged: onPick,
      ),
      IntakeAnswerType.date => FormSelect<String>(
        key: const ValueKey('intake-answer-date'),
        label: l.lawyerAssistIntakeAnswer,
        value: null,
        placeholder: date == null ? l.lawyerAssistIntakeAnswerDate : formatDate(date),
        error: err,
        prefixIcon: AppIcons.calendar,
        options: const [],
        onChanged: null,
      ),
      _ => FormInput(
        key: const ValueKey('intake-answer'),
        label: l.lawyerAssistIntakeAnswer,
        controller: answer,
        hint: q.type == IntakeAnswerType.document ? l.lawyerAssistIntakeAnswerDocs : l.lawyerAssistIntakeAnswerHint,
        keyboardType: q.type == IntakeAnswerType.number ? TextInputType.number : TextInputType.multiline,
        inputFormatters: q.type == IntakeAnswerType.number
            ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]'))]
            : null,
        minLines: q.type == IntakeAnswerType.number ? 1 : 2,
        maxLines: q.type == IntakeAnswerType.number ? 1 : 6,
        maxLength: 1500,
        textCapitalization: TextCapitalization.sentences,
        error: err,
        onChanged: (_) => onChanged(),
      ),
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.lawyerAssistIntakeQuestion(number),
            style: theme.textTheme.labelLarge!.copyWith(color: cs.primary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            serverText(context, q.question),
            key: const ValueKey('intake-question-text'),
            style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700, height: 1.3),
          ),
          if (q.why.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              l.lawyerAssistIntakeWhy(serverText(context, q.why)),
              style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35),
            ),
          ],
          const SizedBox(height: 14),
          if (q.type == IntakeAnswerType.date)
            Stack(
              children: [
                IgnorePointer(child: field),
                Positioned.fill(
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      key: const ValueKey('intake-answer-date-tap'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        final d = await showDateSheet(
                          context,
                          title: l.lawyerAssistIntakeAnswerDate,
                          initial: date ?? DateTime.now(),
                          max: DateTime.now().add(const Duration(days: 3650)),
                          min: DateTime(1950),
                        );
                        if (d != null) onDate(d);
                      },
                    ),
                  ),
                ),
              ],
            )
          else
            field,
          if (onSkip != null) ...[
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: const ValueKey('intake-skip'),
                onPressed: onSkip,
                icon: const Icon(AppIcons.arrowForward, size: 18),
                label: Text(l.lawyerAssistIntakeSkip),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DoneCard extends StatelessWidget {
  const _DoneCard({required this.ready});

  final bool ready;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return AppCard(
      key: const ValueKey('intake-done'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.checkCircle, size: 26, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.lawyerAssistIntakeNoQuestions,
                  style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  l.lawyerAssistIntakeNoQuestionsText,
                  style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeSlideIn(
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    ),
  );
}

class _Facts extends StatelessWidget {
  const _Facts({required this.facts});

  final List<IntakeFact> facts;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < facts.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          Text(serverText(context, facts[i].fact.replaceAll('_', ' ')), style: muted),
          const SizedBox(height: 2),
          Text(serverText(context, facts[i].value), style: theme.textTheme.bodyMedium!.copyWith(height: 1.35)),
          if (facts[i].confidence case final c?)
            Text(
              l.lawyerAssistIntakeSure((c <= 1 ? c * 100 : c).round().clamp(0, 100)),
              style: muted.copyWith(color: cs.primary),
            ),
        ],
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/ai_feedback/ai_feedback.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

/// AI javobi ostidagi baho (2026-12-03 MD §2): "Javob foydali bo'ldimi?" va 👍 / 👎. Bosilsa — sahifa (sabab
/// tanlash qatori va ixtiyoriy izoh), yuborilgach — "Rahmat!" va tanlangan belgi to'ldirilgan; yana bosilsa — bahoni
/// o'zgartirish (backend avvalgisini yangilaydi). [hint] null — chizilmaydi (backend so'ramagan).
class AiFeedbackBar extends ConsumerWidget {
  const AiFeedbackBar({super.key, required this.hint, this.guest, this.onDark = false});

  final AiFeedbackHint? hint;
  final Future<AiFeedbackGuest> Function()? guest;

  /// Tungi (AI) fonda — oq ohanglar.
  final bool onDark;

  /// Baho sahifasi ochilayotgan natijalar (takror bosishdan himoya).
  static final _busy = <String>{};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = hint;
    if (h == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final given = ref.watch(aiFeedbackGivenProvider.select((m) => m[h.key]));
    final muted = onDark ? Colors.white.withValues(alpha: 0.7) : cs.onSurfaceVariant;
    final accent = onDark ? Colors.white : cs.primary;
    Future<void> open(AiVerdict v) async {
      // Ikki marta tez bosilsa (yoki 👍 va 👎 ketma-ket) — sahifa bitta.
      if (_busy.contains(h.key) || ModalRoute.of(context)?.isCurrent == false) return;
      _busy.add(h.key);
      try {
        unawaited(HapticFeedback.selectionClick());
        var initial = given;
        if (initial == null) {
          // Ilova qayta ochilgan bo'lsa ham avvalgi baho (sabab va izoh) yo'qolmasin — faqat bosilganda, bir marta.
          try {
            final g = guest == null ? null : await guest!();
            initial = await ref
                .read(aiFeedbackRepositoryProvider)
                .existing(h, guest: g)
                .timeout(const Duration(seconds: 4));
            if (initial != null) ref.read(aiFeedbackGivenProvider.notifier).put(h, initial);
          } catch (_) {
            initial = null;
          }
          if (!context.mounted) return;
        }
        await showAiFeedbackPage(context, hint: h, verdict: v, guest: guest, initial: initial);
      } finally {
        _busy.remove(h.key);
      }
    }

    Widget thumb(AiVerdict v) {
      final on = given?.verdict == v;
      final icon = switch ((v, on)) {
        (AiVerdict.up, true) => AppIcons.thumbUpFill,
        (AiVerdict.up, false) => AppIcons.thumbUp,
        (AiVerdict.down, true) => AppIcons.thumbDownFill,
        (AiVerdict.down, false) => AppIcons.thumbDown,
      };
      return IconButton(
        key: ValueKey('ai-feedback-${v.wire}-${h.resultId}'),
        tooltip: v == AiVerdict.up ? l.aiFeedbackUp : l.aiFeedbackDown,
        onPressed: () => open(v),
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
          child: Icon(icon, key: ValueKey(icon), size: 20, color: on ? accent : muted),
        ),
      );
    }

    return Semantics(
      container: true,
      child: Row(
        children: [
          Flexible(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Text(
                given != null ? l.aiFeedbackThanks : l.aiFeedbackAsk,
                key: ValueKey(given != null),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: given != null ? accent : muted,
                  fontWeight: given != null ? FontWeight.w600 : null,
                ),
              ),
            ),
          ),
          thumb(AiVerdict.up),
          thumb(AiVerdict.down),
        ],
      ),
    );
  }
}

/// Sabab nomi (`reason_code`).
String aiFeedbackReasonLabel(AppLocalizations l, String code) => switch (code) {
  'helpful' => l.aiFeedbackReasonHelpful,
  'accurate' => l.aiFeedbackReasonAccurate,
  'saved_time' => l.aiFeedbackReasonSavedTime,
  'wrong_info' => l.aiFeedbackReasonWrong,
  'incomplete' => l.aiFeedbackReasonIncomplete,
  'unclear' => l.aiFeedbackReasonUnclear,
  'irrelevant' => l.aiFeedbackReasonIrrelevant,
  'too_slow' => l.aiFeedbackReasonSlow,
  'unsafe' => l.aiFeedbackReasonUnsafe,
  _ => l.aiFeedbackReasonOther,
};

IconData _reasonIcon(String code) => switch (code) {
  'helpful' => AppIcons.thumbUp,
  'accurate' => AppIcons.checkCircle,
  'saved_time' => AppIcons.timer,
  'wrong_info' => AppIcons.warning,
  'incomplete' => AppIcons.hourglassEmpty,
  'unclear' => AppIcons.help,
  'irrelevant' => AppIcons.remove,
  'too_slow' => AppIcons.hourglass,
  'unsafe' => AppIcons.lock,
  _ => AppIcons.edit,
};

/// Baho sahifasi. Natija: true — yuborildi.
Future<bool?> showAiFeedbackPage(
  BuildContext context, {
  required AiFeedbackHint hint,
  required AiVerdict verdict,
  Future<AiFeedbackGuest> Function()? guest,
  AiFeedbackRating? initial,
}) => openFormPage<bool>(
  context,
  builder: (_) => AiFeedbackPage(hint: hint, verdict: verdict, guest: guest, initial: initial),
);

class AiFeedbackPage extends ConsumerStatefulWidget {
  const AiFeedbackPage({super.key, required this.hint, required this.verdict, this.guest, this.initial});

  final AiFeedbackHint hint;
  final AiVerdict verdict;
  final Future<AiFeedbackGuest> Function()? guest;
  final AiFeedbackRating? initial;

  @override
  ConsumerState<AiFeedbackPage> createState() => _AiFeedbackPageState();
}

class _AiFeedbackPageState extends ConsumerState<AiFeedbackPage> {
  late String? _reason = widget.initial?.verdict == widget.verdict ? widget.initial!.reason : null;
  late final _comment = TextEditingController(
    text: widget.initial?.verdict == widget.verdict ? widget.initial!.comment : '',
  );
  bool _busy = false;
  bool _done = false;
  String? _reasonError;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || _done) return;
    final l = AppLocalizations.of(context);
    final reason = _reason;
    if (reason == null) {
      setState(() => _reasonError = l.aiFeedbackReasonPick);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final rating = AiFeedbackRating(verdict: widget.verdict, reason: reason, comment: _comment.text.trim());
    try {
      final guest = widget.guest == null ? null : await widget.guest!();
      await ref.read(aiFeedbackRepositoryProvider).submit(widget.hint, rating, guest: guest);
      ref.read(aiFeedbackGivenProvider.notifier).put(widget.hint, rating);
      if (mounted) setState(() => _done = true);
    } on ApiError catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final up = widget.verdict == AiVerdict.up;
    return FormPage(
      title: l.aiFeedbackTitle,
      // Bosilgan baho belgisi (holat belgilari jadvalida — `state_glyphs`).
      icon: up ? AppIcons.thumbUpFill : AppIcons.thumbDownFill,
      lead: up ? l.aiFeedbackLeadUp : l.aiFeedbackLeadDown,
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(true),
      dirty: _reason != null || _comment.text.trim().isNotEmpty,
      confirmLabel: l.aiFeedbackSend,
      onConfirm: _send,
      children: [
        FormSelect<String>(
          key: const ValueKey('ai-feedback-reason'),
          label: l.aiFeedbackReason,
          placeholder: l.aiFeedbackReasonPick,
          required: true,
          value: _reason,
          error: _reasonError,
          options: [
            for (final c in widget.verdict.reasons)
              SelectOption(value: c, label: aiFeedbackReasonLabel(l, c), icon: _reasonIcon(c)),
          ],
          onChanged: _busy || _done
              ? null
              : (v) => setState(() {
                  _reason = v;
                  _reasonError = null;
                }),
        ),
        FormInput(
          key: const ValueKey('ai-feedback-comment'),
          controller: _comment,
          label: l.aiFeedbackComment,
          hint: l.aiFeedbackCommentHint,
          error: _error,
          enabled: !_busy && !_done,
          maxLines: 4,
          minLines: 2,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [LengthLimitingTextInputFormatter(AiFeedbackRepository.maxComment)],
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

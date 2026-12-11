import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/features/lawyer_ai/data/lawyer_ai_repository.dart';
import 'package:tezkor_himoya_app/features/lawyer_ai/logic/lawyer_ai_state.dart';

/// Javobni baholash sahifasi (2026-11-23, web `CopilotAnswer.tsx` — `Feedback`; 2026-12-02 dan pastki oyna emas —
/// to'liq sahifa, [openFormPage]): 5 yulduz (oltin), "Javob foydali bo'ldi" qatori, ixtiyoriy izoh (500 belgigacha, shaxsiy
/// ma'lumotsiz) va "Yuborish" (yulduz tanlanmaguncha nofaol). Avvalgi baho bo'lsa ([initial]) — o'zgartirish
/// uchun o'sha qiymatlar bilan ochiladi.
///
/// Yuborilayotganda orqaga qaytilmaydi; xato sahifaning o'zida; yozilgan izoh bo'lsa chiqishdan oldin so'raladi.
/// true — yuborildi.
Future<bool> showLawyerAiFeedbackSheet(
  BuildContext context, {
  required Future<void> Function(LawyerAiFeedback feedback) submit,
  LawyerAiFeedback? initial,
}) async {
  final sent = await openFormPage<bool>(
    context,
    builder: (_) => _FeedbackSheet(initial: initial, submit: submit),
  );
  return sent ?? false;
}

class _FeedbackSheet extends StatefulWidget {
  const _FeedbackSheet({required this.initial, required this.submit});

  final LawyerAiFeedback? initial;
  final Future<void> Function(LawyerAiFeedback feedback) submit;

  @override
  State<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<_FeedbackSheet> {
  late int _rating = widget.initial?.rating ?? 0;
  late bool? _useful = widget.initial?.useful;
  late final _comment = TextEditingController(text: widget.initial?.comment ?? '');
  bool _busy = false;
  bool _done = false;
  String _error = '';

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_rating == 0 || _busy || _done) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      await widget.submit(LawyerAiFeedback(rating: _rating, useful: _useful, comment: _comment.text.trim()));
      if (mounted) {
        setState(() {
          _busy = false;
          _done = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      final text = errorText(context, e);
      setState(() {
        _busy = false;
        _error = text.isNotEmpty ? '${l.lawyerAiFeedbackError} $text' : l.lawyerAiFeedbackError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final locked = _busy || _done;
    return FormPage(
      icon: AppIcons.duoStar,
      title: l.lawyerAiFeedbackTitle,
      lead: l.lawyerAiFeedbackLead,
      error: _error,
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(true),
      dirty: _comment.text.trim() != (widget.initial?.comment ?? '').trim(),
      confirmLabel: l.lawyerAiFeedbackSend,
      onConfirm: _rating == 0 ? null : _send,
      caption: _rating == 0 ? l.lawyerAiFeedbackPick : null,
      children: [
        Semantics(
          label: _rating == 0 ? l.lawyerAiFeedbackPick : l.lawyerAiFeedbackStar(_rating),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var n = 1; n <= 5; n++)
                IconButton(
                  tooltip: l.lawyerAiFeedbackStar(n),
                  isSelected: n <= _rating,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  onPressed: locked
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          setState(() => _rating = n);
                        },
                  icon: AnimatedScale(
                    scale: n <= _rating ? 1.12 : 1,
                    duration: motionDurationOf(context, const Duration(milliseconds: 180)),
                    curve: Curves.easeOutBack,
                    child: Icon(
                      n <= _rating ? AppIcons.starFill : AppIcons.star,
                      size: 32,
                      color: n <= _rating ? AppColors.rating(cs) : cs.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
        // "Foydali" — butun qator (yolg'iz kapsula emas); o'chirilsa — backend bahodan o'zi aniqlaydi (null).
        FormSwitch(
          key: const ValueKey('lawyer-ai-feedback-useful'),
          icon: AppIcons.thumbUp,
          label: l.lawyerAiFeedbackUseful,
          value: _useful == true,
          onChanged: locked ? null : (on) => setState(() => _useful = on ? true : null),
        ),
        FormInput(
          controller: _comment,
          label: l.lawyerAiFeedbackComment,
          enabled: !locked,
          minLines: 4,
          maxLines: 8,
          maxLength: lawyerAiFeedbackMax,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

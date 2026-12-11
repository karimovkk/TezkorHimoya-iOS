import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/review_target.dart';
import 'package:tezkor_himoya_app/features/profile/logic/reviews_controller.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/action_error.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/avatar_view.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/motion.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/star_rating.dart';

/// Baholash sahifasini ochadi (2026-12-02 dan pastki oyna emas — to'liq sahifa, [openFormPage]).
/// Natija: true — yuborildi.
Future<bool?> showReviewPage(BuildContext context, {required ReviewTarget target, int initialRating = 5}) =>
    openFormPage<bool>(
      context,
      builder: (_) => ReviewSheet(target: target, initialRating: initialRating),
    );

/// Yakunlangan ishni baholash: tepada mutaxassis kartasi, katta yulduzlar (1-5, standart
/// [initialRating]) va baho nomi, ixtiyoriy izoh. Natija: true — yuborildi.
class ReviewSheet extends ConsumerStatefulWidget {
  const ReviewSheet({super.key, required this.target, this.initialRating = 5});

  final ReviewTarget target;
  final int initialRating;

  @override
  ConsumerState<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<ReviewSheet> {
  final _comment = TextEditingController();
  late int _rating = widget.initialRating.clamp(1, 5);
  bool _busy = false;
  bool _done = false;
  Map<String, String> _serverErrors = const {};

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  String _ratingLabel(AppLocalizations l, int n) => switch (n) {
    1 => l.profileRating1,
    2 => l.profileRating2,
    3 => l.profileRating3,
    4 => l.profileRating4,
    _ => l.profileRating5,
  };

  Future<void> _submit() async {
    if (_busy || _done) return;
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    setState(() {
      _busy = true;
      _serverErrors = const {};
    });
    try {
      await ref.read(reviewsProvider.notifier).submit(widget.target, rating: _rating, comment: _comment.text);
      if (mounted) setState(() => _done = true);
    } on ApiError catch (e) {
      if (!mounted) return;
      final fields = fieldErrorsOf(e, lang);
      setState(() => _serverErrors = fields);
      if (fields['comment'] == null && fields['rating'] == null) {
        showActionError(context, l.profileReviewsSendFailed, e);
      }
    } catch (e) {
      if (mounted) showActionError(context, l.profileReviewsSendFailed, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = widget.target;
    final name = t.lawyerDisplayName.isEmpty ? '—' : t.lawyerDisplayName;
    final locked = _busy || _done;
    return FormPage(
      title: l.profileReviewsModalTitle,
      head: FormHeadCard(
        leading: AvatarView(url: '', name: name, radius: 24),
        title: name,
        subtitle: t.service.isEmpty ? '' : serverText(context, t.service),
      ),
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(true),
      dirty: _comment.text.trim().isNotEmpty,
      confirmLabel: l.commonSend,
      onConfirm: _submit,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              label: l.profileReviewsRatingLabel,
              // 5 yulduz, har birining bosish joyi yulduzdan 1,5 baravar: tor ekranda (320 pt) yulduz kichrayadi
              // (40 → ~34), qator kartadan chiqmaydi, bosish joyi baribir ≥ 48 pt.
              child: LayoutBuilder(
                builder: (context, c) => Center(
                  child: StarRating(
                    value: _rating,
                    size: c.maxWidth.isFinite ? (c.maxWidth / 7.5).clamp(24.0, 40.0) : 40,
                    onChanged: locked ? null : (n) => setState(() => _rating = n),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            AnimatedSwitcher(
              duration: motionOf(context),
              child: Text(
                _ratingLabel(l, _rating),
                key: ValueKey(_rating),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(color: cs.primary),
              ),
            ),
            if (_serverErrors['rating'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _serverErrors['rating']!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
                ),
              ),
          ],
        ),
        FormInput(
          controller: _comment,
          label: l.profileReviewsCommentLabel,
          hint: l.profileReviewsCommentPh,
          enabled: !locked,
          error: _serverErrors['comment'],
          minLines: 4,
          maxLines: 8,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

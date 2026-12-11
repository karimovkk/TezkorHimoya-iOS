import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/doc_viewer/doc_viewer.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/documents/data/models/doc_preview.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_answers.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_errors.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_request_controller.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_request_state.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_stage.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_answers_form.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_feedback.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_field_input.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_fill_banner.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_request_header.dart';

/// Javoblar bosqichi (2026-11-20 — Buyurtma sahifasi uslubida):
///
/// - tepada hujjat nomi va ish kartasi: 4 qadam (birinchisi — hozir), ostida
///   to'ldirilganlik ("4/7 to'ldirildi", qancha majburiy maydon qolgani va ko'k
///   chiziq) hamda "Hujjatni ko'rish" — javoblar bilan to'ldirilgan hujjat
///   (`POST …/preview`) alohida sahifada, asl ko'rinishda ochiladi (bepul
///   ko'rinish — ekran rasmi va yozuvidan himoyalangan; "To'ldirishni davom
///   ettirish" formaga qaytaradi). Avvalgi sahifa ichidagi ochiladigan
///   "Hujjat ko'rinishi" kartasi olib tashlangan;
/// - bo'limlarga ajratilgan anketa;
/// - pastda doim ko'rinib turadigan "Hujjatni yaratish".
///
/// Mahalliy majburiy maydonlar tekshiruvi — yagona to'siq; serverning
/// `missing_required_fields` faqat ogohlantiradi. Tarif cheklovi (402)
/// faqat foydalanuvchi "Hujjatni yaratish"ni bosganda oynada aytiladi.
class DocAnswersPanel extends StatelessWidget {
  const DocAnswersPanel({super.key, required this.requestId, required this.state});

  final String requestId;
  final DocRequestState state;

  // O'z ScaffoldMessenger: panel xabarlari (SnackBar) pastki tugma ustida
  // chiqadi va uni yopib qo'ymaydi.
  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    child: _AnswersView(requestId: requestId, state: state),
  );
}

class _AnswersView extends ConsumerStatefulWidget {
  const _AnswersView({required this.requestId, required this.state});

  final String requestId;
  final DocRequestState state;

  @override
  ConsumerState<_AnswersView> createState() => _AnswersViewState();
}

class _AnswersViewState extends ConsumerState<_AnswersView> {
  bool _touched = false;

  /// Ko'ruvchi ochiq (tez ikki marta bosilsa ikkinchisi ochilmaydi).
  bool _viewing = false;
  Map<String, String> _serverErrors = const {};

  DocRequestController get _notifier => ref.read(docRequestProvider(widget.requestId).notifier);

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    final s = widget.state;
    final missing = missingRequired(s.fields, s.answers);
    if (missing.isNotEmpty) {
      setState(() => _touched = true);
      showSnack(context, l.documentsMissingN(missing.length));
      return;
    }
    final lang = Localizations.localeOf(context).languageCode;
    setState(() => _serverErrors = const {});
    try {
      await _notifier.saveAnswers();
    } catch (e) {
      if (!mounted) return;
      if (isDocPlanGate(e) || (e is ApiError && e.isPaymentRequired)) {
        await showDocPlanGate(context, e, reason: DocPlanReason.answers);
        return;
      }
      final fields = fieldErrorsOf(e, lang);
      if (fields.isNotEmpty) setState(() => _serverErrors = fields);
      showDocError(context, l.documentsAnswersFailed, e);
    }
  }

  /// Javoblar bilan to'ldirilgan hujjat — alohida sahifada, asl ko'rinishda.
  /// Ko'rinish joriy javoblarga mos bo'lsa darhol, aks holda ko'ruvchi uni
  /// so'rab oladi (skelet, xatoda "Qayta urinish").
  Future<void> _openPreview() async {
    if (_viewing) return;
    final l = AppLocalizations.of(context);
    final s = widget.state;
    final notifier = _notifier;
    // `{{field}}` belgilari anketa yorlig'i bilan ko'rsatiladi (formadagidek).
    final labels = {for (final f in s.fields) f.name: serverText(context, docFieldLabel(f))};
    DocSource textOf(DocPreview p) => DocSource.text(p.previewText, labels: labels);
    final fresh = notifier.freshPreview;
    final total = s.fields.length;
    _viewing = true;
    try {
      await openDocViewer(
        context,
        DocViewerArgs(
          title: docRequestTitle(context, s.req),
          subtitle: l.documentsDocPreview,
          // To'lovdan oldingi (bepul) ko'rinish: ekran rasmi, yozuvi va uzatishdan himoyalangan.
          protected: true,
          source: fresh != null ? textOf(fresh) : DocSource.load(() async => textOf(await notifier.loadPreview())),
          banner: DocFillBanner(
            percent: total == 0 ? 100 : (filledCount(s.fields, s.answers) * 100 / total).round(),
            missing: missingRequired(s.fields, s.answers).length,
          ),
          actions: [
            DocViewerAction(
              label: l.documentsFlowContinue,
              icon: AppIcons.editNote,
              primary: true,
              onPressed: (viewer) => Navigator.of(viewer).maybePop(),
            ),
          ],
        ),
      );
    } finally {
      _viewing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = widget.state;
    final total = s.fields.length;
    final known = {for (final f in s.fields) f.name};
    final serverMissing = (s.preview?.missingRequiredFields ?? const [])
        .map((m) => m.key.isNotEmpty ? m.key : m.name)
        .where((k) => k.isNotEmpty && !known.contains(k))
        .toList();
    final saving = s.busy == DocBusy.saving;

    // Ichki Scaffold: tugma `bottomNavigationBar` da — SnackBar uning ustida.
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          DocRequestHeader(
            req: s.req,
            kind: DocCaseKind.fill,
            footer: [
              if (total > 0) _FillProgress(state: s, touched: _touched),
              WideButton(
                label: l.documentsDoneView,
                icon: AppIcons.visibility,
                kind: WideButtonKind.secondary,
                onPressed: _openPreview,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (total == 0)
            StateBar(icon: AppIcons.success, title: '', text: l.documentsNoFields)
          else
            DocAnswersForm(
              // Kalit: ustida qator paydo bo'lsa ham maydonlar holati (fokus) saqlanadi.
              key: const ValueKey('doc-answers-form'),
              fields: s.fields,
              initial: s.answers,
              showMissing: _touched,
              serverErrors: _serverErrors,
              enabled: !saving,
              onChanged: _notifier.setAnswer,
            ),
          if (serverMissing.isNotEmpty) ...[
            const SizedBox(height: 12),
            StateBar(icon: AppIcons.info, title: '', text: l.documentsMissingServer),
          ],
        ],
      ),
      bottomNavigationBar: _BottomBar(
        child: WideButton(
          label: saving ? l.documentsSaving : l.documentsGenerate,
          icon: AppIcons.documentAdd,
          busy: saving,
          onPressed: s.busy == DocBusy.none ? _submit : null,
        ),
      ),
    );
  }
}

/// To'ldirilganlik: "4/7 to'ldirildi", o'ngda qolgan majburiy maydonlar
/// ("Hujjatni yaratish" bosilgandan keyin — qizil) va ko'k chiziq.
class _FillProgress extends StatelessWidget {
  const _FillProgress({required this.state, required this.touched});

  final DocRequestState state;
  final bool touched;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final total = state.fields.length;
    final done = filledCount(state.fields, state.answers);
    final missing = missingRequired(state.fields, state.answers).length;
    final ok = missing == 0;
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Chapda nechtasi to'ldirilgan, o'ngda nechtasi qolgan; sig'masa (tor ekran,
          // katta matn) — ikkinchisi pastki qatorda.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 2,
            children: [
              Text(
                l.documentsFilledOf(done, total),
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                ok ? l.documentsAllFilled : l.documentsRequestLeft(missing),
                style: theme.textTheme.bodySmall?.copyWith(color: !ok && touched ? cs.error : cs.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: total == 0 ? 0 : done / total),
              duration: motionDurationOf(context, const Duration(milliseconds: 420)),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  color: cs.primary,
                  backgroundColor: cs.primary.withValues(alpha: dark ? 0.22 : 0.12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pastki panel: tugma doim ko'rinadi (klaviatura ochilganda ham uning
/// ustida), yorug' temada yumshoq soya bilan ajraladi.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? cs.surfaceContainerLow : cs.surface,
        border: dark ? Border(top: BorderSide(color: cs.outlineVariant)) : null,
        boxShadow: dark
            ? null
            : [BoxShadow(color: cs.shadow.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 10), child: child),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/app_text_field.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/info_capsule.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/documents/data/doc_text.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_realtime_event.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_errors.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_request_controller.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_request_state.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_stage.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_chat_action.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_feedback.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_file_row.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_gate_details.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_gate_pay_card.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_icons.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_link_row.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_request_header.dart';

/// Tayyor hujjat (2026-11-20 — Buyurtma sahifasi uslubida; foydalanuvchi:
/// "«ko'rish» degan tugma… hujjat to'liq original formatda ochilishi kerak"):
///
/// - ish kartasi (hamma qadam o'tilgan), pastida "Hujjatingiz tayyor" qatori,
///   fayl qatori, asosiy tugma
///   "Hujjatni ko'rish" — fayl Bearer bilan olinadi va ilova ichida, asl
///   ko'rinishida ochiladi (avval "Ochish" tizim oynasini ochardi) — va
///   "Ulashish" (saqlash ham shu oynada);
/// - "Boshqa ma'lumotlar bilan yangi hujjat to'ldirish" qatori;
/// - "Advokat tekshiruviga yuborish" — ochiladigan kapsula (forma ichida;
///   to'lov darvozasi — Click/ATMOS kartasi bilan — va natijasi ham shu
///   kapsulada);
/// - advokat ishtirok etgan bo'lsa — "Advokat bilan chat".
class DocDonePanel extends ConsumerStatefulWidget {
  const DocDonePanel({super.key, required this.requestId, required this.state});

  final String requestId;
  final DocRequestState state;

  @override
  ConsumerState<DocDonePanel> createState() => _DocDonePanelState();
}

class _DocDonePanelState extends ConsumerState<DocDonePanel> {
  final _need = TextEditingController();
  final _type = TextEditingController();
  Map<String, String> _fieldErrors = const {};

  /// Fayl ulashish uchun olinmoqda (aylana "Ulashish" tugmasida).
  bool _sharing = false;

  DocRequestController get _notifier => ref.read(docRequestProvider(widget.requestId).notifier);

  @override
  void dispose() {
    _need.dispose();
    _type.dispose();
    super.dispose();
  }

  /// Fayl (Bearer bilan) olinadi, keyin ko'rsatiladi yoki ulashiladi.
  Future<void> _file({required bool share}) async {
    final l = AppLocalizations.of(context);
    setState(() => _sharing = share);
    try {
      final file = await _notifier.fetchFile();
      if (file == null || !mounted) return;
      if (share) {
        await shareDocFile(context, file);
      } else {
        await openDocFile(context, file);
      }
    } catch (e) {
      if (!mounted) return;
      if (e is DocPayFirstException) {
        showSnack(context, l.documentsPayFirst);
      } else if (isDocPlanGate(e)) {
        // Foydalanuvchi o'zi bosgan amal — tarif oynasi shu yerda.
        await showDocPlanGate(context, e, reason: DocPlanReason.file);
      } else {
        showDocError(context, l.documentsFileError, e);
      }
    }
  }

  Future<void> _startNew() async {
    final l = AppLocalizations.of(context);
    try {
      final id = await _notifier.startNew();
      if (id != null && mounted) context.pushReplacement(Routes.documentRequest(id));
    } catch (e) {
      if (!mounted) return;
      if (e is ApiError && e.isPaymentRequired) {
        await showDocPlanGate(context, e, reason: DocPlanReason.fill);
      } else {
        showDocError(context, l.documentsStartError, e);
      }
    }
  }

  Future<void> _sendReview() async {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    setState(() => _fieldErrors = const {});
    final need = _need.text.trim().isEmpty ? l.documentsReviewNeedDefault : _need.text;
    try {
      await _notifier.sendReview(need: need, documentType: _type.text);
    } catch (e) {
      if (!mounted) return;
      final fields = fieldErrorsOf(e, lang);
      if (fields.isNotEmpty) setState(() => _fieldErrors = fields);
      showDocError(context, l.documentsReviewFailed, e);
    }
  }

  Future<void> _check() async {
    final l = AppLocalizations.of(context);
    try {
      await _notifier.refresh();
    } catch (e) {
      if (mounted) showDocError(context, l.documentsStatusFailed, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = widget.state;
    final idle = s.busy == DocBusy.none;
    final fileBusy = s.busy == DocBusy.file;
    final canStartNew = s.req.templateId.isNotEmpty;
    final cf = s.req.contractFile;
    final fileName = cf?.fileName ?? '';
    final ext = fileName.isNotEmpty ? docFileExt(fileName) : extFromMime(cf?.mimeType);
    final lawyerInvolved = s.req.lawyerRequestActive || (s.req.assignedLawyerName ?? '').isNotEmpty || s.reviewSent;
    final stale = s.isStale;

    final view = WideButton(
      label: l.documentsDoneView,
      icon: AppIcons.visibility,
      // Eskirgan (bo'sh) hujjatda asosiy amal — qaytadan to'ldirish.
      kind: stale ? WideButtonKind.secondary : WideButtonKind.primary,
      busy: fileBusy && !_sharing,
      onPressed: idle ? () => _file(share: false) : null,
    );
    final share = WideButton(
      label: l.documentsShare,
      icon: AppIcons.share,
      kind: WideButtonKind.secondary,
      busy: fileBusy && _sharing,
      onPressed: idle ? () => _file(share: true) : null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DocRequestHeader(
          req: s.req,
          kind: DocCaseKind.ready,
          footer: [
            if (!stale) StateBar(icon: AppIcons.documentDone, title: l.documentsReady, text: l.documentsKeptInCabinet),
            if (stale)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StateBar(icon: AppIcons.warning, title: '', text: l.documentsStaleNotice),
                  if (canStartNew) ...[
                    const SizedBox(height: 10),
                    WideButton(
                      label: l.documentsStartNew,
                      icon: AppIcons.documentAdd,
                      busy: s.busy == DocBusy.startNew,
                      onPressed: idle ? _startNew : null,
                    ),
                  ],
                ],
              ),
            DocFileRow(name: fileName.isNotEmpty ? fileName : l.documentsFileGeneric, ext: ext),
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [view, const SizedBox(height: 8), share]),
          ],
        ),
        // Keyingi amallar: yangi hujjat, advokat tekshiruvi va chat — bir xil qatorlar.
        if (canStartNew && !stale) ...[
          const SizedBox(height: 12),
          DocLinkRow(
            icon: AppIcons.documentAdd,
            title: l.documentsStartNew,
            busy: s.busy == DocBusy.startNew,
            onTap: idle ? _startNew : null,
          ),
        ],
        const SizedBox(height: 10),
        _review(context),
        if (lawyerInvolved) ...[
          const SizedBox(height: 10),
          DocLinkRow(
            icon: AppIcons.chat,
            title: l.documentsChatOpen,
            busy: s.busy == DocBusy.chat,
            onTap: idle ? () => openDocRequestChat(context, ref, widget.requestId) : null,
          ),
        ],
      ],
    );
  }

  /// Advokat tekshiruvi: holatga qarab kapsula — izoh, darvoza yoki forma.
  Widget _review(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final s = widget.state;
    final busy = s.busy == DocBusy.review;
    final gate = s.gate;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4);

    if (s.reviewRefused != null) {
      final text = s.reviewRefused!.isNotEmpty
          ? localizeServerText(s.reviewRefused!, lang)
          : l.documentsLawyerPendingLead;
      return InfoCapsule(icon: AppIcons.support, title: l.documentsStepReview, summary: text);
    }
    if (s.reviewSent && gate != null && s.gateOutcome != null) {
      final pooled = s.gateOutcome == DocRealtimeKind.pooled;
      return InfoCapsule(
        icon: pooled ? AppIcons.support : AppIcons.cancel,
        title: pooled ? l.documentsGatePooled : l.documentsCancelledTitle,
        summary: pooled ? l.documentsGatePooledSub : l.documentsCancelledSub,
      );
    }
    if (s.reviewSent && gate != null) {
      // Tekshiruv to'lovi: izoh, sahifalar, Click/ATMOS kartasi (sahifani o'zi
      // ochadi) va so'rov holatini tekshirish. To'langach so'rov advokatlarga o'zi boradi.
      return InfoCapsule(
        icon: AppIcons.wallet,
        title: l.documentsGateTitle,
        summary: gate.amount > 0 ? docGateAmount(gate, lang) : l.documentsGateStatus,
        emphasize: gate.amount > 0,
        initiallyOpen: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.documentsGateSub, style: muted),
            const SizedBox(height: 10),
            DocGateDetails(gate: gate),
            const SizedBox(height: 12),
            DocGatePayCard(
              requestId: widget.requestId,
              gate: gate,
              fallbackProvider: s.req.paymentProvider,
              onChanged: _check,
            ),
            const SizedBox(height: 4),
            AppButton(
              label: l.documentsCheckStatus,
              kind: AppButtonKind.text,
              icon: AppIcons.refresh,
              wrapLabel: true,
              loading: s.busy == DocBusy.refreshing,
              onPressed: s.busy == DocBusy.none ? _check : null,
            ),
          ],
        ),
      );
    }
    if (s.reviewSent) {
      return InfoCapsule(icon: AppIcons.support, title: l.documentsStepReview, summary: l.documentsReviewSent);
    }
    if (!s.req.canSendLawyerRequest) {
      final reason = s.req.lawyerRequestBlockReason.trim();
      return InfoCapsule(
        icon: AppIcons.support,
        title: l.documentsStepReview,
        summary: reason.isNotEmpty ? localizeServerText(reason, lang) : l.documentsLawyerPendingLead,
      );
    }
    return InfoCapsule(
      icon: AppIcons.support,
      title: l.documentsReviewOpen,
      summary: l.documentsReviewOpenSub,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _type,
            label: l.documentsTypeLabel,
            maxLength: 200,
            enabled: !busy,
            errorText: _fieldErrors['requested_document_type'],
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller: _need,
            label: l.documentsReviewNeedLabel,
            hint: l.documentsReviewNeedDefault,
            minLines: 2,
            maxLines: 5,
            maxLength: 4000,
            enabled: !busy,
            textCapitalization: TextCapitalization.sentences,
            errorText: _fieldErrors['need'],
          ),
          const SizedBox(height: 12),
          WideButton(
            label: busy ? l.documentsProcessing : l.documentsReviewSubmit,
            icon: AppIcons.send,
            busy: busy,
            onPressed: s.busy == DocBusy.none ? _sendReview : null,
          ),
        ],
      ),
    );
  }
}

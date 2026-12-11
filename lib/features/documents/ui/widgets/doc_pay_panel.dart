import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/documents/logic/doc_answers.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_errors.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_pay_provider.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_request_controller.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_request_state.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_stage.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_feedback.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_labels.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_link_row.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_request_header.dart';

/// To'lov bosqichi (2026-11-20 — Buyurtma sahifasi uslubida): ish kartasida
/// holat qatori (narx — karta boshida), bitta asosiy tugma "To'lash va yaratish"
/// (Click yoki ATMOS — [docPayProvider]; hech qachon Payme yoki Telegram) va
/// yengil "Holatni tekshirish"; kartadan keyin — "Ma'lumotlarni tahrirlash"
/// (javoblarga qaytish).
///
/// To'lovdan keyin bosqich kutishga o'tadi: to'lov sahifasini u yerdagi
/// Click/ATMOS kartasi o'zi ochadi va holatni backenddan kuzatadi (MOBILE
/// 2026-11-21 §1.2). Avtomatik tasdiqlangan so'rov (`file_ready`) — darhol tayyor.
class DocPayPanel extends ConsumerWidget {
  const DocPayPanel({super.key, required this.requestId, required this.state});

  final String requestId;
  final DocRequestState state;

  Future<void> _pay(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final provider = docPayProvider(ref.read(paymentProvidersProvider).value);
    try {
      // Sahifani kutish bosqichidagi Click/ATMOS kartasi ochadi va kuzatadi.
      await ref.read(docRequestProvider(requestId).notifier).pay(provider);
    } catch (e) {
      if (!context.mounted) return;
      if (isDocPlanGate(e)) {
        // Foydalanuvchi o'zi bosgan amal — tarif oynasi shu yerda.
        await showDocPlanGate(context, e, reason: DocPlanReason.payment);
      } else if (isDocPayUnavailable(e)) {
        // Click/ATMOS hozir ishlamayapti (provayderlar ro'yxati qayta o'qildi).
        showSnack(context, l.documentsPayUnavailable);
      } else {
        // 422/410 provayder xatosi ham — `errorText` (faqat Click yoki ATMOS).
        showDocError(context, l.documentsPayFailed, e);
      }
    }
  }

  Future<void> _check(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(docRequestProvider(requestId).notifier).refresh();
    } catch (e) {
      if (context.mounted) showDocError(context, l.documentsStatusFailed, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // Afzal provayderni oldindan yuklab qo'yamiz.
    ref.watch(paymentProvidersProvider);
    final s = state;
    final price = s.req.price;
    final paying = s.busy == DocBusy.paying;
    final idle = s.busy == DocBusy.none;
    final line = docStateLine(l, DocCaseKind.pay);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DocRequestHeader(
          req: s.req,
          kind: DocCaseKind.pay,
          footer: [
            // Narx ish kartasining boshida (tanga qatori) — bu yerda takrorlanmaydi;
            // bepul bo'lsa (kartada narx yo'q) — "Bepul".
            StateBar(icon: line.icon, title: line.title, text: line.text, time: price > 0 ? '' : l.documentsFree),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WideButton(
                  label: paying ? l.documentsProcessing : l.documentsPay,
                  icon: AppIcons.payments,
                  busy: paying,
                  onPressed: idle ? () => _pay(context, ref) : null,
                ),
                const SizedBox(height: 4),
                AppButton(
                  label: l.documentsCheckStatus,
                  kind: AppButtonKind.text,
                  icon: AppIcons.refresh,
                  wrapLabel: true,
                  loading: s.busy == DocBusy.refreshing,
                  onPressed: idle ? () => _check(context, ref) : null,
                ),
              ],
            ),
          ],
        ),
        if (s.fields.isNotEmpty) ...[
          const SizedBox(height: 12),
          DocLinkRow(
            icon: AppIcons.editNote,
            title: l.documentsBackToAnswers,
            summary: l.documentsFilledOf(filledCount(s.fields, s.answers), s.fields.length),
            onTap: idle ? ref.read(docRequestProvider(requestId).notifier).backToAnswers : null,
          ),
        ],
      ],
    );
  }
}

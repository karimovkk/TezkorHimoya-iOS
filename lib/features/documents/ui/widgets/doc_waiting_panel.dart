import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/payments/click_pay_controller.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/links.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/click_pay_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/info_capsule.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/documents/data/models/doc_payment_gate.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_pay_provider.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_request_controller.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_request_state.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_stage.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_chat_action.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_feedback.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_gate_details.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_gate_pay_card.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_labels.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_plan_footer.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_request_header.dart';

/// Kutish bosqichlari (2026-11-20 — Buyurtma sahifasi uslubida): hujjat
/// tayyorlanmoqda, navbatchi advokat kutilmoqda, advokat ishni oldi, to'lov
/// tasdiqlanmoqda, to'lov darvozasi, darvoza bekor qilindi, so'rov yopilgan.
/// Fondagi tekshiruvda yaratish tarif talab qilsa — kartada qulf va yagona
/// "Tarifni tanlash" ([DocPlanFooter]).
///
/// Har biri — ish kartasining pastida holat qatori (`StateBar`: belgi, nom,
/// izoh) va bitta amal (advokat ishlayotganda — "Advokat bilan chat",
/// qolganida — "Holatni tekshirish"); kartadan keyin — bosqichning o'z
/// bo'limi: to'lovda Click/ATMOS kartasi ([ClickPayCard], [DocGatePayCard])
/// va darvoza to'lovi kapsulasi (summa, sahifalar). 2026-11-21 dan Telegram
/// orqali tasdiqlash va uning holati yo'q. Ranglar — ko'k (jarayon), kulrang
/// (yopilgan), qizil faqat bekor qilingan to'lov.
class DocWaitingPanel extends ConsumerWidget {
  const DocWaitingPanel({super.key, required this.requestId, required this.state});

  final String requestId;
  final DocRequestState state;

  Future<void> _check(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(docRequestProvider(requestId).notifier).refresh();
    } catch (e) {
      if (context.mounted) showDocError(context, l.documentsStatusFailed, e);
    }
  }

  /// To'lov sahifasini ochish — faqat to'lov yozuvi (id) kelmagan, lekin
  /// provayderning ruxsat etilgan hostidagi havola bor bo'lsa ([checkoutUrlOf]).
  Future<void> _openPayment(BuildContext context, String url) async {
    final l = AppLocalizations.of(context);
    final ok = await Links.openPayment(url);
    if (!ok && context.mounted) showSnack(context, l.commonLinkFailed);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final s = state;
    final idle = s.busy == DocBusy.none;
    final notifier = ref.read(docRequestProvider(requestId).notifier);
    // Fondagi tekshiruvda yaratish tarif talab qildi: karta qulf va "Tarifni
    // tanlash" bilan (2-qadam) — "tayyorlanmoqda" deyilmaydi.
    final planBlocked = s.planGate != null && (s.stage == DocStage.generating || s.stage == DocStage.pending);
    final kind = planBlocked ? DocCaseKind.planNeeded : docKindOfStage(s.stage);
    final line = docStateLine(l, kind);
    final bar = StateBar(icon: line.icon, title: line.title, text: line.text, tone: line.tone);

    final refreshing = s.busy == DocBusy.refreshing;
    final onCheck = idle ? () => _check(context, ref) : null;
    final check = WideButton(
      label: l.documentsCheckStatus,
      icon: AppIcons.refresh,
      kind: WideButtonKind.tonal,
      busy: refreshing,
      onPressed: onCheck,
    );
    // Kartada asosiy amal (chat, to'lov sahifasi) bo'lsa — yengilroq tugma.
    final checkLight = AppButton(
      label: l.documentsCheckStatus,
      kind: AppButtonKind.text,
      icon: AppIcons.refresh,
      wrapLabel: true,
      loading: refreshing,
      onPressed: onCheck,
    );
    final constructor = (s.req.constructorAction?.available ?? false)
        ? WideButton(
            label: l.documentsConstructorContinue,
            icon: AppIcons.editNote,
            kind: WideButtonKind.secondary,
            onPressed: idle ? notifier.openConstructor : null,
          )
        : null;
    final stopped = s.pollStopped
        ? StateBar(icon: AppIcons.timer, title: '', text: l.documentsStillPending, tone: StateBarTone.neutral)
        : null;
    final reason = s.req.lawyerRequestBlockReason.trim();
    final why = reason.isEmpty
        ? null
        : StateBar(icon: AppIcons.info, title: '', text: localizeServerText(reason, lang));

    // Amallar bitta ustunda (kartaning pastki joyi).
    Widget actions(List<Widget> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[if (i > 0) const SizedBox(height: 8), items[i]],
      ],
    );

    final (footer, sections) = switch (s.stage) {
      _ when planBlocked => (<Widget>[DocPlanFooter(requestId: requestId, error: s.planGate)], const <Widget>[]),
      DocStage.generating => (<Widget>[bar, ?stopped, check], const <Widget>[]),
      DocStage.lawyerReview => (
        <Widget>[
          bar,
          ?stopped,
          ?why,
          actions([check, ?constructor]),
        ],
        const <Widget>[],
      ),
      DocStage.claimed => (
        <Widget>[
          bar,
          ?stopped,
          ?why,
          actions([DocChatAction(requestId: requestId, busy: s.busy), checkLight, ?constructor]),
        ],
        const <Widget>[],
      ),
      // To'lov darvozasi: Click/ATMOS kartasi (asosiy amal) va "To'lov" kapsulasi.
      DocStage.payGate => (
        <Widget>[bar, checkLight],
        <Widget>[
          DocGatePayCard(
            requestId: requestId,
            gate: s.knownGate,
            fallbackProvider: s.req.paymentProvider,
            onChanged: () => _check(context, ref),
          ),
          _gate(context, lang, s, paying: true),
        ],
      ),
      DocStage.payCancelled => (
        <Widget>[bar, check],
        <Widget>[if (s.knownGate != null) _gate(context, lang, s, paying: false)],
      ),
      DocStage.closed => (
        <Widget>[
          bar,
          // Katalog qobiqdan tashqaridagi yo'l: `go` stekni tozalab yuborardi
          // (orqaga qaytib bo'lmasdi).
          WideButton(
            label: l.documentsBrowse,
            icon: AppIcons.documentAdd,
            kind: WideButtonKind.secondary,
            onPressed: () => context.push(Routes.documents),
          ),
        ],
        const <Widget>[],
      ),
      _ => _pending(context, ref, bar: bar, stopped: stopped, check: check, checkLight: checkLight),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DocRequestHeader(req: s.req, kind: kind, footer: footer),
        for (final w in sections) ...[const SizedBox(height: 12), w],
      ],
    );
  }

  /// To'lov tasdiqlanmoqda ("O'zim to'ldiraman"): Click/ATMOS kartasi
  /// (shartnoma §11 — ochish, kutish, havolani yangilash va chek). Shu
  /// ochilishda yaratilgan to'lov — sahifani karta o'zi ochadi; qayta kirilgan
  /// so'rovda (to'lov id si bor) — havola saqlanmaydi, bosilganda o'sha to'lovga
  /// yangisi so'raladi (§14). Provayder — so'rovdagi (`payment`/`payment_gate`),
  /// bo'lmasa yoqilgani ([docPaymentProviderOf]). To'lov yozuvi yo'q — holat
  /// qatori va tekshiruv (avtomatik tasdiq `file_ready` — o'zgarmagan).
  (List<Widget>, List<Widget>) _pending(
    BuildContext context,
    WidgetRef ref, {
    required Widget bar,
    required Widget? stopped,
    required Widget check,
    required Widget checkLight,
  }) {
    final l = AppLocalizations.of(context);
    final s = state;
    final fresh = s.payment;
    final providers = ref.watch(paymentProvidersProvider).value;
    final reopened = fresh == null && s.stage == DocStage.pending && (s.req.paymentId ?? '').isNotEmpty;
    ClickPayment? pay;
    if (fresh != null && fresh.id.isNotEmpty) {
      // Amalga oshmagan to'lov ham kartada ("Qayta urinish" — o'sha to'lovga yangi havola).
      pay = ClickPayment.fromInfo(fresh, provider: docPaymentProviderOf(fresh.provider, providers));
    } else if (reopened) {
      pay = ClickPayment(
        id: s.req.paymentId!,
        status: PayStatus.of(s.req.paymentStatus ?? ''),
        amount: s.req.price.round(),
        currency: s.req.currency,
        provider: docPaymentProviderOf(s.req.paymentProvider, providers),
        url: null,
      );
    }
    if (pay != null && hostedCheckoutProviders.contains(pay.provider)) {
      return (
        <Widget>[bar, ?stopped],
        <Widget>[
          ClickPayCard(
            args: ClickPayArgs(payment: pay, domainType: clickDomainDocument, domainId: requestId),
            autoOpen: fresh != null,
            onPaid: () => ref.read(docRequestProvider(requestId).notifier).refresh(),
            onRefresh: () => ref.read(docRequestProvider(requestId).notifier).refresh(),
          ),
        ],
      );
    }
    // To'lov yozuvi (id) yo'q, lekin provayder sahifasi havolasi bor — o'sha.
    final provider = docPaymentProviderOf(fresh?.provider ?? s.req.paymentProvider, providers);
    final payUrl = checkoutUrlOf(fresh?.paymentUrl ?? s.req.paymentUrl, provider: provider);
    return (
      <Widget>[
        bar,
        ?stopped,
        if (payUrl != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WideButton(
                label: l.documentsPayOpen,
                icon: AppIcons.openExternal,
                onPressed: () => _openPayment(context, payUrl),
              ),
              const SizedBox(height: 4),
              checkLight,
            ],
          )
        else
          check,
      ],
      const <Widget>[],
    );
  }

  /// Advokat tekshiruvi to'lovi kapsulasi — summa va sahifalar. Darvoza
  /// ma'lum bo'lmasa (so'rov uni qaytarmagan) — so'rov narxi bilan; u ham
  /// bo'lmasa — "summa hali ko'rinmayapti". [paying] — to'lov hali kutilmoqda
  /// (izoh bilan; asosiy amal — to'lov kartasi, shuning uchun kapsula yopiq).
  Widget _gate(BuildContext context, String lang, DocRequestState s, {required bool paying}) {
    final l = AppLocalizations.of(context);
    final known = s.knownGate;
    final shown =
        known ??
        (s.req.price > 0
            ? DocPaymentGate(
                id: '',
                status: 'pending',
                paymentId: s.req.paymentId ?? '',
                amount: s.req.price,
                currency: s.req.currency,
                pageCount: 0,
                includedPages: 0,
                extraPages: 0,
              )
            : null);
    if (shown == null) return StateBar(icon: AppIcons.info, title: '', text: l.documentsGateNoFacts);
    return InfoCapsule(
      icon: AppIcons.wallet,
      title: l.documentsRequestGateRow,
      summary: shown.amount > 0 ? docGateAmount(shown, lang) : l.documentsGateNoFacts,
      emphasize: shown.amount > 0,
      initiallyOpen: !paying,
      child: DocGateDetails(gate: shown, hint: paying ? l.documentsGateRefreshHint : ''),
    );
  }
}

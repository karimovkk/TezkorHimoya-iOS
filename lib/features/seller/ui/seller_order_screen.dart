import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/agent/widgets/client_update_page.dart';
import 'package:tezkor_himoya_app/core/doc_requests/widgets/doc_request_sheet.dart';
import 'package:tezkor_himoya_app/core/doc_requests/widgets/doc_requests_section.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/lawyer_assist/lawyer_assist_providers.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/redirect.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/lawyer_ai_access.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/inline_action.dart';
import 'package:tezkor_himoya_app/core/widgets/activity_journal_screen.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/info_capsule.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/answer_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/checklist_rules.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/order_checklist_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/order_negotiation_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/order_phase.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_order_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/supplemental_options.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/work_sections.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_client_questions.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/case_ai_tools.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/complete_order_sheet.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/order_document_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/order_rules_capsule.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/reassignment_capsule.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_answer_bar.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_order_case.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/order_call_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_case_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_case_line.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_case_skeleton.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_checklist_panel.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_negotiation_panel.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_order_actions.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_order_facts.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_order_hero.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_order_journey.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/client_question.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_order_history.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_order_missing.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_order_payment.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_order_problem.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_order_result.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_order_tiles.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_start_sheet.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/supplemental_sheet.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/work_error_codes.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/order_call_buttons.dart';
import 'package:tezkor_himoya_app/core/widgets/process_sheet.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';

/// Marketplace buyurtmasi, advokat ko'rinishi (`GET /marketplace/me/orders/{id}`)
/// — 2026-11-21, v3 "A": mijozning tasdiqlangan buyurtma sahifasi naqshida,
/// yuqoridan pastga:
///
/// 1. Xizmat nomi va "Buyurtma berildi: …".
/// 2. Ish kartasi ([SellerCaseCard]): "ISH" raqami (bosilsa nusxalanadi,
///    ≥ 48 pt), narx va ko'k qalqon "To'langan — Tezkor Himoya kafolatida",
///    "Mijoz", advokat yo'li (Qabul → Boshlash → Bajarish → Topshirish;
///    halqa — javob yoki topshirish muddati), holat bir marta ([StateBar]:
///    ko'k, 5 daqiqadan kam qolganda va muddat o'tganda qizil) va chat.
/// 3. Natija (topshirilgan bo'lsa, ochiq kapsula).
/// 4. Kapsulalar ([InfoCapsule]): Buyurtma tafsilotlari (PhoneGate), Mijoz
///    savoli, Nazorat ro'yxati (ish jarayonida — ochiq), Buyurtma hujjati
///    ([OrderDocumentSection], xizmat shabloni bo'lsa), To'lov ("Qo'shimcha
///    to'lov so'rash" bilan), Narx kelishuvi (bo'lsa), Ijrochi qoidalari
///    ([OrderRulesSection]), Jarayon tarixi, Qayta biriktirish tarixi
///    ([ReassignmentSection]), "Muammo bormi?" (bekor qilishni so'rash, qaror,
///    bekor qilish). Ko'rinmagan kapsula joy olmaydi.
/// 5. Pastda yopishgan BITTA asosiy amal ([SellerBottomPanel]): javob
///    kutilmoqda — [Rad etish] [Qabul qilish]; to'langan, boshlanmagan —
///    "Ishni boshlash"; jarayonda — "Natijani topshirish" (majburiy bandlar
///    qolsa yoki ish to'xtatilgan bo'lsa nofaol, sababi ustida yozilgan);
///    topshirilgan — tugma yo'q (holat qatorida — mijoz tasdig'i kutilmoqda).
/// 6. Sarlavhada "TH AI" ([WorkAiButton]) — buyurtma konteksti bilan.
/// 7. Buyurtma topilmasa, lekin narx taklifi kelgan bo'lsa — taklif paneli
///    ([SellerOrderMissing]).
///
/// Material dialog yo'q: qabul — pastki oynada tasdiq, rad etish — sabablar
/// oynasi, ishni boshlash, yakunlash, qo'shimcha to'lov, bekor qilish —
/// pastki oynalar. Biznes qoidalari o'zgarmagan (javob — umumiy
/// [answerProvider]: 409, muddat, 403; 403 dan keyin tegishli tugma
/// yashiriladi; 409 da buyurtma qayta o'qiladi). Rad etilgach buyurtma
/// ro'yxatdan chiqsa — "Siz bu buyurtmani rad etdingiz". Yangilash belgisi
/// yo'q — pastga tortib yangilanadi; buyurtma hodisalarida o'zi yangilanadi.
/// Tasdiqlanmagan hisobda hech narsa so'ralmaydi.
///
/// Buyurtma boshqa mutaxassisga o'tdi (2026-11-21, MOBILE §8 —
/// `marketplace.assignment_revoked`, [AnswerState.isRevoked]): javob
/// tugmalari chizilmaydi, ish kartasida "Buyurtma boshqa mutaxassisga o'tdi"
/// va bitta amal — "Yangi" buyurtmalar; sahifa bir marta qayta o'qiladi.
/// Buyurtma endi ko'rinmasa (404) yoki qayta o'qishda 403 bo'lsa — eski
/// ma'lumot va tugmalari qolmaydi: o'rnida shu holat (yoki "topilmadi").
///
/// Web: `components/marketplace/order/OrderDetailPage.tsx` (`view="seller"`).
class SellerOrderScreen extends ConsumerStatefulWidget {
  const SellerOrderScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<SellerOrderScreen> createState() => _SellerOrderScreenState();
}

class _SellerOrderScreenState extends ConsumerState<SellerOrderScreen> {
  bool _refreshing = false;

  /// Qayta o'qishda 403: buyurtma endi bu hisobga ko'rinmaydi (boshqa
  /// mutaxassisga o'tgan) — eski ma'lumot va uning tugmalari ko'rsatilmaydi.
  /// Keyingi muvaffaqiyatli o'qishda olinadi.
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    // Buyurtma qaytarib olindi: sahifa bir marta qayta o'qiladi (backend
    // 403 yoki 404 qaytarishi kutiladi — backend savoli).
    ref.listenManual(answerProvider.select((s) => s.revoked.containsKey(_id)), (was, now) {
      if (now && was != true) unawaited(_refresh(quiet: true));
    });
  }

  /// Sahifadagi katta nom sarlavha ostiga surilib ketdimi (2026-11-27, B4: shunda nom tepa qatorga chiqadi;
  /// avval tepada doim "Buyurtma", ostida katta nom — ikki sarlavha edi).
  final _pastTitle = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _pastTitle.dispose();
    super.dispose();
  }

  /// Server rad etgan amallar (403) — tugmalari yashiriladi: `start`,
  /// `complete`, `supplemental`, `cancel`, `review`.
  final _refused = <String>{};

  String get _id => widget.orderId;

  /// Buyurtma (ish jarayonida — nazorat ro'yxati ham) qayta o'qiladi.
  /// [quiet] — xato xabarsiz (amaldan keyingi yangilash).
  Future<void> _refresh({bool quiet = false}) async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      await ref.read(sellerOrderProvider(_id).notifier).refresh();
      // Qo'shimcha opsiyalar ham qayta so'raladi (avvalgi so'rov o'tmagan bo'lishi mumkin).
      ref.invalidate(sellerSupplementalOptionsProvider(_id));
      if (mounted && _gone) setState(() => _gone = false);
      final o = ref.read(sellerOrderProvider(_id)).value;
      if (o != null && SellerOrderView(o).showChecklist) {
        await ref.read(orderChecklistProvider(_id).notifier).reload();
      }
    } catch (e) {
      // 403: buyurtma endi ko'rinmaydi — eski tugmalar qolmasin (xabar ham shart emas).
      if (e is ApiError && e.isForbidden) {
        if (mounted) setState(() => _gone = true);
        return;
      }
      if (mounted && !quiet) showErrorSnack(context, e);
    } finally {
      _refreshing = false;
    }
  }

  void _refuse(String action) {
    if (mounted) setState(() => _refused.add(action));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final limited = ref.watch(sessionProvider.select((s) => s.sellerLimited));
    // TH AI buyurtma konteksti bilan (yopiq yoki rad etilgan bo'lsa — tugma o'zi chizilmaydi).
    final order = limited || _gone ? null : ref.watch(sellerOrderProvider(_id)).value;
    // Boshqa mutaxassisga o'tgan buyurtma uchun TH AI ham yo'q.
    final moved =
        order != null &&
        ref.watch(answerProvider.select((s) => s.isRevoked(_id, deadline: order.assignmentDeadlineAt)));
    final name = order == null
        ? ''
        : (order.title.isNotEmpty ? serverText(context, order.title) : l.sellerWorkOrderTitle);
    final appBar = AppBar(
      title: name.isEmpty
          ? Text(l.sellerWorkOrderTitle)
          : ValueListenableBuilder<bool>(
              valueListenable: _pastTitle,
              builder: (context, past, _) => AnimatedSwitcher(
                duration: motionDurationOf(context, const Duration(milliseconds: 180)),
                child: past
                    ? _BarTitle(key: const ValueKey('bar-title'), name: name, fallback: l.sellerWorkOrderTitle)
                    : const SizedBox.shrink(key: ValueKey('bar-empty')),
              ),
            ),
      actions: [
        if (order != null && !moved)
          WorkAiButton(route: sellerOrderAiRoute(order, phase: SellerOrderView(order).phase.name)),
        const HelpAction(),
      ],
    );
    if (limited) {
      return Scaffold(
        appBar: appBar,
        body: EmptyView(
          icon: AppIcons.duoLock,
          title: l.sellerV3KitLockOrdersTitle,
          message: l.sellerV3KitLockOrdersText,
          action: WideButton(
            label: l.sellerKitMenuVerify,
            icon: AppIcons.shieldCheck,
            onPressed: () => openRoute(context, Routes.onboarding),
          ),
        ),
      );
    }
    final value = ref.watch(sellerOrderProvider(_id));
    // Natija shu javob muddatiga berilgan bo'lsagina (buyurtma yangi muddat bilan
    // qaytadan javob kutsa — eski natija qo'llanmaydi).
    final due = value.value?.assignmentDeadlineAt;
    final answer = ref.watch(
      answerProvider.select(
        (s) => (
          outcome: s.outcomeOf(_id, deadline: due),
          refusal: s.forbiddenOf(_id, deadline: due),
          revoked: s.isRevoked(_id, deadline: due),
        ),
      ),
    );
    final gone = _gone || value.error is SellerOrderNotFound;
    Widget body;
    Widget? bottom;
    if (answer.revoked && (gone || (value.hasError && !value.hasValue))) {
      // Boshqa mutaxassisga o'tdi va endi ko'rinmaydi — sababi va "Yangi" buyurtmalar.
      body = const _Revoked();
    } else if (gone) {
      // Qayta o'qishda yo'qolgan buyurtma ham (eski qiymat saqlansa ham).
      body = answer.outcome == AnswerOutcome.declined ? const _Declined() : SellerOrderMissing(orderId: _id);
    } else if (value.hasValue) {
      final c = SellerOrderCase.of(value.requireValue);
      body = NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.depth == 0 && n.metrics.axis == Axis.vertical) _pastTitle.value = n.metrics.pixels > 64;
          return false;
        },
        child: _body(context, c, answer.outcome, answer.refusal, revoked: answer.revoked),
      );
      bottom = _bottomBar(context, c, answer.outcome, answer.refusal, revoked: answer.revoked);
    } else if (value.hasError) {
      body = ErrorView(error: value.error, onRetry: () => ref.invalidate(sellerOrderProvider(_id)));
    } else {
      body = const SellerCaseDetailSkeleton();
    }
    return Scaffold(appBar: appBar, body: body, bottomNavigationBar: bottom);
  }

  Widget _body(
    BuildContext context,
    SellerOrderCase c,
    AnswerOutcome? outcome,
    ApiError? refusal, {
    required bool revoked,
  }) {
    final l = AppLocalizations.of(context);
    final v = c.view;
    final o = c.order;
    final session = ref.watch(sessionProvider);
    final list = v.showChecklist ? ref.watch(orderChecklistProvider(o.id)) : null;
    final checklist = list != null && (list.isLoading || list.hasError || list.value != null);
    final negotiation = v.showNegotiation ? ref.watch(orderNegotiationProvider(o.id)).value : null;
    // Opsiya qolmagan xizmatda "Qo'shimcha to'lov" umuman yo'q (2026-12-03, egasi).
    final supplemental =
        v.canRequestSupplemental &&
        !_refused.contains('supplemental') &&
        ref.watch(sellerSupplementalOptionsProvider(o.id)).value == true;
    final questions =
        o.roomId.isNotEmpty &&
        sellerOrderChat(session, v) == 'open' &&
        !closedPhases.contains(v.phase) &&
        lawyerAiEntryOpen(ref);
    final awaiting = c.kind == SellerOrderKind.awaiting;
    final tail = keepTailOf(context);
    final lang = Localizations.localeOf(context).languageCode;
    // 2026-12-02 qayta dizayn (egasi: "to'liq o'zgartirish, joylashuvga qarash kerak, yetim yoki sig'may qolib
    // pastga tushib ketish bo'lmasin"): bosh karta (raqam va sana, nom, narx, mijoz qatori), holat kartasi (sanoq,
    // bog'lanish, chat), "Jarayon", keyin bo'limlar. Alohida narx kartasi va "Himoyalangan chat" kapsulasi yo'q
    // (narx — boshda, chat — tugmalarda).
    // 2026-12-03 (egasi): bosh karta ixcham, "Tezkor Himoya kafolatida" yo'q; to'rtta asosiy bo'lim — 3D belgili
    // kartalar ([SellerOrderTiles]); hamma bo'lim joyida ochilmaydi — pastdan oynada ([InfoCapsuleSheets]).
    // «Mijozdan hujjatlar» oynasida "Hujjat so'rash" yo'q (amal — chatdagi "+" da).
    final docs = DocRequestsSection.visibleFor(ref, o.clientUserId);
    // 2026-12-03 (kechqurun, egasi): amallar — bosh kartadan keyin, kartasiz, oq doira tugmalar ([SellerOrderActions]);
    // oq holat kartasi yo'q ("to'liq olib tashla, alohida tursin tugmalar, background card bo'lmasin umuman").
    // "Qo'shimcha to'lov so'rash" ham shu yerda (To'lov oynasida — faqat holati, takror tugma yo'q).
    final actions = _actions(context, c, session, revoked: revoked, supplemental: supplemental, docs: docs);
    final tiles = <SellerOrderTile>[
      (
        id: 'details',
        art: 'assets/images/order_tiles/details.png',
        icon: AppIcons.document,
        label: l.sellerOrdersRowDetails,
        summary: SellerOrderFacts.summary(context, o),
        content: SellerOrderFacts(order: o),
      ),
      if (docs)
        (
          id: 'documents',
          art: 'assets/images/order_tiles/documents.png',
          icon: AppIcons.upload,
          label: l.docRequestsSectionTitle,
          summary: DocRequestsSection.summaryFor(ref, l, o.clientUserId),
          content: DocRequestsSheetBody(clientUserId: o.clientUserId, clientName: o.clientName),
        ),
      (
        id: 'payment',
        art: 'assets/images/order_tiles/payment.png',
        icon: AppIcons.wallet,
        label: l.sellerOrdersRowPayment,
        summary: SellerOrderPayment.summary(context, o),
        content: SellerOrderPayment(c: c),
      ),
      (
        id: 'history',
        art: 'assets/images/order_tiles/history.png',
        icon: AppIcons.history,
        label: l.sellerOrdersRowHistory,
        summary: SellerOrderHistory.summary(l, c),
        // Pastida — faoliyat jurnalidagi to'liq tarix (2026-12-03 MD §4.3: «Tarix»).
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SellerOrderHistory(c: c),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: InlineAction(
                key: const ValueKey('order-activity-history'),
                icon: AppIcons.history,
                label: l.activityHistoryAll,
                onPressed: () => openObjectHistory(context, type: 'order', id: o.id),
              ),
            ),
          ],
        ),
      ),
    ];
    final sections = <(String, Widget, double)>[
      (
        'hero',
        SellerOrderHero(
          number: o.workId,
          date: o.createdAt,
          title: o.title.isNotEmpty ? serverText(context, o.title) : l.sellerWorkOrderTitle,
          price: o.price > 0 ? formatSom(o.price, lang) : '',
          client: o.clientName,
          // Mijoz kartasi (2026-11-28, egasi; chat sarlavhasidagidek — mijozning foydalanuvchi id'si bilan).
          onClient: o.clientUserId.isEmpty ? null : () => openRoute(context, Routes.sellerClient(o.clientUserId)),
        ),
        12,
      ),
      (
        'case',
        SellerCaseCard(
          c: c,
          detail: true,
          headless: true,
          onExpired: c.kind == SellerOrderKind.awaiting
              ? () {
                  // Javob muddati o'tdi: tugmalar yopiladi, buyurtma qayta o'qiladi.
                  if (mounted) setState(() {});
                  unawaited(_refresh(quiet: true));
                }
              : null,
          footer: (context, left, warn) =>
              _cardFooter(context, c, left, warn, outcome, refusal, session: session, revoked: revoked),
        ),
        0,
      ),
      if (actions.isNotEmpty)
        ('actions', SellerOrderActions(key: const ValueKey('seller-order-actions'), actions: actions), 16),
      ('journey', SellerOrderJourney(title: l.ordersTimelineTitle, steps: SellerOrderJourney.of(l, c)), 12),
      ('tiles', SellerOrderTiles(tiles: tiles), 12),
      if (v.showResult)
        (
          'result',
          InfoCapsule(
            icon: AppIcons.sealCheckFill,
            title: keepTogether(l.sellerWorkResultTitle, tail: tail),
            summary: keepTogether(formatDateTime(o.completedAt), tail: tail),
            child: SellerOrderResult(order: o),
          ),
          10,
        ),
      // Javob kutilayotganda savol holat kartasining o'zida (qaror shu matnga qarab qilinadi) — kapsula takrorlamaydi.
      if (o.note.isNotEmpty && !awaiting)
        (
          'question',
          InfoCapsule(
            icon: AppIcons.chatText,
            title: keepTogether(l.sellerOrdersRowQuestion, tail: tail),
            child: Text(o.note, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45)),
          ),
          10,
        ),
      // TH AI "Mijozga savollar" (MD 2026-11-26 §5): chat ochiq, ish yopilmagan, TH AI rad etmagan.
      if (questions)
        (
          'ai-questions',
          InfoCapsule(
            icon: AppIcons.sparkle,
            title: keepTogether(l.sellerWorkAiQuestionsTitle, tail: tail),
            summary: keepTogether(l.sellerWorkAiQuestionsSummary, tail: tail),
            child: SellerClientQuestions(orderId: o.id, roomId: o.roomId),
          ),
          10,
        ),
      if (checklist)
        (
          'checklist',
          InfoCapsule(
            icon: AppIcons.checklist,
            title: keepTogether(l.sellerWorkChecklistTitle, tail: tail),
            summary: keepTogether(SellerChecklistPanel.summary(l, list.value), tail: tail),
            child: SellerChecklistPanel(view: v),
          ),
          10,
        ),
      ('order-document', OrderDocumentSection(c: c), 0),
      if (negotiation != null)
        (
          'negotiation',
          InfoCapsule(
            icon: AppIcons.coins,
            title: keepTogether(l.sellerWorkNegTitle, tail: tail),
            summary: keepTogether(SellerNegotiationPanel.summary(l, negotiation), tail: tail),
            child: SellerNegotiationPanel(order: o),
          ),
          10,
        ),
      ('rules', OrderRulesSection(orderId: o.id), 0),
      ('reassignments', ReassignmentSection(order: o), 0),
      if (SellerOrderProblem.shows(v, _refused))
        (
          'problem',
          InfoCapsule(
            icon: AppIcons.helpCenter,
            title: keepTogether(l.sellerWorkCancelProblemTitle, tail: tail),
            summary: keepTogether(SellerOrderProblem.summary(l, v, _refused), tail: tail),
            child: SellerOrderProblem(view: v, refused: _refused, onRefused: _refuse),
          ),
          10,
        ),
    ];
    final inset = MediaQuery.paddingOf(context).bottom;
    return RefreshIndicator.adaptive(
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + inset),
        child: DocRequestsWatch(
          clientUserId: o.clientUserId,
          child: InfoCapsuleSheets(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < sections.length; i++)
                  KeyedSubtree(
                    key: ValueKey(sections[i].$1),
                    child: Padding(
                      padding: EdgeInsets.only(bottom: i == sections.length - 1 ? 0 : sections[i].$3),
                      child: FadeSlideIn(
                        delay: Duration(milliseconds: 40 * (i < 6 ? i : 6)),
                        child: sections[i].$2,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Bosh kartadan keyingi holat — faqat vaqt yoki xato muhim bo'lganda, kartasiz (2026-12-03, egasi: oq holat kartasi
  /// "to'liq olib tashla"): javob kutilayotgan buyurtmada — sanoq va mijoz savoli (qaror shunga qarab qilinadi),
  /// boshqa mutaxassisga o'tganda — sababi va bitta havola, mijoz shikoyatidan keyin qayta bajarishda — o'z muddati
  /// bilan, boshqa holatlarda — faqat muddat o'tgan yoki tugayotganda (qizil). Oddiy holat izohi ("Ish jarayonida — …")
  /// va "Bog'landingiz" qatori yo'q: bosqich va muddat «Jarayon»da.
  List<Widget> _cardFooter(
    BuildContext context,
    SellerOrderCase c,
    Duration? left,
    bool warn,
    AnswerOutcome? outcome,
    ApiError? refusal, {
    required SessionState session,
    required bool revoked,
  }) {
    final l = AppLocalizations.of(context);
    final viewer = session.user?.id ?? '';
    final o = c.order;
    final awaiting = c.kind == SellerOrderKind.awaiting;
    final tail = keepTailOf(context);
    // Javob kutayotgan buyurtma boshqa mutaxassisga o'tdi: holat va bitta amal.
    if (awaiting && revoked) {
      return [
        StateBar(
          icon: AppIcons.group,
          title: l.newOrderLiveReassigned,
          text: l.newOrderRevokedText,
          tone: StateBarTone.neutral,
        ),
        WideButton(
          label: l.shellRequests,
          icon: AppIcons.receipt,
          kind: WideButtonKind.secondary,
          onPressed: () => openRoute(context, Routes.sellerRequestsAt(Routes.sectionNew)),
        ),
      ];
    }
    final SellerCaseLine line = awaiting && outcome == AnswerOutcome.forbidden && refusal != null
        ? (
            icon: AppIcons.lock,
            title: workRefusalText(context, refusal, l.sellerWorkOrderForbidden),
            text: '',
            time: '',
            tone: StateBarTone.neutral,
          )
        : sellerCaseLine(
            l,
            c,
            left: left,
            warn: warn,
            outcome: awaiting ? outcome : null,
            canAnswer: canAnswerAssignments(session),
            viewerId: viewer,
          );
    if (!awaiting && !o.rework.required && line.tone != StateBarTone.danger) return const [];
    return [
      StateBar(
        icon: line.icon,
        title: keepTogether(line.title, tail: tail),
        text: keepTogether(line.text, tail: tail),
        time: line.time,
        tone: line.tone,
      ),
      // Javob kutilmoqda: mijoz savoli shu yerda (2 qator, "Batafsil") — qaror uchun kapsula ochish shart emas.
      if (awaiting && o.note.isNotEmpty) _Question(title: l.sellerOrdersRowQuestion, text: o.note),
    ];
  }

  /// Amallar qatori (mumkin bo'lmagani — umuman yo'q): Chat (xabarlar hisobga ochiq va buyurtmada xona
  /// bor — yozish yoki faqat o'qish), Qo'ng'iroq (ruxsat etilgan tur bo'lsa; ikkalasi — tanlov oynasi), Hujjat
  /// so'rash (avvalgi qoida: bo'lim ko'rinadi, ish yopilmagan va javob kutilmayapti), Vazifa qo'shish (Vazifalarim
  /// ochiq hisobda — shu mijoz bilan yangi vazifa formasi; bozor buyurtmasi "Mening ishlarim"dagi ish emas, shuning
  /// uchun ish emas, mijoz bog'lanadi) va Qo'shimcha to'lov so'rash (server ruxsat bersa). Javob kutilayotgan buyurtmada
  /// — faqat chat (bo'lsa); boshqa mutaxassisga o'tgan buyurtmada — hech narsa.
  List<SellerOrderAction> _actions(
    BuildContext context,
    SellerOrderCase c,
    SessionState session, {
    required bool revoked,
    required bool supplemental,
    required bool docs,
  }) {
    final l = AppLocalizations.of(context);
    final o = c.order;
    final v = c.view;
    final awaiting = c.kind == SellerOrderKind.awaiting;
    if (awaiting && revoked) return const [];
    final chat = sellerOrderChat(session, v).isNotEmpty;
    final calls = !awaiting && OrderCallButtons.viewOf(ref, o) == OrderCallView.buttons;
    final request = docs && !closedPhases.contains(v.phase) && !v.showAssignment;
    final tasks =
        !awaiting &&
        !v.resolutionRequired &&
        v.phase != MarketPhase.cancelled &&
        appRedirect(session: session, consentRequired: false, path: Routes.sellerTasks) == null;
    // «Holat xabari» (2026-12-07, MD `kdoc.md` §7): AI tayyorlagan xabar mijoz chatiga — imkoniyat yoqilgan
    // bo'lsa, chatga yozish mumkin (faqat o'qish uchun ochiq chat emas) va ish yopilmagan.
    final update =
        sellerOrderChat(session, v) == 'open' &&
        !awaiting &&
        !closedPhases.contains(v.phase) &&
        ref.watch(clientUpdateOptionsProvider).value != null;
    return [
      if (chat)
        (
          id: 'chat',
          icon: AppIcons.chatText,
          label: l.sellerOrderPageActChat,
          onTap: () => openRoute(context, Routes.sellerChat(o.roomId)),
          custom: null,
        ),
      if (calls)
        (
          id: 'call',
          icon: AppIcons.call,
          label: l.sellerOrderPageActCall,
          onTap: null,
          custom: (circle) => OrderCallButtons(order: o, round: true, circle: circle),
        ),
      if (request)
        (
          id: 'document',
          icon: AppIcons.documentAdd,
          label: l.sellerOrderPageActDocument,
          onTap: () => unawaited(showDocRequestSheet(context, clientUserId: o.clientUserId, clientName: o.clientName)),
          custom: null,
        ),
      if (tasks)
        (id: 'task', icon: AppIcons.checklist, label: l.sellerOrderPageActTask, onTap: () => _addTask(o), custom: null),
      if (update)
        (
          id: 'update',
          icon: AppIcons.send,
          label: l.agentUpdateAction,
          onTap: () => unawaited(showClientUpdatePage(context, orderId: o.id)),
          custom: null,
        ),
      // «Mijozga savollar» (MD `LexGo_Lawyer_AI_Mobile.md` §2, faqat pilot): shu buyurtma bo'yicha.
      if (!awaiting && v.phase != MarketPhase.cancelled && intakeOpen(ref))
        (
          id: 'intake',
          icon: AppIcons.lightbulb,
          label: l.lawyerAssistOrderAction,
          onTap: () => openRoute(context, Routes.assistIntakeFor(order: o.id, name: o.clientName)),
          custom: null,
        ),
      if (supplemental)
        (
          id: 'supplemental',
          icon: AppIcons.handCoins,
          label: l.sellerOrderPageActSupplemental,
          onTap: () => _supplemental(o),
          custom: null,
        ),
    ];
  }

  /// Pastki panel — faqat BITTA asosiy amal (javob, boshlash, topshirish); yo'q bo'lsa — panel ham yo'q
  /// (2026-12-03: chat va qo'ng'iroq — holat kartasidagi amallar qatorida, pastda takrorlanmaydi).
  Widget? _bottomBar(
    BuildContext context,
    SellerOrderCase c,
    AnswerOutcome? outcome,
    ApiError? refusal, {
    required bool revoked,
  }) => _bottom(context, c, outcome, refusal, revoked: revoked);

  /// Pastda yopishgan BITTA asosiy amal (yo'q bo'lsa — null). Qaytarib
  /// olingan buyurtmada javob tugmalari yo'q.
  Widget? _bottom(
    BuildContext context,
    SellerOrderCase c,
    AnswerOutcome? outcome,
    ApiError? refusal, {
    required bool revoked,
  }) {
    final l = AppLocalizations.of(context);
    final v = c.view;
    final o = c.order;
    if (c.kind == SellerOrderKind.awaiting) {
      final deadline = o.assignmentDeadlineAt;
      final over = deadline != null && !deadline.isAfter(DateTime.now().toUtc());
      final can = ref.watch(sessionProvider.select(canAnswerAssignments));
      if (revoked || outcome != null || refusal != null || over || !can) return null;
      return SellerBottomPanel(
        child: SellerAnswerButtons(orderId: o.id, deadline: deadline, onAnswered: _answered),
      );
    }
    // Server boshlashga ruxsat bergan bo'lsa (qo'shimcha to'lov kutilayotgan bo'lsa ham).
    if (v.showStart && !_refused.contains('start')) {
      return SellerBottomPanel(
        child: WideButton(label: l.sellerWorkStartTitle, icon: AppIcons.rocket, onPressed: () => _start(o)),
      );
    }
    if (v.canComplete && !_refused.contains('complete')) {
      final blockers = v.showChecklist ? checklistBlockers(ref.watch(orderChecklistProvider(o.id)).value).length : 0;
      final note = o.workPaused ? l.sellerWorkPausedHint : (blockers > 0 ? l.sellerWorkDeliverLeft(blockers) : '');
      return SellerBottomPanel(
        note: note,
        child: WideButton(
          label: l.sellerOrdersDeliverAction,
          icon: AppIcons.send,
          onPressed: note.isEmpty ? () => _deliver(o) : null,
        ),
      );
    }
    return null;
  }

  /// Javobdan keyin: qisqa xabar va buyurtma qayta o'qiladi (rad etilgani
  /// odatda boshqa ijrochiga o'tadi — sahifa "rad etdingiz" ko'rinishiga o'tadi).
  void _answered(AnswerOutcome outcome) {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final text = switch (outcome) {
      AnswerOutcome.accepted => l.sellerWorkAccepted,
      AnswerOutcome.declined => l.sellerWorkDeclined,
      AnswerOutcome.taken => l.sellerWorkOrderTaken,
      AnswerOutcome.expired => l.sellerWorkOrderExpired,
      AnswerOutcome.forbidden => workRefusalText(
        context,
        ref.read(answerProvider).errors[_id] ?? ApiError(403),
        l.sellerWorkOrderForbidden,
      ),
    };
    showSnack(context, text);
    unawaited(_refresh(quiet: true));
  }

  Future<void> _start(SellerOrder o) async {
    final l = AppLocalizations.of(context);
    // Tasdiq oynasi (matn yo'q) — sudrab yopiladi; so'rov ketayotganda oyna o'zi ushlaydi.
    final r = await showActionSheet<SellerStartOutcome>(context, builder: (_) => SellerStartSheet(order: o));
    if (r == null || !mounted) return;
    if (r.refused) _refuse('start');
    final due = r.due;
    showSnack(context, r.started && due != null ? l.sellerWorkStartDoneDue(formatDateTime(due)) : r.message);
  }

  Future<void> _deliver(SellerOrder o) async {
    final l = AppLocalizations.of(context);
    final done = await showCompleteOrderSheet(context, o, onRefused: () => _refuse('complete'));
    // 2026-11-28 (15-band): "Natija topshirildi" — nishon va "Ajoyib!".
    if (done == true && mounted) {
      await showDoneSheet(context, title: l.sellerWorkCompleteDoneTitle, text: l.sellerWorkCompleteDoneText);
    }
  }

  /// Shu mijoz bilan yangi vazifa — faqat forma (Vazifalarim ro'yxati ochilmaydi): orqaga yoki saqlangach — shu
  /// buyurtmaga qaytiladi (2026-12-03, egasi: "orqaga qaytishni bossam Vazifalarim ichida paydo bo'lyapti").
  Future<void> _addTask(SellerOrder o) async {
    final l = AppLocalizations.of(context);
    final saved = await context.push<Object?>(Routes.sellerTaskNewAt(clientId: o.clientUserId));
    if (saved != null && mounted) showSnack(context, l.tasksCreated);
  }

  void _supplemental(SellerOrder o) => showSupplementalSheet(context, o, onRefused: () => _refuse('supplemental'));
}

/// Javob kutilayotgan buyurtmada holat kartasidagi mijoz savoli: kichik qalin nom va matn (2 qator, "Batafsil").
class _Question extends StatelessWidget {
  const _Question({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        ClientQuestion(text, maxLines: 3),
      ],
    );
  }
}

/// Buyurtma boshqa mutaxassisga o'tdi va endi bu hisobga ko'rinmaydi
/// (`assignment_revoked`, keyin 403/404): sababi va "Yangi" buyurtmalar.
class _Revoked extends StatelessWidget {
  const _Revoked();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EmptyView(
      icon: AppIcons.group,
      title: l.newOrderLiveReassigned,
      message: l.newOrderRevokedText,
      action: WideButton(
        label: l.shellRequests,
        icon: AppIcons.receipt,
        kind: WideButtonKind.secondary,
        onPressed: () => openRoute(context, Routes.sellerRequestsAt(Routes.sectionNew)),
      ),
    );
  }
}

/// Advokat rad etgan buyurtma ro'yxatdan chiqdi (boshqa mutaxassisga beriladi).
class _Declined extends StatelessWidget {
  const _Declined();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EmptyView(
      icon: AppIcons.cancel,
      title: l.sellerOrdersDeclinedTitle,
      message: l.sellerOrdersDeclinedText,
      action: WideButton(
        label: l.shellRequests,
        icon: AppIcons.receipt,
        kind: WideButtonKind.secondary,
        onPressed: () => openRoute(context, Routes.sellerRequestsAt(Routes.sectionNew)),
      ),
    );
  }
}

/// Sarlavha qatoridagi xizmat nomi (sahifadagi katta nom surilib ketgach): 2 qatorgacha; sig'masa (tor ekran,
/// katta matn) — umumiy "Buyurtma" (nom hech qachon kesilmaydi).
class _BarTitle extends StatelessWidget {
  const _BarTitle({super.key, required this.name, required this.fallback});

  final String name;
  final String fallback;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.2);
    // Yetim yo'q (2026-12-03): "… - 1 000 / so'm" emas — oxirgi bo'laklar birga ko'chadi ([keepTogether]).
    final tail = keepTailOf(context);
    return LayoutBuilder(
      builder: (context, c) {
        bool fits(String text) {
          final p = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 2,
          )..layout(maxWidth: c.maxWidth);
          final ok = !p.didExceedMaxLines && p.minIntrinsicWidth <= c.maxWidth;
          p.dispose();
          return ok;
        }

        for (final text in [keepTogether(name, tail: tail), keepTogether(name, tail: false)]) {
          if (fits(text)) return Text(text, maxLines: 2, style: style);
        }
        return Text(fallback, maxLines: 2);
      },
    );
  }
}

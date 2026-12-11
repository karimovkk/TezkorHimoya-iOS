import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/application_card.dart';
import 'package:tezkor_himoya_app/core/widgets/case_card.dart';
import 'package:tezkor_himoya_app/core/widgets/case_countdown.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/seller/logic/work/answer_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/answer_queue.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/doc_pool_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/doc_pool_state.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/work_sections.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/client_question.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/seller_case_header.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_answer_bar.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/work_error_codes.dart';

/// Sanoq matni: `mm:ss`, bir soatdan ko'p bo'lsa — `h:mm:ss` (raqamlar
/// sakramaydi — `tabularFigures`).
String answerClock(Duration left) {
  final total = left.isNegative ? 0 : left.inSeconds;
  final h = total ~/ 3600;
  final mm = ((total % 3600) ~/ 60).toString().padLeft(2, '0');
  final ss = (total % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
}

/// Javob kutayotgan yangi buyurtma kartasi (v3 "A", egasi tasdiqlagan
/// prototip, 2026-11-21) — mijozning "Jarayondagi ishlar" kartasi tilida;
/// bosh sahifadagi "Yangi buyurtmalar"da va Buyurtmalar tabining "Yangi"
/// filtrida bir xil:
///
/// - boshi ([SellerCaseHeader], 2026-11-27): kichik kulrang "ISH #…", xizmat
///   nomi (`serverText`), mijoz va narx bir qatorda;
/// - mijoz savoli ([ClientQuestion]: 2 qator,
///   oxiri so'nadi, "Batafsil" — o'girilmaydi);
/// - holat qatori "Javob bering · mm:ss" ([CaseCountdown]): ko'k, 5 daqiqadan
///   kam qolganda va muddat o'tganda qizil (egasi qarori); izohi manbaga
///   qarab — biriktirish: "Vaqt tugasa, buyurtma boshqa mutaxassisga o'tadi",
///   taklif: "Boshqa mutaxassis ham qabul qilishi mumkin";
/// - [Rad etish] [Qabul qilish] — yagona javob paneli ([SellerAnswerButtons]:
///   buyurtma va taklif sahifalarida ham shu): qabul — pastki oynada tasdiq,
///   rad — sabablar oynasi ([showDeclineSheet]); javob umumiy
///   [answerProvider] orqali — natija hamma joyda bir xil (409, muddat, 403
///   qoidalari o'zgarmagan);
/// - javob bera olmasa (`accept_orders` yopiq) — faqat o'qish: tugmalar yo'q,
///   sababi kulrang qatorda; hujjat so'rovida — bitta "Ishni olish".
///
/// Karta bosilsa — buyurtma (marketplace) yoki taklif sahifasi.
class DecisionCard extends ConsumerWidget {
  const DecisionCard({
    super.key,
    required this.item,
    this.compact = false,
    this.dense = false,
    this.window,
    this.onExpired,
  });

  final AnswerItem item;

  /// Ro'yxatda (Buyurtmalar) — ko'rinish bir xil (savol 2 qatorgacha);
  /// avvalgi chaqiruvlar uchun qoldirilgan.
  final bool compact;

  /// Javob oynasi (avvalgi halqa uchun edi) — yangi kartada halqa yo'q;
  /// avvalgi chaqiruvlar uchun qoldirilgan.
  final Duration? window;

  /// Muddat shu kartada o'tganda (ro'yxatni yangilash uchun).
  final VoidCallback? onExpired;

  /// Buyurtmalar ro'yxati uchun (2026-12-02 dan — ariza kartasi, [ApplicationCard]; egasi namunasi
  /// `design/references/2026-12-02/9.png`): "№ ISH raqami", sana, xizmat nomi, pastda mijoz va narx, o'ngda holat
  /// kapsulasi (javob kutilsa — sanoq, 5 daqiqadan kam qolganda qizil), ostida [Rad etish] [Qabul qilish]. Holatlar
  /// (natija, muddat, faqat o'qish, hujjat) — kartaning pastida. false — bosh sahifadagi to'liq karta.
  final bool dense;

  /// Shu buyurtmaga javob bera oladimi: biriktirish — `canAnswerAssignments`,
  /// taklif — `canAnswerOffers` (rol siyosati ham), hujjat — cheklanmagan.
  static bool canAnswer(SessionState s, AnswerSource source) => switch (source) {
    AnswerSource.assignment => canAnswerAssignments(s),
    AnswerSource.offer => canAnswerOffers(s),
    AnswerSource.document => !s.sellerLimited,
  };

  /// Buyurtmaning ish raqami (`MP-…`) — qaysi manbada bo'lsa.
  static String workIdOf(AnswerItem i) {
    for (final id in [i.order?.workId, i.offer?.workId, i.cabinet?.workId]) {
      if (id != null && id.trim().isNotEmpty) return id.trim();
    }
    return '';
  }

  /// Manba yozuvi (raqam bo'lmasa kartaning chap tepasida).
  static String sourceLabel(AppLocalizations l, AnswerSource s) => switch (s) {
    AnswerSource.assignment => l.sellerKitSourceAssignment,
    AnswerSource.offer => l.sellerKitSourceOffer,
    AnswerSource.document => l.sellerKitSourceDocument,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final id = item.id;
    final canAct = ref.watch(sessionProvider.select((s) => canAnswer(s, item.source)));
    final due = item.deadlineAt;
    final answer = ref.watch(
      answerProvider.select(
        (s) => (outcome: s.outcomeOf(id, deadline: due), refusal: s.forbiddenOf(id, deadline: due)),
      ),
    );
    final docDenied =
        item.source == AnswerSource.document &&
        ref.watch(docPoolProvider.select((v) => v.value?.outcomes[id] == DocClaimOutcome.denied));
    final source = sourceLabel(l, item.source);
    final title = item.title.trim().isNotEmpty ? serverText(context, item.title.trim()) : source;
    final question = item.question.trim();
    Widget state(BuildContext context, Duration? left) => _AnswerState(
      item: item,
      left: left,
      canAct: canAct,
      outcome: answer.outcome ?? item.outcome,
      refusal: answer.refusal,
      docDenied: docDenied,
    );
    final deadline = item.deadlineAt;
    if (dense) {
      return _ApplicationDecision(
        item: item,
        title: title,
        question: question,
        canAct: canAct,
        outcome: answer.outcome ?? item.outcome,
        refusal: answer.refusal,
        docDenied: docDenied,
        onExpired: onExpired,
      );
    }
    return CaseCard(
      onTap: item.source == AnswerSource.document ? null : () => openRoute(context, item.route),
      header: MergeSemantics(
        child: SellerCaseHeader(
          workId: workIdOf(item),
          price: item.amount ?? 0,
          client: item.clientName,
          fallback: source,
          budget: item.budgetText,
          title: title,
        ),
      ),
      title: question.isEmpty ? null : ClientQuestion(question),
      footerGap: 14,
      footer: [
        deadline == null
            ? state(context, null)
            : CaseCountdown(
                until: deadline,
                warnBelow: CaseCountdown.lawyerWarn,
                onExpired: onExpired,
                // Ochilganda o'tib bo'lgan muddat — yangilash so'ralmaydi (ro'yxat
                // qayta qurilganda har karta qayta-qayta so'rov yubormasin).
                skipPastExpiry: true,
                builder: state,
              ),
      ],
    );
  }
}

/// Buyurtmalar ro'yxatidagi yangi buyurtma — ariza kartasi ([ApplicationCard], 2026-12-02, egasi namunasi
/// `design/references/2026-12-02/9.png`): "№ ISH raqami" (nusxalanadi), sana, xizmat nomi, pastda mijoz va narx,
/// o'ngda holat kapsulasi "Javob bering · mm:ss" (5 daqiqadan kam qolganda qizil); ostida mijoz savoli (bir qator,
/// "Batafsil") va [Rad etish] [Qabul qilish]. Javobdan keyin kapsula natijani aytadi, tugmalar o'rnida — kerak
/// bo'lsa bitta kulrang izoh yoki "Buyurtmani ochish". Muddat shu kartada tugasa — kapsula qizil "Javob muddati
/// tugadi" va [onExpired] (ochilganda o'tib bo'lgan muddatda chaqirilmaydi — ro'yxat qayta-qayta so'ralmaydi).
class _ApplicationDecision extends StatefulWidget {
  const _ApplicationDecision({
    required this.item,
    required this.title,
    required this.question,
    required this.canAct,
    required this.outcome,
    required this.refusal,
    required this.docDenied,
    this.onExpired,
  });

  final AnswerItem item;
  final String title;
  final String question;
  final bool canAct;
  final AnswerOutcome? outcome;
  final ApiError? refusal;
  final bool docDenied;
  final VoidCallback? onExpired;

  @override
  State<_ApplicationDecision> createState() => _ApplicationDecisionState();
}

class _ApplicationDecisionState extends State<_ApplicationDecision> {
  void _expired() {
    if (!mounted) return;
    setState(() {});
    widget.onExpired?.call();
  }

  ApplicationStatus _pill(AppLocalizations l, {required bool over}) {
    final item = widget.item;
    ApplicationStatus quiet(String label) => ApplicationStatus(label: label, tone: ApplicationTone.neutral);
    final o = widget.outcome;
    if (o != null) {
      return switch (o) {
        AnswerOutcome.accepted => ApplicationStatus(label: l.sellerWorkAccepted, tone: ApplicationTone.active),
        AnswerOutcome.declined => quiet(l.sellerWorkDeclined),
        AnswerOutcome.taken => quiet(l.sellerWorkPillTaken),
        AnswerOutcome.expired => ApplicationStatus(label: l.sellerWorkRespondOver, tone: ApplicationTone.danger),
        AnswerOutcome.forbidden => quiet(l.sellerWorkPillForbidden),
      };
    }
    if (item.source == AnswerSource.document) {
      return widget.docDenied
          ? quiet(l.sellerWorkPillForbidden)
          : ApplicationStatus(label: l.sellerWorkPillDocument, tone: ApplicationTone.active);
    }
    if (over) return ApplicationStatus(label: l.sellerWorkRespondOver, tone: ApplicationTone.danger);
    if (widget.refusal != null) return quiet(l.sellerWorkPillForbidden);
    final due = item.deadlineAt;
    // `accept_orders` yopiq: faqat o'qish — sanoq kulrang (qizarmaydi).
    if (!widget.canAct) {
      return ApplicationStatus(
        label: l.sellerKitReadOnlyTitle,
        tone: ApplicationTone.neutral,
        until: due,
        onExpired: _expired,
      );
    }
    return ApplicationStatus(
      label: l.sellerKitAnswerNow,
      tone: ApplicationTone.action,
      until: due,
      warnBelow: CaseCountdown.lawyerWarn,
      onExpired: _expired,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final item = widget.item;
    final lang = Localizations.localeOf(context).languageCode;
    final amount = item.amount ?? 0;
    final money = amount > 0 ? formatSom(amount, lang) : item.budgetText.trim();
    final client = item.clientName.trim();
    final due = item.deadlineAt;
    final over = due != null && !due.isAfter(DateTime.now().toUtc());
    final question = widget.question;
    final state = _AnswerState(
      item: item,
      left: over ? Duration.zero : null,
      canAct: widget.canAct,
      outcome: widget.outcome,
      refusal: widget.refusal,
      docDenied: widget.docDenied,
      application: true,
      gapAbove: question.isNotEmpty,
    );
    return ApplicationCard(
      number: DecisionCard.workIdOf(item),
      title: widget.title,
      date: item.createdAt,
      leadIcon: client.isNotEmpty ? AppIcons.person : AppIcons.coins,
      leadText: client,
      leadExtra: money,
      status: _pill(l, over: over),
      onTap: item.source == AnswerSource.document ? null : () => openRoute(context, item.route),
      footer: question.isEmpty && state.quietInList
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Savol bir qatorda (oxiri so'nadi, "Batafsil" — to'liq; mijozning so'zlari o'girilmaydi).
                if (question.isNotEmpty) ClientQuestion(question, maxLines: 1),
                state,
              ],
            ),
    );
  }
}

/// Holat qatori va amallar (natija, muddat, ruxsat, faqat o'qish, javob).
/// Holat almashsa (javob berildi, muddat tugadi) — silliq o'tish; har
/// soniyadagi vaqt yangilanishi o'tish emas (kalit — holat turi).
class _AnswerState extends StatelessWidget {
  const _AnswerState({
    required this.item,
    required this.left,
    required this.canAct,
    required this.outcome,
    required this.refusal,
    required this.docDenied,
    this.application = false,
    this.gapAbove = false,
  });

  /// Ariza kartasida (Buyurtmalar ro'yxati): holat — kartaning kapsulasida, bu yerda faqat amal yoki bitta
  /// kulrang izoh.
  final bool application;

  /// Ariza kartasida ustida mijoz savoli bor — qatorlardan oldin 12 pt.
  final bool gapAbove;

  final AnswerItem item;

  /// Qolgan vaqt; null — muddatsiz.
  final Duration? left;
  final bool canAct;
  final AnswerOutcome? outcome;
  final ApiError? refusal;
  final bool docDenied;

  bool get _over => left != null && left == Duration.zero;

  /// Ariza kartasida aytadigani yo'q (natija kapsulada, izoh kerak emas): boshqa ijrochi oldi, biriktirish rad
  /// etildi, sababsiz ruxsat yo'q.
  bool get quietInList => switch (outcome) {
    AnswerOutcome.taken => true,
    AnswerOutcome.declined => item.source == AnswerSource.assignment,
    AnswerOutcome.forbidden => refusal == null,
    _ => false,
  };

  /// Holat turi (o'tish animatsiyasi kaliti).
  String get _stateKey {
    final o = outcome;
    if (o != null) return 'outcome-${o.name}';
    if (item.source == AnswerSource.document) return 'doc-$docDenied';
    if (_over) return 'over';
    if (refusal != null) return 'refused';
    return canAct ? 'answer' : 'read-only';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final body = KeyedSubtree(
      key: ValueKey(_stateKey),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _rows(context, l)),
    );
    // "Harakatni kamaytirish"da — darhol, o'tishsiz (0 davomiylikdagi AnimatedSize
    // o'z joylashuvi ichida qayta belgilanadi — Flutter xatosi).
    if (reduceMotionOf(context)) return body;
    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(duration: const Duration(milliseconds: 220), child: body),
    );
  }

  List<Widget> _rows(BuildContext context, AppLocalizations l) {
    if (application) {
      final rows = _listRows(context, l);
      return [if (gapAbove && rows.isNotEmpty) const SizedBox(height: 12), ...rows];
    }
    final time = left == null ? '' : answerClock(left!);
    final o = outcome;
    if (o != null) return _outcome(context, l, o);
    if (item.source == AnswerSource.document) {
      return [
        StateBar(icon: AppIcons.group, title: '', text: l.sellerKitDocHint, tone: StateBarTone.info),
        if (canAct && !docDenied) ...[const SizedBox(height: 14), _ClaimButton(item: item)],
        if (docDenied) ...[
          const SizedBox(height: 8),
          StateBar(icon: AppIcons.lock, title: l.sellerWorkOrderForbidden, tone: StateBarTone.neutral),
        ],
      ];
    }
    if (_over) {
      return [
        StateBar(
          icon: AppIcons.timer,
          title: l.sellerWorkRespondOver,
          text: l.sellerKitAnswerOverText,
          tone: StateBarTone.danger,
        ),
      ];
    }
    final e = refusal;
    if (e != null) {
      return [
        StateBar(
          icon: AppIcons.lock,
          title: workRefusalText(context, e, l.sellerWorkOrderForbidden),
          tone: StateBarTone.neutral,
        ),
      ];
    }
    if (!canAct) {
      // `accept_orders` yopiq: karta o'qish uchun, sanoq kulrang.
      return [
        StateBar(
          icon: AppIcons.pauseCircle,
          title: l.sellerKitReadOnlyTitle,
          text: l.sellerKitReadOnlyText,
          time: time,
          tone: StateBarTone.neutral,
        ),
      ];
    }
    // 2026-11-27 (B1): taymer — bir qatorli ixcham bar, nima bo'lishi — ostida kulrang izoh.
    final theme = Theme.of(context);
    return [
      StateBar(
        icon: AppIcons.timer,
        title: l.sellerKitAnswerNow,
        time: time,
        tone: left == null ? StateBarTone.info : CaseCountdown.toneOf(context),
      ),
      const SizedBox(height: 6),
      Text(
        item.source == AnswerSource.assignment ? l.sellerOrdersAnswerAssignHint : l.sellerOrdersAnswerOfferHint,
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.35),
      ),
      const SizedBox(height: 12),
      SellerAnswerButtons(
        orderId: item.id,
        offer: item.source == AnswerSource.offer,
        deadline: item.deadlineAt,
        height: 48,
        onAnswered: (o) => _notify(context, o),
      ),
    ];
  }

  /// Ariza kartasidagi qatorlar: javob kutilganda — [Rad etish] [Qabul qilish]; qolganida — bitta kulrang izoh
  /// (holat nomi kapsulada), qabul qilingan biriktirishda — "Buyurtmani ochish", hujjat so'rovida — "Ishni olish".
  List<Widget> _listRows(BuildContext context, AppLocalizations l) {
    final theme = Theme.of(context);
    Widget note(String text) =>
        Text(text, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.35));
    if (quietInList) return const [];
    final o = outcome;
    if (o != null) {
      final e = refusal;
      return switch (o) {
        AnswerOutcome.accepted when item.source == AnswerSource.assignment => [
          WideButton(
            label: l.sellerWorkOpenOrder,
            icon: AppIcons.arrowForward,
            kind: WideButtonKind.tonal,
            height: 48,
            onPressed: () => openRoute(context, Routes.sellerOrder(item.id)),
          ),
        ],
        AnswerOutcome.accepted => [note(l.sellerWorkAcceptedText)],
        AnswerOutcome.declined => [note(l.sellerWorkDeclinedText)],
        AnswerOutcome.expired => [note(l.sellerWorkOrderExpired)],
        AnswerOutcome.forbidden when e != null => [note(workRefusalText(context, e, l.sellerWorkOrderForbidden))],
        _ => const [],
      };
    }
    if (item.source == AnswerSource.document) {
      return [
        note(l.sellerKitDocHint),
        if (canAct && !docDenied) ...[const SizedBox(height: 12), _ClaimButton(item: item)],
      ];
    }
    if (_over) return [note(l.sellerKitAnswerOverText)];
    final e = refusal;
    if (e != null) return [note(workRefusalText(context, e, l.sellerWorkOrderForbidden))];
    if (!canAct) return [note(l.sellerKitReadOnlyText)];
    return [
      SellerAnswerButtons(
        orderId: item.id,
        offer: item.source == AnswerSource.offer,
        deadline: item.deadlineAt,
        height: 48,
        onAnswered: (o) => _notify(context, o),
      ),
    ];
  }

  /// Javobdan keyin qisqa xabar (karta o'zi natijani ko'rsatadi).
  void _notify(BuildContext context, AnswerOutcome o) {
    final l = AppLocalizations.of(context);
    final text = switch (o) {
      AnswerOutcome.accepted => l.sellerWorkAccepted,
      AnswerOutcome.declined => l.sellerWorkDeclined,
      AnswerOutcome.taken => l.sellerWorkOrderTaken,
      AnswerOutcome.expired => l.sellerWorkOrderExpired,
      AnswerOutcome.forbidden => workRefusalText(
        context,
        ProviderScope.containerOf(context, listen: false).read(answerProvider).errors[item.id] ?? ApiError(403),
        l.sellerWorkOrderForbidden,
      ),
    };
    showSnack(context, text);
  }

  List<Widget> _outcome(BuildContext context, AppLocalizations l, AnswerOutcome o) {
    final assignment = item.source == AnswerSource.assignment;
    final bar = switch (o) {
      AnswerOutcome.accepted => StateBar(
        icon: AppIcons.success,
        title: l.sellerWorkAccepted,
        text: l.sellerWorkAcceptedText,
        tone: StateBarTone.info,
      ),
      AnswerOutcome.declined => StateBar(
        icon: AppIcons.cancel,
        title: l.sellerWorkDeclined,
        text: assignment ? '' : l.sellerWorkDeclinedText,
        tone: StateBarTone.neutral,
      ),
      AnswerOutcome.taken => StateBar(icon: AppIcons.group, title: l.sellerWorkOrderTaken, tone: StateBarTone.neutral),
      AnswerOutcome.expired => StateBar(
        icon: AppIcons.timer,
        title: l.sellerWorkRespondOver,
        text: l.sellerWorkOrderExpired,
        tone: StateBarTone.danger,
      ),
      AnswerOutcome.forbidden => StateBar(
        icon: AppIcons.lock,
        title: refusal == null
            ? l.sellerWorkOrderForbidden
            : workRefusalText(context, refusal!, l.sellerWorkOrderForbidden),
        tone: StateBarTone.neutral,
      ),
    };
    return [
      bar,
      if (o == AnswerOutcome.accepted && assignment) ...[
        const SizedBox(height: 14),
        WideButton(
          label: l.sellerWorkOpenOrder,
          icon: AppIcons.arrowForward,
          kind: WideButtonKind.tonal,
          height: 48,
          onPressed: () => openRoute(context, Routes.sellerOrder(item.id)),
        ),
      ],
    ];
  }
}

/// Hujjat so'rovi: "Ishni olish" — birinchi olgan bajaradi (409 — boshqasi
/// oldi, 403 — ruxsat yo'q). Olingach yozuv sahifasi ochiladi.
class _ClaimButton extends ConsumerStatefulWidget {
  const _ClaimButton({required this.item});

  final AnswerItem item;

  @override
  ConsumerState<_ClaimButton> createState() => _ClaimButtonState();
}

class _ClaimButtonState extends ConsumerState<_ClaimButton> {
  bool _busy = false;

  Future<void> _claim() async {
    final doc = widget.item.doc;
    if (_busy || doc == null) return;
    final l = AppLocalizations.of(context);
    // Olingan yoki boshqasi olgan karta navbatdan darhol chiqadi — navigator
    // va xabarlar oldindan olinadi.
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final codes = workErrorCodes(l);
    setState(() => _busy = true);
    try {
      final r = await ref.read(docPoolProvider.notifier).claim(doc);
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(r == null ? l.sellerWorkDocClaimedByOther : l.sellerWorkDocClaimedOk)));
      if (r != null) unawaited(router.push(Routes.sellerDocument(r.recordId.isNotEmpty ? r.recordId : doc.id)));
    } catch (e) {
      if (mounted) showErrorSnack(context, e, codes: codes);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => WideButton(
    label: AppLocalizations.of(context).sellerWorkDocClaim,
    icon: AppIcons.handshake,
    busy: _busy,
    height: 48,
    onPressed: _busy ? null : _claim,
  );
}

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/calls/call_session.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/features/calls/logic/modules/call_clock.dart';
import 'package:tezkor_himoya_app/features/calls/logic/modules/call_extension.dart';
import 'package:tezkor_himoya_app/features/calls/ui/modules/call_floating_sheet.dart';
import 'package:tezkor_himoya_app/features/calls/ui/widgets/call_duration_text.dart';

/// Mijozga (to'lovchiga) pullik uzaytirish so'rovi — qo'ng'iroq ekranining
/// pastida qorong'i karta (yozib olish so'rovi kartasi kabi), orqasi xira:
/// "Advokat uchrashuvni 10 daqiqaga uzaytirmoqchi. Narxi — 20 000 so'm",
/// javob muddati sanog'i, "Rad etish" | "Tasdiqlash". Javob — `PATCH
/// .../extension-payment-request {approved}` (backend 2026-11-21);
/// tasdiqlansa Click yoki ATMOS to'lov sahifasi ochiladi.
///
/// Javob berilgach karta yo'qoladi — o'rnida xabarlar qatorida izoh
/// ([CallExtensionStatusCard]). [hidden] — ustida yozib olish so'rovi bor.
class CallExtensionPromptLayer extends ConsumerWidget {
  const CallExtensionPromptLayer({super.key, required this.session, this.hidden = false});

  final CallSession session;
  final bool hidden;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ext = ref.watch(callExtensionViewProvider(session));
    final show = !hidden && ext != null && ext.asking;
    final pad = MediaQuery.paddingOf(context);
    final bottom = math.max(8.0, pad.bottom - 18);
    final duration = motionDurationOf(context, const Duration(milliseconds: 220));
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: show ? 1 : 0,
            duration: duration,
            child: ColoredBox(color: AppColors.callShade.withValues(alpha: 0.42)),
          ),
        ),
        if (show)
          LayoutBuilder(
            builder: (context, box) => Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(8, 0, 8, bottom),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 520,
                    maxHeight: math.max(180, box.maxHeight - pad.top - bottom - 12),
                  ),
                  child: FadeSlideIn(
                    key: ValueKey('ext:${ext.request.id}'),
                    child: CallExtensionAskCard(
                      view: ext,
                      onAnswer: (ok) => unawaited(ref.read(callExtensionProvider(session).notifier).answer(ok)),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// To'lovchi kartasi ([CallExtensionPromptLayer] ichida).
class CallExtensionAskCard extends StatelessWidget {
  const CallExtensionAskCard({super.key, required this.view, required this.onAnswer});

  final CallExtensionView view;
  final ValueChanged<bool> onAnswer;

  /// Bundan tor kartada (yoki katta matnda) tugmalar ustma-ust.
  static const stackBelow = 340.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).toString();
    final v = view;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.callSheet,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.callOnDark.withValues(alpha: 0.08), width: 0.8),
          boxShadow: [
            BoxShadow(color: AppColors.callShade.withValues(alpha: 0.35), blurRadius: 26, offset: const Offset(0, 8)),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final stacked = c.maxWidth < stackBelow || scale >= 1.3;
            final yes = CallSheetButton(label: l.callRoomExtConfirm, busy: v.sending, onPressed: () => onAnswer(true));
            final no = CallSheetButton(
              label: l.callRoomExtDecline,
              kind: CallSheetButtonKind.glass,
              onPressed: v.sending ? null : () => onAnswer(false),
            );
            final texts = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: Icon(AppIcons.timer, size: 40, color: AppColors.callOnDark)),
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  header: true,
                  child: Text(l.callRoomExtAskTitle, textAlign: TextAlign.center, style: CallSheetText.title),
                ),
                const SizedBox(height: 8),
                Text(
                  l.callRoomExtAskLead(v.request.minutes, CallSheetText.money(v.amount, lang)),
                  textAlign: TextAlign.center,
                  style: CallSheetText.lead(),
                ),
                const SizedBox(height: 6),
                Text(l.callRoomExtAskNote, textAlign: TextAlign.center, style: CallSheetText.small()),
                if (v.sendFailed) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _failText(l, v.error),
                      textAlign: TextAlign.center,
                      style: CallSheetText.small(alpha: 1, color: AppColors.callMissed),
                    ),
                  ),
                ],
              ],
            );
            final buttons = stacked
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [yes, const SizedBox(height: 10), no],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: no),
                      const SizedBox(width: 10),
                      Expanded(child: yes),
                    ],
                  );
            final deadline = v.deadline;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(child: SingleChildScrollView(child: texts)),
                  const SizedBox(height: 16),
                  buttons,
                  if (deadline != null) ...[
                    const SizedBox(height: 12),
                    CallDeadlineText(deadline: deadline, center: true),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Javob yuborilmagandagi matn: internet yo'q — `commonOffline`, qolgani —
/// "Javob yuborilmadi".
String _failText(AppLocalizations l, Object? error) =>
    error is ApiError && error.isNetwork ? l.commonOffline : l.callRoomExtSendFailed;

/// Kutilayotgan uzaytirish holati — xabarlar qatorida: tashkilotchida "Mijoz
/// tasdig'i kutilmoqda" (so'ralgan daqiqa va summa, javob muddati, mijoz
/// javobi, to'lov qabul qilingani), to'lovchida — javobidan keyingi izoh:
/// to'lov sahifasi ochildi ("To'lov sahifasini qayta ochish"), havola kelmadi
/// ("Yordam") yoki to'lov qabul qilindi.
class CallExtensionStatusCard extends StatelessWidget {
  const CallExtensionStatusCard({super.key, required this.view});

  final CallExtensionView view;

  /// Kartaning eni chegarasi (xabarlar qatoridagidek).
  static const maxWidth = 360.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).toString();
    final v = view;
    final String title;
    final String lead;
    final String footer;
    var action = _StatusAction.none;
    if (v.payer) {
      title = l.callRoomExtAskTitle;
      footer = '';
      if (v.mine != true) {
        lead = l.callRoomExtNoNote;
      } else {
        switch (v.pay) {
          case CallExtPay.paid:
            lead = l.callRoomExtPaid;
          case CallExtPay.opened:
            lead = l.callRoomExtPayOpened;
            action = _StatusAction.reopen;
          case CallExtPay.linkMissing:
            lead = l.callRoomExtPayLinkMissing;
            action = _StatusAction.support;
          case CallExtPay.notOpened:
            // Havola keldi, lekin sahifa ochilmadi (masalan, ilova qulfi).
            lead = l.callRoomExtYesNote;
            action = _StatusAction.reopen;
          case CallExtPay.none:
            // Boshqa qurilmada javob berilgan yoki ekran qayta ochilgan.
            lead = l.callRoomExtYesNote;
            if (v.request.hasPaymentLink || v.request.paymentId.isNotEmpty) action = _StatusAction.reopen;
        }
      }
    } else {
      title = l.callRoomExtWaitTitle;
      lead = l.callRoomExtWaitLead(v.request.minutes, CallSheetText.money(v.amount, lang));
      footer = v.paid
          ? l.callRoomExtPaid
          : v.peer == true
          ? l.callRoomExtPeerYes
          : v.peer == false
          ? l.callRoomExtPeerNo
          : l.callRoomExtExpiry;
    }
    // To'lovchi tasdiqlagach — muddat "to'lov uchun"; to'langach yoki rad
    // etgach — sanoq kerak emas (javob berildi, kutadigan narsa yo'q).
    final paying = v.payer && v.mine == true;
    final deadline = v.paid || (v.payer && v.mine == false) ? null : v.deadline;
    final session = v.session;
    return Semantics(
      container: true,
      liveRegion: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.callShade.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.callOnDark.withValues(alpha: 0.14), width: 0.8),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(AppIcons.timer, size: 18, color: AppColors.callOnDark),
                    ),
                    const SizedBox(width: 8),
                    // Tor ekran va katta matnda uzun so'z ("подтверждения")
                    // bo'linmasin — shrift kichrayadi ([FitText]).
                    Expanded(
                      child: FitText(
                        title,
                        style: const TextStyle(
                          fontFamily: AppText.display,
                          fontSize: 15.5,
                          height: 1.28,
                          fontWeight: FontWeight.w600,
                          color: AppColors.callOnDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(lead, style: CallSheetText.small(alpha: 0.82).copyWith(fontSize: 14)),
                if (deadline != null) ...[
                  const SizedBox(height: 6),
                  CallDeadlineText(deadline: deadline, paying: paying),
                ],
                if (footer.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    footer,
                    style: CallSheetText.small(
                      alpha: v.peer == null && !v.paid ? 0.6 : 1,
                      color: v.peer == true || v.paid ? AppColors.callBlueOnDark : AppColors.callOnDark,
                    ),
                  ),
                ],
                if (action != _StatusAction.none && session != null) ...[
                  const SizedBox(height: 10),
                  _StatusActionButton(action: action, session: session, busy: v.reopening),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Holat kartasidagi amal.
enum _StatusAction { none, reopen, support }

/// "To'lov sahifasini qayta ochish" yoki "Yordam" — kartaning ichida, oq-shaffof
/// to'liq enli tugma (≥ 48 pt, nom kesilmaydi).
class _StatusActionButton extends ConsumerWidget {
  const _StatusActionButton({required this.action, required this.session, required this.busy});

  final _StatusAction action;
  final CallSession session;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return switch (action) {
      _StatusAction.reopen => CallSheetButton(
        label: l.callRoomExtPayReopen,
        kind: CallSheetButtonKind.glass,
        busy: busy,
        icon: AppIcons.openExternal,
        onPressed: () => unawaited(ref.read(callExtensionProvider(session).notifier).reopenPayment()),
      ),
      _StatusAction.support => CallSheetButton(
        label: l.commonSupport,
        kind: CallSheetButtonKind.glass,
        icon: AppIcons.support,
        onPressed: () => openRoute(context, Routes.support),
      ),
      _StatusAction.none => const SizedBox.shrink(),
    };
  }
}

/// "Javob berish uchun: 04:21" ([paying] — "To'lov uchun: 04:21") — muddatgacha
/// har soniyada (oxirgi daqiqada qizil); muddat o'tgach yo'qoladi va soat to'xtaydi.
class CallDeadlineText extends ConsumerStatefulWidget {
  const CallDeadlineText({super.key, required this.deadline, this.center = false, this.paying = false});

  final DateTime deadline;
  final bool center;

  /// Mijoz tasdiqlagan, to'lov kutilmoqda.
  final bool paying;

  @override
  ConsumerState<CallDeadlineText> createState() => _CallDeadlineTextState();
}

class _CallDeadlineTextState extends ConsumerState<CallDeadlineText> {
  Timer? _tick;

  DateTime _now() => ref.read(callRoomNowProvider)();

  int get _left {
    final ms = widget.deadline.difference(_now()).inMilliseconds;
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(CallDeadlineText old) {
    super.didUpdateWidget(old);
    if (old.deadline != widget.deadline) _sync();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _sync() {
    if (_left <= 0) {
      _tick?.cancel();
      _tick = null;
      return;
    }
    _tick ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (_left <= 0) {
        _tick?.cancel();
        _tick = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final left = _left;
    if (left <= 0) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final low = left <= 60;
    final color = low ? AppColors.callMissed : AppColors.callOnDark.withValues(alpha: 0.66);
    return Row(
      mainAxisSize: widget.center ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: widget.center ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Icon(AppIcons.hourglass, size: 16, color: color)),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            widget.paying
                ? l.callRoomExtPayLeft(callClock(Duration(seconds: left)))
                : l.callRoomExtLeft(callClock(Duration(seconds: left))),
            style: TextStyle(
              fontFamily: AppText.body,
              fontSize: 13.5,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

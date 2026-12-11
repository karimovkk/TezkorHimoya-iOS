import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/payments/click_pay_controller.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/click_pay_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/status_chip.dart';
import 'package:tezkor_himoya_app/core/widgets/process_sheet.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_purchase.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_labels.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_style.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/notice_banner.dart';

/// Xariddan keyingi holat: 100% to'lov (Click yoki ATMOS sahifasida — [click]
/// kartasi), keyin mutaxassis qabuli, keyin xavfsiz chat. 2026-11-21 dan
/// Telegram orqali tasdiqlash va tashqi "… orqali to'lash" tugmasi yo'q.
///
/// Tepada holat belgisi (to'langan — yashil "✓"), sarlavha va izoh, uch
/// bosqichli chiziq, summa kartasi; tugmalar pastda qotirilgan. Qabul
/// kutilayotganda "Hozir tekshirish" buyurtmani qayta o'qiydi; tekshiruv
/// xatosi [error] da ko'rsatiladi. To'lov kutilayotgan, lekin javobda to'lov
/// yozuvi yo'q ([click] null) — xato izohi va "Yordam" ([onSupport]).
class PurchaseResultView extends StatelessWidget {
  const PurchaseResultView({
    super.key,
    required this.result,
    required this.provider,
    required this.fallbackAmount,
    required this.busy,
    required this.onOpenOrder,
    required this.onRecheck,
    this.onSupport,
    this.error,
    this.click,
  });

  final MarketPurchase result;

  /// To'lov provayderi (javobda bo'lmasa — tanlangani).
  final String provider;
  final num fallbackAmount;
  final bool busy;
  final VoidCallback onOpenOrder;
  final VoidCallback onRecheck;

  /// "Yordam" (to'lov yozuvi kelmagan holatda).
  final VoidCallback? onSupport;

  /// Oxirgi tekshiruv xatosi (null — yo'q).
  final Object? error;

  /// Click yoki ATMOS to'lovi (Click shartnomasi §5): xulosa ostida to'lov
  /// kartasi (ochish, kutish, havolani yangilash, chek); pastdagi "Qayta
  /// tekshirish" o'rniga. To'langach — [onRecheck] (buyurtma yangilanadi:
  /// mutaxassis javobi kutiladi). null — javobda to'lov yozuvi yo'q.
  final ClickPayArgs? click;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final r = result;
    final p = r.payment;
    final paidVia = p != null && p.provider.isNotEmpty ? p.provider : provider;
    final paidSure = r.paidSure;
    final clickOn = click != null;
    // To'lov kutilmoqda, lekin javobda to'lov yozuvi yo'q: to'lov sahifasini
    // ochib bo'lmaydi — xato izohi va "Yordam" (Telegram matni emas).
    final payMissing = r.phase == PurchasePhase.pending && !clickOn && !paidSure;
    // Click/ATMOS bilan to'lov kutilayotganda tekshiruvni karta qiladi;
    // to'langach (mutaxassis javobi kutilmoqda) yoki to'lov yozuvi yo'q — bu tugma.
    final canRecheck =
        (r.phase == PurchasePhase.accepting || payMissing) &&
        (r.orderId.isNotEmpty || r.workId.isNotEmpty || (p != null && p.id.isNotEmpty));
    final errorLine = error == null ? '' : errorText(context, error);
    final name = providerName(l, paidVia);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.45);

    // Holatlar bitta brend ko'kida (foydalanuvchi talabi: statuslar rang-barang
    // bo'lmasin); faqat rad etilgan — xato rangida.
    final (String title, String lead, AppTone tone) = switch (r.phase) {
      PurchasePhase.accepting => (
        paidSure ? l.lawyersBuyAcceptTitle : l.lawyersBuySentTitle,
        r.currentMessage.isNotEmpty ? serverText(context, r.currentMessage) : l.lawyersBuyAcceptLead,
        AppTone.info,
      ),
      PurchasePhase.pending => (
        l.lawyersBuyPayTitle,
        clickOn
            ? (click!.payment.isAtmos ? l.lawyersBuyPayLeadAtmos : l.lawyersBuyPayLeadClick)
            : l.lawyersBuyPayLeadMissing,
        AppTone.info,
      ),
      PurchasePhase.paid => (l.lawyersBuyPaidTitle, '', AppTone.info),
      PurchasePhase.resolution => (l.lawyersBuyResolveTitle, l.lawyersBuyResolveLead, AppTone.info),
      PurchasePhase.completed => (l.lawyersBuyCompletedTitle, '', AppTone.info),
      PurchasePhase.cancelled => (l.lawyersBuyRejectedTitle, l.lawyersBuyRejectedLead, AppTone.danger),
    };
    final amount = r.amount > 0 ? r.amount : fallbackAmount;

    final Widget badge = switch (r.phase) {
      PurchasePhase.paid || PurchasePhase.completed => const ProcessBadge(size: 92),
      PurchasePhase.cancelled => IconBadge(icon: AppIcons.duoWarning, color: cs.error, size: 84),
      PurchasePhase.resolution => const IconBadge(icon: AppIcons.duoHandshake, size: 84),
      PurchasePhase.accepting => const IconBadge(icon: AppIcons.duoHourglass, size: 84),
      PurchasePhase.pending => const IconBadge(icon: AppIcons.duoWallet, size: 84),
    };

    return Column(
      children: [
        // Sahifa qisqa — hammasi bir ustunda quriladi (to'lov kartasi ekrandan
        // pastda bo'lsa ham kuzatuvni davom ettiradi: dangasa ro'yxat uni olib tashlardi).
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: badge),
                // Belgining shaffof hoshiyasi hisobga olinadi (sarlavhadan uzilmasin).
                SizedBox(height: IconBadge.gapBelow(84)),
                FadeSlideIn(
                  child: Column(
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
                      ),
                      if (r.workId.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(r.workId, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                      ],
                      const SizedBox(height: 10),
                      // Mutaxassis javobi: sanoq FAQAT backenddagi `acceptance_deadline_at`
                      // dan (2026-11-17 Click shartnomasi §6 — o'zimiz 30 daqiqa qo'ymaymiz).
                      if (r.phase == PurchasePhase.accepting && r.deadlineAt != null)
                        _AcceptCountdown(until: r.deadlineAt!, tone: tone, onExpired: onRecheck)
                      else
                        StatusChip(
                          label: r.phase == PurchasePhase.accepting
                              ? l.lawyersBuyAcceptWait
                              : r.phase == PurchasePhase.pending
                              ? l.lawyersBuyPending
                              : title,
                          tone: tone,
                        ),
                      if (lead.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(lead, textAlign: TextAlign.center, style: muted),
                      ],
                      if (r.phase == PurchasePhase.accepting) ...[
                        const SizedBox(height: 8),
                        Text(
                          l.lawyersBuyAcceptNote,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
                if (payMissing) ...[
                  const SizedBox(height: 14),
                  NoticeBanner(
                    tone: AppTone.danger,
                    icon: AppIcons.warning,
                    text: l.lawyersBuyPayMissing,
                    child: onSupport == null
                        ? null
                        : Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              onPressed: onSupport,
                              icon: const Icon(AppIcons.support, size: 18),
                              label: Text(l.commonSupport),
                            ),
                          ),
                  ),
                ],
                const SizedBox(height: 22),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 80),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (r.phase != PurchasePhase.cancelled) ...[
                          _PhaseSteps(phase: r.phase),
                          const SizedBox(height: 16),
                          Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.7)),
                          const SizedBox(height: 14),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.lawyersBuyTotalFull,
                                    style: theme.textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formatSom(amount, lang),
                                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: dark ? cs.surfaceContainerHigh : cs.surfaceContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(AppIcons.card, size: 16, color: cs.primary),
                                  const SizedBox(width: 6),
                                  Text(name, style: theme.textTheme.labelLarge),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (click case final args?) ...[
                  const SizedBox(height: 14),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 120),
                    child: ClickPayCard(args: args, autoOpen: true, onPaid: onRecheck, onRefresh: onRecheck),
                  ),
                ],
              ],
            ),
          ),
        ),
        // Amallar — pastda qotirilgan.
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorLine.isNotEmpty) ...[
                  NoticeBanner(tone: AppTone.danger, icon: AppIcons.warning, text: errorLine),
                  const SizedBox(height: 10),
                ],
                AppButton(
                  label: r.orderId.isNotEmpty ? l.lawyersOpenOrder : l.lawyersBuyToOrders,
                  kind: clickOn && !paidSure ? AppButtonKind.secondary : AppButtonKind.primary,
                  onPressed: onOpenOrder,
                ),
                if (canRecheck) ...[
                  const SizedBox(height: 4),
                  AppButton(
                    label: l.lawyersPaymentRecheck,
                    icon: AppIcons.refresh,
                    kind: AppButtonKind.text,
                    loading: busy,
                    onPressed: onRecheck,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Bosqich holati.
enum _StepState { done, active, warning, todo }

/// Uch bosqich: to'lov → mutaxassis qabuli → xavfsiz chat. Bajarilganlari
/// yashil "✓", joriysi ko'k, keyingilari kulrang; orasidagi chiziq to'lib boradi.
class _PhaseSteps extends StatelessWidget {
  const _PhaseSteps({required this.phase});

  final PurchasePhase phase;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final states = switch (phase) {
      PurchasePhase.pending => const [_StepState.active, _StepState.todo, _StepState.todo],
      PurchasePhase.accepting => const [_StepState.done, _StepState.active, _StepState.todo],
      PurchasePhase.resolution => const [_StepState.done, _StepState.warning, _StepState.todo],
      PurchasePhase.paid => const [_StepState.done, _StepState.done, _StepState.active],
      PurchasePhase.completed || PurchasePhase.cancelled => const [_StepState.done, _StepState.done, _StepState.done],
    };
    final labels = [l.lawyersBuyStepPay, l.lawyersBuyStepAccept, l.lawyersBuyStepChat];

    Widget dot(int i) {
      final s = states[i];
      final (Color bg, Color fg, Widget inner) = switch (s) {
        // Bosh sahifadagi kuzatuv kabi: o'tilgan — to'q, hozirgi — ko'k, muammo — qizil
        // (foydalanuvchi talabi: statuslar rang-barang bo'lmasin).
        _StepState.done => (cs.onSurface, cs.surface, Icon(AppIcons.check, size: 16, color: cs.surface)),
        _StepState.active => (cs.primary, cs.onPrimary, Text('${i + 1}')),
        _StepState.warning => (cs.error, cs.onError, Icon(AppIcons.warning, size: 16, color: cs.onError)),
        _StepState.todo => (cs.surfaceContainerHigh, cs.onSurfaceVariant, Text('${i + 1}')),
      };
      return AnimatedContainer(
        duration: motionOf(context, const Duration(milliseconds: 260)),
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          boxShadow: s == _StepState.active && theme.brightness == Brightness.light
              ? [BoxShadow(color: cs.primary.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 3))]
              : null,
        ),
        child: DefaultTextStyle.merge(
          style: theme.textTheme.labelLarge?.copyWith(color: fg, fontWeight: FontWeight.w700),
          child: inner,
        ),
      );
    }

    Widget line(int i) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: states[i] == _StepState.done ? 1 : 0),
      duration: motionOf(context, const Duration(milliseconds: 600)),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: LinearProgressIndicator(value: v, minHeight: 3, color: cs.onSurface, backgroundColor: cs.outlineVariant),
      ),
    );

    // Har bosqich — ustun (doira va ostida nomi); chiziqlar ustun markazlari orasida.
    return LayoutBuilder(
      builder: (context, c) {
        final col = c.maxWidth / 3;
        return Stack(
          children: [
            for (var i = 0; i < 2; i++)
              Positioned(left: col * i + col / 2 + 24, width: col - 48, top: 14.5, height: 3, child: line(i)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Column(
                      children: [
                        dot(i),
                        const SizedBox(height: 8),
                        Text(
                          labels[i],
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: states[i] == _StepState.todo ? cs.onSurfaceVariant : cs.onSurface,
                            fontWeight: states[i] == _StepState.active ? FontWeight.w700 : FontWeight.w500,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Mutaxassis javobigacha qolgan vaqt — har soniya yangilanadi ("29:41").
/// Muddat o'tsa — "Mutaxassis javobi kutilmoqda" va [onExpired] bir marta
/// (holatni backend hal qiladi — buyurtma qayta o'qiladi). Ochilganda muddat
/// allaqachon o'tgan bo'lsa chaqirilmaydi (qayta o'qish aylanib qolmasin).
/// Backend muddatni o'zgartirsa — sanoq qaytadan.
class _AcceptCountdown extends StatefulWidget {
  const _AcceptCountdown({required this.until, required this.tone, this.onExpired});

  final DateTime until;
  final AppTone tone;
  final VoidCallback? onExpired;

  @override
  State<_AcceptCountdown> createState() => _AcceptCountdownState();
}

class _AcceptCountdownState extends State<_AcceptCountdown> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(_AcceptCountdown old) {
    super.didUpdateWidget(old);
    if (old.until != widget.until) _start();
  }

  void _start() {
    _tick?.cancel();
    _tick = null;
    if (_left == Duration.zero) return;
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_left == Duration.zero) {
        _tick?.cancel();
        _tick = null;
        widget.onExpired?.call();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Duration get _left {
    final d = widget.until.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  static String _clock(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final left = _left;
    return StatusChip(
      label: left == Duration.zero ? l.lawyersBuyAcceptWait : l.lawyersBuyAcceptLeft(_clock(left)),
      tone: widget.tone,
    );
  }
}

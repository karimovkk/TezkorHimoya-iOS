import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/case_step_track.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';

import 'package:tezkor_himoya_app/features/orders/data/models/market_order.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_detail_controller.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_resolution_view.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_countdown.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_labels.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_resolution_sheet.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_section.dart';

enum _Mark { done, now, todo, bad }

/// Ijrochi rad etgan yoki 30 daqiqada javob bermagan buyurtma: operator
/// taklifi (boshqa mutaxassis yoki to'liq qaytarish) tanlov kartalarida va
/// tanlov muddati, so'ng yangi mutaxassis bosqichlari yoki qaytarish holati.
/// Tanlov faqat server `can_choose` desa; har tanlov tasdiqlash oynasi
/// (pastdan) orqali va bir marta yuboriladi.
///
/// Ranglar (2026-11-20): bir rangli — tanlovlar oq kartada ko'k belgi bilan;
/// vaqt — och ko'k qator, oxirgi 5 daqiqada qizil; bosqichlar "Jarayon
/// tarixi"dagi kabi doiralar: bajarilgan — to'q doira ✓, hozirgisi — ko'k
/// doira, keyingisi — kulrang, rad etilgan — qizil doira ×.
///
/// Qaytarish holati faqat shu kartada (ish kartasida takrorlanmaydi): summa,
/// bosqichlar va bitta izoh (qo'lda/avtomatik, yangilangan vaqt).
///
/// Holat buyurtmaning o'z `resolution` maydonidan o'qiladi.
class OrderResolutionCard extends ConsumerStatefulWidget {
  const OrderResolutionCard({super.key, required this.order});

  final MarketOrder order;

  @override
  ConsumerState<OrderResolutionCard> createState() => _OrderResolutionCardState();
}

class _OrderResolutionCardState extends ConsumerState<OrderResolutionCard> {
  /// Shu ekranda yuborilgan tanlov: server tasdiqlaguncha tugmalar qaytmaydi.
  String _sent = '';

  /// Server tanlovni rad etdi (403).
  bool _refused = false;

  void _refresh() => unawaited(ref.read(orderDetailProvider(widget.order.id).notifier).refresh().catchError((_) {}));

  Future<void> _choose(String choice) async {
    final r = await showOrderResolutionSheet(context, order: widget.order, choice: choice);
    if (!mounted || r == null) return;
    switch (r) {
      case ResolutionDialogResult.sent:
        setState(() => _sent = choice);
      case ResolutionDialogResult.closed:
        _refresh();
      case ResolutionDialogResult.refused:
        setState(() => _refused = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final o = widget.order;
    final v = ResolutionView.of(o, sent: _sent, refused: _refused);
    if (!v.involved) return const SizedBox.shrink();
    final offer = o.resolution?.offer;
    final preview = refundPreviewOf(o);
    final (title, lead, icon) = switch (v.mode) {
      ResolutionMode.choose => (l.ordersResolutionTitleChoose, l.ordersResolutionLeadChoose, AppIcons.scales),
      ResolutionMode.refund => (l.ordersResolutionTitleRefund, l.ordersResolutionLeadRefund, AppIcons.refund),
      ResolutionMode.closed => (l.ordersResolutionTitleClosed, l.ordersResolutionLeadClosed, AppIcons.lock),
      ResolutionMode.reassign => (l.ordersResolutionTitleReassign, l.ordersResolutionLeadReassign, AppIcons.findLawyer),
      ResolutionMode.expired => (l.ordersResolutionTitleExpired, l.ordersResolutionExpired, AppIcons.timerOff),
      ResolutionMode.working => (l.ordersResolutionTitle, l.ordersResolutionLeadWorking, AppIcons.support),
    };
    final body = theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4);
    final children = <Widget>[Text(lead, style: body)];

    if (v.canChoose && offer != null) {
      if (offer.message.trim().isNotEmpty) {
        children.addAll([const SizedBox(height: 12), _OperatorNote(text: offer.message.trim())]);
      }
      children.add(const SizedBox(height: 14));
      children.add(
        Semantics(
          container: true,
          label: l.ordersResolutionChooseLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (offer.options.contains(ResolutionChoice.reassign))
                _Choice(
                  icon: AppIcons.findLawyer,
                  title: l.ordersResolutionChoiceReassign,
                  text: l.ordersResolutionChoiceTextReassign,
                  meta: l.ordersResolutionChoiceMetaReassign,
                  onTap: () => _choose(ResolutionChoice.reassign),
                ),
              if (offer.options.contains(ResolutionChoice.reassign) && offer.options.contains(ResolutionChoice.refund))
                const SizedBox(height: 10),
              if (offer.options.contains(ResolutionChoice.refund))
                _Choice(
                  icon: AppIcons.refund,
                  title: l.ordersResolutionChoiceRefund,
                  text: l.ordersResolutionChoiceTextRefund,
                  meta: preview.source == RefundSource.none
                      ? l.ordersResolutionNotCharged
                      : orderMoney(preview.amount, preview.currency, lang),
                  onTap: () => _choose(ResolutionChoice.refund),
                ),
            ],
          ),
        ),
      );
      final deadline = offer.deadlineAt;
      if (deadline != null) {
        children.add(
          OrderCountdown(
            until: deadline,
            onExpired: _refresh,
            // Jami daqiqa va soniya (`m:ss`); 5 daqiqadan kam qolsa — qizil (haqiqiy shoshilinchlik).
            builder: (context, left) {
              final urgent = left < const Duration(minutes: 5);
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: StateBar(
                  icon: AppIcons.timer,
                  tone: urgent ? StateBarTone.danger : StateBarTone.info,
                  title: l.ordersResolutionDeadline(
                    '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}',
                  ),
                ),
              );
            },
          ),
        );
      }
    }

    if (v.chosen == ResolutionChoice.reassign) {
      final found = v.newSeller.isNotEmpty;
      children.addAll([
        const SizedBox(height: 14),
        Semantics(
          container: true,
          label: l.ordersResolutionReassignSteps,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Step(mark: _Mark.done, label: l.ordersResolutionRstepChosen, next: found ? _Mark.done : _Mark.now),
              _Step(
                mark: found ? _Mark.done : _Mark.now,
                label: found ? l.ordersResolutionRstepFound(v.newSeller) : l.ordersResolutionRstepSearching,
                next: found ? _Mark.now : _Mark.todo,
              ),
              _Step(mark: found ? _Mark.now : _Mark.todo, label: l.ordersResolutionRstepContinue, last: true),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          found
              ? l.ordersResolutionReassignGoing
              : (o.clientMessage.isNotEmpty ? serverText(context, o.clientMessage) : l.ordersResolutionReassignWait),
          style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
      ]);
    }

    if (v.refunding) children.addAll(_refund(context, v, preview));

    if (v.closed) {
      children.addAll([
        const SizedBox(height: 12),
        _Line(icon: AppIcons.lock, text: l.ordersResolutionClosedOrder),
        _Line(
          icon: AppIcons.chat,
          text: o.chatReadOnly
              ? l.ordersResolutionClosedChatRead
              : (o.canStartChat ? l.ordersResolutionClosedChatOpen : l.ordersResolutionClosedChat),
        ),
        _Line(icon: AppIcons.callOff, text: l.ordersResolutionClosedCalls),
        _Line(icon: AppIcons.block, text: l.ordersResolutionClosedServices),
      ]);
    }

    return OrderSection(
      icon: icon,
      title: title,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  /// Qaytarish holati: summa, bosqichlar va izoh (bosqich nomi summa ostida
  /// takrorlanmaydi — bosqichlarning o'zi ko'rsatadi).
  List<Widget> _refund(BuildContext context, ResolutionView v, RefundPreview preview) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final rf = widget.order.resolution?.refund;
    final step = v.step;
    final amount = rf?.amount ?? preview.amount;
    final currency = rf?.currency ?? preview.currency;
    const steps = [RefundStep.requested, RefundStep.processing, RefundStep.refunded];
    final at = steps.indexOf(step == RefundStep.rejected ? RefundStep.processing : step);
    _Mark mark(int i) => step == RefundStep.rejected && steps[i] == RefundStep.refunded
        ? _Mark.bad
        : (i < at || step == RefundStep.refunded)
        ? _Mark.done
        : (i == at ? _Mark.now : _Mark.todo);
    final meta = switch (step) {
      RefundStep.rejected => l.ordersResolutionRefundRejected,
      RefundStep.refunded => l.ordersResolutionRefundDone,
      RefundStep.none => l.ordersResolutionRefundNone,
      _ => rf != null && !rf.providerEnabled ? l.ordersResolutionManualText : l.ordersResolutionRefundWait,
    };
    final updated = rf?.updatedAt;
    return [
      const SizedBox(height: 14),
      DecoratedBox(
        decoration: BoxDecoration(
          color: theme.brightness == Brightness.dark ? cs.surfaceContainerHigh : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.ordersResolutionRefundAmount,
                style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              Text(
                step == RefundStep.none ? l.ordersResolutionNotCharged : orderMoney(amount, currency, lang),
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
      if (step != RefundStep.none) ...[
        const SizedBox(height: 14),
        Semantics(
          container: true,
          label: l.ordersResolutionRefundSteps,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < steps.length; i++)
                _Step(
                  mark: mark(i),
                  next: i + 1 < steps.length ? mark(i + 1) : null,
                  label: steps[i] == RefundStep.refunded && step == RefundStep.rejected
                      ? l.ordersResolutionStepRejected
                      : _stepLabel(l, steps[i]),
                  last: i == steps.length - 1,
                ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 10),
      Text(
        // Yangilangan vaqt — alohida qatorda (gap oxiridagi nuqtadan keyin "·" qo'yilmaydi).
        updated == null ? meta : '$meta\n${l.ordersResolutionUpdated(formatDateTime(updated))}',
        style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
      ),
    ];
  }

  String _stepLabel(AppLocalizations l, RefundStep s) => switch (s) {
    RefundStep.requested => l.ordersResolutionStepRequested,
    RefundStep.processing => l.ordersResolutionStepProcessing,
    RefundStep.refunded => l.ordersResolutionStepRefunded,
    RefundStep.rejected => l.ordersResolutionStepRejected,
    RefundStep.none => l.ordersResolutionNotCharged,
  };
}

/// Operator xabari: belgi va sarlavhali och ko'k "pufak".
class _OperatorNote extends StatelessWidget {
  const _OperatorNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? cs.surfaceContainerHigh : cs.primary.withValues(alpha: 0.06),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(4),
          topRight: Radius.circular(16),
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const IconTile(icon: AppIcons.support, size: 20),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l.ordersResolutionFromOperator,
                    style: theme.textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(text, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
          ],
        ),
      ),
    );
  }
}

/// Katta tanlov kartasi: belgi, nom, izoh, summa yoki izoh (belgi bilan) va "›".
class _Choice extends StatelessWidget {
  const _Choice({required this.icon, required this.title, required this.text, required this.meta, required this.onTap});

  final IconData icon;
  final String title;
  final String text;
  final String meta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: cs.outlineVariant, width: 1.2),
    );
    return PressScale(
      child: Material(
        color: theme.brightness == Brightness.dark ? cs.surfaceContainer : cs.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconTile(icon: icon, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FitText(title, style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      FitText(
                        text,
                        style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35),
                      ),
                      const SizedBox(height: 8),
                      FitText(meta, style: theme.textTheme.labelLarge!.copyWith(color: cs.primary)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Icon(AppIcons.chevronRight, size: 20, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kichik bosqich qatori (yangi mutaxassis, qaytarish) — "Jarayon tarixi"
/// qadamlari bilan bir xil ko'rinishda: chapda doira va pastga chiziq,
/// o'ngda nomi. Bajarilgan — to'q doira ichida ✓, hozirgisi — ko'k doira
/// (atrofida yengil nur), keyingisi — och kulrang doira, rad etilgan —
/// qizil doira ichida ×. Chiziq o'tilgan qismda to'q, hozirgi bosqichga
/// kirishda to'qdan ko'kka o'tadi.
class _Step extends StatelessWidget {
  const _Step({required this.mark, required this.label, this.last = false, this.next});

  final _Mark mark;
  final String label;
  final bool last;

  /// Keyingi bosqich belgisi (chiziq rangi uchun).
  final _Mark? next;

  static const _node = 24.0;
  static const _halo = 3.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final p = CaseStepPalette.of(context);
    final (fill, glyph, icon) = switch (mark) {
      _Mark.done => (p.ink, p.card, AppIcons.check),
      _Mark.now => (p.active, p.onActive, null),
      _Mark.todo => (p.rail, p.later, null),
      _Mark.bad => (cs.error, cs.onError, AppIcons.close),
    };
    final node = Container(
      width: _node,
      height: _node,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        boxShadow: mark == _Mark.now ? [BoxShadow(color: p.active.withValues(alpha: 0.18), spreadRadius: _halo)] : null,
      ),
      child: icon != null
          ? Icon(icon, size: 14, color: glyph)
          // Hozirgi bosqich — oq nuqta; keyingisi — bo'sh doira.
          : (mark == _Mark.now
                ? Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: glyph, shape: BoxShape.circle),
                  )
                : null),
    );
    final into = next == _Mark.now;
    final top = mark == _Mark.done ? p.ink : p.rail;
    final bottom = into ? p.active : (mark == _Mark.done && next == _Mark.done ? p.ink : p.rail);
    const box = _node + _halo * 2;
    // Chiziq Stack bilan (IntrinsicHeight emas): nom [FitText] (LayoutBuilder) — u ichki o'lchamni bermaydi.
    return Stack(
      children: [
        if (!last)
          Positioned(
            left: box / 2 - 1.5,
            top: box,
            bottom: 2,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [top, bottom],
                ),
              ),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.all(_halo), child: node),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: _halo + 2, bottom: last ? 0 : 14),
                // Eng uzun so'z ham sig'adi ("Обрабатывается", 320 pt, ×2 — shrift biroz kichrayadi).
                child: FitText(
                  label,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    fontWeight: mark == _Mark.now ? FontWeight.w700 : FontWeight.w500,
                    color: mark == _Mark.todo ? cs.onSurfaceVariant : (mark == _Mark.bad ? cs.error : cs.onSurface),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Belgi va matn qatori (yopilgan buyurtma oqibatlari).
class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

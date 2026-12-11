import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/vertical_steps.dart';

import 'package:tezkor_himoya_app/features/orders/logic/order_case.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_status.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_labels.dart';

/// "Jarayon tarixi" kapsulasining ichi (2026-11-20; g'oya — B variantidan):
/// o'sha 4 qadam tik joylashgan — chapda qadam doirasi (o'tilgan — to'q,
/// hozirgisi — ko'k, keyingisi — kulrang) va pastga chiziq, o'ngda nomi va
/// sanasi yoki holati ("Buyurtma berildi · 18.11.2026, 04:31", "450 000 so'm ·
/// To'langan", "Ish boshlandi · …", "Topshirish: …"). Hamma sana bitta
/// ko'rinishda — sahifa boshidagidek (`formatDateTime`).
///
/// Bekor qilingan buyurtma — buyurtma sanasi va "Bekor qilindi" (kulrang "×").
///
/// Chizish — umumiy [VerticalSteps] (core, 2026-11-20); ko'rinish o'zgarmagan.
class OrderHistorySteps extends StatelessWidget {
  const OrderHistorySteps({super.key, required this.c});

  final OrderCase c;

  static const _node = 34.0;

  /// Kapsula ostidagi qisqa qiymat: oxirgi voqea.
  static String summary(AppLocalizations l, OrderCase c) {
    final o = c.order;
    if (o.completedAt != null && (c.kind == OrderCaseKind.done || c.kind == OrderCaseKind.rated)) {
      return '${l.ordersPhaseCompleted}: ${formatDateTime(o.completedAt)}';
    }
    if (o.startedAt != null) return '${l.ordersHistoryStarted}: ${formatDateTime(o.startedAt)}';
    if (o.createdAt != null) return '${l.ordersHistoryCreated}: ${formatDateTime(o.createdAt)}';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final o = c.order;
    final now = DateTime.now().toUtc();
    final labels = orderStepLabels(l);
    final created = o.createdAt == null
        ? l.ordersHistoryCreated
        : '${l.ordersHistoryCreated}$orderSep${formatDateTime(o.createdAt)}';
    if (c.step == 0) {
      return VerticalSteps(
        nodeSize: _node,
        announce: false,
        current: 1,
        steps: [
          VerticalStep(title: labels[0], text: created, statusIndex: 0),
          VerticalStep(title: orderPhaseLabel(l, o, MarketPhase.cancelled), statusIndex: 0, closed: true),
        ],
      );
    }
    final allDone = c.kind == OrderCaseKind.rated || (c.kind == OrderCaseKind.done && !c.rateOpenAt(now));
    final current = allDone ? 4 : c.step - 1;
    final amount = o.payment != null && o.payment!.amount > 0 ? o.payment!.amount : o.price;
    final paid = o.paymentStatus == 'paid' || c.step >= 3;
    final payText = [
      if (amount > 0) orderMoney(amount, o.currency, lang),
      if (current >= 1) paid ? l.ordersPhasePaid : l.ordersPhasePending,
    ].join(orderSep);
    final state = orderStateLine(l, c, now);
    final work = o.startedAt != null
        ? '${l.ordersHistoryStarted}$orderSep${formatDateTime(o.startedAt)}'
        : (current == 2 ? state.title : '');
    final due = o.expectedCompletedAt;
    final result = o.completedAt != null && current >= 3
        ? '${l.ordersPhaseCompleted}$orderSep${formatDateTime(o.completedAt)}'
        : (due != null ? l.ordersDueOn(formatDateTime(due)) : l.ordersHistoryResultLater);
    final rows = [created, payText, work, result];
    return VerticalSteps(
      nodeSize: _node,
      announce: false,
      current: current,
      steps: [
        for (var i = 0; i < 4; i++)
          VerticalStep(title: labels[i], text: rows[i], statusIndex: i, ring: i == current ? c.ringAt(now) : null),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/application_card.dart';

import 'package:tezkor_himoya_app/features/orders/data/models/market_order.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_case.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_case_card.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_labels.dart';

/// «Arizalarim» kartasi (2026-12-02, egasi namunasi `design/references/2026-12-02/9.png`; avvalgi "Tanish karta" —
/// kuzatuv, holat qatori va tugmalar — ro'yxatdan olib tashlangan, ular buyurtma sahifasida): umumiy
/// [ApplicationCard] — "№ ISH raqami" (nusxalanadi), yuborilgan sana, xizmat nomi, mutaxassis va holat kapsulasi
/// ([orderPill]: navbat sizda — to'liq ko'k, jarayonda — och ko'k, yakunlangan — to'q yozuv, bekor — qizil).
///
/// Karta bosilsa — buyurtma sahifasi ([onTap]); baholash oynasi ochiq bo'lsa — [onRate] (sahifa baholash
/// bo'limiga surilgan). Kapsuladagi muddat (mutaxassis javobi, tanlov, baholash) tugaganda karta o'zi yangilanadi.
class OrderTile extends StatefulWidget {
  const OrderTile({super.key, required this.order, required this.onTap, this.onRate});

  final MarketOrder order;
  final VoidCallback onTap;

  /// Baholash oynasi ochiq bo'lsa (null — [onTap]).
  final VoidCallback? onRate;

  @override
  State<OrderTile> createState() => _OrderTileState();
}

class _OrderTileState extends State<OrderTile> {
  void _expired() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final o = widget.order;
    final c = OrderCase.of(o);
    final now = DateTime.now().toUtc();
    final lead = orderLeadOf(l, c);
    return ApplicationCard(
      number: o.workId,
      title: o.title.isNotEmpty ? serverText(context, o.title) : '—',
      date: o.createdAt,
      status: orderPill(l, c, now, onExpired: _expired),
      leadIcon: lead?.icon,
      leadText: lead?.text ?? '',
      onTap: c.rateOpenAt(now) ? (widget.onRate ?? widget.onTap) : widget.onTap,
    );
  }
}

/// Kartadagi "kim bilan": mutaxassis ismi; hali tanlanmagan — "Mutaxassis tanlanmoqda"; boshqasiga topshirilgan
/// (ismi yashirin) — "Yangi mutaxassisga topshirildi". Qaror kutilayotgan va mutaxassissiz yopilgan buyurtmada — yo'q
/// ([OrderCaseCard.showSellerOf] bilan bir qoida).
({IconData icon, String text})? orderLeadOf(AppLocalizations l, OrderCase c) {
  if (!OrderCaseCard.showSellerOf(c)) return null;
  final name = c.seller;
  if (name.isNotEmpty) return (icon: AppIcons.person, text: name);
  if (orderReplacing(c.order)) return (icon: AppIcons.group, text: l.ordersLeadHandover);
  return (icon: AppIcons.hourglass, text: l.ordersSpecialistPending);
}

/// Holat kapsulasi: qisqa nom, ohang va (mutaxassis javobi, tanlov, baholash) muddat sanog'i. Ma'nosi buyurtma
/// sahifasidagi holat qatori ([orderStateLine]) bilan bir xil; muddati o'tgan javob va tanlovda — sanoqsiz.
ApplicationStatus orderPill(AppLocalizations l, OrderCase c, DateTime now, {VoidCallback? onExpired}) {
  final o = c.order;
  ApplicationStatus pill(String label, ApplicationTone tone, {bool timed = false}) {
    final left = c.leftAt(now);
    final until = timed && left != null && left > Duration.zero ? c.deadline : null;
    return ApplicationStatus(label: label, tone: tone, until: until, onExpired: until == null ? null : onExpired);
  }

  switch (c.kind) {
    case OrderCaseKind.request:
      return pill(l.ordersPillRequest, ApplicationTone.active);
    case OrderCaseKind.payNow:
      // To'lov o'tgan, buyurtma holati hali yangilanmagan — "to'lang" deyilmaydi.
      return OrderCase.paidNow(o)
          ? pill(l.ordersPillPaid, ApplicationTone.active)
          : pill(l.ordersPillPay, ApplicationTone.action);
    case OrderCaseKind.payWait:
      return pill(l.ordersPillPayCheck, ApplicationTone.neutral);
    case OrderCaseKind.awaiting:
      return pill(l.ordersPillAwaiting, ApplicationTone.active, timed: true);
    case OrderCaseKind.choose:
      return pill(l.ordersPillChoose, ApplicationTone.action, timed: true);
    case OrderCaseKind.resolving:
      return pill(l.ordersPillResolving, ApplicationTone.active);
    case OrderCaseKind.starting:
      return pill(l.ordersPillStarting, ApplicationTone.active);
    case OrderCaseKind.working:
      if (o.workPaused || o.deadlinePaused) return pill(l.ordersPillPaused, ApplicationTone.neutral);
      if (orderLateWork(o)) {
        return o.status == 'quality_check'
            ? pill(l.ordersPillReview, ApplicationTone.active)
            : pill(l.ordersPillResult, ApplicationTone.active);
      }
      final due = o.expectedCompletedAt;
      if (due != null && !due.isAfter(now)) return pill(l.ordersPillOverdue, ApplicationTone.danger);
      return pill(l.ordersPillWorking, ApplicationTone.active);
    case OrderCaseKind.review:
      return pill(l.ordersPillReview, ApplicationTone.neutral);
    case OrderCaseKind.done:
      return c.rateOpenAt(now)
          ? pill(l.ordersPillRate, ApplicationTone.action, timed: true)
          : pill(l.ordersPillDone, ApplicationTone.done);
    case OrderCaseKind.rated:
      return pill(l.ordersPillDone, ApplicationTone.done);
    case OrderCaseKind.cancelled:
      if (o.status == 'refund_pending') return pill(l.ordersPillRefunding, ApplicationTone.neutral);
      if (o.status == 'refunded') return pill(l.ordersPillRefunded, ApplicationTone.done);
      return pill(l.ordersPillCancelled, ApplicationTone.danger);
  }
}

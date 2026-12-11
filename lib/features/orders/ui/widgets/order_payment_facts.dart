import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/receipt/order_receipt_button.dart';

import 'package:tezkor_himoya_app/features/orders/data/models/market_order.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_case.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_info_row.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_labels.dart';

/// "To'lov" kapsulasining ichi: summa, usul va holat; to'langan va ish
/// davom etayotgan bo'lsa — ko'k qalqon "Tezkor Himoya himoyasida" (brend
/// va'dasi, yashil emas); mutaxassis javobi kutilsa — "boshqa hech narsa
/// to'lanmaydi". To'langan bo'lsa — «Chekni ochish» (qog'oz chek, [OrderReceiptButton]; 2026-12-03).
class OrderPaymentFacts extends StatelessWidget {
  const OrderPaymentFacts({super.key, required this.c});

  final OrderCase c;

  /// Ko'rsatadigan narsa bormi.
  static bool shows(MarketOrder o) => o.price > 0 || o.payment != null;

  /// To'lov holati nomi.
  static String statusOf(AppLocalizations l, MarketOrder o) {
    final pay = o.payment;
    if (o.status == 'refunded' || o.paymentStatus == 'refunded' || pay?.status == 'refunded') {
      return l.ordersPhaseRefunded;
    }
    // Backend 2026-12-02: pulning bir qismi qaytarilgan (to'liq qaytarish — `refunded`).
    if (o.paymentStatus == 'partially_refunded' || (pay?.isPartlyRefunded ?? false)) {
      return l.ordersPhasePartlyRefunded;
    }
    if (o.paymentStatus == 'paid' || (pay?.isPaid ?? false)) return l.ordersPhasePaid;
    if (pay != null && pay.isFailed && !o.isStopped) return l.ordersPayFailedShort;
    // Yopilgan, to'lanmagan buyurtma — to'lov endi kutilmaydi.
    if (o.isStopped) return l.ordersPhaseCancelled;
    return l.ordersPhasePending;
  }

  /// Kapsula ostidagi qisqa qiymat: "450 000 so'm · To'langan".
  static String summary(AppLocalizations l, MarketOrder o, String lang) {
    final amount = _amount(o);
    return [if (amount > 0) orderMoney(amount, o.currency, lang), statusOf(l, o)].join(orderSep);
  }

  static num _amount(MarketOrder o) => o.payment != null && o.payment!.amount > 0 ? o.payment!.amount : o.price;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final o = c.order;
    final amount = _amount(o);
    final provider = orderProviderName(o.payment?.provider ?? '');
    final paid = o.paymentStatus == 'paid';
    // Pul platformada saqlanadi: to'langan va ish hali yakunlanmagan.
    final held = paid && !c.finished;
    final line = Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.6));
    final rows = <Widget>[
      if (amount > 0)
        OrderInfoRow(label: l.ordersPayAmount, value: orderMoney(amount, o.currency, lang), emphasize: true),
      if (provider.isNotEmpty) OrderInfoRow(label: l.ordersPayMethod, value: provider),
      OrderInfoRow(label: l.ordersFactStatus, value: statusOf(l, o)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[if (i > 0) line, rows[i]],
        if (held) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const IconTile(icon: AppIcons.shieldCheck, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.ordersPriceSafe,
                  // Qorong'i temada ko'k matn ochroq (kontrast ≥ 4.5:1).
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.brightness == Brightness.dark
                        ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)
                        : cs.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (c.kind == OrderCaseKind.awaiting && paid) ...[
          const SizedBox(height: 8),
          Text(
            l.ordersAwaitingPaid,
            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35),
          ),
        ],
        if (paid) ...[const SizedBox(height: 12), OrderReceiptButton(orderId: o.id, paymentId: o.payment?.id ?? '')],
      ],
    );
  }
}

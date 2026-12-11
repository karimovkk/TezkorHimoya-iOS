import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

import 'package:tezkor_himoya_app/features/seller_clients/data/models/client_records.dart';
import 'package:tezkor_himoya_app/features/seller_clients/data/models/client_work_order.dart';
import 'package:tezkor_himoya_app/features/seller_clients/logic/client_payments.dart';
import 'package:tezkor_himoya_app/features/seller_clients/ui/widgets/client_labels.dart';

/// Mijozning to'lovlari (shu advokat bilan): tepada jami — "Jami to'langan",
/// katta summa, to'lovlar soni va kutilayotgani; ostida har to'lov — summa,
/// qaysi xizmat uchun, holat, turi (avans, qo'shimcha …), usul va sana.
/// Eng yangisi birinchi. Faqat ko'rish; summalar backend qatorlaridan.
class ClientPaymentsCard extends StatelessWidget {
  const ClientPaymentsCard({super.key, required this.payments, this.orders = const []});

  final List<ClientPayment> payments;

  /// To'lov qaysi xizmat uchunligini yozish uchun.
  final List<ClientWorkOrder> orders;

  static String money(num amount, String currency, String lang) =>
      currency.toUpperCase() == 'UZS' ? formatSom(amount, lang) : '${formatAmount(amount)} $currency';

  static String kindLabel(AppLocalizations l, ClientPayKind k) => switch (k) {
    ClientPayKind.advance => l.sellerClientsPayKindAdvance,
    ClientPayKind.full => l.sellerClientsPayKindFull,
    ClientPayKind.extra => l.sellerClientsPayKindExtra,
    ClientPayKind.extension => l.sellerClientsPayKindExtension,
    ClientPayKind.none => '',
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final sum = ClientPaymentSummary.of(payments);
    final sorted = [...payments]
      ..sort((a, b) {
        final x = a.createdAt, y = b.createdAt;
        if (x == null && y == null) return 0;
        if (x == null) return 1;
        if (y == null) return -1;
        return y.compareTo(x);
      });
    final titles = {for (final o in orders) o.id: o.serviceTitle};
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final head = ClientLabels.join([
      ClientLabels.tight(l.sellerClientsPayments(payments.length)),
      if (sum.pending > 0) l.sellerClientsPendingSum(ClientLabels.tight(formatSom(sum.pending, lang))),
    ]);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Row(
                children: [
                  const TintedGlyph(icon: AppIcons.coins, size: 34),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.sellerClientsPaidTotal, style: muted?.copyWith(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 2),
                        Text(
                          formatSom(sum.paid, lang),
                          key: const ValueKey('client-payments-total'),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        FitText(head, minScale: 0.6, style: muted!),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final p in sorted) ...[
            Divider(height: 1, thickness: 0.6, indent: 56, color: cs.outlineVariant),
            _PaymentRow(key: ValueKey('client-payment-${p.id}'), payment: p, service: titles[p.orderId] ?? ''),
          ],
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({super.key, required this.payment, required this.service});

  final ClientPayment payment;
  final String service;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final p = payment;
    final paid = ClientPaymentSummary.isPaid(p);
    final about = service.isNotEmpty ? serverText(context, service) : serverText(context, p.description);
    final line = ClientLabels.join([
      ClientLabels.paymentStatus(l, p.status),
      ClientPaymentsCard.kindLabel(l, ClientPaymentSummary.kindOf(p)),
      ClientLabels.paymentMethod(l, p.method),
      formatDate(p.createdAt),
    ]);
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TintedGlyph(icon: AppIcons.receipt, size: 26, color: paid ? null : cs.onSurfaceVariant),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ClientPaymentsCard.money(p.amount, p.currency, lang),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (about.isNotEmpty) ...[const SizedBox(height: 2), FitText(about, minScale: 0.6, style: muted!)],
                    if (line.isNotEmpty) ...[const SizedBox(height: 2), FitText(line, minScale: 0.6, style: muted!)],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

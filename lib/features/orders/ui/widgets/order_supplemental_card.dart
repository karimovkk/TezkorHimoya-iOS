import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/payments/click_pay_controller.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/links.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/click_pay_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/orders/data/models/order_supplemental.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_countdown.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_info_row.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_labels.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_option_line.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_section.dart';

/// Mutaxassis so'ragan qo'shimcha to'lov: sarlavha va izoh, qolgan vaqt (och
/// ko'k qator), opsiyalar, qo'shimcha summa va yangi umumiy narx. Holat belgi
/// bilan farqlanadi.
///
/// 2026-11-21 dan (MOBILE §1.3) mijoz uni shu yerda Click yoki ATMOS orqali
/// to'laydi — kutilayotgan so'rovda havola yoki to'lov id si bo'lsa
/// ([OrderSupplemental.payable]):
/// - to'lov id si bor — umumiy [ClickPayCard] (ochish, kutish, havolani
///   yangilash, chek); holat `GET /payments/{id}` dan (asosiy buyurtma
///   allaqachon to'langan — [clickDomainAdditional]);
/// - faqat havola — "{Click/ATMOS} orqali to'lash" ([Links.openPayment]);
///   havolani yangilab bo'lmaydi, shuning uchun ilovaga qaytilganda buyurtma
///   qayta o'qiladi (`marketplace.*` hodisalarida — buyurtma sahifasi o'zi).
///
/// To'langach yoki holat o'zgarsa — [onRefresh] (buyurtma qayta o'qiladi; narx
/// backendda o'zi yangilanadi, ilova "to'landi" demaydi). Qolgan vaqt qizil
/// bo'lmaydi: qizil faqat xato va muddati o'tgan holat uchun (o'tgani —
/// "Muddati o'tdi" holati, o'z belgisi bilan). Ish kartasida bu holat qayta
/// yozilmaydi — shu karta egasi.
class OrderSupplementalCard extends StatefulWidget {
  const OrderSupplementalCard({super.key, required this.supplemental, this.orderId = '', this.onRefresh});

  final OrderSupplemental supplemental;

  /// Buyurtma id si (to'lov yozuvi — ilova qayta ochilganda shu buyurtmaga qaytiladi).
  final String orderId;

  /// Buyurtmani qayta o'qish (to'landi, holat o'zgardi, ilovaga qaytildi).
  final VoidCallback? onRefresh;

  @override
  State<OrderSupplementalCard> createState() => _OrderSupplementalCardState();
}

class _OrderSupplementalCardState extends State<OrderSupplementalCard> {
  /// Faqat havola bilan ochilgan to'lov sahifasidan ilovaga qaytishni kutadi.
  AppLifecycleListener? _life;

  @override
  void dispose() {
    _life?.dispose();
    super.dispose();
  }

  /// To'lov id si yo'q: havola o'zi ochiladi; ilovaga qaytilganda buyurtma qayta o'qiladi.
  Future<void> _openLink(String url) async {
    final l = AppLocalizations.of(context);
    _life ??= AppLifecycleListener(onResume: () => widget.onRefresh?.call());
    final ok = await Links.openPayment(url);
    if (!ok && mounted) showSnack(context, l.commonLinkFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final s = widget.supplemental;
    final (title, text, icon) = switch (s.status) {
      'approved' => (l.ordersSupApproved, l.ordersSupApprovedText, AppIcons.success),
      'rejected' => (l.ordersSupRejected, l.ordersSupRejectedText, AppIcons.cancel),
      'escalated' => (l.ordersSupEscalated, l.ordersSupEscalatedText, AppIcons.support),
      'expired' => (l.ordersSupExpired, l.ordersSupExpiredText, AppIcons.timerOff),
      'cancelled' => (l.ordersSupCancelled, l.ordersSupCancelledText, AppIcons.cancel),
      _ => (l.ordersSupPending, l.ordersSupPendingText, AppIcons.coins),
    };
    final pending = s.status == 'pending';
    final expires = s.expiresAt;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    return OrderSection(
      icon: icon,
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
          if (pending && expires != null)
            OrderCountdown(
              until: expires,
              builder: (context, left) => Padding(
                padding: const EdgeInsets.only(top: 12),
                child: StateBar(icon: AppIcons.timer, title: orderTimeLeft(l, left)),
              ),
            ),
          if (s.options.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l.ordersSupOptions, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            for (final o in s.options)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: OrderOptionLine(
                  icon: AppIcons.add,
                  label: o.label.isNotEmpty ? serverText(context, o.label) : l.ordersOption,
                  amount: o.amount != 0 ? '+${formatAmount(o.amount)}' : '',
                ),
              ),
          ],
          if (s.amount > 0 || s.newTotal > 0) ...[
            const SizedBox(height: 8),
            if (s.amount > 0) OrderInfoRow(label: l.ordersSupAmount, value: formatSom(s.amount, lang)),
            if (s.newTotal > 0)
              OrderInfoRow(label: l.ordersSupNewTotal, value: formatSom(s.newTotal, lang), emphasize: true),
          ],
          if (s.note.isNotEmpty) ...[const SizedBox(height: 8), Text(s.note, style: muted)],
          if (s.payable) ...[const SizedBox(height: 14), _pay(context, s)],
        ],
      ),
    );
  }

  /// To'lov amali: to'lov kartasi (id bor) yoki havolani ochuvchi tugma.
  Widget _pay(BuildContext context, OrderSupplemental s) {
    final l = AppLocalizations.of(context);
    final provider = hostedCheckoutProviders.contains(s.provider) ? s.provider : 'click';
    if (s.paymentId.isNotEmpty) {
      return ClickPayCard(
        args: ClickPayArgs(
          payment: ClickPayment(
            id: s.paymentId,
            status: PayStatus.pending,
            amount: s.amount.round(),
            currency: 'UZS',
            provider: provider,
            // Havolaning yoshi — so'rov yaratilgan vaqt (u ham noma'lum bo'lsa,
            // havola ishlatilmaydi: bosilganda o'sha to'lovga yangisi olinadi).
            url: s.createdAt != null ? s.paymentUrl : null,
          ),
          domainType: clickDomainAdditional,
          domainId: widget.orderId,
          issuedAt: s.createdAt,
        ),
        onPaid: widget.onRefresh,
        onRefresh: widget.onRefresh,
      );
    }
    final url = s.paymentUrl!;
    return WideButton(
      label: l.ordersSupPay(orderProviderName(provider)),
      icon: AppIcons.openExternal,
      onPressed: () => _openLink(url),
    );
  }
}

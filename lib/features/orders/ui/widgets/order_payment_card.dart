import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/payments/click_pay_controller.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/links.dart';
import 'package:tezkor_himoya_app/core/widgets/click_pay_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/orders/data/models/market_order.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_case.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_labels.dart';

/// To'lov kutilayotgan buyurtma — ish kartasidagi asosiy amal (2026-11-20;
/// 2026-11-21 dan faqat Click va ATMOS — MOBILE §1):
///
/// - Click / ATMOS — umumiy [ClickPayCard] (o'z kartasi, ish kartasi ostida):
///   buyurtmadagi havola ishlatilmaydi, bosilganda o'sha to'lovga yangisi
///   olinadi (`POST /payments/{id}/{click|atmos}/checkout`), yangi buyurtma
///   ochilmaydi;
/// - to'lov yozuvisiz (id siz), lekin Click/ATMOS sahifasi havolasi bor
///   ([OrderCase.payLinkOf]) — holat qatori va to'liq ko'k "{provayder}
///   orqali to'lash" ([Links.openPayment]);
/// - qolgani (eski, kutilayotgan qo'lda to'lov — `telegram_manual` va
///   provayderi noma'lum to'lov) — neytral "To'lov holati tekshirilmoqda",
///   "Yordam" va "Yangilash" (backend savoli 11). Telegram yoki operator
///   tasdig'i haqida gapirilmaydi.
///
/// Ikkala oxirgisida — "Yangilash" (buyurtma qayta o'qiladi). Ikkinchi hisob
/// (`POST /payments`) yaratilmaydi.
class OrderPaymentCard extends StatelessWidget {
  const OrderPaymentCard({super.key, required this.order, required this.onRefresh, required this.refreshing});

  final MarketOrder order;
  final VoidCallback onRefresh;
  final bool refreshing;

  /// Click yoki ATMOS hisobi (o'z kartasi bilan, ish kartasidan tashqarida).
  static bool hosted(MarketOrder o) {
    final pay = o.payment;
    return pay != null && hostedCheckoutProviders.contains(pay.provider) && pay.id.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pay = order.payment;
    // Click (shartnoma §14): havola yo'q yoki eskirgan bo'lsa — o'sha to'lov
    // uchun yangisi so'raladi (`POST /payments/{id}/click/checkout`), yangi
    // buyurtma ochilmaydi. Ochish, kutish va chek — Click kartasida.
    if (pay != null && hosted(order)) {
      // Buyurtmadagi havolaning yoshi noma'lum (20 daqiqa yashaydi) — u
      // ishlatilmaydi, bosilganda o'sha to'lovga yangisi olinadi.
      final p = ClickPayment.fromInfo(pay);
      return ClickPayCard(
        args: ClickPayArgs(
          payment: ClickPayment(
            id: p.id,
            status: p.status,
            amount: p.amount > 0 ? p.amount : order.price.round(),
            currency: p.currency,
            provider: p.provider,
            url: null,
          ),
          domainType: clickDomainOrder,
          domainId: order.id,
        ),
        onPaid: onRefresh,
        onRefresh: onRefresh,
      );
    }
    final url = OrderCase.payLinkOf(order);
    final provider = orderProviderName(pay?.provider ?? '');
    final refresh = WideButton(
      label: l.ordersRefresh,
      icon: AppIcons.refresh,
      kind: WideButtonKind.tonal,
      busy: refreshing,
      onPressed: refreshing ? null : onRefresh,
    );
    if (url != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StateBar(icon: AppIcons.wallet, title: l.ordersPayNowTitle, text: l.ordersPayLeadOnline(provider)),
          const SizedBox(height: 10),
          WideButton(
            label: l.ordersPayProceed(provider),
            icon: AppIcons.openExternal,
            onPressed: () async {
              final ok = await Links.openPayment(url);
              if (!ok && context.mounted) showSnack(context, l.commonLinkFailed);
            },
          ),
          const SizedBox(height: 10),
          refresh,
        ],
      );
    }
    // Eski kutilayotgan qo'lda to'lov yoki to'lov yozuvi yo'q — neytral holat.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StateBar(icon: AppIcons.hourglass, title: l.ordersPayCheckingOld, text: l.ordersWaitNote),
        const SizedBox(height: 10),
        refresh,
        const SizedBox(height: 4),
        Align(
          alignment: AlignmentDirectional.center,
          child: TextButton.icon(
            onPressed: () => context.push(Routes.support),
            icon: const Icon(AppIcons.support, size: 18),
            label: Text(l.commonSupport),
          ),
        ),
      ],
    );
  }
}

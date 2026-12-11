import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/receipt/order_receipt_button.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/supplemental_request.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_order_case.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/order_money_section.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_fact_row.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/work_labels.dart';

/// "To'lov" kapsulasining ichi: summa, to'lov holati (faqat to'lanmagan yoki
/// qaytarilgan bo'lsa — "To'langan" sahifada bir marta, ish kartasidagi ko'k
/// qalqon "To'langan — Tezkor Himoya kafolatida"), qo'shimcha to'lov so'rovi
/// holati (opsiyalar, summa, yangi narx, muddat va izoh) va "Qo'shimcha
/// to'lov so'rash" ([onRequest] — server ruxsat bersa; so'rov 24 soat amal
/// qiladi, tasdiqlanguncha ish to'xtaydi — oynada yozilgan).
///
/// 2026-11-23 (web bilan tenglik): summa ostida «Narx tarkibi» (qismlar,
/// omillar, oraliq, komissiya va «Sizga tushadi» — [OrderPriceBreakdown]) va
/// «Sizning to'lovlaringiz» (30/30/40 reja va backend qatorlari —
/// [OrderPayoutsView]; xato faqat shu yerda, "Qayta urinish" bilan). Ilova
/// pulni o'zi hisoblamaydi.
///
/// 2026-12-03: to'langan buyurtmada oxirida — «Chekni ochish» ([OrderReceiptButton]: ilova ichidagi qog'oz chek).
/// "Qo'shimcha to'lov so'rash" endi holat kartasidagi amallar qatorida ([onRequest] — boshqa joylar uchun qolgan).
///
/// Ranglar: faqat ko'k / to'q / kulrang (yashil va sariq yo'q).
///
/// Web: `components/marketplace/OrderExtras.tsx` (`SupplementalPanel`),
/// `order/OrderPricing.tsx`, `order/PayoutStages.tsx`.
class SellerOrderPayment extends StatelessWidget {
  const SellerOrderPayment({super.key, required this.c, this.onRequest});

  final SellerOrderCase c;

  /// "Qo'shimcha to'lov so'rash" (null — tugma yo'q).
  final VoidCallback? onRequest;

  /// To'lov holati matni ('' — server aytmagan).
  static String statusOf(AppLocalizations l, SellerOrder o) => switch (o.paymentStatus) {
    '' => '',
    'paid' => l.sellerWorkOrderPaid,
    'refunded' => l.sellerWorkOrderRefunded,
    'partially_refunded' => l.sellerWorkOrderPartlyRefunded,
    'refund_pending' => l.sellerWorkOrderRefundPending,
    _ => l.sellerWorkPhasePending,
  };

  /// To'lov holati alohida yoziladimi: to'langan bo'lsa — yo'q (ish kartasida bor).
  static bool showsStatus(SellerOrder o) => o.paymentStatus != 'paid';

  /// Kapsula ostidagi qisqa qiymat: summa, advokatga tushadigan qism (backend
  /// aytgan bo'lsa) va to'lanmagan bo'lsa — holati.
  static String summary(BuildContext context, SellerOrder o) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final net = o.pricing?.commission?.net ?? 0;
    return [
      if (o.price > 0) formatSom(o.price, lang),
      if (net > 0) l.orderMoneyNetShort(formatSom(net, lang)),
      if (showsStatus(o)) statusOf(l, o),
    ].where((s) => s.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final o = c.order;
    final sup = o.supplemental;
    final pricing = o.pricing;
    final request = onRequest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SellerFactRow(
          label: l.sellerOrdersPayAmount,
          value: o.price > 0 ? formatSom(o.price, lang) : '',
          emphasize: true,
        ),
        if (showsStatus(o)) SellerFactRow(label: l.sellerOrdersPayStatus, value: statusOf(l, o)),
        if (pricing != null && pricing.shows) ...[const SizedBox(height: 10), OrderPriceBreakdown(pricing: pricing)],
        if (OrderPayoutsView.wanted(o)) OrderPayoutsView(order: o),
        if (sup != null) ...[const SizedBox(height: 12), _Supplemental(request: sup)],
        if (request != null) ...[
          const SizedBox(height: 14),
          WideButton(
            label: l.sellerWorkSupTitle,
            icon: AppIcons.payments,
            kind: WideButtonKind.secondary,
            onPressed: request,
          ),
        ],
        if (o.paymentStatus == 'paid') ...[
          const SizedBox(height: 14),
          OrderReceiptButton(orderId: o.id, paymentId: o.paymentId),
        ],
      ],
    );
  }
}

/// Qo'shimcha to'lov so'rovi: holat qatori (kutilmoqda va tasdiqlangan —
/// ko'k, qolgani — kulrang), opsiyalar, summa, yangi umumiy narx va izoh.
class _Supplemental extends StatelessWidget {
  const _Supplemental({required this.request});

  final SupplementalRequest request;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final s = request;
    final (title, text) = WorkLabels.supplemental(l, s.status);
    final open =
        s.status == SupplementalStatus.pending ||
        s.status == SupplementalStatus.escalated ||
        s.status == SupplementalStatus.approved;
    final options = s.options.map((o) => serverText(context, o.label)).where((x) => x.isNotEmpty).join(', ');
    final expires = s.pending && s.expiresAt != null ? l.sellerWorkSupExpiresAt(formatDateTime(s.expiresAt)) : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StateBar(
          icon: s.status == SupplementalStatus.approved ? AppIcons.success : AppIcons.hourglass,
          title: title,
          text: [text, expires].where((x) => x.isNotEmpty).join('\n'),
          tone: open ? StateBarTone.info : StateBarTone.neutral,
        ),
        const SizedBox(height: 4),
        SellerFactRow(label: l.sellerWorkSupOptions, value: options),
        SellerFactRow(label: l.sellerWorkSupAmount, value: s.amount > 0 ? formatSom(s.amount, lang) : ''),
        SellerFactRow(
          label: l.sellerWorkSupNewTotal,
          value: s.newTotal > 0 ? formatSom(s.newTotal, lang) : '',
          emphasize: true,
        ),
        if (s.note.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(s.note, style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
        ],
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/phone_format.dart';

import 'package:tezkor_himoya_app/features/orders/data/models/market_order.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_case.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_info_row.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_labels.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_option_line.dart';

/// "Buyurtma tafsilotlari" kapsulasining ichi: mutaxassis telefoni (yashirilgan
/// yoki "To'lovdan keyin ochiladi"), paket, bog'lanish, bog'lanish tezligi,
/// qulay vaqt, izohingiz va tanlangan opsiyalar. Holat — ish kartasida,
/// mutaxassis ismi — ish kartasi boshida, sanalar — "Jarayon tarixi"da (bir
/// marta).
///
/// Katalog matnlari (paket, opsiya) ilova yozuvida; bog'lanish tezligi kod
/// bo'yicha tarjimadan (noma'lum kod — backend yozuvi); mijoz izohi
/// o'zgartirilmaydi.
class OrderFactsCard extends StatelessWidget {
  const OrderFactsCard({super.key, required this.order});

  final MarketOrder order;

  /// Egasi qarori 9 (kutilmoqda): xizmat yakunlangach (`phone_hidden_reason:
  /// service_closed`, MOBILE 2026-11-21 §6) telefon qatori yashirilmay,
  /// "Xizmat yakunlangan. Raqam yashirildi." ko'rsatilsinmi. Bugun — YO'Q:
  /// qator avvalgidek yashiriladi. Egasi tasdiqlasa — `true`.
  static const showServiceClosed = false;

  /// Ko'rsatadigan narsa bormi.
  static bool shows(MarketOrder o) =>
      _phone(o, closedRow: showServiceClosed) != _Phone.none ||
      o.packageTitle.isNotEmpty ||
      o.packageTier.isNotEmpty ||
      o.preferredChannel.isNotEmpty ||
      o.contactSpeed.isNotEmpty ||
      o.contactSpeedLabel.isNotEmpty ||
      o.preferredTime.isNotEmpty ||
      o.note.isNotEmpty ||
      o.selectedOptions.isNotEmpty;

  /// Kapsula ostidagi qisqa qiymat: paket · bog'lanish · tezlik.
  static String summary(BuildContext context, MarketOrder o) {
    final l = AppLocalizations.of(context);
    final speed = _speed(context, o);
    return [
      if (o.packageTitle.isNotEmpty) serverText(context, o.packageTitle),
      if (o.preferredChannel.isNotEmpty) orderChannelLabel(l, o.preferredChannel),
      if (speed.isNotEmpty) speed,
    ].join(orderSep);
  }

  /// Bog'lanish tezligi: kod bo'yicha tarjima, bo'lmasa backend yozuvi (ilova yozuvida).
  static String _speed(BuildContext context, MarketOrder o) {
    final known = orderSpeedLabel(AppLocalizations.of(context), o.contactSpeed);
    if (known.isNotEmpty) return known;
    return o.contactSpeedLabel.isNotEmpty ? serverText(context, o.contactSpeedLabel) : '';
  }

  /// Mutaxassis telefoni: ko'rsatiladi (yashirilgan), to'lovdan keyin ochiladi,
  /// xizmat yakunlangan ([closedRow] bo'lsa — [showServiceClosed]) yoki qator
  /// yo'q (mutaxassis hali yo'q / almashtirilmoqda / boshqa sabab).
  static _Phone _phone(MarketOrder o, {required bool closedRow}) {
    if (OrderCase.sellerNameOf(o).isEmpty) return _Phone.none;
    if (o.lawyerPhone.isNotEmpty) return _Phone.shown;
    final reason = o.lawyerPhoneHiddenReason;
    if (o.lawyerPhoneVisible == false && reason == 'service_closed') {
      return closedRow ? _Phone.serviceClosed : _Phone.none;
    }
    final locked = o.lawyerPhoneVisible == false && (reason.isEmpty || reason == 'payment_pending');
    return locked ? _Phone.afterPayment : _Phone.none;
  }

  /// "Mutaxassis telefoni" qatorining qiymati ('' — qator yo'q). [closedRow] —
  /// egasi qarori 9 kaliti (testlar ikkala holatni tekshiradi).
  @visibleForTesting
  static String phoneValue(AppLocalizations l, MarketOrder o, {bool closedRow = showServiceClosed}) =>
      switch (_phone(o, closedRow: closedRow)) {
        _Phone.shown => _phoneLine(o.lawyerPhone),
        _Phone.afterPayment => l.ordersPhoneHidden,
        _Phone.serviceClosed => l.ordersPhoneServiceClosed,
        _Phone.none => '',
      };

  /// Yashirilgan telefon ikki bo'lakda bo'linmaydi ("+998 90" va "*** ** 67"):
  /// tor joyda faqat ular orasidan qatorga o'tadi — oxirgi raqamlar yolg'iz qolmaydi.
  static String _phoneLine(String phone) {
    final parts = maskUzPhone(phone).split(' ');
    if (parts.length < 3) return parts.join('\u00A0');
    return '${parts.take(2).join('\u00A0')} ${parts.skip(2).join('\u00A0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final o = order;
    final speed = _speed(context, o);
    final phone = phoneValue(l, o);
    final rows = <(String, String)>[
      if (phone.isNotEmpty) (l.ordersFactSellerPhone, phone),
      if (o.packageTitle.isNotEmpty || o.packageTier.isNotEmpty)
        (
          l.ordersFactPackage,
          [o.packageTitle, o.packageTier].where((s) => s.isNotEmpty).map((s) => serverText(context, s)).join(orderSep),
        ),
      if (o.preferredChannel.isNotEmpty) (l.ordersFactChannel, orderChannelLabel(l, o.preferredChannel)),
      if (speed.isNotEmpty) (l.ordersFactContactSpeed, speed),
      if (o.preferredTime.isNotEmpty) (l.ordersFactTime, o.preferredTime),
      if (o.note.isNotEmpty) (l.ordersFactNote, o.note),
    ];
    final line = Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.6));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[if (i > 0) line, OrderInfoRow(label: rows[i].$1, value: rows[i].$2)],
        if (o.selectedOptions.isNotEmpty) ...[
          if (rows.isNotEmpty) line,
          const SizedBox(height: 10),
          Text(l.ordersOptionsTitle, style: theme.textTheme.labelLarge),
          const SizedBox(height: 2),
          for (final opt in o.selectedOptions)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OrderOptionLine(
                icon: AppIcons.check,
                label: opt.label.isNotEmpty ? serverText(context, opt.label) : l.ordersOption,
                amount: opt.amount != 0 ? '+${orderMoney(opt.amount, 'UZS', lang)}' : '',
              ),
            ),
        ],
      ],
    );
  }
}

/// Mutaxassis telefoni qatori.
enum _Phone { none, shown, afterPayment, serviceClosed }

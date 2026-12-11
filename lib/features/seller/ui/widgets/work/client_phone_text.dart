import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/utils/phone_format.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/phone_gate.dart';

/// Mijoz telefoni: backend bergan bo'lsa — to'liq (`displayPhone`), yashirin
/// bo'lsa sababi ("to'lovdan keyin ochiladi", "xizmat yakunlangach
/// yashirildi" yoki "yashirilgan").
///
/// 2026-11-21 (MOBILE §6): backend raqamni faqat to'langan, faol buyurtmada
/// beradi (`phone_visible`); qolgan paytda `phone: null` va sabab
/// (`payment_pending` / `service_closed`). 2026-12-03 (egasi: "xizmat faol
/// bo'lsa nomer ko'rib turishi kerak") — backend bergan raqam yulduzchasiz,
/// veb-saytdagidek.
///
/// Web: `components/marketplace/order/phone.ts` (`clientPhoneShow`).
class ClientPhoneText extends StatelessWidget {
  const ClientPhoneText({super.key, required this.phone, required this.gate, this.paid = true});

  final String phone;
  final PhoneGate gate;

  /// Buyurtma to'langanmi (server aytmasa, to'lovgacha yashirin).
  final bool paid;

  /// Ko'rsatiladigan matn ('' — raqam ham, sabab ham yo'q).
  static String textOf(AppLocalizations l, {required String phone, required PhoneGate gate, bool paid = true}) {
    if (gate.hidden) {
      if (gate.closed) return l.sellerWorkPhoneServiceClosed;
      return gate.waitsForPayment ? l.sellerWorkPhoneAfterPayment : l.sellerWorkPhoneHidden;
    }
    if (gate.visible != true && !paid) return l.sellerWorkPhoneAfterPayment;
    return phone.isEmpty ? '' : displayPhone(phone);
  }

  @override
  Widget build(BuildContext context) {
    final text = textOf(AppLocalizations.of(context), phone: phone, gate: gate, paid: paid);
    return Text(text.isEmpty ? '—' : text);
  }
}

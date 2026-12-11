import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order.dart';

/// Advokat buyurtmasidagi forma sahifalari boshidagi kontekst kartasi (2026-12-02, namunadagi "logo, nom, yuridik
/// nom"): fonsiz glif ([icon]), xizmat nomi va "ISH MP-… · Mijoz" — qaysi buyurtma ustida ishlayotgani darhol
/// ko'rinsin.
FormHeadCard sellerOrderHead(BuildContext context, SellerOrder o, {required IconData icon}) {
  final l = AppLocalizations.of(context);
  final client = o.clientName.trim();
  final parts = [if (o.workId.isNotEmpty) '${l.sellerOrdersCase} ${o.workId}', if (client.isNotEmpty) client];
  return FormHeadCard(
    icon: icon,
    title: o.title.isNotEmpty ? serverText(context, o.title) : l.sellerWorkOrderTitle,
    subtitle: parts.join(' · '),
  );
}

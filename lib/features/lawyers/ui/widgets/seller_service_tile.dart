import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/lawyer_profile.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/client_order_ref.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_service.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_labels.dart';

/// Profildagi xizmat qatori (yadrodagi [LawyerProfileServiceRow]): nom,
/// kategoriya, narx va muddat, "Sotib olish" / "Sotib olingan".
/// Butun qator bosiladi: sotib olingan bo'lsa — mavjud buyurtma, aks holda
/// xizmat sahifasi ([onOpen], 2026-11-19; berilmasa — sotib olish); sahifa
/// ochilishini o'ngdagi "›" bildiradi. "Sotib olish" tugmasi —
/// to'g'ridan-to'g'ri xarid ([onBuy]).
///
/// Narx 0 — "Narx kelishiladi", sotib olib bo'lmaydi. [canBuy] false —
/// tugma ko'rsatilmaydi (o'z profili, sotuvchi akkaunti, tasdiqlanmagan yoki band).
class SellerServiceTile extends StatelessWidget {
  const SellerServiceTile({
    super.key,
    required this.service,
    required this.canBuy,
    required this.onBuy,
    this.bought,
    this.onOpenOrder,
    this.onOpen,
  });

  final MarketService service;
  final bool canBuy;
  final VoidCallback onBuy;

  /// Qator bosilganda — xizmat sahifasi (xarid yopiq yoki narx kelishiladigan
  /// bo'lsa ham ochiladi, sababini sahifa aytadi).
  final VoidCallback? onOpen;

  /// Shu xizmat bo'yicha ochiq buyurtma.
  final ClientOrderRef? bought;
  final VoidCallback? onOpenOrder;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final svc = service;
    final category = svc.categoryTitle.isEmpty ? '' : serverText(context, categoryLabel(l, svc.categoryTitle));
    final buyable = canBuy && svc.price > 0 && bought == null;
    return LawyerProfileServiceRow(
      title: serverText(context, svc.title),
      category: category,
      duration: deliveryLabel(l, svc.deliveryMinutes),
      note: svc.experienceNote,
      badge: svc.isSponsored ? l.lawyersCardPromoted : '',
      price: svc.price > 0 ? formatSom(svc.price, lang) : l.lawyersPriceAsk,
      priceMuted: svc.price <= 0,
      priceHint: svc.priceCapped ? l.lawyersPriceCapped : '',
      doneLabel: bought != null ? l.lawyersDetailBought : '',
      actionLabel: bought == null && canBuy ? l.lawyersDetailBuy : '',
      onAction: svc.price > 0 ? onBuy : null,
      onTap: bought != null ? onOpenOrder : (onOpen ?? (buyable ? onBuy : null)),
      chevron: bought == null && onOpen != null,
    );
  }
}

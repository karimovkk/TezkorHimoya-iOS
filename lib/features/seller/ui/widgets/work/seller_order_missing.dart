import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/info_capsule.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/seller/logic/work/negotiation_inbox.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_negotiation_panel.dart';

/// Buyurtma topilmadi (to'lovi hali tasdiqlanmagan yoki boshqa ijrochiga
/// o'tgan). Shu buyurtma bo'yicha narx taklifi kelgan bo'lsa
/// ([notedNegotiationProvider]) — "topilmadi" o'rniga izoh va taklif paneli:
/// qabul, o'z narxi yoki rad (`PATCH /marketplace/negotiations/{id}`).
/// Aks holda — "Buyurtma topilmadi" va "Buyurtmalar" (Faol).
///
/// Web: `components/marketplace/order/OrderDetailPage.tsx` (`status ===
/// "missing"` → `placeholder` va `NegotiationPanel`).
class SellerOrderMissing extends ConsumerWidget {
  const SellerOrderMissing({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final noted = ref.watch(notedNegotiationProvider(orderId)).value;
    if (noted == null) {
      return EmptyView(
        icon: AppIcons.duoSearch,
        title: l.sellerWorkOrderMissingTitle,
        message: l.sellerWorkOrderMissingText,
        action: WideButton(
          label: l.shellRequests,
          icon: AppIcons.receipt,
          kind: WideButtonKind.secondary,
          onPressed: () => openRoute(context, Routes.sellerRequestsAt(Routes.sectionActive)),
        ),
      );
    }
    final inset = MediaQuery.paddingOf(context).bottom;
    return RefreshIndicator.adaptive(
      onRefresh: () => ref.read(notedNegotiationProvider(orderId).notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 8, 16, 28 + inset),
        children: [
          StateBar(icon: AppIcons.info, title: '', text: l.sellerOrdersMissingNegotiation),
          const SizedBox(height: 12),
          InfoCapsule(
            icon: AppIcons.coins,
            title: l.sellerWorkNegTitle,
            summary: SellerNegotiationPanel.summary(l, noted),
            initiallyOpen: true,
            child: SellerNegotiationPanel.noted(orderId: orderId),
          ),
        ],
      ),
    );
  }
}

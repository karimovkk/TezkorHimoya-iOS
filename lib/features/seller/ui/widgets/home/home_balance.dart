import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/cabinet_data.dart';
import 'package:tezkor_himoya_app/features/seller/logic/payouts/balance_privacy.dart';
import 'package:tezkor_himoya_app/features/seller/logic/payouts/balance_sync.dart';
import 'package:tezkor_himoya_app/features/seller/logic/payouts/seller_balance.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/balance_card.dart';

/// Bosh sahifadagi balans bloki (2026-11-21) — [SellerBalanceCard] ga kerakli
/// hamma narsa: kabinet moliyasi ([sellerFinanceOf], yangi so'rov yo'q), hisob
/// ID'si (sessiyadan) va to'lov hodisalarida yangilanish
/// ([sellerBalanceSyncProvider]). [onTap] — "Hisob-kitob" sahifasini ochadi;
/// [ai] — kartaning pastki tasmasidagi TH AI maydoni (2026-12-02), [panelKey] —
/// tanishtiruvdagi balans nishoni. Kapsulada ko'z (summani yashirish — [balanceHiddenProvider]) va
/// "Hisob-kitob" belgisi.
///
/// Tasdiqlanmagan hisobda chizilmaydi (web ham pul ko'rsatmaydi; bosh sahifa
/// uni baribir qo'ymaydi — bu himoya).
///
/// 2026-12-03: [header] berilsa — sahifa boshi (chetdan chetga ko'k panel, tepada sarlavha belgilari; karta emas).
class SellerHomeBalance extends ConsumerWidget {
  const SellerHomeBalance({super.key, required this.cabinet, required this.onTap, this.ai, this.panelKey, this.header});

  final CabinetData cabinet;
  final VoidCallback onTap;
  final Widget? ai;
  final Key? panelKey;
  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (cabinet.limitedAccess) return const SizedBox.shrink();
    ref.watch(sellerBalanceSyncProvider);
    final id = ref.watch(sessionProvider.select((s) => s.user?.lexgoId ?? ''));
    return SellerBalanceCard(
      finance: sellerFinanceOf(cabinet.stats),
      accountId: id,
      onTap: onTap,
      onHistory: onTap,
      hidden: ref.watch(balanceHiddenProvider),
      onToggleHidden: () => ref.read(balanceHiddenProvider.notifier).toggle(),
      ai: ai,
      panelKey: panelKey,
      header: header,
    );
  }
}

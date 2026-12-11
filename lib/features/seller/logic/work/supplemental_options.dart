import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/seller_orders_repository.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_order_controller.dart';

/// Buyurtmada mijozdan qo'shimcha to'lov so'rash uchun opsiya qolganmi (2026-12-03, egasi: "opsiya bo'lmasa bu
/// xizmatda yo'q bo'lishi kerak, chiqmasligi kerak").
///
/// Xizmat (yoki paket) opsiyalari (`GET /marketplace/services/{id}/price-options`) dan buyurtmada to'langanlari
/// ayirilgach biror opsiya qolsa — true. Buyurtmaning xizmati, paketi yoki to'langan opsiyalari o'zgarsa qayta
/// so'raladi; xato — false (amal ko'rinmaydi; sahifani tortib yangilaganda qayta so'raladi).
final sellerSupplementalOptionsProvider = FutureProvider.autoDispose.family<bool, String>((ref, orderId) async {
  await ref.watch(
    sellerOrderProvider(orderId)
        .selectAsync((o) => '${o.serviceId}|${o.packageId}|${o.selectedOptions.map((x) => x.id).join(',')}'),
  );
  final order = ref.read(sellerOrderProvider(orderId)).value;
  if (order == null) return false;
  final paid = {for (final x in order.selectedOptions) x.id};
  try {
    final sections = await ref.read(sellerOrdersRepositoryProvider).priceOptions(order);
    return sections.any((s) => s.options.any((x) => !paid.contains(x.id)));
  } on ApiError {
    return false;
  }
});

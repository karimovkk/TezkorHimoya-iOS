import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/orders/data/models/order_refund.dart';
import 'package:tezkor_himoya_app/features/orders/data/models/order_resolution_offer.dart';

/// Ijrochi rad etgan yoki 30 daqiqada javob bermagan buyurtma bo'yicha
/// call-markaz qarori (`resolution`): mijozga taklif va qaytarish holati.
/// Tanlov faqat server [canChoose] desa ko'rsatiladi.
///
/// Web: `resolutionOf` (`law/lib/services/resolution.ts`).
class OrderResolution {
  const OrderResolution({required this.offer, required this.refund, required this.canChoose});

  final OrderResolutionOffer? offer;
  final OrderRefund? refund;
  final bool canChoose;

  /// Bo'sh obyekt yoki taklif, qaytarish va `can_choose` yo'q bo'lsa — null.
  static OrderResolution? tryParse(Object? v) {
    final d = dict(v);
    if (d.isEmpty) return null;
    final offer = OrderResolutionOffer.tryParse(d['offer']);
    final refund = OrderRefund.tryParse(d['refund']);
    if (offer == null && refund == null && d['can_choose'] != true) return null;
    return OrderResolution(offer: offer, refund: refund, canChoose: d['can_choose'] == true);
  }
}

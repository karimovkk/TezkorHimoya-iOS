import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';

/// Katalog elementining narx qoidalari (web `catalogPricingOf`). Butun so'm.
///
/// 2026-11-21 (MOBILE §9, FRONTEND §3): `pricing_limits` da `min_allowed` va
/// `max_allowed` (hisoblangan narx; tavsiya ham shu) — avval ular, keyin
/// eski kalitlar. Yangi katalog xizmatida ham "Ruxsat etilgan oraliq" va
/// formadagi chegara tekshiruvi shundan ishlaydi.
class CatalogPricing {
  const CatalogPricing({
    required this.recommended,
    required this.minimum,
    required this.maximum,
    required this.discountPercent,
  });

  final int recommended;

  /// E'londagi eng past narx (0 — cheklanmagan).
  final int minimum;

  /// Eng yuqori narx (0 — belgilanmagan).
  final int maximum;
  final num? discountPercent;

  static CatalogPricing? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final d = dict(raw);
    if (d.isEmpty) return null;
    final pct = numOrNull(d['maximum_listing_discount_percent']);
    int nonNeg(int v) => v < 0 ? 0 : v;
    return CatalogPricing(
      recommended: nonNeg(uzs(d, const ['recommended_price', 'max_allowed'])),
      minimum: nonNeg(uzs(d, const ['min_allowed', 'minimum_listing_price'])),
      maximum: nonNeg(uzs(d, const ['max_allowed', 'maximum_price'])),
      discountPercent: pct != null && pct >= 0 && pct <= 100 ? pct : null,
    );
  }
}

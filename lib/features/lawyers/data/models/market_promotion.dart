import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Sotuvchining pullik reklamasi ("Top" belgisi uchun).
///
/// Web: `marketplace.ts` → `normPromotion`.
class MarketPromotion {
  const MarketPromotion({
    required this.id,
    required this.active,
    required this.packageTitle,
    required this.daysLeft,
    required this.boostScore,
    required this.serviceId,
    required this.serviceTitle,
  });

  final String id;
  final bool active;
  final String packageTitle;
  final num daysLeft;
  final num boostScore;
  final String serviceId;
  final String serviceTitle;

  /// `promotion` yo'q (null) bo'lsa null.
  static MarketPromotion? fromJsonOrNull(Object? v) {
    if (v == null) return null;
    final j = dict(v);
    return MarketPromotion(
      id: str(j['id'] ?? j['promotion_id']),
      active: j['active'] == true,
      packageTitle: str(j['package_title']),
      daysLeft: numOf(j['days_left']),
      boostScore: numOf(j['boost_score']),
      serviceId: str(j['service_id']),
      serviceTitle: str(j['service_title']),
    );
  }
}

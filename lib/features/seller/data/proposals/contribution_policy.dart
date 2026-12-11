import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Xizmat taklif qilish siyosati (`GET /marketplace/me/service-contributions` → `policy`): muallif ulushi foizi va
/// uni yoqish shartlari — xizmatni yoqqan hamkasblar soni va sotuvlar soni. Raqamlarni Tezkor Himoya o'zgartiradi,
/// ilova o'zi yozmaydi; kelmagani (yoki 0) — null.
class ContributionPolicy {
  const ContributionPolicy({this.authorSharePercent, this.minEnabledSellers, this.minSales});

  final num? authorSharePercent;
  final int? minEnabledSellers;
  final int? minSales;

  /// Ikkala shart ham ma'lum.
  bool get hasThresholds => minEnabledSellers != null && minSales != null;

  /// Javobdagi `policy`; yo'q yoki bo'sh — null.
  static ContributionPolicy? fromBody(Object? body) {
    final p = dict(dict(body)['policy']);
    if (p.isEmpty) return null;
    final percent = numOrNull(p['author_share_percent']);
    int? count(Object? v) => switch (intOrNull(v)) {
      final n? when n > 0 => n,
      _ => null,
    };
    return ContributionPolicy(
      authorSharePercent: percent != null && percent > 0 ? percent : null,
      minEnabledSellers: count(p['author_share_min_enabled_sellers']),
      minSales: count(p['author_share_min_sales']),
    );
  }
}

import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/feature_access.dart';

/// Joriy obuna imkoniyatlari va limitlari: `GET /subscriptions/me/features`.
/// `subscription_id` bo'sh — obuna yo'q.
/// Web manbasi: `law/lib/services/subscriptionContract.ts` (`getMyFeatures`).
class MyFeatures {
  const MyFeatures({
    required this.subscriptionId,
    required this.planId,
    required this.items,
    this.planVersion,
  });

  final String subscriptionId;
  final String planId;
  final int? planVersion;

  /// `feature_key` siz elementlar tashlanadi.
  final List<FeatureAccess> items;

  bool get hasSubscription => subscriptionId.isNotEmpty;

  factory MyFeatures.fromJson(Object? v) {
    final d = dict(v);
    return MyFeatures(
      subscriptionId: str(d['subscription_id']),
      planId: str(d['plan_id']),
      planVersion: numOrNull(d['plan_version'])?.round(),
      items: listOf(d['items']).map(FeatureAccess.fromJson).where((f) => f.key.isNotEmpty).toList(),
    );
  }
}

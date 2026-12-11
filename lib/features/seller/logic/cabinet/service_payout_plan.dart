import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/providers.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_payout_plan.dart';

/// Xizmatning to'lov rejasi (2026-12-03 MD §1.1). Oyna ochilganda bir marta o'qiladi.
final servicePayoutPlanProvider = FutureProvider.autoDispose.family<ServicePayoutPlan, String>((ref, serviceId) async {
  final body = await ref
      .read(apiClientProvider)
      .get('/marketplace/services/${Uri.encodeComponent(serviceId)}/payout-plan');
  return ServicePayoutPlan.fromJson(body);
});

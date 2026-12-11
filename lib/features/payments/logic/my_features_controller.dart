import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_features.dart';
import 'package:tezkor_himoya_app/features/payments/data/payments_repository.dart';

/// Joriy obuna imkoniyatlari va ishlatilishi (`GET /subscriptions/me/features`).
/// null — obuna yo'q (bo'sh `subscription_id`, 404/405/501 yoki boshqa xato,
/// web bilan bir xil).
final myFeaturesProvider =
    AsyncNotifierProvider.autoDispose<MyFeaturesController, MyFeatures?>(MyFeaturesController.new);

class MyFeaturesController extends AsyncNotifier<MyFeatures?> {
  @override
  Future<MyFeatures?> build() async {
    try {
      final features = await ref.read(paymentsRepositoryProvider).myFeatures();
      return features.hasSubscription ? features : null;
    } on ApiError {
      return null;
    }
  }
}

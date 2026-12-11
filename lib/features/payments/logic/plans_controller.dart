import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';
import 'package:tezkor_himoya_app/features/payments/data/payments_repository.dart';
import 'package:tezkor_himoya_app/features/payments/logic/my_features_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/my_subscription_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/payment_history_controller.dart';

/// Faol tariflar (`GET /subscription-plans`).
final plansProvider = AsyncNotifierProvider.autoDispose<PlansController, List<SubscriptionPlan>>(PlansController.new);

/// Tarif hodisasi: `subscription.*` (faollashdi, so'rov tasdiqlandi/rad
/// etildi, ...) yoki yordamchi yaratgan to'lov.
bool isSubscriptionEvent(Map<String, dynamic> event) {
  final name = str(event['event']);
  return name.startsWith('subscription.') || name == 'support.assist_subscription_checkout_created';
}

class PlansController extends AsyncNotifier<List<SubscriptionPlan>> {
  @override
  Future<List<SubscriptionPlan>> build() async {
    _listenLive();
    return ref.read(paymentsRepositoryProvider).plans();
  }

  /// Tarif hodisalari kelganda yoki socket qayta ulanganda tariflar, obuna
  /// va to'lovlar qayta o'qiladi (web: `PlansPanel`, 400 ms kechikish bilan).
  void _listenLive() {
    final socket = ref.read(userSocketProvider);
    Timer? debounce;
    void schedule() {
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 400), () {
        if (!ref.mounted) return;
        ref.invalidate(mySubscriptionProvider);
        ref.invalidate(myFeaturesProvider);
        ref.invalidate(paymentHistoryProvider);
        ref.invalidateSelf();
      });
    }

    final events = socket.events.where(isSubscriptionEvent).listen((_) => schedule());
    final resync = socket.reconnected.listen((_) => schedule());
    ref.onDispose(() {
      debounce?.cancel();
      events.cancel();
      resync.cancel();
    });
  }
}

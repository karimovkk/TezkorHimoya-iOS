import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_subscription.dart';
import 'package:tezkor_himoya_app/features/payments/data/payments_repository.dart';

/// Joriy obuna (`GET /clients/me` `.subscription`). null — obuna yo'q.
final mySubscriptionProvider = AsyncNotifierProvider.autoDispose<MySubscriptionController, MySubscription?>(
  MySubscriptionController.new,
);

class MySubscriptionController extends AsyncNotifier<MySubscription?> {
  @override
  Future<MySubscription?> build() async {
    try {
      return await ref.read(paymentsRepositoryProvider).mySubscription();
    } on ApiError catch (e) {
      // Web kabi: profilni o'qib bo'lmasa — obuna yo'q. Tarmoq va server
      // xatosi esa "Qayta urinish" bilan ko'rsatiladi.
      if (e.isNetwork || e.isServerError) rethrow;
      return null;
    }
  }

  /// "Obunani bekor qilish" = avtomatik yangilanishni o'chirish
  /// (`PATCH /subscriptions/{id}/auto-renew {auto_renew: false}`); to'langan
  /// davr saqlanadi. [fallbackSubscriptionId] — `/subscriptions/me/features`
  /// dagi id (profil id bermasa).
  Future<void> cancelRenewal({String fallbackSubscriptionId = ''}) async {
    final sub = state.value;
    final id = sub != null && sub.id.isNotEmpty ? sub.id : fallbackSubscriptionId;
    if (id.isEmpty) return;
    await ref.read(paymentsRepositoryProvider).setAutoRenew(id, false);
    if (!ref.mounted) return;
    if (sub != null) state = AsyncData(sub.copyWith(autoRenew: false));
  }

  /// Avtoto'lov kalitini almashtiradi (`PATCH /subscriptions/{id}/auto-renew`;
  /// web `AutopayCard.toggle`): holat darhol yangilanadi, xato bo'lsa qaytariladi
  /// va xato chaqiruvchiga qaytadi. Pul yechilmaydi — faqat sozlama.
  /// [fallbackSubscriptionId] — profil id bermasa, `/subscriptions/me/features` dagi.
  Future<void> setRenewal(bool on, {String fallbackSubscriptionId = ''}) async {
    final sub = state.value;
    final id = sub != null && sub.id.isNotEmpty ? sub.id : fallbackSubscriptionId;
    if (id.isEmpty) return;
    final before = sub?.autoRenew;
    if (sub != null) state = AsyncData(sub.copyWith(autoRenew: on));
    try {
      await ref.read(paymentsRepositoryProvider).setAutoRenew(id, on);
    } catch (_) {
      final now = state.value;
      if (ref.mounted && now != null) state = AsyncData(now.withAutoRenew(before));
      rethrow;
    }
  }

  /// Yangilanish tanlovi boshqa joyda (to'lov sahifasida) saqlandi — karta
  /// darhol shuni ko'rsatadi (web `PlansPanel` kabi, profil qayta o'qilmaydi).
  void autoRenewSaved(bool autoRenew) {
    final sub = state.value;
    if (sub != null) state = AsyncData(sub.copyWith(autoRenew: autoRenew));
  }
}

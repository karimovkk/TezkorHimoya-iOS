import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_contract.dart';
import 'package:tezkor_himoya_app/features/payments/data/payments_repository.dart';

/// Obuna shartnomasi (`GET /subscriptions/{id}/contract`), obuna id si bo'yicha.
/// O'qib bo'lmasa — null (web kabi: "Mening tarifim" shartnomasiz ko'rinadi);
/// faqat tarmoq va server xatosi xato holati bo'ladi ("Qayta urinish").
final subscriptionContractProvider = AsyncNotifierProvider.autoDispose
    .family<SubscriptionContractController, SubscriptionContract?, String>(SubscriptionContractController.new);

class SubscriptionContractController extends AsyncNotifier<SubscriptionContract?> {
  SubscriptionContractController(this.subscriptionId);

  final String subscriptionId;

  /// Rozilik yuborilmoqda (takroriy bosish yuborilmaydi).
  bool _sending = false;

  @override
  Future<SubscriptionContract?> build() async {
    if (subscriptionId.isEmpty) return null;
    try {
      return await ref.read(paymentsRepositoryProvider).subscriptionContract(subscriptionId);
    } on ApiError catch (e) {
      if (e.isNetwork || e.isServerError) rethrow;
      return null;
    }
  }

  /// «Yangi shartlarga roziman» — `POST /subscriptions/{id}/renewal-consent
  /// {accepted: true}`. Faqat foydalanuvchi aniq bosganda chaqiriladi; xato
  /// chaqiruvchiga qaytadi. Muvaffaqiyatda shartnoma "rozilik berilgan" bo'ladi.
  Future<void> consent() async {
    final cur = state.value;
    // Rozilik bir marta: yuborilayotgan yoki allaqachon berilgan bo'lsa — qayta yuborilmaydi.
    if (cur == null || _sending || cur.consentGiven) return;
    _sending = true;
    try {
      await ref.read(paymentsRepositoryProvider).giveRenewalConsent(cur.subscriptionId);
      if (!ref.mounted) return;
      final latest = state.value ?? cur;
      state = AsyncData(
        SubscriptionContract(
          subscriptionId: latest.subscriptionId,
          status: latest.status,
          title: latest.title,
          names: latest.names,
          version: latest.version,
          prices: latest.prices,
          entitlements: latest.entitlements,
          termsChanged: latest.termsChanged,
          consent: RenewalConsent(accepted: true, at: DateTime.now().toUtc()),
          next: latest.next,
        ),
      );
    } finally {
      _sending = false;
    }
  }
}

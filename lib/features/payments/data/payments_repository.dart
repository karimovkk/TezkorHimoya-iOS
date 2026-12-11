import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/payments/payment_info.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_features.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_subscription.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/payment_card.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/payment_record.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/plan_purchase.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/plan_quote.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_contract.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';
import 'package:tezkor_himoya_app/features/payments/data/payments_api.dart';

final paymentsRepositoryProvider = Provider<PaymentsRepository>((ref) {
  final client = ref.watch(apiClientProvider);
  return PaymentsRepository(PaymentsApi(client), client);
});

/// Tariflar va to'lovlar: JSON → model.
class PaymentsRepository {
  PaymentsRepository(this._api, this._client);

  final PaymentsApi _api;
  final ApiClient _client;

  /// Faqat faol tariflar (`is_active` yo'q — faol).
  Future<List<SubscriptionPlan>> plans() async =>
      SubscriptionPlan.listFromBody(await _api.plans()).where((p) => p.isActive).toList();

  Future<PlanQuote> quote(String planId, BillingPeriod period) async =>
      PlanQuote.fromJson(await _api.quote(planId, period.wire));

  /// null — obuna yo'q.
  Future<MySubscription?> mySubscription() async => MySubscription.fromProfile(await _api.clientMe());

  Future<MyFeatures> myFeatures() async => MyFeatures.fromJson(await _api.myFeatures());

  Future<void> setAutoRenew(String subscriptionId, bool autoRenew) async {
    await _api.setAutoRenew(subscriptionId, autoRenew);
  }

  /// Tarif xaridi (`POST /subscription-plans/{id}/purchase`) — HAQIQIY PUL,
  /// faqat foydalanuvchi "To'lash" ni bosganda. [provider] bo'sh — backend
  /// o'zi tanlaydi.
  Future<PlanPurchase> purchasePlan(
    String planId,
    BillingPeriod period, {
    required bool autoRenew,
    String provider = '',
  }) async => PlanPurchase.fromJson(
    await _api.purchasePlan(planId, billingPeriod: period.wire, autoRenew: autoRenew, provider: provider),
    planId: planId,
  );

  /// `GET /payments/{id}` — to'lov holati.
  Future<PaymentInfo> payment(String paymentId) => fetchPayment(_client, paymentId);

  Future<List<PaymentRecord>> payments() async => PaymentRecord.listFromBody(await _api.payments());

  /// Obuna shartnomasi (`GET /subscriptions/{id}/contract`).
  Future<SubscriptionContract> subscriptionContract(String subscriptionId) async =>
      SubscriptionContract.fromJson(await _api.subscriptionContract(subscriptionId), fallbackId: subscriptionId);

  /// Yangi shartlarga rozilik (faqat foydalanuvchi bosganda).
  Future<void> giveRenewalConsent(String subscriptionId) async {
    await _api.renewalConsent(subscriptionId);
  }

  /// Avtoto'lov uchun kartalar. 403 xato sifatida qaytadi (bo'lim chizilmaydi).
  Future<List<PaymentCard>> paymentCards() async => PaymentCard.listFromBody(await _api.paymentMethods());

  /// Karta yozuvini ulash (asosiy sifatida).
  Future<void> addPaymentCard({required String brand, required String last4, String expires = ''}) async {
    await _api.addPaymentMethod({
      'brand': brand,
      'last4': last4,
      if (expires.trim().isNotEmpty) 'expires': expires.trim(),
      'is_default': true,
    });
  }
}

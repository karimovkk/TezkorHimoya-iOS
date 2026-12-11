import 'package:tezkor_himoya_app/core/network/api_client.dart';

/// Tariflar va to'lovlar HTTP chaqiruvlari.
///
/// Tarif faqat `POST /subscription-plans/{id}/purchase` bilan sotib olinadi
/// (MOBILE 2026-11-21 §0.2, §1.3): to'lov Click yoki ATMOS, holat
/// `GET /payments/{id}` bilan kuzatiladi. `POST /payments` (tarif uchun) va
/// Telegram orqali tasdiqlash endi yo'q (410). Deep link va ilova ichidagi
/// to'lov (IAP) yo'q.
class PaymentsApi {
  PaymentsApi(this._client);

  final ApiClient _client;

  String _plan(String planId) => '/subscription-plans/${Uri.encodeComponent(planId)}';

  /// `GET /subscription-plans` (ochiq; matnlar `{uz, ru, en}` bo'lib keladi).
  Future<dynamic> plans() => _client.get('/subscription-plans');

  /// `GET /subscription-plans/{id}/quote?billing_period=`
  Future<dynamic> quote(String planId, String billingPeriod) =>
      _client.get('${_plan(planId)}/quote', query: {'billing_period': billingPeriod});

  /// `GET /clients/me` — joriy obuna shu javob ichida (`subscription`).
  Future<dynamic> clientMe() => _client.get('/clients/me');

  /// `GET /subscriptions/me/features`
  Future<dynamic> myFeatures() => _client.get('/subscriptions/me/features');

  /// `PATCH /subscriptions/{subscriptionId}/auto-renew {auto_renew}`
  Future<dynamic> setAutoRenew(String subscriptionId, bool autoRenew) => _client.patch(
    '/subscriptions/${Uri.encodeComponent(subscriptionId)}/auto-renew',
    body: {'auto_renew': autoRenew},
  );

  /// Tarif xaridi (HAQIQIY PUL — faqat foydalanuvchi bosganda):
  /// `POST /subscription-plans/{id}/purchase`. Summani backend hisoblaydi —
  /// ilova narx yubormaydi. [provider] — `click` yoki `atmos`; bo'sh bo'lsa
  /// umuman yuborilmaydi va backend o'zi tanlaydi (Click, u o'chiq bo'lsa
  /// ATMOS — MOBILE §1.1). Javobda `status`, `subscription_id` va `payment`
  /// (yashirin `payment_url` bilan).
  Future<dynamic> purchasePlan(
    String planId, {
    required String billingPeriod,
    required bool autoRenew,
    String provider = '',
  }) => _client.post(
    '${_plan(planId)}/purchase',
    body: {
      'billing_period': billingPeriod,
      if (provider.trim().isNotEmpty) 'provider': provider.trim().toLowerCase(),
      'currency': 'UZS',
      'auto_renew': autoRenew,
      'family_members': <Object>[],
      'provider_payload': <String, Object>{},
    },
  );

  /// `GET /payments` — to'lovlar tarixi.
  Future<dynamic> payments() => _client.get('/payments');

  // ── Obuna shartnomasi (web `subscriptionContract.ts`) ──────────────

  /// `GET /subscriptions/{id}/contract` — joriy davr shartlari, tarif o'zgargan
  /// bo'lsa yangi versiya narxlari va shartlari, rozilik holati.
  Future<dynamic> subscriptionContract(String subscriptionId) =>
      _client.get('/subscriptions/${Uri.encodeComponent(subscriptionId)}/contract');

  /// `POST /subscriptions/{id}/renewal-consent {accepted: true}` — yangi
  /// shartlarga rozilik. Faqat foydalanuvchi aniq bosganda.
  Future<dynamic> renewalConsent(String subscriptionId) => _client.post(
    '/subscriptions/${Uri.encodeComponent(subscriptionId)}/renewal-consent',
    body: const {'accepted': true},
  );

  // ── Avtoto'lov kartasi (web `PlansPanel.AutopayCard`) ──────────────

  /// `GET /clients/me/payment-methods` — profilga ulangan kartalar (faqat
  /// metama'lumot). 403 — bu hisobda bo'lim yo'q.
  Future<dynamic> paymentMethods() => _client.get('/clients/me/payment-methods');

  /// `POST /clients/me/payment-methods {brand, last4, expires?, is_default}` —
  /// karta yozuvi (pul yechilmaydi).
  Future<dynamic> addPaymentMethod(Map<String, dynamic> body) =>
      _client.post('/clients/me/payment-methods', body: body);
}

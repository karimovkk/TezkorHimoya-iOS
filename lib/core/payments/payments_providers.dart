import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../network/api_error.dart';
import '../network/json_read.dart';
import '../providers.dart';
import 'click_payment.dart';
import 'payment_info.dart';
import 'payment_return.dart';

/// Yoqilgan to'lov provayderlari (`GET /payments/providers`, token shart emas).
/// 2026-11-21 dan production faqat `click` va `atmos` beradi (har biri
/// `enabled` bilan, `fallback_provider: click`); ilova boshqa qiymatni olmaydi
/// ([PaymentProviders.fromJson]). Ro'yxat o'qilmasa — provayder yuborilmaydi
/// va backend o'zi tanlaydi.
final paymentProvidersProvider = FutureProvider.autoDispose<PaymentProviders>((ref) async {
  final body = await ref.read(apiClientProvider).get('/payments/providers');
  return PaymentProviders.fromJson(body);
});

/// To'lov holatini o'qiydi: `GET /payments/{id}`.
Future<PaymentInfo> fetchPayment(ApiClient api, String paymentId) async {
  final body = await api.get('/payments/${Uri.encodeComponent(paymentId)}');
  return PaymentInfo.fromJson(dict(body));
}

/// Click to'lovi holati: `GET /payments/{id}` (faqat `paid` — muvaffaqiyat).
Future<PaymentStatusInfo> fetchPaymentStatus(ApiClient api, String paymentId) async {
  final body = await api.get('/payments/${Uri.encodeComponent(paymentId)}');
  return PaymentStatusInfo.fromJson(body, id: paymentId);
}

/// Xizmat buyurtmasining Click to'lovi holati — buyurtmaning o'zidan
/// (2026-11-17 shartnomasi §4: `GET /marketplace/me/orders/{order_id}` haqiqat manbai).
Future<PaymentStatusInfo> fetchOrderPaymentStatus(ApiClient api, String orderId, {String paymentId = ''}) async {
  final body = await api.get('/marketplace/me/orders/${Uri.encodeComponent(orderId)}');
  return PaymentStatusInfo.fromOrder(body, paymentId: paymentId);
}

/// Eskirgan havola o'rniga yangisi: `POST /payments/{id}/click/checkout`
/// (ATMOS — `/payments/{id}/atmos/checkout`). Yangi buyurtma ochilmaydi —
/// o'sha to'lovning o'zi.
///
/// 2026-11-23: tanada `return_url` ([paymentReturnUrl]) — to'lovdan keyin
/// provayder ilovaga qaytaradi. Backend uni rad etsa (422
/// `return_url_not_allowed`, eski sozlama) — bir marta usiz qayta so'raladi.
Future<RenewedCheckout> renewCheckout(ApiClient api, String paymentId, {String provider = 'click'}) async {
  final via = provider.trim().toLowerCase() == 'atmos' ? 'atmos' : 'click';
  final path = '/payments/${Uri.encodeComponent(paymentId)}/$via/checkout';
  Object? body;
  try {
    body = await api.post(path, body: const {'return_url': paymentReturnUrl});
  } on ApiError catch (e) {
    if (!(e.isValidation && e.errorCode == 'return_url_not_allowed')) rethrow;
    body = await api.post(path);
  }
  return RenewedCheckout.fromJson(body, provider: via);
}

/// To'langan to'lov cheki (PDF, Bearer bilan): `GET /payments/{id}/receipt`.
Future<DownloadedFile> downloadReceipt(ApiClient api, String paymentId) =>
    api.download('/payments/${Uri.encodeComponent(paymentId)}/receipt');

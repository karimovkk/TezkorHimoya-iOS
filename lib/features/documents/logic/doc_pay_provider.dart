import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/payments/click_payment.dart';
import 'package:tezkor_himoya_app/core/payments/payment_info.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';

/// `POST /document-requests/{id}/payments` qabul qiladigan provayderlar —
/// 2026-11-21 dan faqat Click va ATMOS (MOBILE §1). `payme` (422) va
/// `telegram_manual` (410) bu yo'lga yuborilmaydi.
const docPayProviders = ['click', 'atmos'];

/// Hujjat to'lovi provayderi: yoqilgan Click/ATMOS
/// ([PaymentProviders.preferred]); ro'yxat hali kelmagan, o'qilmagan yoki
/// bo'sh — `click` (backendning `fallback_provider` standarti; o'chiq bo'lsa
/// backend 503 qaytaradi va to'lov kartasi sababini aytadi). Hech qachon `payme`.
String docPayProvider(PaymentProviders? providers) {
  final p = providers?.preferred ?? '';
  return docPayProviders.contains(p) ? p : docPayProviders.first;
}

/// Qayta ochilgan so'rov to'lovining provayderi: so'rovdagi (`payment` yoki
/// `payment_gate`) Click/ATMOS, bo'lmasa [docPayProvider].
String docPaymentProviderOf(String fromRequest, PaymentProviders? providers) {
  final p = fromRequest.trim().toLowerCase();
  return hostedCheckoutProviders.contains(p) ? p : docPayProvider(providers);
}

/// `lawyer-review` ga yuboriladigan provayder: yoqilgan Click/ATMOS; ro'yxat
/// yo'q yoki bo'sh — '' (yuborilmaydi, backend o'zi tanlaydi).
String docReviewProvider(PaymentProviders? providers) {
  final p = providers?.preferred ?? '';
  return hostedCheckoutProviders.contains(p) ? p : '';
}

/// Provayderlar ro'yxati (`GET /payments/providers`) — logika qatlamidan:
/// o'qish tugaguncha provayder tirik turadi (u `autoDispose`). O'qib
/// bo'lmasa yoki javob kechiksa — null (provayder yuborilmaydi).
Future<PaymentProviders?> readPaymentProviders(Ref ref) async {
  final sub = ref.listen(paymentProvidersProvider.future, (_, _) {});
  try {
    return await sub.read().timeout(const Duration(seconds: 10));
  } catch (_) {
    return null;
  } finally {
    sub.close();
  }
}

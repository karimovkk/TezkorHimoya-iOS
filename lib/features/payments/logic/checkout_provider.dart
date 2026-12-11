import 'package:tezkor_himoya_app/core/payments/payment_info.dart';

/// Tarif xaridiga yuboriladigan provayder (MOBILE 2026-11-21 §1.1):
/// - foydalanuvchi tanlagani — hali yoqilgan bo'lsa;
/// - bo'lmasa ro'yxatdagi birinchi yoqilgani (Click, keyin ATMOS) yoki
///   `fallback_provider` ([PaymentProviders.preferred]);
/// - ro'yxat o'qilmagan bo'lsa — tanlangani, u ham bo'lmasa '' (yuborilmaydi,
///   backend o'zi tanlaydi: Click, u o'chiq bo'lsa ATMOS).
///
/// Hech qachon Telegram (qo'lda to'lov) yoki boshqa qiymat emas.
String checkoutProviderFor(PaymentProviders? list, String? chosen) {
  final picked = (chosen ?? '').trim().toLowerCase();
  if (list == null) return PaymentProviders.hostedOrder.contains(picked) ? picked : '';
  if (picked.isNotEmpty && list.isEnabled(picked)) return picked;
  return list.preferred;
}

/// [failed] provayder ishlamaganda taklif qilinadigan boshqasi: ro'yxatdagi
/// yoqilgan boshqa Click/ATMOS ('' — yo'q, faqat yordam qoladi).
String alternativeProvider(PaymentProviders? list, String? failed) {
  if (list == null) return '';
  final bad = (failed ?? '').trim().toLowerCase();
  for (final p in list.hosted) {
    if (p != bad) return p;
  }
  return '';
}

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';

/// Tanlangan to'lov provayderi bilan tarifni sotib bo'lmaydi (MOBILE
/// 2026-11-21 §1.1, BACKEND §1):
/// - 503 / `payment_provider_not_configured` — provayder sozlanmagan;
/// - 422 `payment_provider_not_allowed` — ruxsat etilmagan qiymat;
/// - 410 `payment_provider_removed` — olib tashlangan provayder (Telegram);
/// - 422 `marketplace_payment_provider_invalid` — eski nomi.
///
/// Bunda provayderlar ro'yxati qayta o'qiladi: boshqa provayder (Click yoki
/// ATMOS) yoqilgan bo'lsa — u taklif qilinadi, bo'lmasa — yordam. Telegram
/// orqali tasdiqlash yo'li endi yo'q.
bool isProviderError(Object? error) {
  if (error is! ApiError) return false;
  if (error.status == 503) return true;
  return const {
    'payment_provider_not_configured',
    'payment_provider_not_allowed',
    'payment_provider_removed',
    'marketplace_payment_provider_invalid',
  }.contains(error.errorCode);
}

/// 422: tarif tanlangan davrni sotmaydi — `detail.allowed_billing_periods`
/// (yoki javob tepasida; bo'sh — boshqa xato).
List<BillingPeriod> refusedBillingPeriods(Object? error) {
  if (error is! ApiError || error.status != 422) return const [];
  final allowed = dict(error.data['detail'])['allowed_billing_periods'] ?? error.data['allowed_billing_periods'];
  return BillingPeriod.listFrom(listOf(allowed));
}

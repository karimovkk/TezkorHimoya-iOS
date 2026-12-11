import 'package:tezkor_himoya_app/core/network/api_error.dart';

/// 402 tarif cheklovi kodlari (web: `law/lib/planGate.ts`) va qo'lda hujjat
/// to'ldirish tarifi (`manual_document_plan_required` — web `ManualDocPlanGate`).
const docPlanGateCodes = {
  'feature_limit_exhausted',
  'active_subscription_required',
  'feature_not_in_plan',
  'ai_subscription_required',
  'manual_document_plan_required',
};

/// Tarif cheklovi (402 + ma'lum kod): to'lovga emas, tariflarga yo'naltiriladi.
/// Boshqa 402 hujjat uchun "to'lanmagan".
bool isDocPlanGate(Object? e) => e is ApiError && e.status == 402 && docPlanGateCodes.contains(e.errorCode);

/// Provayder hozir ishlamaydi (web `PAYMENT_PROVIDER_ERRORS` dagi umumiy kodlar).
const docPayUnavailableCodes = {'payment_provider_not_configured', 'payment_provider_unavailable'};

/// Onlayn to'lov tizimi (Click/ATMOS) hozir ishlamayapti: 503 (web
/// `isProviderUnavailable`), provayderni rad etgan 400 (web
/// `isProviderUnsupported`) yoki provayder kodi. Mijozga xom xato emas,
/// "to'lov tizimi hozir ishlamayapti" deyiladi.
bool isDocPayUnavailable(Object? e) {
  if (e is! ApiError) return false;
  if (e.isProviderUnavailable || docPayUnavailableCodes.contains(e.errorCode)) return true;
  return e.status == 400 && RegExp('provider', caseSensitive: false).hasMatch(e.message ?? '');
}

/// Provayder qabul qilinmadi: 422 `payment_provider_not_allowed` (faqat Click
/// yoki ATMOS) yoki 410 `payment_provider_removed` (Telegram/qo'lda to'lov
/// olib tashlangan) — BACKEND 2026-11-21 §1. Provayderlar ro'yxati qayta
/// o'qiladi, matn — `errorText` (`commonErrPaymentProvider`).
const docProviderRejectedCodes = {'payment_provider_not_allowed', 'payment_provider_removed'};

/// [docProviderRejectedCodes] yoki provayder sozlanmagan (503): bundan keyin
/// `paymentProvidersProvider` qayta o'qiladi.
bool isDocProviderStale(Object? e) =>
    e is ApiError && (docProviderRejectedCodes.contains(e.errorCode) || e.isProviderUnavailable);

/// Faylni olishdan oldin to'lovni yakunlash kerak (fayl 402 qaytardi).
class DocPayFirstException implements Exception {
  const DocPayFirstException();

  @override
  String toString() => 'DocPayFirstException';
}

/// Tariflar va to'lovlar ekranlari uchun matn va holat tanlash.
library;

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/feature_access.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/payment_record.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';

String periodLabel(AppLocalizations l, BillingPeriod period) => switch (period) {
  BillingPeriod.monthly => l.paymentsPeriodMonthly,
  BillingPeriod.sixMonth => l.paymentsPeriodSixMonth,
  BillingPeriod.yearly => l.paymentsPeriodYearly,
  BillingPeriod.prepaidYearly => l.paymentsPeriodPrepaidYearly,
};

const _paid = {'paid', 'succeeded', 'success', 'completed', 'confirmed'};
const _failed = {'failed', 'rejected', 'expired'};
const _cancelled = {'cancelled', 'canceled'};

/// To'lov holati matni. Noma'lum holat — hali kutilmoqda.
String paymentStatusLabel(AppLocalizations l, String status) {
  final s = status.trim().toLowerCase();
  if (_paid.contains(s)) return l.paymentsStatusPaid;
  if (_failed.contains(s)) return l.paymentsStatusFailed;
  if (_cancelled.contains(s)) return l.paymentsStatusCancelled;
  if (s == 'refunded') return l.paymentsStatusRefunded;
  // Backend 2026-12-02: qisman qaytarish va 48 soat to'lanmay bekor qilingan to'lov.
  if (s == 'partially_refunded') return l.paymentsStatusPartiallyRefunded;
  if (s == PaymentRecord.lapsedStatus) return l.paymentsStatusLapsed;
  return l.paymentsStatusPending;
}

/// To'lov holati turi — rang lug'ati (2026-11-20): to'langan — to'q "✓",
/// kutilmoqda — och ko'k, muvaffaqiyatsiz va muddati o'tgan — qizil, bekor
/// qilingan, qaytarilgan (qisman ham) va 48 soat to'lanmay bekor qilingan —
/// kulrang. Holatni belgi ham aytadi. Noma'lum holat — hali kutilmoqda.
enum PaymentStatusKind { paid, pending, failed, closed }

PaymentStatusKind paymentStatusKind(String status) {
  final s = status.trim().toLowerCase();
  if (_paid.contains(s)) return PaymentStatusKind.paid;
  if (_failed.contains(s)) return PaymentStatusKind.failed;
  if (_cancelled.contains(s) || const {'refunded', 'partially_refunded', PaymentRecord.lapsedStatus}.contains(s)) {
    return PaymentStatusKind.closed;
  }
  return PaymentStatusKind.pending;
}

/// Tarif nomi ilova tili va yozuvida: backend nomlari xaritasidan (kirill
/// interfeysda backend `uz_cyrl` bersa — u), bo'lmasa o'girilgan
/// ([serverI18nFor]).
String planNameOf(AppLocalizations l, SubscriptionPlan p) {
  final locale = localeOfName(l.localeName);
  return serverI18nFor(locale, p.names, p.nameFor(locale.languageCode));
}

/// Tarif imkoniyatlari ilova tili va yozuvida (kirillda backend `uz_cyrl`
/// ro'yxati bo'lsa — u).
List<String> planFeaturesOf(AppLocalizations l, SubscriptionPlan p) {
  final locale = localeOfName(l.localeName);
  final own = uzScriptOf(locale) == UzScript.cyrillic ? p.featuresByLang['uz_cyrl'] : null;
  if (own != null && own.isNotEmpty) return own;
  return [for (final f in p.featuresFor(locale.languageCode)) serverTextFor(locale, f)];
}

/// Imkoniyat nomi: ma'lum kalit — ilova tarjimasi, bo'lmasa backend nomi.
String featureLabel(AppLocalizations l, String key, String backendTitle) {
  final known = switch (key) {
    'ai_requests' => l.paymentsFeatureAiRequests,
    'doc_analysis' => l.paymentsFeatureDocAnalysis,
    'history_days' => l.paymentsFeatureHistoryDays,
    'export' => l.paymentsFeatureExport,
    'case_law_search' => l.paymentsFeatureCaseLawSearch,
    'manual_document_templates' => l.paymentsFeatureManualDocumentTemplates,
    'template_download' => l.paymentsFeatureTemplateDownload,
    'manual_document_fill' => l.paymentsFeatureManualDocumentFill,
    'manual_documents' => l.paymentsFeatureManualDocuments,
    'sos_call_minutes' => l.paymentsFeatureSosMinutes,
    _ => null,
  };
  if (known != null) return known;
  return backendTitle.isNotEmpty ? serverTextIn(l, backendTitle) : l.paymentsFeatureOther;
}

/// Imkoniyatdan foydalanish matni (`law/components/portal/MyPlanCard.tsx` `usage`).
/// SOS daqiqalari (`sos_call_minutes`, `metered_by: sos_calls`) — daqiqada:
/// backend `limit`/`used` ni daqiqada beradi (MOBILE 2026-11-21 §2).
String featureUsage(AppLocalizations l, FeatureAccess f) {
  if (!f.allowed || f.mode == 'unavailable') return l.paymentsUsageUnavailable;
  if (f.isUnlimited) return l.paymentsUsageUnlimited;
  final limit = f.limit;
  if (limit != null && f.isMinutes) return l.paymentsMinutesUsage(f.used ?? 0, limit);
  if (limit != null) return l.paymentsUsageUsed(f.used ?? 0, limit);
  final remaining = f.remaining;
  return remaining != null ? l.paymentsUsageRemaining(remaining) : l.paymentsUsageLimited;
}

/// To'lov provayderi nomi (brend nomlari tarjima qilinmaydi). 2026-11-21 dan
/// faqat Click va ATMOS sotiladi; boshqa nom — eski yozuv uchun (bosh harf bilan).
String providerName(String provider) => switch (provider.trim().toLowerCase()) {
  'click' => 'Click',
  'atmos' => 'ATMOS',
  'payme' => 'Payme',
  final p => p.isEmpty ? '' : p[0].toUpperCase() + p.substring(1).replaceAll('_', ' '),
};

/// Narx matnini (`"49 000 so'm / oy"`) summa va qolgan qismlarga ajratadi —
/// summa katta, qolgani mayda yoziladi (so'z tartibi har tilda o'zicha).
(String before, String amount, String after) splitAround(String full, String amount) {
  final i = full.indexOf(amount);
  if (i < 0) return ('', full, '');
  return (full.substring(0, i), amount, full.substring(i + amount.length));
}

/// Summadagi raqam guruhlari bo'linmas bo'shliq bilan (`1 989 300` — bitta
/// bo'lak): katta matnda ham qator summa o'rtasidan bo'linmaydi. Valyuta va
/// so'zlar oldidagi bo'shliq oddiy qoladi (tor joyda o'sha yerdan o'raladi).
String keepDigitsTogether(String s) => s.replaceAllMapped(_digitGap, (m) => '${m[1]}\u00A0');

final _digitGap = RegExp(r'(\d) (?=\d)');

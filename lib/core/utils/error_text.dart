import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../l10n/server_text.dart';
import '../network/api_error.dart';
import '../network/json_read.dart';
import '../payments/sos_usage.dart';
import 'date_format.dart';

/// Xato uchun foydalanuvchiga ko'rsatiladigan BITTA matn.
///
/// Qoidalar (`law/lib/errorText.ts`):
/// - Ma'lum kod tarjima qilinadi; noma'lum kod uchun status bo'yicha umumiy
///   matn. Xom kod hech qachon ko'rsatilmaydi.
/// - Kod bo'lmasa, server matni (o'zbekcha keladi) ko'rsatiladi; ru/en
///   interfeysda ko'p uchraydigan iboralar tarjima qilinadi, o'zbek
///   interfeysida matn ilova yozuvida (kirill, yangi lotin — `serverText`).
///
/// [codes] — ekranning o'z kodlari: `{'rating_window_closed': l.urgentRatingClosed}`.
String errorText(BuildContext context, Object? error, {Map<String, String>? codes}) =>
    errorTextFor(AppLocalizations.of(context), Localizations.localeOf(context).toString(), error, codes: codes);

/// [lang] — til kodi yoki lokal tegi (`uz`, `uz_Cyrl`, `ru`); oddiy `uz` da
/// yozuv ilova tilidan ([serverTextLang]).
String errorTextFor(AppLocalizations l, String lang, Object? error, {Map<String, String>? codes}) {
  if (error is! ApiError) return l.commonServerError;
  final e = error;
  if (e.status == 0) return e.isAborted ? '' : l.commonOffline;
  final code = e.errorCode;
  final server = localizeServerText(e.serverText, lang);
  if (code.isNotEmpty) {
    // Ilova tanimaydigan kod (masalan, xizmat taklifidagi to'lov rejasi tekshiruvi, 422) — backendning o'z
    // matni umumiy "Xatolik yuz berdi" dan aniqroq (sababi va tuzatish yo'li). 5xx da — avvalgidek.
    return codes?[code] ??
        _limitText(l, e, code) ??
        _waitText(l, e, code) ??
        _codeText(l, code) ??
        (e.status < 500 && server.isNotEmpty ? server : _statusText(l, e));
  }
  if (e.status == 404) return server.isNotEmpty && server != 'Not Found' ? server : l.commonNotFound;
  if (e.status == 422) {
    final field = e.fieldErrors.values
        .map((m) => m.replaceFirst(RegExp(r'^value error,\s*', caseSensitive: false), '').trim())
        .firstWhere((m) => m.isNotEmpty && !ApiError.isCodeLike(m), orElse: () => '');
    if (server.isNotEmpty) return server;
    return field.isNotEmpty ? localizeServerText(field, lang) : l.commonServerError;
  }
  if (e.status >= 500 && e.status != 503) return _statusText(l, e);
  return server.isNotEmpty ? server : _statusText(l, e);
}

/// 422 maydon xatolari (`phone` → matn) — maydon ostida ko'rsatish uchun.
Map<String, String> fieldErrorsOf(Object? error, String lang) {
  if (error is! ApiError || !error.isValidation) return const {};
  return error.fieldErrors.map(
    (k, v) => MapEntry(
      k,
      localizeServerText(v.replaceFirst(RegExp(r'^value error,\s*', caseSensitive: false), '').trim(), lang),
    ),
  )..removeWhere((_, v) => v.isEmpty || ApiError.isCodeLike(v));
}

/// 402 `feature_limit_exhausted` — faqat SOS daqiqalari bo'lsa o'z matni
/// (yangilanish sanasi bilan, kelsa); boshqa imkoniyat limiti (AI, hujjat) —
/// umumiy "tarif kerak" ([_statusText]). SOS ekani: `feature_key:
/// sos_call_minutes`, yoki kalit yo'q, lekin `remaining_seconds` bor
/// (soniyada faqat SOS daqiqalari sanaladi; MOBILE 2026-11-21 §2).
String? _limitText(AppLocalizations l, ApiError e, String code) {
  if (code != SosUsage.limitExhaustedCode) return null;
  final detail = dict(e.data['detail']);
  final feature = str(pick(detail, const ['feature_key']) ?? pick(e.data, const ['feature_key'])).trim();
  final seconds = pick(detail, const ['remaining_seconds']) ?? pick(e.data, const ['remaining_seconds']);
  final sos = feature == SosUsage.featureKey || (feature.isEmpty && seconds != null);
  if (!sos) return null;
  final at = SosUsage.fromLimitError(e)?.resetAt;
  // Sana va soat bitta bo'lak (bo'linmas bo'shliq).
  return at != null
      ? l.commonErrSosMinutesOverOn(formatDateTime(at).replaceAll(' ', '\u00A0'))
      : l.commonErrSosMinutesOver;
}

/// 429 `urgent_request_rate_limited` (2026-12-05 xavfsizlik relizi: 10 daqiqada 5 tadan ko'p Tezkor so'rovi) —
/// necha daqiqadan keyin (`Retry-After`, bo'lmasa 10 daqiqa; yuqoriga yaxlitlanadi).
String? _waitText(AppLocalizations l, ApiError e, String code) {
  if (code != 'urgent_request_rate_limited') return null;
  final seconds = e.retryAfterSec(600);
  return l.commonErrUrgentTooMany(seconds <= 0 ? 1 : (seconds / 60).ceil());
}

String? _codeText(AppLocalizations l, String code) => switch (code) {
  'payment_provider_not_allowed' || 'payment_provider_removed' => l.commonErrPaymentProvider,
  'external_seller_search_forbidden' => l.commonErrPeopleSearchClosed,
  'external_seller_call_requires_paid_order' => l.commonErrCallNeedsPaidOrder,
  'external_seller_invite_forbidden' => l.commonErrInviteOrderClientOnly,
  'region_invalid' => l.commonErrRegionInvalid,
  'referral_code_invalid' => l.commonErrReferralInvalid,
  'platform_contact_blocked' => l.commonContactBlocked,
  'role_page_access_denied' => l.commonPageClosed,
  'category_not_found' => l.commonErrCategoryNotFound,
  'subcategory_not_found' => l.commonErrSubcategoryNotFound,
  'subcategory_category_mismatch' => l.commonErrSubcategoryMismatch,
  'experience_dates_invalid' => l.commonErrExperienceDatesInvalid,
  'experience_future_date' => l.commonErrExperienceFutureDate,
  'experience_evidence_too_large' => l.commonErrEvidenceTooLarge,
  'experience_evidence_type_not_allowed' => l.commonErrEvidenceType,
  // 2026-12-05 xavfsizlik relizi.
  'urgent_call_already_active' => l.commonErrUrgentCallActive,
  'family_seats_exceeded' => l.commonErrFamilySeats,
  'recording_already_active' => l.commonErrRecordingActive,
  'manual_document_plan_required' => l.commonErrDocPlan,
  _ => null,
};

String _statusText(AppLocalizations l, ApiError e) {
  switch (e.status) {
    case 401:
      return l.commonLoginRequired;
    case 402:
      return l.commonPaymentRequired;
    case 403:
      return l.commonForbidden;
    case 404:
      return l.commonNotFound;
    case 409:
      return l.commonConflict;
    case 413:
      return l.commonFileTooBig;
    case 415:
      return l.commonUnsupportedFile;
    case 429:
      return l.commonRateLimited;
    case 503:
      return l.commonServiceUnavailable;
  }
  final id = e.requestId;
  return id != null ? '${l.commonServerError} ${l.commonRequestId(id)}' : l.commonServerError;
}

/// Server matnlari faqat o'zbekcha keladi. ru/en uchun ko'p uchraydigan
/// iboralar tarjima qilinadi, qolgani o'zgarishsiz (`law/lib/apiMessage.ts`);
/// o'zbek interfeysida — ilova yozuvida ([serverTextLang]: kirill, yangi
/// lotin; oddiy `uz` da yozuv ilova tilidan).
///
/// [lang] — til kodi yoki lokal tegi (`uz`, `uz_Cyrl`, `ru`, `en`).
String localizeServerText(String text, String lang) {
  final d = text.trim();
  if (d.isEmpty) return d;
  final base = lang.split(RegExp('[-_]')).first.toLowerCase();
  if (base == 'uz') return serverTextLang(lang, d);
  for (final (re, ru, en) in _table) {
    final m = re.firstMatch(d);
    if (m != null) {
      final out = base == 'ru' ? ru : en;
      return out.replaceAll(r'$1', m.groupCount >= 1 ? (m.group(1) ?? '') : '');
    }
  }
  return serverTextLang(lang, d);
}

final _table = <(RegExp, String, String)>[
  (RegExp(r"^Ruxsat yo'q", caseSensitive: false), 'Нет доступа.', 'Not allowed.'),
  (RegExp('Login qiling', caseSensitive: false), 'Войдите в аккаунт.', 'Please sign in.'),
  (
    RegExp(r"Phone yoki password noto'g'ri", caseSensitive: false),
    'Неверный телефон или пароль.',
    'Wrong phone or password.',
  ),
  (
    RegExp('Bu phone bilan user mavjud', caseSensitive: false),
    'Пользователь с этим номером уже существует.',
    'A user with this phone already exists.',
  ),
  (
    RegExp('Qayta yuborish uchun kuting', caseSensitive: false),
    'Подождите перед повторной отправкой.',
    'Please wait before resending.',
  ),
  (
    RegExp('Urinishlar limiti tugadi', caseSensitive: false),
    'Слишком много попыток. Попробуйте позже.',
    'Too many attempts. Try again later.',
  ),
  (
    RegExp(r"Kod 3 marta noto'g'ri kiritildi", caseSensitive: false),
    'Код введён неверно 3 раза. Попробуйте через 15 минут.',
    'The code was wrong 3 times. Try again in 15 minutes.',
  ),
  (
    RegExp('Tasdiqlash kodi muddati tugagan', caseSensitive: false),
    'Срок действия кода истёк.',
    'The code has expired.',
  ),
  (RegExp(r"kodi? noto'g'ri", caseSensitive: false), 'Неверный код.', 'Wrong code.'),
  (
    RegExp('bugungi OTP limiti tugagan', caseSensitive: false),
    'Дневной лимит кодов для этого номера исчерпан.',
    'The daily code limit for this number is used up.',
  ),
  (
    RegExp(r"Private chat ochish uchun .*to'lov qiling", caseSensitive: false),
    'Чтобы открыть приватный чат, оплатите его.',
    'Pay for the private chat to open it.',
  ),
  (
    RegExp('(Payme|Click|ATMOS|OneID|MyID) integratsiyasi sozlanmagan', caseSensitive: false),
    r'Интеграция $1 ещё не настроена.',
    r'$1 integration is not configured yet.',
  ),
  (
    RegExp('Demo provider productionda yopiq', caseSensitive: false),
    'Демо-провайдер закрыт в production.',
    'The demo provider is closed in production.',
  ),
  (RegExp('Demo endpoint yopiq', caseSensitive: false), 'Демо-режим отключён.', 'Demo mode is off.'),
  (
    RegExp('Meetingni faqat host tugata oladi', caseSensitive: false),
    'Завершить встречу может только организатор.',
    'Only the host can end the meeting.',
  ),
  (
    RegExp("Faqat meeting host user qo'sha oladi", caseSensitive: false),
    'Приглашать может только организатор встречи.',
    'Only the meeting host can invite.',
  ),
  (
    RegExp('Order boshqa yurist tomonidan olingan', caseSensitive: false),
    'Заказ уже взят другим исполнителем.',
    'The order was taken by another provider.',
  ),
  (
    RegExp(r"Admin tasdig'idan keyin foydalanish mumkin", caseSensitive: false),
    'Доступно после подтверждения администратором.',
    'Available after admin approval.',
  ),
  (
    RegExp('Mutaxassis yoki xizmat topilmadi', caseSensitive: false),
    'Специалист или услуга не найдены.',
    'The specialist or the service was not found.',
  ),
  (
    RegExp("Bu mutaxassis ushbu xizmatni ko'rsatmaydi", caseSensitive: false),
    'Этот специалист не оказывает эту услугу.',
    'This specialist does not offer this service.',
  ),
  (
    RegExp("aktiv so'rovingiz bor", caseSensitive: false),
    'У вас уже есть активный запрос по этой услуге.',
    'You already have an active request for this service.',
  ),
  (RegExp(r'(\S.*) topilmadi$', caseSensitive: false), r'$1 не найден(а).', r'$1 not found.'),
  (RegExp('mavjud emas', caseSensitive: false), 'Недоступно.', 'Not available.'),
  (RegExp('muddati tugagan', caseSensitive: false), 'Срок истёк.', 'Expired.'),
  (RegExp("noto'g'ri", caseSensitive: false), 'Неверные данные.', 'Invalid data.'),
];

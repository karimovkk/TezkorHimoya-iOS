import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/regions/region_error.dart';

/// Taklif kodini tekshirish natijasi: `GET /referrals/{code}/validate`
/// (ommaviy, 2026-11-21, MOBILE §5).
///
/// Javob: `{"code": "THREF001", "valid": true, "referrer_name": "Dilshod"}`
/// yoki `{"code": "...", "valid": false}`. Kod katta harfda qaytadi.
class ReferralCheck {
  const ReferralCheck({required this.code, required this.valid, this.referrerName = ''});

  /// Backend qaytargan kod (katta harfda).
  final String code;
  final bool valid;

  /// Taklif qilgan odamning ismi ('' — yo'q). Ism o'girilmaydi.
  final String referrerName;

  /// [requested] — so'ralgan kod (javobda `code` bo'lmasa).
  factory ReferralCheck.fromJson(Map<String, dynamic> j, {String requested = ''}) => ReferralCheck(
    code: str(j['code'] ?? j['referral_code'], requested).trim(),
    valid: boolOf(j['valid']),
    referrerName: str(pick(j, const ['referrer_name', 'referrer', 'name'])).trim(),
  );

  /// Kod ko'rinishi (web `law/lib/referral.ts`): 3–32 ta lotin harfi, raqam,
  /// `_` yoki `-`.
  static final format = RegExp(r'^[A-Za-z0-9_-]{3,32}$');

  /// [text] (chetidagi bo'shliqsiz) — to'g'ri ko'rinishdagi kod.
  static bool isWellFormed(String text) => format.hasMatch(text.trim());

  /// Kesh va solishtirish kaliti: chetidagi bo'shliqsiz, katta harfda.
  static String keyOf(String text) => text.trim().toUpperCase();

  @override
  String toString() => 'ReferralCheck(valid: $valid)';
}

/// [error] — 422 `referral_code_invalid`: ro'yxatdan o'tishda yuborilgan
/// taklif kodi topilmadi (`register/start` yoki `register/verify`). Javob
/// shakli hujjatlarda tepada `{"code": …}`; `detail.code` ham tekshiriladi
/// (backend savoli 18).
bool isReferralCodeInvalid(Object? error) => apiErrorHasCode(error, 'referral_code_invalid');

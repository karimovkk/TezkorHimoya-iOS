import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/platform/device_identity.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

/// Kirish, ro'yxatdan o'tish va parolni tiklash so'rovlari.
///
/// Hammasi tokensiz yuboriladi (web: `apiLogin` — raw fetch) va `ApiClient`
/// ularda 401 bo'lsa refresh qilmaydi (noto'g'ri kod ikki marta yuborilib,
/// urinishlar kuymasin). Kod va parol hech qachon log qilinmaydi.
///
/// Sessiya ochadigan uchtasi (kirish, 2FA, ro'yxatdan o'tish kodi) qurilmani ham yuboradi — `device_id`,
/// `device_label`, `platform` (2026-12-01 MD §2): backend "Faol qurilmalar"da bir telefonni bitta qator qiladi.
class AuthApi {
  const AuthApi(this._client, [this._device]);

  final ApiClient _client;
  final Future<DeviceIdentity> Function()? _device;

  Future<dynamic> _post(String path, Map<String, dynamic> body) =>
      _client.send('POST', path, body: body, authorized: false);

  /// [body] + qurilma maydonlari (o'qib bo'lmasa — usiz: kirish to'xtamasin).
  Future<dynamic> _postWithDevice(String path, Map<String, dynamic> body) async {
    Map<String, String> device = const {};
    try {
      device = (await _device?.call())?.toJson() ?? const {};
    } catch (_) {}
    return _post(path, {...body, ...device});
  }

  /// 200 tokenlar, 428 yoki 200 + `two_factor_required` — 2FA challenge.
  Future<dynamic> login({required String phone, required String password}) =>
      _postWithDevice('/auth/login', {'phone': phone, 'password': password});

  Future<dynamic> loginTwoFactor({required String verificationId, required String code}) =>
      _postWithDevice('/auth/login/2fa', {'verification_id': verificationId, 'code': code});

  /// Kod yuboradi. Qayta yuborish ham shu so'rov (alohida endpoint yo'q).
  Future<dynamic> registerStart(Map<String, dynamic> body) => _post('/auth/register/start', body);

  Future<dynamic> registerVerify({required String verificationId, required String code}) =>
      _postWithDevice('/auth/register/verify', {'verification_id': verificationId, 'code': code});

  /// Noma'lum raqam uchun ham bir xil javob (hisob borligi oshkor qilinmaydi).
  Future<dynamic> forgotPassword({required String phone}) => _post('/auth/password/forgot', {'phone': phone});

  /// Kodni ishlatib yubormasdan tekshiradi (2026-11-23): `{valid, reset_token,
  /// expires_at}`; ruxsat 10 daqiqa amal qiladi. Noto'g'ri kod xatolari — avvalgidek.
  Future<dynamic> verifyResetCode({required String verificationId, required String code}) =>
      _post('/auth/password/verify', {'verification_id': verificationId, 'code': code});

  /// [resetToken] bo'lsa — `{verification_id, reset_token, password}` (2026-11-23),
  /// bo'lmasa eski shakl `{verification_id, code, password}`.
  Future<dynamic> resetPassword({
    required String verificationId,
    required String code,
    required String password,
    String? resetToken,
  }) => _post('/auth/password/reset', {
    'verification_id': verificationId,
    if (resetToken != null && resetToken.isNotEmpty) 'reset_token': resetToken else 'code': code,
    'password': password,
  });

  /// Taklif kodini tekshiradi (ommaviy, tokensiz): `GET /referrals/{code}/validate`
  /// → `{code, valid, referrer_name}`. Eskirgan so'rov [cancelToken] bilan to'xtatiladi.
  Future<dynamic> validateReferral(String code, {CancelToken? cancelToken}) => _client.send(
    'GET',
    '/referrals/${Uri.encodeComponent(code)}/validate',
    authorized: false,
    cancelToken: cancelToken,
  );
}

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(apiClientProvider), () => ref.read(deviceIdentityProvider).load()),
);

import 'package:tezkor_himoya_app/core/network/api_client.dart';

/// Profil va hisob sozlamalari HTTP chaqiruvlari (faqat [ApiClient] orqali).
/// Javob JSON ko'rinishida qaytadi, modelga [ProfileRepository] aylantiradi.
///
/// Web manbasi: `law/lib/services/backend.ts` (`/clients/me`, oila,
/// kartalar, referal, sharhlar, 2FA, OTP kanali, sessiyalar).
class ProfileApi {
  const ProfileApi(this._api);

  final ApiClient _api;

  static String _id(String id) => Uri.encodeComponent(id);

  // ── Hisob (barcha rollar) ─────────────────────────────────────────
  Future<dynamic> getAccount() => _api.get('/clients/me');

  /// Qisman yangilash: `{name?, email?, avatar_url?}`.
  Future<dynamic> updateAccount(Map<String, dynamic> patch) => _api.put('/clients/me', body: patch);

  // ── Onlayn holat (MD 2026-11-26 §9) ───────────────────────────────
  /// `{presence_visible: bool}` — hamma qurilmada bir xil.
  Future<dynamic> presenceSettings() => _api.get('/secure-chat-presence/settings');

  Future<dynamic> setPresenceVisible(bool visible) =>
      _api.patch('/secure-chat-presence/settings', body: {'presence_visible': visible});

  // ── Oila a'zolari ─────────────────────────────────────────────────
  Future<dynamic> listFamily() => _api.get('/clients/me/family-members');

  /// `{name, phone (+998XXXXXXXXX), relation?}`.
  Future<dynamic> addFamily(Map<String, dynamic> body) => _api.post('/clients/me/family-members', body: body);

  /// 402 — egasining faol tarifi yo'q.
  Future<dynamic> setFamilyAccess(String id, bool shared) =>
      _api.patch('/clients/me/family-members/${_id(id)}', body: {'shared_access': shared});

  Future<dynamic> deleteFamily(String id) => _api.delete('/clients/me/family-members/${_id(id)}');

  // ── Saqlangan kartalar (faqat metama'lumot) ───────────────────────
  Future<dynamic> listCards() => _api.get('/clients/me/payment-methods');

  /// `{brand?, last4, expires?, is_default?}`.
  Future<dynamic> addCard(Map<String, dynamic> body) => _api.post('/clients/me/payment-methods', body: body);

  Future<dynamic> deleteCard(String id) => _api.delete('/clients/me/payment-methods/${_id(id)}');

  // ── Referal ───────────────────────────────────────────────────────
  Future<dynamic> getReferral() => _api.get('/referrals/me');

  /// Backendning nisbiy yo'lidagi rasm (QR) — Bearer bilan.
  Future<DownloadedFile> downloadImage(String path) => _api.download(path.startsWith('/') ? path : '/$path');

  // ── Sharhlar ──────────────────────────────────────────────────────
  Future<dynamic> listPendingReviews() => _api.get('/reviews/pending');

  Future<dynamic> listMyReviews() => _api.get('/reviews/me');

  /// `{case_id?, lawyer_user_id?, rating (1-5), comment?}`.
  Future<dynamic> submitReview(Map<String, dynamic> body) => _api.post('/reviews', body: body);

  // ── 2FA ───────────────────────────────────────────────────────────
  /// Bir martalik kod bilan yoqish, 1-qadam (qayta chaqirish — qayta yuborish).
  Future<dynamic> start2fa() => _api.post('/auth/2fa/start', body: const <String, dynamic>{});

  Future<dynamic> verify2fa(String verificationId, String code) =>
      _api.post('/auth/2fa/verify', body: {'verification_id': verificationId, 'code': code});

  /// 403 — 2FA rol uchun majburiy.
  Future<dynamic> disable2fa() => _api.delete('/auth/2fa');

  Future<dynamic> setupTotp() => _api.post('/auth/2fa/totp/setup', body: const <String, dynamic>{});

  Future<dynamic> enableTotp(String setupId, String code) =>
      _api.post('/auth/2fa/totp/enable', body: {'setup_id': setupId, 'code': code});

  // ── OTP kanali ────────────────────────────────────────────────────
  Future<dynamic> getOtpDelivery() => _api.get('/auth/otp-delivery');

  /// Kod YANGI kanal orqali yuboriladi (qayta chaqirish — qayta yuborish).
  Future<dynamic> startOtpDeliveryChange(String method, String language) =>
      _api.post('/auth/otp-delivery/change/start', body: {'method': method, 'language': language});

  Future<dynamic> verifyOtpDeliveryChange(String verificationId, String code) =>
      _api.post('/auth/otp-delivery/change/verify', body: {'verification_id': verificationId, 'code': code});

  // ── Sessiyalar ────────────────────────────────────────────────────
  Future<dynamic> listSessions() => _api.get('/auth/sessions');

  Future<dynamic> revokeSession(String id) => _api.delete('/auth/sessions/${_id(id)}');

  // ── Qurilmalar (2026-12-03 MD §1) ─────────────────────────────────
  /// `GET /auth/devices?include_inactive=false` — faol qurilmalar (eski backendda 404).
  Future<dynamic> listDevices() => _api.get('/auth/devices', query: {'include_inactive': 'false'});

  /// Bo'sh nom — avtomatik nomga qaytadi.
  Future<dynamic> renameDevice(String id, String name) => _api.patch('/auth/devices/${_id(id)}', body: {'name': name});

  /// Qurilmaning hamma sessiyasi, ishonchli qurilma holati va push tokenlari bekor qilinadi.
  Future<dynamic> signOutDevice(String id) => _api.delete('/auth/devices/${_id(id)}');

  /// «Bu men emasman» — qurilma darhol chiqariladi, keyin parol yangilanadi (shu qurilmada — 409).
  Future<dynamic> deviceNotMe(String id) => _api.post('/auth/devices/${_id(id)}/not-me');

  // ── Parolni o'zgartirish (2026-12-03 MD §1.6) ─────────────────────
  /// 15 daqiqa ichida qo'shimcha tasdiq bo'lmasa — 428 `step_up_required`; noto'g'ri joriy parol — 400.
  Future<dynamic> changePassword({required String current, required String next, required bool signOutOthers}) =>
      _api.post(
        '/auth/password/change',
        body: {'current_password': current, 'new_password': next, 'sign_out_other_devices': signOutOthers},
      );

  /// Qo'shimcha tasdiq: kod yuboriladi (Authenticator ulangan bo'lsa — `delivery_method: totp`, kod yuborilmaydi).
  Future<dynamic> stepUpStart() => _api.post('/auth/step-up/start');

  /// Kod to'g'ri bo'lsa — yangi access token (15 daqiqa amal qiladi).
  Future<dynamic> stepUpVerify(String verificationId, String code) =>
      _api.post('/auth/step-up/verify', body: {'verification_id': verificationId, 'code': code});

  // ── Hisob jurnallari (web `AccountAudit`) ─────────────────────────
  /// `GET /auth/security-log?category=&limit=&offset=` — kirish va xavfsizlik jurnali (2026-12-03 MD §2; eski
  /// backendda 404 — [loginHistory]).
  Future<dynamic> securityLog({String category = '', int limit = 50, int offset = 0}) => _api.get(
    '/auth/security-log',
    query: {if (category.isNotEmpty) 'category': category, 'limit': limit, 'offset': offset < 0 ? 0 : offset},
  );

  /// `GET /auth/login-history` — kirish tarixi (2026-12-01 MD §3: o'qiladigan sarlavha, qurilma, usul).
  Future<dynamic> loginHistory() => _api.get('/auth/login-history');

  /// `GET /auth/security-events` — eski backend uchun ([loginHistory] yo'q bo'lsa; javobi o'sha shaklda).
  Future<dynamic> securityEvents() => _api.get('/auth/security-events');

  /// `GET /users/me/activity?limit=&offset=` — o'z harakatlarim jurnali (`limit` 1..200).
  Future<dynamic> myActivity({int limit = 200, int offset = 0}) =>
      _api.get('/users/me/activity', query: {'limit': limit.clamp(1, 200), 'offset': offset < 0 ? 0 : offset});
}

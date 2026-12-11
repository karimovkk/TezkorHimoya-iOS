import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/activity_entry.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/client_profile.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/family_member.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/my_review.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/otp_challenge.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/otp_delivery_method.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/otp_delivery_settings.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/payment_method.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/referral_info.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/review_target.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/step_up_challenge.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/totp_setup.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/user_device.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/user_session.dart';
import 'package:tezkor_himoya_app/features/profile/data/profile_api.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ProfileApi(ref.watch(apiClientProvider))),
);

/// Profil ma'lumotlari: API javobi → model, so'rov tanasi → API.
class ProfileRepository {
  const ProfileRepository(this._api);

  final ProfileApi _api;

  // ── Hisob ─────────────────────────────────────────────────────────
  Future<ClientProfile> account() async => ClientProfile.fromJson(dict(await _api.getAccount()));

  /// Faqat berilgan maydonlar yuboriladi. '' — email yoki rasmni o'chiradi.
  /// [avatarUrl] faqat rasm o'zgarganda beriladi.
  Future<void> updateAccount({String? name, String? email, String? avatarUrl}) async {
    await _api.updateAccount({'name': ?name, 'email': ?email, 'avatar_url': ?avatarUrl});
  }

  // ── Onlayn holat (MD 2026-11-26 §9) ───────────────────────────────
  /// Suhbatdoshlarga onlayn holatim ko'rinadimi (maydon yo'q — ko'rinadi).
  Future<bool> presenceVisible() async => dict(await _api.presenceSettings())['presence_visible'] != false;

  Future<bool> setPresenceVisible(bool visible) async {
    final body = dict(await _api.setPresenceVisible(visible));
    return body.containsKey('presence_visible') ? body['presence_visible'] != false : visible;
  }

  // ── Oila ──────────────────────────────────────────────────────────
  Future<List<FamilyMember>> family() async =>
      mapList(listFrom(await _api.listFamily(), const ['items', 'data']), FamilyMember.fromJson);

  /// [phone] — E.164 (`+998XXXXXXXXX`); bo'sh [relation] yuborilmaydi.
  Future<void> addFamily({required String name, required String phone, String? relation}) async {
    final r = relation?.trim() ?? '';
    await _api.addFamily({'name': name, 'phone': phone, if (r.isNotEmpty) 'relation': r});
  }

  Future<void> setFamilyAccess(String id, bool shared) async => _api.setFamilyAccess(id, shared);

  Future<void> deleteFamily(String id) async => _api.deleteFamily(id);

  // ── Kartalar ──────────────────────────────────────────────────────
  Future<List<PaymentMethod>> cards() async =>
      mapList(listFrom(await _api.listCards(), const ['items', 'data']), PaymentMethod.fromJson);

  /// Faqat tur, oxirgi 4 raqam va muddat (bo'sh muddat yuborilmaydi).
  Future<void> addCard({required String brand, required String last4, String? expires}) async {
    final e = expires?.trim() ?? '';
    await _api.addCard({'brand': brand, 'last4': last4, if (e.isNotEmpty) 'expires': e});
  }

  Future<void> deleteCard(String id) async => _api.deleteCard(id);

  // ── Referal ───────────────────────────────────────────────────────
  Future<ReferralInfo> referral() async => ReferralInfo.fromJson(dict(await _api.getReferral()));

  /// Nisbiy yo'ldagi rasm baytlari; rasm bo'lmasa null.
  Future<Uint8List?> protectedImage(String path) async {
    final f = await _api.downloadImage(path);
    final type = (f.contentType ?? '').toLowerCase();
    if (f.bytes.isEmpty || (type.isNotEmpty && !type.startsWith('image/'))) return null;
    return Uint8List.fromList(f.bytes);
  }

  // ── Sharhlar ──────────────────────────────────────────────────────
  Future<List<ReviewTarget>> pendingReviews() async =>
      mapList(listFrom(await _api.listPendingReviews(), const ['items', 'data']), ReviewTarget.fromJson);

  Future<List<MyReview>> myReviews() async =>
      mapList(listFrom(await _api.listMyReviews(), const ['items', 'data']), MyReview.fromJson);

  /// Bo'sh izoh va yo'q ID lar yuborilmaydi (web: `undefined` maydonlar tushib qoladi).
  Future<void> submitReview({String? caseId, String? lawyerUserId, required int rating, String? comment}) async {
    final c = comment?.trim() ?? '';
    await _api.submitReview({
      'case_id': ?caseId,
      'lawyer_user_id': ?lawyerUserId,
      'rating': rating.clamp(1, 5),
      if (c.isNotEmpty) 'comment': c,
    });
  }

  // ── 2FA ───────────────────────────────────────────────────────────
  Future<OtpChallenge> start2fa() async => OtpChallenge.fromJson(await _api.start2fa());

  Future<void> verify2fa(String verificationId, String code) async => _api.verify2fa(verificationId, code);

  Future<void> disable2fa() async => _api.disable2fa();

  Future<TotpSetup> setupTotp() async => TotpSetup.fromJson(dict(await _api.setupTotp()));

  Future<void> enableTotp(String setupId, String code) async => _api.enableTotp(setupId, code);

  // ── OTP kanali ────────────────────────────────────────────────────
  Future<OtpDeliverySettings> otpDelivery() async => OtpDeliverySettings.fromJson(dict(await _api.getOtpDelivery()));

  /// [language] — backend OTP tili: `uz_latn` | `ru` | `en`.
  Future<OtpChallenge> startOtpDeliveryChange(OtpDeliveryMethod method, String language) async =>
      OtpChallenge.fromJson(await _api.startOtpDeliveryChange(method.wire, language));

  Future<void> verifyOtpDeliveryChange(String verificationId, String code) async =>
      _api.verifyOtpDeliveryChange(verificationId, code);

  // ── Sessiyalar ────────────────────────────────────────────────────
  Future<List<UserSession>> sessions() async =>
      mapList(listFrom(await _api.listSessions(), const ['items', 'data', 'sessions']), UserSession.fromJson);

  Future<void> revokeSession(String id) async => _api.revokeSession(id);

  // ── Qurilmalar (2026-12-03 MD §1) ─────────────────────────────────
  /// `GET /auth/devices`; eski backendda (yo'l yo'q yoki javob boshqa shaklda) — `GET /auth/sessions` dan
  /// ([DeviceList.legacy]).
  Future<DeviceList> devices() async {
    try {
      final list = DeviceList.fromBody(await _api.listDevices());
      if (list != null) return list;
    } on ApiError catch (e) {
      if (!e.isRouteMissing) rethrow;
    }
    final legacy = [for (final s in await sessions()) UserDevice.fromSession(s)];
    return DeviceList(items: [...legacy.where((d) => d.current), ...legacy.where((d) => !d.current)], legacy: true);
  }

  Future<void> renameDevice(String id, String name) async => _api.renameDevice(id, name);

  /// `true` — chiqarilgan qurilma shu qurilma ekan (backend `is_current`).
  Future<bool> signOutDevice(String id) async => boolOf(dict(await _api.signOutDevice(id))['is_current']);

  Future<void> deviceNotMe(String id) async => _api.deviceNotMe(id);

  /// Parolni o'zgartirish; muvaffaqiyatda yangi access token (eski tokenlar ishlamaydi) va chiqarilgan
  /// qurilmalar soni qaytadi.
  Future<({String? token, int signedOut})> changePassword({
    required String current,
    required String next,
    required bool signOutOthers,
  }) async {
    final j = dict(await _api.changePassword(current: current, next: next, signOutOthers: signOutOthers));
    return (token: strOrNull(j['access_token']), signedOut: intOf(j['signed_out_devices']));
  }

  Future<StepUpChallenge> stepUpStart() async => StepUpChallenge.fromJson(await _api.stepUpStart());

  /// Tasdiqlangach yangi access token (qo'shimcha tasdiq shu tokenga yoziladi).
  Future<String?> stepUpVerify(String verificationId, String code) async =>
      strOrNull(dict(await _api.stepUpVerify(verificationId, code))['access_token']);

  // ── Hisob jurnallari ──────────────────────────────────────────────
  /// Kirish va xavfsizlik jurnali: `GET /auth/security-log` (2026-12-03 MD §2), eski backendda (404/405) —
  /// `GET /auth/login-history`, undan ham eskisida — `GET /auth/security-events`.
  Future<List<ActivityEntry>> securityEvents() async {
    try {
      return ActivityEntry.listFromBody(await _api.securityLog());
    } on ApiError catch (e) {
      if (!e.isRouteMissing) rethrow;
    }
    try {
      return ActivityEntry.listFromBody(await _api.loginHistory());
    } on ApiError catch (e) {
      if (!e.isRouteMissing) rethrow;
      return ActivityEntry.listFromBody(await _api.securityEvents());
    }
  }

  Future<List<ActivityEntry>> myActivity() async => ActivityEntry.listFromBody(await _api.myActivity());
}

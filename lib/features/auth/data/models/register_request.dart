import 'package:tezkor_himoya_app/features/auth/data/models/otp_channel.dart';
import 'package:tezkor_himoya_app/features/auth/data/models/register_role.dart';

/// `POST /auth/register/start` so'rovi. Qayta yuborish ham xuddi shu so'rov.
///
/// Taklif kodi (`referral_code`) yana yuboriladi (2026-11-21, MOBILE §5:
/// backend uni tekshiradi, noma'lum kod — 422 `referral_code_invalid`;
/// 2026-11-18 dagi "olib tashlash" qarori backend talabi bilan bekor).
/// Bo'sh bo'lsa umuman yuborilmaydi.
///
/// Parol faqat xotirada turadi (qayta yuborish uchun) va hech qayerga
/// yozilmaydi, log qilinmaydi.
///
/// Web manbasi: `registerStart` (`law/lib/services/backend.ts`).
class RegisterRequest {
  const RegisterRequest({
    required this.role,
    required this.firstName,
    required this.lastName,
    required this.region,
    required this.phone,
    required this.password,
    required this.channel,
    this.middleName = '',
    this.referralCode = '',
  });

  final RegisterRole role;
  final String firstName;
  final String lastName;
  final String middleName;

  /// Viloyat kaliti (`tashkent`, `tashkent_region`, … — `UzRegion.wire`).
  final String region;

  /// E.164: `+998901234567`.
  final String phone;
  final String password;
  final OtpChannel channel;

  /// Taklif kodi (ixtiyoriy; chetidagi bo'shliqlar yuborilmaydi).
  final String referralCode;

  /// "Ism Familiya Otasining ismi".
  String get name => '$firstName $lastName $middleName'.replaceAll(RegExp(r'\s+'), ' ').trim();

  /// Bo'sh ixtiyoriy maydonlar yuborilmaydi.
  Map<String, dynamic> toJson() {
    final referral = referralCode.trim();
    return {
      'role': role.wire,
      'name': name,
      'phone': phone,
      'password': password,
      'otp_delivery_method': channel.wire,
      if (region.isNotEmpty) 'region': region,
      if (referral.isNotEmpty) 'referral_code': referral,
      if (firstName.isNotEmpty) 'first_name': firstName,
      if (lastName.isNotEmpty) 'last_name': lastName,
      if (middleName.isNotEmpty) 'middle_name': middleName,
    };
  }

  RegisterRequest withChannel(OtpChannel value) => RegisterRequest(
    role: role,
    firstName: firstName,
    lastName: lastName,
    middleName: middleName,
    region: region,
    phone: phone,
    password: password,
    channel: value,
    referralCode: referralCode,
  );

  /// Kod shu ma'lumotlar uchun berilganmi (kanal ham). Biror narsa o'zgarsa
  /// yangi kod kerak; o'zgarmasa amal qilayotgan kod qayta ishlatiladi.
  /// Taklif kodi ham hisobga olinadi (katta-kichik harf farqisiz): u o'zgarsa
  /// backend yangi kodni yangi taklif kodi bilan tekshirishi kerak.
  bool sameIssue(RegisterRequest o) =>
      role == o.role &&
      phone == o.phone &&
      firstName == o.firstName &&
      lastName == o.lastName &&
      middleName == o.middleName &&
      region == o.region &&
      password == o.password &&
      channel == o.channel &&
      referralCode.trim().toUpperCase() == o.referralCode.trim().toUpperCase();

  @override
  String toString() => 'RegisterRequest(${role.wire}, ${channel.wire})';
}

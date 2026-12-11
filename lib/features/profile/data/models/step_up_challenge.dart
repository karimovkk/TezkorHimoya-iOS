import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'otp_delivery_method.dart';

/// Qo'shimcha tasdiq (`POST /auth/step-up/start`, 2026-12-03 MD §1.6): muhim amaldan oldin kod so'raladi.
/// [totp] — Authenticator ulangan: kod yuborilmaydi, ilovadagi kod kiritiladi.
class StepUpChallenge {
  const StepUpChallenge({required this.id, required this.totp, this.method, this.expiresAt});

  final String id;
  final bool totp;

  /// Kod yuborilgan kanal (SMS, Telegram); [totp] da — null.
  final OtpDeliveryMethod? method;
  final DateTime? expiresAt;

  factory StepUpChallenge.fromJson(Object? body) {
    final j = dict(body);
    final delivery = str(j['delivery_method']).trim().toLowerCase();
    final totp = delivery == 'totp' || str(j['purpose']).trim() == 'step_up_totp';
    return StepUpChallenge(
      id: str(j['verification_id']).trim(),
      totp: totp,
      method: totp ? null : OtpDeliveryMethod.parse(delivery),
      expiresAt: dateOf(j['expires_at']),
    );
  }
}

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// `GET /referrals/me` dan bosh sahifa kartasi uchun: nechta do'st qo'shildi.
///
/// Web: `backend.ts` → `getMyReferral` (`joined_count ?? joined`,
/// `invited_count ?? invited`).
class ReferralSummary {
  const ReferralSummary({required this.joined, required this.invited});

  final int joined;
  final int invited;

  factory ReferralSummary.fromJson(Map<String, dynamic> j) => ReferralSummary(
        joined: intOf(j['joined_count'] ?? j['joined']),
        invited: intOf(j['invited_count'] ?? j['invited']),
      );
}

import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/model_helpers.dart';

/// Taklif qilingan do'st: `GET /referrals/me` → `items` | `referrals` elementi.
///
/// Web: `getMyReferral` ichidagi `items` normalizatori.
class ReferralInvite {
  const ReferralInvite({
    required this.name,
    required this.phone,
    required this.status,
    required this.reward,
    required this.joinedAt,
  });

  final String name;

  /// Boshqa odamning raqami — ekranda yashirilgan ko'rinishda.
  final String phone;

  /// `invited` (standart) | `joined` | `rewarded`.
  final String status;

  /// So'm (butun).
  final num reward;
  final DateTime? joinedAt;

  factory ReferralInvite.fromJson(Map<String, dynamic> j) {
    final pl = dict(j['payload']);
    final name = firstText([
      textOf(j, const ['name']),
      textOf(pl, const ['name', 'invitee_name', 'referred_name']),
      textOf(j, const ['title']),
    ]);
    final phone = firstText([textOf(j, const ['phone']), textOf(pl, const ['phone', 'invitee_phone'])]);
    final r1 = somOf(j, const ['reward']);
    final r2 = r1 != 0 ? r1 : somOf(pl, const ['reward', 'reward_amount']);
    final reward = r2 != 0 ? r2 : somOf(j, const ['price']);
    return ReferralInvite(
      name: name,
      phone: phone,
      status: (strOrNull(j['status']) ?? 'invited').toLowerCase(),
      reward: reward,
      joinedAt: dateOf(pick(j, const ['joined_at']) ?? pick(pl, const ['joined_at']) ?? pick(j, const ['created_at'])),
    );
  }
}

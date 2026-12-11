import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/model_helpers.dart';
import 'package:tezkor_himoya_app/features/profile/data/models/referral_invite.dart';

/// O'z taklif dasturi: `GET /referrals/me`.
///
/// 2026-11-21 (MOBILE §5): `{code, link, register_url, qr_url, joined_count,
/// discount_unlocked, discount_percent, remaining_to_unlock, items}`; FRONTEND
/// §5.2 da qo'shimcha `landing_url`, `invited_count`, `eligible_after`.
/// `invited_count` bo'lmasa — `items` soni; mukofot balansi endi kelmaydi
/// ([rewardBalance] null — qatori yashiriladi; backend savoli 17).
///
/// Web: `getMyReferral` (`law/lib/services/backend.ts`). Chegirmani backend
/// o'zi qo'llaydi — ilova faqat jarayonni ko'rsatadi.
class ReferralInfo {
  const ReferralInfo({
    required this.code,
    required this.link,
    required this.registerUrl,
    required this.landingUrl,
    required this.qrUrl,
    required this.invited,
    required this.joined,
    required this.rewardBalance,
    required this.discountUnlocked,
    required this.discountPercent,
    required this.eligibleAfter,
    required this.remainingToUnlock,
    required this.appliesTo,
    required this.items,
  });

  final String code;

  /// Ulashish havolasi (`link` | `register_url` | `share_url`), '' — yo'q.
  final String link;
  final String registerUrl;
  final String landingUrl;

  /// `data:image`, `https://` yoki backendning nisbiy yo'li (Bearer kerak).
  final String qrUrl;

  /// Taklif qilinganlar: `invited_count`, bo'lmasa `items` soni.
  final int invited;
  final int joined;

  /// Bonus balansi, so'm; null — javobda yo'q (2026-11-21 dan kelmaydi).
  final num? rewardBalance;
  final bool discountUnlocked;
  final int discountPercent;

  /// Chegirma uchun kerakli qo'shilgan do'stlar soni (standart 5).
  final int eligibleAfter;
  final int remainingToUnlock;

  /// Masalan `subscription` / `commission`.
  final String appliesTo;
  final List<ReferralInvite> items;

  factory ReferralInfo.fromJson(Map<String, dynamic> j) {
    final rawItems = j['items'] ?? j['referrals'];
    final items = mapList(rawItems, ReferralInvite.fromJson);
    final invited = pick(j, const ['invited_count', 'invited']);
    final hasReward = const [
      'reward_balance',
      'balance',
    ].any((k) => j[k] is num || (j[k] is String && (j[k] as String).trim().isNotEmpty));
    return ReferralInfo(
      code: textOf(j, const ['code']),
      link: textOf(j, const ['link', 'register_url', 'share_url']),
      registerUrl: textOf(j, const ['register_url', 'link']),
      landingUrl: textOf(j, const ['landing_url']),
      qrUrl: textOf(j, const ['qr_url']),
      invited: invited == null ? items.length : intOf(invited),
      joined: intOf(pick(j, const ['joined_count', 'joined'])),
      rewardBalance: hasReward ? somOf(j, const ['reward_balance', 'balance']) : null,
      discountUnlocked: boolOf(j['discount_unlocked']),
      discountPercent: intOf(j['discount_percent']),
      eligibleAfter: intOf(j['eligible_after'], 5),
      remainingToUnlock: intOf(j['remaining_to_unlock']),
      appliesTo: textOf(j, const ['applies_to']),
      items: items,
    );
  }
}

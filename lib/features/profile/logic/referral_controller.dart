import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/config/env.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/referral_info.dart';
import 'package:tezkor_himoya_app/features/profile/data/profile_repository.dart';

/// O'z taklif kodi, havolasi va statistikasi (`GET /referrals/me`).
final referralProvider = AsyncNotifierProvider.autoDispose<ReferralController, ReferralInfo>(ReferralController.new);

class ReferralController extends AsyncNotifier<ReferralInfo> {
  @override
  Future<ReferralInfo> build() => ref.read(profileRepositoryProvider).referral();
}

/// Ulashish havolasi: serverniki, bo'lmasa veb-saytdagi ro'yxatdan o'tish
/// (`<sayt>/register?ref=KOD`, web ham shunday qiladi). Kod yo'q — ''.
/// Faqat foydalanuvchining O'Z kodi ishlatiladi (to'qib chiqarilmaydi).
String referralShareLink(ReferralInfo r) {
  if (r.link.isNotEmpty) return r.link;
  if (r.code.isEmpty) return '';
  return '${Env.webBase}/register?ref=${Uri.encodeQueryComponent(r.code)}';
}

/// Chegirma maqsadi: kerakli do'stlar soni (standart 5), shu maqsad tomon
/// qo'shilganlar va chegirma foizi (standart 5).
({int goal, int joined, int percent, int remaining}) referralGoal(ReferralInfo r) {
  final goal = r.eligibleAfter > 0 ? r.eligibleAfter : 5;
  final joined = r.joined.clamp(0, goal);
  final percent = r.discountPercent > 0 ? r.discountPercent : 5;
  final remaining = r.remainingToUnlock > 0 ? r.remainingToUnlock : goal;
  return (goal: goal, joined: joined, percent: percent, remaining: remaining);
}

/// Sotuvchi (advokat/yurist) komissiyasining boshlang'ich foizi (web
/// `ReferralProgress`, T2-08 / S-28).
const sellerCommissionBase = 18;

/// Komissiya zinapoyasi: shuncha faol taklif qilingan sotuvchi → shu foiz
/// (18% → 16 / 15 / 13%). Foizni backend qo'llaydi — ilova faqat ko'rsatadi.
const sellerCommissionTiers = <({int joined, int pct})>[
  (joined: 5, pct: 16),
  (joined: 10, pct: 15),
  (joined: 20, pct: 13),
];

/// Joriy komissiya va keyingi pog'ona: [joined] — qo'shilgan (faol) hamkasblar.
/// Hammasi ochilgan bo'lsa [nextPct] null, [goal] — oxirgi pog'ona.
({int current, int? nextPct, int goal, int remaining}) sellerCommission(int joined) {
  var current = sellerCommissionBase;
  ({int joined, int pct})? next;
  for (final t in sellerCommissionTiers) {
    if (joined >= t.joined) {
      current = t.pct;
    } else {
      next ??= t;
    }
  }
  final goal = next?.joined ?? sellerCommissionTiers.last.joined;
  final remaining = goal - joined;
  return (current: current, nextPct: next?.pct, goal: goal, remaining: remaining < 0 ? 0 : remaining);
}

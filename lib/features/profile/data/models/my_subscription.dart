import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/payments/sos_usage.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/model_helpers.dart';

/// `GET /clients/me` ichidagi faol obuna (alohida GET yo'q).
///
/// Web: `normMySubscription` (`law/lib/services/backend.ts`).
/// 2026-11-21 (MOBILE §2): `plan_slug`, `covered_as_family_member`,
/// `owner_user_id` va `sos_usage` ham keladi.
class MySubscription {
  const MySubscription({
    required this.id,
    required this.planName,
    required this.planId,
    required this.status,
    required this.renewsAt,
    required this.autoRenew,
    required this.provider,
    this.planSlug = '',
    this.coveredAsFamilyMember = false,
    this.ownerUserId = '',
    this.sosUsage,
  });

  /// Obunaning o'z ID si (tarif ID si emas).
  final String id;
  final String planName;
  final String planId;

  /// Standart: `active`.
  final String status;
  final DateTime? renewsAt;

  /// null — backend avtoyangilanish haqida aytmagan.
  final bool? autoRenew;

  /// '' — backend aytmagan.
  final String provider;

  /// Tarif slug'i (`shaxsiy-advokat-standard`, …).
  final String planSlug;

  /// Boshqa odamning tarifiga oila a'zosi sifatida qo'shilgan (tarifni egasi boshqaradi).
  final bool coveredAsFamilyMember;

  /// Tarif egasining id si ('' — o'zi yoki backend aytmagan).
  final String ownerUserId;

  /// SOS daqiqalari (null — eski javob).
  final SosUsage? sosUsage;

  /// Tarif nomi, tarif ID si, obuna ID si va tarif slug'ining hech biri
  /// bo'lmasa (va oila a'zosi belgisi yo'q bo'lsa) — obuna yo'q (null).
  /// Oila a'zosining obunasida id lar bo'lmasligi mumkin, lekin `plan_slug`
  /// keladi. Yolg'iz `status` obuna hisoblanmaydi.
  static MySubscription? maybeFromJson(Object? v) {
    final j = dict(v);
    final plan = dict(j['plan']);
    final planName = firstText([
      textOf(j, const ['plan_name', 'plan_title']),
      textOf(plan, const ['title', 'name']),
    ]);
    final planId = firstText([
      textOf(j, const ['plan_id']),
      textOf(plan, const ['id']),
    ]);
    final id = textOf(j, const ['id', 'subscription_id']);
    final slug = firstText([
      textOf(j, const ['plan_slug']),
      textOf(plan, const ['slug']),
    ]);
    final family = j['covered_as_family_member'] == true;
    if (planName.isEmpty && planId.isEmpty && id.isEmpty && slug.isEmpty && !family) return null;
    final ar = j['auto_renew'] ?? j['autopay'] ?? j['auto_pay'];
    return MySubscription(
      id: id,
      planName: planName,
      planId: planId,
      status: (strOrNull(j['status']) ?? 'active').toLowerCase(),
      renewsAt: dateOf(pick(j, const ['renews_at', 'ends_at', 'next_charge_at'])),
      autoRenew: ar is bool ? ar : null,
      provider: textOf(j, const ['provider', 'payment_provider']),
      planSlug: slug,
      coveredAsFamilyMember: family,
      ownerUserId: textOf(j, const ['owner_user_id']),
      sosUsage: SosUsage.fromJson(j['sos_usage']),
    );
  }
}

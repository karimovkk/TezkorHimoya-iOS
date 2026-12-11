import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/payments/sos_usage.dart';

/// Joriy obuna: `GET /clients/me` ichidagi `subscription` (alohida GET yo'q).
///
/// `id` — obunaning o'z id si (tarif id si emas); `PATCH
/// /subscriptions/{id}/auto-renew` shuni oladi.
/// Web manbasi: `law/lib/services/backend.ts` (`normMySubscription`).
///
/// 2026-11-21 (MOBILE §2): `plan_slug`, `covered_as_family_member`,
/// `owner_user_id` va `sos_usage` (SOS daqiqalari) ham keladi. Oila a'zosi
/// sifatida qamrab olingan obunani uning egasi boshqaradi.
class MySubscription {
  const MySubscription({
    required this.id,
    required this.planName,
    required this.planId,
    required this.status,
    required this.provider,
    this.renewsAt,
    this.autoRenew,
    this.planSlug = '',
    this.coveredAsFamilyMember = false,
    this.ownerUserId = '',
    this.sosUsage,
  });

  final String id;
  final String planName;
  final String planId;

  /// Standart: `active`.
  final String status;
  final DateTime? renewsAt;

  /// null — backend aytmagan.
  final bool? autoRenew;
  final String provider;

  /// Tarif slug'i (`shaxsiy-advokat-standard`, …) — id bo'lmasa tarifni shu bilan topamiz.
  final String planSlug;

  /// Foydalanuvchi boshqa odamning tarifiga oila a'zosi sifatida qo'shilgan:
  /// bekor qilish, avtomatik yangilanish va shartnoma roziligi — egasida.
  final bool coveredAsFamilyMember;

  /// Tarif egasining id si ('' — o'zi egasi yoki backend aytmagan).
  final String ownerUserId;

  /// SOS daqiqalari (null — eski javob).
  final SosUsage? sosUsage;

  /// Tugagan yoki hali faollashmagan (to'lanmagan) obuna holatlari — SOS
  /// darvozasidagi ro'yxat bilan bir xil. `cancelled` bu yerda yo'q: u faqat
  /// avtomatik yangilanish o'chirilganini bildiradi, to'langan davr davom etadi.
  static const _inactive = {
    'expired',
    'ended',
    'inactive',
    'pending',
    'pending_payment',
    'awaiting_payment',
    'unpaid',
    'failed',
    'refunded',
    'suspended',
  };

  /// Obuna amalda (holati tugagan/to'lanmagan emas).
  bool get isActive => !_inactive.contains(status.trim().toLowerCase());

  /// `id`, `plan_id`, `plan_name` va `plan_slug` hammasi bo'sh (va oila
  /// a'zosi belgisi yo'q) bo'lsa — obuna yo'q (null). Oila a'zosining obunasida
  /// id lar bo'lmasligi mumkin, lekin `plan_slug` keladi (MOBILE §2) — u ham
  /// obuna belgisi. Yolg'iz `status` (masalan `none`) obuna hisoblanmaydi.
  /// Zaxira kalitlar JS `??` kabi o'qiladi (bo'sh matn ham qiymat).
  static MySubscription? fromJson(Object? v) {
    final d = dict(v);
    final plan = dict(d['plan']);
    final planName = str(
      pickDefined(d, const ['plan_name', 'plan_title']) ?? pickDefined(plan, const ['title', 'name']),
    );
    final planId = str(d['plan_id'] ?? plan['id']);
    final id = str(pickDefined(d, const ['id', 'subscription_id']));
    final slug = str(pick(d, const ['plan_slug']) ?? plan['slug']).trim();
    final family = d['covered_as_family_member'] == true;
    final status = str(d['status']).trim();
    if (planName.isEmpty && planId.isEmpty && id.isEmpty && slug.isEmpty && !family) return null;
    final renew = pickDefined(d, const ['auto_renew', 'autopay', 'auto_pay']);
    return MySubscription(
      id: id,
      planName: planName,
      planId: planId,
      status: status.isEmpty ? 'active' : status,
      renewsAt: dateOf(pickDefined(d, const ['renews_at', 'ends_at', 'next_charge_at'])),
      autoRenew: renew is bool ? renew : null,
      provider: str(pickDefined(d, const ['provider', 'payment_provider'])),
      planSlug: slug,
      coveredAsFamilyMember: family,
      ownerUserId: str(d['owner_user_id']).trim(),
      sosUsage: SosUsage.fromJson(d['sos_usage']),
    );
  }

  /// `GET /clients/me` javobidan.
  static MySubscription? fromProfile(Object? body) => fromJson(dict(body)['subscription']);

  /// Yangilanish bayrog'i aniq qiymat bilan (null — "backend aytmagan" holatiga qaytish).
  MySubscription withAutoRenew(bool? autoRenew) => MySubscription(
    id: id,
    planName: planName,
    planId: planId,
    status: status,
    provider: provider,
    renewsAt: renewsAt,
    autoRenew: autoRenew,
    planSlug: planSlug,
    coveredAsFamilyMember: coveredAsFamilyMember,
    ownerUserId: ownerUserId,
    sosUsage: sosUsage,
  );

  MySubscription copyWith({bool? autoRenew}) => withAutoRenew(autoRenew ?? this.autoRenew);
}

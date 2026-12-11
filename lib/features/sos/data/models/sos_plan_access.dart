import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/payments/sos_usage.dart';

/// Shoshilinch yordamdan foydalanish huquqi (2026-11-18, foydalanuvchi qarori:
/// SOS faqat **"Shaxsiy advokat"** tarifi bilan ishlaydi, "tarifni sotib olish
/// shart"; qolgan daqiqalar ko'rsatilmaydi).
///
/// 2026-11-21 (MOBILE §2): backend `subscription.sos_usage` ni beradi —
/// `active` (SOS shu obuna bilan ishlaydimi) va daqiqalar (30 daqiqa / 30 kun).
/// U kelsa — hukm shundan ([usage]); kelmasa (eski javob) — avvalgidek tarif
/// slug'i bo'yicha: `shaxsiy-advokat-standard`, `shaxsiy-advokat-premium`
/// (`shaxsiy-advokat-gift` — sovg'a mahsuloti, obuna emas; katalogda
/// `billing_type: gift`).
class SosPlanAccess {
  const SosPlanAccess({required this.hasPlan, this.usage});

  /// Faol "Shaxsiy advokat" obunasi bor (SOS ochiq).
  final bool hasPlan;

  /// Backend daqiqalari (null — eski javob, daqiqalar noma'lum).
  final SosUsage? usage;

  /// Tarif bor, lekin daqiqalar tugagan: forma o'rnida "daqiqalar tugadi"
  /// (yangilanish sanasi va ishonch telefoni), tarif taklifi emas.
  bool get exhausted => hasPlan && (usage?.exhausted ?? false);

  static const _slugPrefix = 'shaxsiy-advokat';

  /// Tarif nomi slug'i yo'q bo'lsa (eski `/clients/me`) — nomdagi so'zlar (uz/ru/en).
  static final _name = RegExp(r"shaxsiy\s+advokat|личный\s+адвокат|personal\s+lawyer", caseSensitive: false);

  /// Obuna holati — tugagan yoki hali faollashmagan (to'lanmagan).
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

  /// "Shaxsiy advokat" tarifining slug'imi (sovg'a mahsuloti emas).
  static bool isPlanSlug(String slug) {
    final s = slug.trim().toLowerCase();
    return s.startsWith(_slugPrefix) && !s.contains('gift');
  }

  /// `GET /clients/me` (joriy obuna — `subscription`, alohida GET yo'q; web
  /// `normMySubscription`) va ochiq `GET /subscription-plans` (tarif slug'i —
  /// obunaning `plan_id` si bo'yicha, bo'lmasa nomi bo'yicha; web
  /// `PlansPanel` → `slugOf`) javoblaridan. [plans] null — o'qilmagan
  /// (obunaning o'zida slug bo'lsa kerak emas).
  ///
  /// Obuna faol emas: holati tugagan/to'lanmagan yoki tugash sanasi o'tgan.
  /// `cancelled` — faqat avtomatik yangilanish o'chirilgan (to'langan davr
  /// davom etadi), shuning uchun sana bo'yicha tekshiriladi.
  static SosPlanAccess resolve({required Object? profile, Object? plans, required DateTime now}) {
    final sub = dict(dict(profile)['subscription']);
    if (sub.isEmpty) return const SosPlanAccess(hasPlan: false);
    // 2026-11-21: backend o'zi aytadi (oila a'zosi ham shu bilan).
    final usage = SosUsage.fromJson(sub['sos_usage']);
    if (usage != null) return SosPlanAccess(hasPlan: usage.active, usage: usage);
    final plan = dict(sub['plan']);
    final planId = str(pick(sub, const ['plan_id']) ?? plan['id']).trim();
    final slug = str(pick(sub, const ['plan_slug', 'slug']) ?? plan['slug']).trim();
    final names = [
      ..._names(pick(sub, const ['plan_name', 'plan_title'])),
      ..._names(pick(plan, const ['title', 'name'])),
    ];
    if (planId.isEmpty && slug.isEmpty && names.isEmpty) return const SosPlanAccess(hasPlan: false);
    final status = str(sub['status']).trim().toLowerCase();
    if (_inactive.contains(status)) return const SosPlanAccess(hasPlan: false);
    final ends = dateOf(pick(sub, const ['ends_at', 'expires_at', 'active_until', 'current_period_end']));
    if (ends != null && ends.isBefore(now)) return const SosPlanAccess(hasPlan: false);

    if (slug.isNotEmpty) return SosPlanAccess(hasPlan: isPlanSlug(slug));
    // Katalogdan: avval id, keyin nom (har qaysi tilda) bo'yicha.
    final catalog = [
      for (final p in listFrom(plans, const ['plans', 'items', 'data'])) dict(p),
    ];
    Map<String, dynamic>? match;
    if (planId.isNotEmpty) match = catalog.where((p) => str(p['id']) == planId).firstOrNull;
    match ??= names.isEmpty
        ? null
        : catalog.where((p) => _names(pick(p, const ['name', 'title'])).any(names.contains)).firstOrNull;
    if (match != null) {
      final gift = str(match['billing_type']).toLowerCase() == 'gift';
      return SosPlanAccess(hasPlan: !gift && isPlanSlug(str(match['slug'])));
    }
    return SosPlanAccess(hasPlan: names.any(_name.hasMatch));
  }

  /// Tarifni aniqlash uchun ochiq katalog kerakmi: obuna bor, lekin unda
  /// `sos_usage` ham, tarif slug'i ham yo'q (faqat `plan_id`/nom).
  static bool needsCatalog(Object? profile) {
    final sub = dict(dict(profile)['subscription']);
    if (sub.isEmpty || SosUsage.fromJson(sub['sos_usage']) != null) return false;
    return strOrNull(pick(sub, const ['plan_slug', 'slug']) ?? dict(sub['plan'])['slug']) == null;
  }

  /// Nom matn yoki `{uz, ru, en}` bo'lib keladi.
  static List<String> _names(Object? v) {
    if (v is Map) return [for (final x in v.values) ?strOrNull(x)];
    return [?strOrNull(v)];
  }
}

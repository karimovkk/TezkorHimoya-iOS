import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// Muallif ulushi jarayoni (2026-12-03 MD §6, `GET /marketplace/me/service-contributions` →
/// `author_share_progress[]`): taklif qilgan xizmatingiz ulush berishi uchun kerakli ko'rsatkichlar.
/// Foiz va chegaralar — backenddan; ilova hisoblamaydi.
class AuthorShareProgress {
  const AuthorShareProgress({
    required this.serviceId,
    required this.title,
    required this.activated,
    required this.thresholdsMet,
    required this.enabledSellers,
    required this.enabledSellersRequired,
    required this.sales,
    required this.salesRequired,
    required this.percent,
  });

  final String serviceId;
  final String title;
  final bool activated;
  final bool thresholdsMet;
  final int enabledSellers;
  final int enabledSellersRequired;
  final int sales;
  final int salesRequired;

  /// Muallif ulushi foizi (masalan, 2).
  final num percent;

  /// Chizig'i: ikki chegaraning o'rtachasi (0–1).
  double get progress {
    double part(int v, int need) => need <= 0 ? 1 : (v / need).clamp(0, 1).toDouble();
    return (part(enabledSellers, enabledSellersRequired) + part(sales, salesRequired)) / 2;
  }

  static AuthorShareProgress? tryParse(Object? v, {Map<String, dynamic> parent = const {}}) {
    final d = dict(v);
    if (d.isEmpty) return null;
    final service = dict(d['service'] ?? parent['service']);
    return AuthorShareProgress(
      serviceId: trimmed(d['service_id'] ?? parent['service_id'] ?? service['id']),
      title: trimmed(
        d['service_title'] ??
            d['service_name'] ??
            parent['service_title'] ??
            parent['title'] ??
            service['title'] ??
            service['name'],
      ),
      activated: d['activated'] == true,
      thresholdsMet: d['thresholds_met'] == true,
      enabledSellers: intOf(d['enabled_sellers']),
      enabledSellersRequired: intOf(d['enabled_sellers_required']),
      sales: intOf(d['sales']),
      salesRequired: intOf(d['sales_required']),
      percent: numOrNull(d['percent']) ?? 0,
    );
  }

  /// Javob: `{author_share_progress: [...]}` yoki `{items: [{service…, author_share_progress: {...}}]}` yoki ro'yxat.
  static List<AuthorShareProgress> parseAll(Object? body) {
    final d = dict(body);
    final direct = d['author_share_progress'];
    if (direct is List) return [for (final x in direct) ?tryParse(x)];
    final rows = body is List ? body : (d['items'] ?? d['contributions'] ?? const []);
    return [
      for (final r in listOf(rows))
        if (dict(r)['author_share_progress'] != null) ?tryParse(dict(r)['author_share_progress'], parent: dict(r)),
    ];
  }
}

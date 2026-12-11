import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Narxga qo'llangan aksiya (`quote.campaign`). `id` ham, `title` ham
/// bo'lmasa aksiya yo'q (`law/lib/services/backend.ts` `planQuoteOf`).
class PlanQuoteCampaign {
  const PlanQuoteCampaign({
    required this.id,
    required this.title,
    required this.discountType,
    required this.discountValue,
    this.endsAt,
  });

  final String id;
  final String title;
  final String discountType;
  final num discountValue;
  final DateTime? endsAt;

  static PlanQuoteCampaign? fromJson(Object? v) {
    final c = dict(v);
    final id = str(c['id']);
    final title = str(c['title']);
    if (id.isEmpty && title.isEmpty) return null;
    return PlanQuoteCampaign(
      id: id,
      title: title,
      discountType: str(c['discount_type']),
      discountValue: numOf(c['discount_value']),
      endsAt: dateOf(c['ends_at']),
    );
  }
}

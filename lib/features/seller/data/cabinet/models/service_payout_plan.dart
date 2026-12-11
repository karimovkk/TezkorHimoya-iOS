import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/payout_section.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// Xizmatning to'lov rejasi (2026-12-03 MD §1.1, `GET /marketplace/services/{id}/payout-plan`): qabulda
/// [acceptancePercent], qolgani — [sections]. Sotuvchiga backend misol hisob-kitobini ham qo'shadi ([examplePrice],
/// [commissionPercent], [amounts] — bo'lim kaliti bo'yicha to'lanadigan summa; `acceptance` — qabul qismi). Ilova
/// hech narsani hisoblamaydi: misol kelmasa — faqat foizlar.
class ServicePayoutPlan {
  const ServicePayoutPlan({
    required this.acceptancePercent,
    required this.sections,
    this.examplePrice,
    this.commissionPercent,
    this.amounts = const {},
  });

  /// Qabul qismining kaliti ([amounts] da).
  static const acceptanceKey = 'acceptance';

  final num acceptancePercent;
  final List<PayoutSection> sections;
  final num? examplePrice;
  final num? commissionPercent;
  final Map<String, num> amounts;

  factory ServicePayoutPlan.fromJson(Object? body) {
    final j = dict(body);
    final plan = j['plan'] is Map ? dict(j['plan']) : j;
    final ex = dict(pick(j, const ['example', 'example_calculation', 'calculation']));
    final amounts = <String, num>{};
    for (final row in listOf(pick(ex, const ['rows', 'items', 'lines', 'payouts', 'sections']))) {
      final d = dict(row);
      final stage = trimmed(d['stage']).toLowerCase();
      final key = stage == acceptanceKey ? acceptanceKey : trimmed(d['section_key'] ?? d['key']);
      final amount = uzsOpt(d, const ['payable_amount', 'net_amount', 'amount']);
      if (key.isNotEmpty && amount != null) amounts[key] = amount;
    }
    final accepted = uzsOpt(ex, const ['acceptance_payable_amount', 'acceptance_amount']);
    if (accepted != null) amounts.putIfAbsent(acceptanceKey, () => accepted);
    return ServicePayoutPlan(
      acceptancePercent: numOrNull(plan['acceptance_percent']) ?? 40,
      sections: PayoutSection.listOfJson(plan['sections'] ?? plan['payout_sections']),
      examplePrice: uzsOpt(ex, const ['price', 'gross_amount', 'order_price']),
      commissionPercent: numOrNull(ex['commission_percent'] ?? j['commission_percent']),
      amounts: amounts,
    );
  }
}

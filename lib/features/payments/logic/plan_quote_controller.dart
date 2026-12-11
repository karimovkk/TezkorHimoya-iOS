import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/plan_quote.dart';
import 'package:tezkor_himoya_app/features/payments/data/payments_repository.dart';

typedef PlanQuoteKey = ({String planId, BillingPeriod period});

/// Bitta tarif va davr uchun backend narxi (faqat pullik tariflar so'raladi).
final planQuoteProvider =
    AsyncNotifierProvider.autoDispose.family<PlanQuoteController, PlanQuote, PlanQuoteKey>(PlanQuoteController.new);

class PlanQuoteController extends AsyncNotifier<PlanQuote> {
  PlanQuoteController(this.key);

  final PlanQuoteKey key;

  @override
  Future<PlanQuote> build() => ref.read(paymentsRepositoryProvider).quote(key.planId, key.period);
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/payments/data/models/payment_record.dart';
import 'package:tezkor_himoya_app/features/payments/data/payments_repository.dart';

/// Tarif to'lovlari tarixi (`GET /payments`, `kind` — `subscription_plan`,
/// eski `subscription` yoki bo'sh).
final paymentHistoryProvider =
    AsyncNotifierProvider.autoDispose<PaymentHistoryController, List<PaymentRecord>>(PaymentHistoryController.new);

class PaymentHistoryController extends AsyncNotifier<List<PaymentRecord>> {
  @override
  Future<List<PaymentRecord>> build() async =>
      (await ref.read(paymentsRepositoryProvider).payments()).where((p) => p.isSubscription).toList();
}

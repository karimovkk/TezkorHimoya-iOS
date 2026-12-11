import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/payment_method.dart';
import 'package:tezkor_himoya_app/features/profile/data/profile_repository.dart';

/// Saqlangan karta yozuvlari (`/clients/me/payment-methods`). Faqat
/// metama'lumot: to'liq raqam hech qachon so'ralmaydi. Tahrirlash yo'li yo'q.
final paymentCardsProvider =
    AsyncNotifierProvider.autoDispose<PaymentCardsController, List<PaymentMethod>>(PaymentCardsController.new);

class PaymentCardsController extends AsyncNotifier<List<PaymentMethod>> {
  ProfileRepository get _repo => ref.read(profileRepositoryProvider);

  @override
  Future<List<PaymentMethod>> build() => _repo.cards();

  /// [last4] — aniq 4 raqam, [expires] — `MM/YY` yoki ''.
  Future<void> add({required String brand, required String last4, String? expires}) async {
    await _repo.addCard(brand: brand, last4: last4, expires: expires);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> remove(String id) async {
    await _repo.deleteCard(id);
    if (!ref.mounted) return;
    final list = state.value;
    if (list == null) return ref.invalidateSelf();
    state = AsyncData([for (final c in list) if (c.id != id) c]);
  }
}

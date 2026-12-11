import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/payment_card.dart';
import 'package:tezkor_himoya_app/features/payments/data/payments_repository.dart';

/// Avtoto'lov kartalari holati. [forbidden] — 403: bu hisobga bo'lim yo'q
/// (tariflar sahifasida chizilmaydi).
class AutopayCards {
  const AutopayCards({this.cards = const [], this.forbidden = false});

  final List<PaymentCard> cards;
  final bool forbidden;

  PaymentCard? get primary => PaymentCard.primaryOf(cards);
}

/// Avtoto'lov uchun kartalar (`GET /clients/me/payment-methods`, web
/// `AutopayCard`). Mijoz ham, advokat/yurist ham ko'radi; 403 — bo'lim yo'q.
/// Pul hech qachon yechilmaydi — karta faqat sozlama sifatida saqlanadi.
final autopayCardsProvider = AsyncNotifierProvider.autoDispose<AutopayCardsController, AutopayCards>(
  AutopayCardsController.new,
);

class AutopayCardsController extends AsyncNotifier<AutopayCards> {
  @override
  Future<AutopayCards> build() async {
    try {
      return AutopayCards(cards: await ref.read(paymentsRepositoryProvider).paymentCards());
    } on ApiError catch (e) {
      if (e.isForbidden || e.isRoleDenied) return const AutopayCards(forbidden: true);
      rethrow;
    }
  }

  /// Karta yozuvini ulaydi (asosiy) va ro'yxatni qayta o'qiydi. Xato chaqiruvchiga.
  Future<void> add({required String brand, required String last4, String expires = ''}) async {
    await ref.read(paymentsRepositoryProvider).addPaymentCard(brand: brand, last4: last4, expires: expires);
    if (!ref.mounted) return;
    try {
      final cards = await ref.read(paymentsRepositoryProvider).paymentCards();
      if (ref.mounted) state = AsyncData(AutopayCards(cards: cards));
    } catch (_) {
      // Karta qo'shildi; ro'yxat keyingi ochilishda yangilanadi.
    }
  }
}

/// Oxirgi 4 raqam: faqat raqamlar, aynan 4 ta (web `BindCardForm`). Yaroqsiz — null.
String? cardLast4Of(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  return digits.length == 4 ? digits : null;
}

/// Amal qilish muddati (`MM/YY`, ixtiyoriy) muammosi.
enum CardExpiryProblem { format, past }

/// '' — muammo yo'q (bo'sh ham joiz). [now] — testlar uchun.
CardExpiryProblem? cardExpiryProblem(String input, {DateTime? now}) {
  final s = input.trim();
  if (s.isEmpty) return null;
  final m = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(s);
  if (m == null) return CardExpiryProblem.format;
  final month = int.parse(m[1]!);
  if (month < 1 || month > 12) return CardExpiryProblem.format;
  final year = 2000 + int.parse(m[2]!);
  final t = now ?? DateTime.now();
  if (year < t.year || (year == t.year && month < t.month)) return CardExpiryProblem.past;
  return null;
}

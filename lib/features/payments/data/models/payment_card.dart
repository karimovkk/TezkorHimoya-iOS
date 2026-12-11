import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Avtoto'lov uchun profilga ulangan karta: `GET /clients/me/payment-methods`
/// elementi (web `listPaymentMethods`). Faqat metama'lumot — tur, oxirgi 4
/// raqam va muddat; to'liq raqam, CVV yoki token yo'q. Bu yerdan pul
/// yechilmaydi — faqat sozlama.
class PaymentCard {
  const PaymentCard({
    required this.id,
    required this.brand,
    required this.last4,
    this.expires = '',
    this.isDefault = false,
  });

  final String id;

  /// `uzcard` | `humo` | `visa` | `mastercard` | ''.
  final String brand;
  final String last4;

  /// `MM/YY` yoki ''.
  final String expires;
  final bool isDefault;

  /// Karta turlari (web `BindCardForm` tanlovi).
  static const brands = ['uzcard', 'humo', 'visa', 'mastercard'];

  factory PaymentCard.fromJson(Map<String, dynamic> j) => PaymentCard(
    id: str(j['id']),
    brand: str(j['brand']).trim(),
    last4: str(j['last4']).trim(),
    expires: str(j['expires']).trim(),
    isDefault: boolOf(j['is_default']),
  );

  static List<PaymentCard> listFromBody(Object? body) =>
      mapList(listFrom(body, const ['items', 'data', 'payment_methods', 'methods']), PaymentCard.fromJson);

  /// Kartadagi yozuv: `UZCARD •••• 4417` (raqamlar ajralmaydi).
  String get label {
    final b = brand.toUpperCase();
    final digits = '••••\u00A0$last4';
    return b.isEmpty ? digits : '$b $digits';
  }

  /// Asosiy karta, bo'lmasa birinchisi (web `AutopayCard`); yo'q — null.
  static PaymentCard? primaryOf(List<PaymentCard> cards) {
    for (final c in cards) {
      if (c.isDefault) return c;
    }
    return cards.isEmpty ? null : cards.first;
  }
}

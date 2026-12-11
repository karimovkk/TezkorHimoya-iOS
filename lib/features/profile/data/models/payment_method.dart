import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Saqlangan karta yozuvi: `GET /clients/me/payment-methods` elementi.
///
/// Faqat metama'lumot (tur, oxirgi 4 raqam, muddat). To'liq karta raqami,
/// CVV yoki token YO'Q — bu to'lov vositasi emas.
/// Web: `normMethod` (`law/lib/services/backend.ts`).
class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expires,
    required this.isDefault,
  });

  final String id;

  /// `uzcard` | `humo` | `visa` | `mastercard` | ''.
  final String brand;
  final String last4;

  /// `MM/YY` yoki ''.
  final String expires;
  final bool isDefault;

  factory PaymentMethod.fromJson(Map<String, dynamic> j) => PaymentMethod(
        id: str(j['id']),
        brand: str(j['brand']).trim(),
        last4: str(j['last4']).trim(),
        expires: str(j['expires']).trim(),
        isDefault: boolOf(j['is_default']),
      );
}

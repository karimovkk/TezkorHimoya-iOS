import '../router/routes.dart';
import 'click_pay_controller.dart';

/// Ilova qaytganda yoki qayta ochilganda tekshirilgan to'lov ([checkPendingPayment])
/// uchun "Ochish" qayerga olib boradi:
/// - xizmat buyurtmasi va uning qo'shimcha to'lovi — buyurtma sahifasi;
/// - hujjat so'rovi — so'rov sahifasi;
/// - tarif — tariflar sahifasi;
/// - xususiy chat, qo'ng'iroqni uzaytirish, SOS va noma'lum domen — null
///   (alohida sahifa yo'q: xabarning o'zi yetadi).
///
/// Id bo'sh bo'lsa (yozuv buzilgan) — null.
String? pendingPaymentRoute(String domainType, String domainId) {
  final id = domainId.trim();
  return switch (domainType.trim()) {
    clickDomainOrder || clickDomainAdditional when id.isNotEmpty => Routes.order(id),
    clickDomainDocument when id.isNotEmpty => Routes.documentRequest(id),
    clickDomainSubscription => Routes.plans,
    _ => null,
  };
}

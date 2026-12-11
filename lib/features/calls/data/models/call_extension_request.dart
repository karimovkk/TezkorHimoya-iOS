import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart' show checkoutUrlOf;

/// Pullik uzaytirish so'rovi: `pending_extension_request {id, minutes, amount,
/// status, expires_at, provider, payment_url}`.
///
/// Tashkilotchi so'raganda (`POST .../extension-payment-request {minutes}`)
/// qo'ng'iroq pauzaga o'tadi va to'lovchining (mijozning) javobini kutadi;
/// pauza 5 daqiqada o'zi tugaydi va uchrashuv qolgan vaqti bilan davom etadi.
///
/// Backend 2026-11-21 (MOBILE §1.3, §7.4): mijoz `PATCH
/// .../extension-payment-request {approved}` bilan javob beradi; tasdiqlasa —
/// [paymentUrl] (Click yoki ATMOS sahifasi) ochiladi. To'lov tasdiqlangach
/// server `call.payment_extension_approved` va `call.extended` yuboradi.
///
/// Web: `normCallLimits` → `pendingExtensionRequest` (`lib/services/backend.ts`).
class CallExtensionRequest {
  const CallExtensionRequest({
    required this.id,
    required this.minutes,
    required this.amount,
    this.status = '',
    this.expiresAt,
    this.provider = '',
    this.paymentUrl,
    this.paymentId = '',
  });

  final String id;

  /// So'ralgan daqiqalar.
  final int minutes;

  /// To'lov summasi, so'm — backendniki (ilova o'zi hisoblamaydi).
  final int amount;

  /// So'rov holati (qiymatlari hujjatlanmagan; kichik harfda).
  final String status;

  /// Javob muddati; bo'lmasa `pause_expires_at` ishlatiladi
  /// ([CallLimits.extensionDeadline]).
  final DateTime? expiresAt;

  /// To'lov provayderi (`click` | `atmos`; '' — aytilmagan, Click deb olinadi).
  final String provider;

  /// To'lov sahifasi: faqat `https` va ruxsat etilgan host bo'lsa
  /// (`checkoutUrlOf`), aks holda null. Faqat xotirada — log qilinmaydi va
  /// saqlanmaydi.
  final String? paymentUrl;

  /// To'lov ID (`payment_id` yoki `payment.id`) — faqat backend bersa
  /// (hujjatlanmagan, backend savoli 6). Bor bo'lsa, eskirgan havola o'rniga
  /// yangisi olinadi (`POST /payments/{id}/{provider}/checkout`).
  final String paymentId;

  /// Javobda to'lov sahifasi bor (haqiqiy va ruxsat etilgan havola).
  bool get hasPaymentLink => paymentUrl != null;

  /// So'rov yo'q (`null`, Map emas yoki bo'sh obyekt) — `null`.
  static CallExtensionRequest? fromJson(Object? v) {
    if (v is! Map || v.isEmpty) return null;
    final d = dict(v);
    final provider = str(pick(d, const ['provider', 'payment_provider'])).trim().toLowerCase();
    return CallExtensionRequest(
      id: str(d['id']).trim(),
      minutes: intOf(d['minutes']),
      amount: intOf(d['amount']),
      status: str(d['status']).trim().toLowerCase(),
      expiresAt: dateOf(d['expires_at']),
      provider: provider,
      paymentUrl: checkoutUrlOf(d['payment_url'], provider: provider.isEmpty ? 'click' : provider),
      paymentId: str(pick(d, const ['payment_id']) ?? pick(dict(d['payment']), const ['id'])).trim(),
    );
  }

  /// Shu so'rov, lekin to'lov ma'lumoti boshqa joydan (masalan javobning
  /// ildizidagi `payment_url` / `provider`) — o'zida bo'lmasa.
  CallExtensionRequest withPaymentFrom(Map<String, dynamic> root) {
    if (hasPaymentLink) return this;
    final via = provider.isNotEmpty
        ? provider
        : str(pick(root, const ['provider', 'payment_provider'])).trim().toLowerCase();
    final url = checkoutUrlOf(root['payment_url'], provider: via.isEmpty ? 'click' : via);
    if (url == null) return this;
    return CallExtensionRequest(
      id: id,
      minutes: minutes,
      amount: amount,
      status: status,
      expiresAt: expiresAt,
      provider: via,
      paymentUrl: url,
      paymentId: paymentId.isNotEmpty
          ? paymentId
          : str(pick(root, const ['payment_id']) ?? pick(dict(root['payment']), const ['id'])).trim(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CallExtensionRequest &&
      other.id == id &&
      other.minutes == minutes &&
      other.amount == amount &&
      other.status == status &&
      other.expiresAt == expiresAt &&
      other.provider == provider &&
      other.paymentUrl == paymentUrl &&
      other.paymentId == paymentId;

  @override
  int get hashCode => Object.hash(id, minutes, amount, status, expiresAt, provider, paymentUrl, paymentId);

  /// Havola hech qayerga chiqmasin (log, xato matni).
  @override
  String toString() => 'CallExtensionRequest($id, $minutes min, $amount, $status, link: $hasPaymentLink)';
}

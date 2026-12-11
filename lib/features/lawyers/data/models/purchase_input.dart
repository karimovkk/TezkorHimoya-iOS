/// Xarid so'rovi tanasi
/// (`POST /marketplace/lawyers/{id}/services/{sid}/purchase-request`).
///
/// Web: `marketplace.ts` → `purchaseBodyOf` (`PurchaseDialog.submit` dan
/// chaqirilgandek: `contact_speed` har doim beriladi, shuning uchun
/// `details` ham har doim yuboriladi).
class PurchaseInput {
  const PurchaseInput({
    required this.paymentProvider,
    required this.note,
    required this.preferredChannel,
    required this.selectedOptionIds,
    this.contactSpeed = '',
    this.preferredTime = '',
    this.urgency = '',
    this.region = '',
  });

  /// `click` | `atmos` | '' — bo'sh bo'lsa provayder yuborilmaydi va backend
  /// o'zi tanlaydi (Click, u o'chiq bo'lsa ATMOS — MOBILE 2026-11-21 §1.1).
  final String paymentProvider;
  final String note;

  /// `chat` | `audio` | `video`.
  final String preferredChannel;
  final List<String> selectedOptionIds;

  /// `within_15_min` | `within_1_hour` | `today` | `tomorrow` | '' (tanlanmagan).
  final String contactSpeed;

  /// Web tanlangan tezlikning tarjima qilingan nomini yuboradi.
  final String preferredTime;

  /// `today` | `tomorrow` | `later` | ''.
  final String urgency;
  final String region;

  static const channels = ['chat', 'audio', 'video'];
  static const contactSpeeds = ['within_15_min', 'within_1_hour', 'today', 'tomorrow'];

  /// Xarid qabul qiladigan provayderlar, tanlov tartibida (2026-11-21 dan
  /// faqat Click va ATMOS; `GET /payments/providers` da yoqilganlari taklif
  /// qilinadi). Boshqa qiymat backendda 422 `payment_provider_not_allowed`.
  static const providers = ['click', 'atmos'];
  static const noteMax = 1000;

  /// Bog'lanish tezligidan shoshilinchlik (`URGENCY_OF`).
  static String urgencyOf(String speed) => switch (speed) {
    'within_15_min' || 'within_1_hour' || 'today' => 'today',
    'tomorrow' => 'tomorrow',
    _ => '',
  };

  Map<String, dynamic> toJson() {
    final n = note.trim();
    final body = <String, dynamic>{
      'selected_option_ids': selectedOptionIds,
      'note': n,
      'preferred_channel': preferredChannel,
      // Click shartnomasi (2026-11-16 §5, 2026-11-17 §2) va web: `contact_channel`.
      'contact_channel': preferredChannel,
    };
    final time = preferredTime.trim();
    if (time.isNotEmpty) body['preferred_time'] = time;
    if (contactSpeed.isNotEmpty) body['contact_speed'] = contactSpeed;
    body['details'] = <String, dynamic>{
      'note': n,
      'contact_channel': preferredChannel,
      if (contactSpeed.isNotEmpty) 'contact_speed': contactSpeed,
      if (urgency.isNotEmpty) 'urgency': urgency,
    };
    if (urgency.isNotEmpty) body['urgency'] = urgency;
    if (region.trim().isNotEmpty) body['region'] = region.trim();
    if (paymentProvider.isNotEmpty) {
      body['payment_provider'] = paymentProvider;
      body['currency'] = 'UZS';
    }
    return body;
  }

  /// Mutaxassis tanlanmagan xarid (`POST /orders`, backend o'zi mos mutaxassisni
  /// tanlaydi): `{service_id, source: marketplace, payment_provider, currency,
  /// details}` — formaning javoblari `details` ichida (yagona erkin qism),
  /// `problem` = izoh. Web: `marketplace.ts` → `requestMarketplaceMatch`.
  Map<String, dynamic> toMatchJson(String serviceId) {
    final body = toJson();
    final nested = body.remove('details');
    return {
      'service_id': serviceId,
      'source': 'marketplace',
      if (paymentProvider.isNotEmpty) ...{'payment_provider': paymentProvider, 'currency': 'UZS'},
      'details': {...body, if (nested is Map<String, dynamic>) ...nested, 'problem': note.trim()},
    };
  }
}

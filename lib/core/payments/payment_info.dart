import '../network/json_read.dart';
import '../utils/links.dart';

/// To'lov yozuvi: domen javobidagi `payment` (tarif `/purchase`, xizmat xaridi,
/// hujjat to'lovi) yoki `GET /payments/{id}` javobi.
///
/// 2026-11-21 dan (MOBILE §1, BACKEND §1): to'lov faqat Click yoki ATMOS.
/// `payment_url` — bir martalik yashirin havola; uni `ClickPayCard` ochadi va
/// holatni backenddan kuzatadi (faqat `paid` — muvaffaqiyat). Operator yoki
/// Telegram orqali tasdiqlash endi yo'q.
class PaymentInfo {
  const PaymentInfo({
    required this.id,
    required this.status,
    required this.amount,
    required this.currency,
    required this.provider,
    required this.paymentUrl,
    required this.raw,
    this.cancelReason = '',
  });

  final String id;

  /// `pending`, `paid`, `failed`, `cancelled`, `refunded`, ...
  final String status;
  final int amount;
  final String currency;

  /// `click` yoki `atmos` (eski yozuvlarda boshqa qiymat bo'lishi mumkin).
  final String provider;

  /// Faqat https bo'lsa to'ldiriladi.
  final String? paymentUrl;
  final Map<String, dynamic> raw;

  /// `cancel_reason` (backend 2026-12-02): `pending_expired` — 48 soat to'lanmay bekor qilingan.
  final String cancelReason;

  bool get isPaid => const {'paid', 'succeeded', 'success', 'completed', 'confirmed'}.contains(status);
  bool get isFailed => const {'failed', 'cancelled', 'canceled', 'rejected', 'expired', 'refunded'}.contains(status);

  /// To'langan, keyin pulning bir qismi qaytarilgan (backend 2026-12-02) — kutilayotgan to'lov emas.
  bool get isPartlyRefunded => status == 'partially_refunded';
  bool get isPending => !isPaid && !isFailed && !isPartlyRefunded;

  /// Eskirgan, ishlatmang: 2026-11-21 dan qo'lda (Telegram) to'lov yo'q,
  /// havolasiz to'lov — vaqtincha ishlamagan provayder (havola `ClickPayCard`
  /// da yangilanadi). Faqat hali ko'chirilmagan eski kod uchun qoldirilgan;
  /// ichidagi provayder nomi — tarixiy qiymat (eski yozuvlarni tanish uchun).
  bool get isManual => provider == 'telegram_manual' || (paymentUrl == null && isPending);

  /// Eskirgan, ishlatmang: to'lov sahifasini `ClickPayCard` ochadi (host
  /// tekshiruvi va kuzatuv bilan). Bu faqat https havolani tekshirmasdan
  /// ochadi. Ochilmasa false.
  Future<bool> open() async => paymentUrl != null && await Links.openHttps(paymentUrl!);

  /// Javobning o'zi to'lov yoki `payment` / `invoice` ichida bo'lishi mumkin.
  ///
  /// Provayder: avval `payment.provider`, keyin javob tepasidagi
  /// `provider`/`payment_provider` (2026-11-21: "Added fields: provider"),
  /// keyin `method` (`GET /payments/{id}` shakli, Click 2026-11-16 §12).
  factory PaymentInfo.fromJson(Map<String, dynamic> body) {
    final p = dict(body['payment']).isNotEmpty ? dict(body['payment']) : body;
    final invoice = dict(p['invoice']).isNotEmpty ? dict(p['invoice']) : dict(body['invoice']);
    final url =
        strOrNull(pick(p, const ['payment_url', 'checkout_url'])) ??
        strOrNull(pick(invoice, const ['payment_url', 'checkout_url'])) ??
        strOrNull(pick(body, const ['payment_url', 'checkout_url']));
    const own = ['provider', 'payment_provider'];
    return PaymentInfo(
      id: str(pick(p, const ['id', 'payment_id']) ?? body['payment_id']),
      status: (strOrNull(pick(p, const ['status', 'payment_status'])) ?? 'pending').toLowerCase(),
      amount: intOf(pick(p, const ['amount', 'total', 'amount_uzs'])),
      currency: strOrNull(p['currency']) ?? 'UZS',
      provider: str(pick(p, own) ?? pick(body, own) ?? pick(p, const ['method']) ?? pick(body, const ['method']))
          .trim()
          .toLowerCase(),
      paymentUrl: url != null && Links.isHttps(url) ? url : null,
      raw: body,
      // Backend sababni `provider_payload.cancel_reason` da beradi (2026-12-02 javobi); tepadagisi — zaxira.
      cancelReason: str(
        dict(p['provider_payload'])['cancel_reason'] ?? pick(p, const ['cancel_reason']) ?? body['cancel_reason'],
      ).trim().toLowerCase(),
    );
  }

  /// Javobda provayder bo'lmasa — xarid so'rovida yuborilgani (yoki backend
  /// tanlagan standart). Qolgani o'zgarmaydi.
  PaymentInfo withProvider(String value) => PaymentInfo(
    id: id,
    status: status,
    amount: amount,
    currency: currency,
    provider: value.trim().toLowerCase(),
    paymentUrl: paymentUrl,
    raw: raw,
    cancelReason: cancelReason,
  );
}

/// `GET /payments/providers` → `{items: [{provider, enabled, label, status}], fallback_provider, currency}`.
class PaymentProvider {
  const PaymentProvider({required this.provider, required this.enabled, required this.label});
  final String provider;
  final bool enabled;
  final String label;

  factory PaymentProvider.fromJson(Map<String, dynamic> j) => PaymentProvider(
    provider: str(j['provider']).trim().toLowerCase(),
    enabled: boolOf(j['enabled']) && str(j['status']) != 'disabled',
    label: str(pick(j, const ['label', 'title', 'name']) ?? j['provider']),
  );
}

/// Yoqilgan to'lov provayderlari. 2026-11-21 dan (MOBILE §1.1) faqat Click va
/// ATMOS: `{"items": [{"provider": "click", "enabled": …}, {"provider": "atmos",
/// "enabled": …}], "fallback_provider": "click"}`. Ro'yxatdagi boshqa qiymatlar
/// (eski javoblardagi Telegram va Payme qatorlari) tashlanadi: ularni yuborish
/// 422/410 beradi.
class PaymentProviders {
  const PaymentProviders({required this.items, required this.fallback});

  /// Faqat Click va ATMOS ([fromJson] boshqasini olmaydi).
  final List<PaymentProvider> items;

  /// `fallback_provider` — faqat `click` yoki `atmos`, aks holda ''.
  final String fallback;

  /// Ilova sotadigan provayderlar, tanlov tartibida: avval Click, keyin ATMOS.
  static const hostedOrder = ['click', 'atmos'];

  List<PaymentProvider> get enabled => items.where((p) => p.enabled).toList();

  /// Yoqilgan Click/ATMOS — [hostedOrder] tartibida (tanlov kartalari shu).
  List<String> get hosted => [
    for (final p in hostedOrder)
      if (isEnabled(p)) p,
  ];

  /// [provider] ro'yxatda bor va yoqilgan.
  bool isEnabled(String provider) {
    final key = provider.trim().toLowerCase();
    return items.any((p) => p.provider == key && p.enabled);
  }

  /// Eskirgan, ishlatmang: 2026-11-17 dagi "ATMOS faqat xizmat xaridida"
  /// qoidasi bekor (BACKEND 2026-11-21 §1: provayder qabul qiladigan har
  /// oqimda `click` yoki `atmos`). [preferred] endi undan foydalanmaydi.
  static const marketplaceOnly = {'atmos'};

  /// So'rovga yuboriladigan provayder: [hostedOrder] tartibida birinchi
  /// yoqilgani, bo'lmasa [fallback]. '' — provayder yuborilmaydi va backend
  /// o'zi tanlaydi (Click, u o'chiq bo'lsa ATMOS — MOBILE §1.1). Hech qachon
  /// Telegram (qo'lda to'lov) emas.
  String get preferred {
    final list = hosted;
    return list.isNotEmpty ? list.first : fallback;
  }

  factory PaymentProviders.fromJson(Object? body) {
    final j = dict(body);
    final all = mapList(listFrom(body, const ['items', 'providers', 'data']), PaymentProvider.fromJson);
    final fallback = str(j['fallback_provider']).trim().toLowerCase();
    return PaymentProviders(
      items: [
        for (final p in all)
          if (hostedOrder.contains(p.provider)) p,
      ],
      fallback: hostedOrder.contains(fallback) ? fallback : '',
    );
  }
}

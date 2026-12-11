import '../config/env.dart';
import '../network/api_error.dart';
import '../network/json_read.dart';
import 'payment_info.dart';

/// Click to'lovi — backend shartnomasi
/// (`TEZKOR_HIMOYA_CLICK_MOBILE_INTEGRATION_2026_11_16.md`; web:
/// `law/lib/services/clickCheckout.ts`).
///
/// Pul bilan bog'liq hamma narsani backend boshqaradi: to'lovni domen
/// endpointi (xizmat, tarif, hujjat, SOS) yaratadi, bir martalik **yashirin**
/// to'lov havolasini qaytaradi va to'lovni faqat Click'ning imzolangan
/// Complete chaqiruvidan keyin `paid` qiladi. Ilova:
/// - havolani o'zi yasamaydi, o'zgartirmaydi, unga hech narsa qo'shmaydi;
/// - havolani faqat xotirada ushlaydi — saqlamaydi, logga yozmaydi
///   (saqlanadigani faqat `payment_id` va domen id si);
/// - backend `paid` deguncha kuzatadi (faqat `paid` — muvaffaqiyat): xizmat
///   buyurtmasida `GET /marketplace/me/orders/{order_id}` (2026-11-17 shartnomasi,
///   `TEZKOR_HIMOYA_CLICK_MOBILE_INTEGRATION_2026_11_17.md` — buyurtma javobi
///   haqiqat manbai), boshqalarida `GET /payments/{id}`;
/// - eskirgan havolani faqat `POST /payments/{id}/click/checkout` bilan yangilaydi.
///
/// Backend havolasi Click'ning rasmiy sahifasiga (`my.click.uz`) 303 bilan
/// o'tkazadi; u yerda summa ko'rinishi normal (callback'ni backend tekshiradi).

/// To'lov holati (`GET /payments/{id}` → `status`).
enum PayStatus {
  /// Click to'lovi kutilmoqda.
  pending,

  /// Click Prepare qabul qilindi (hali to'lanmagan).
  prepared,

  /// Imzolangan Complete qayta ishlandi — yagona muvaffaqiyat.
  paid,
  cancelled,
  refunded,

  /// Pulning bir qismi qaytarildi (`partially_refunded`, backend 2026-12-02); to'liq qaytarish — [refunded].
  partiallyRefunded,

  /// 48 soat to'lanmay qolgan kutilayotgan to'lov backendda bekor qilindi (`cancelled` +
  /// `cancel_reason: "pending_expired"`, backend 2026-12-02) — mijozga yangi to'lov taklif qilinadi.
  lapsed,
  failed;

  /// Kutish tugaydigan holat.
  bool get isTerminal => this != pending && this != prepared;

  /// `cancel_reason` (backend 2026-12-02): 48 soat to'lanmagan kutilayotgan to'lov.
  static const pendingExpiredReason = 'pending_expired';

  /// To'lov yozuvidagi bekor qilinish sababi. Backend uni `provider_payload.cancel_reason` da beradi (2026-12-02
  /// javobi: `GET /payments`, `GET /payments/{id}` va buyurtmadagi `payment` — hammasida shu joyda, tepada emas);
  /// tepadagi `cancel_reason` — eski/boshqa shakl uchun zaxira.
  static Object? cancelReasonIn(Object? payment) {
    final p = dict(payment);
    return dict(p['provider_payload'])['cancel_reason'] ?? p['cancel_reason'];
  }

  /// Holat va bekor qilinish sababi birga: `cancelled` + `pending_expired` — [lapsed].
  static PayStatus ofPayment(String raw, Object? cancelReason) {
    final s = of(raw);
    return s == cancelled && str(cancelReason).trim().toLowerCase() == pendingExpiredReason ? lapsed : s;
  }

  static PayStatus of(String raw) => switch (raw.trim().toLowerCase()) {
    'paid' => paid,
    'prepared' => prepared,
    'refunded' => refunded,
    'partially_refunded' => partiallyRefunded,
    'pending_expired' => lapsed,
    'failed' => failed,
    // To'lov yopilgan yoki muddati o'tgan — yakunlangan (ATMOS: "paid, cancelled,
    // failed, or closed"); rad etilgan — amalga oshmagan.
    'cancelled' || 'canceled' || 'closed' || 'expired' => cancelled,
    'rejected' || 'declined' || 'error' => failed,
    _ => pending,
  };
}

/// To'lov sahifasi tizim brauzer oynasida ochiladigan va holati backenddan
/// kuzatiladigan provayderlar: Click (2026-11-16/17) va ATMOS (2026-11-17).
/// 2026-11-21 dan (MOBILE §1) ilova faqat shular orqali sotadi — har oqimda.
const hostedCheckoutProviders = {'click', 'atmos'};

/// ATMOS'ning rasmiy to'lov sahifasi hosti (ATMOS shartnomasi: "The current
/// official payment host is checkout.atmos.uz").
const atmosCheckoutHost = 'checkout.atmos.uz';

/// Ochiladigan to'lov havolasi: faqat `https://`, bo'sh joysiz va provayderning
/// ruxsat etilgan hostida ([checkoutHostsOf]): Click — **API manzilining
/// o'zi** (`lexgo.api.cognilabs.org`; 2026-11-17 Click shartnomasi §8 —
/// boshlang'ich havola backendniki, Click'ga u o'zi o'tkazadi); ATMOS —
/// rasmiy `checkout.atmos.uz` (yoki backend havolasi).
/// Qaytariladigani **aynan qanday kelgan bo'lsa** — qayta yasalmaydi. Aks holda null.
String? checkoutUrlOf(Object? value, {String provider = 'click'}) {
  final s = value is String ? value.trim() : '';
  if (!RegExp(r'^https://\S+$', caseSensitive: false).hasMatch(s)) return null;
  final host = Uri.tryParse(s)?.host.toLowerCase() ?? '';
  return host.isNotEmpty && checkoutHostsOf(provider).contains(host) ? s : null;
}

/// To'lov havolasi qaysi hostdan bo'lishi kerak: API manzilining hosti.
String get checkoutHost => (Uri.tryParse(Env.apiBase)?.host ?? '').toLowerCase();

/// Provayder havolasi uchun ruxsat etilgan hostlar.
Set<String> checkoutHostsOf(String provider) => switch (provider.trim().toLowerCase()) {
  'atmos' => {atmosCheckoutHost, checkoutHost},
  _ => {checkoutHost},
};

/// Domen endpointi qaytargan to'lov (`{payment: {...}}` yoki tepada
/// `payment_id`). [url] — faqat xotirada.
class ClickPayment {
  const ClickPayment({
    required this.id,
    required this.status,
    required this.amount,
    required this.currency,
    required this.provider,
    required this.url,
  });

  final String id;
  final PayStatus status;
  final int amount;
  final String currency;
  final String provider;

  /// Bir martalik yashirin havola (20 daqiqa yashaydi). Saqlanmaydi.
  final String? url;

  bool get isClick => provider == 'click';
  bool get isAtmos => provider == 'atmos';

  /// Bo'lim holatni aniqroq bilsa (masalan, buyurtma "to'langan" bo'lib qoldi).
  ClickPayment withStatus(PayStatus s) =>
      ClickPayment(id: id, status: s, amount: amount, currency: currency, provider: provider, url: url);

  /// Javobda to'lov bo'lmasa (id yo'q) — null.
  static ClickPayment? fromDomain(Object? body) {
    final d = dict(body);
    final p = dict(d['payment']);
    final id = str(p['id'] ?? d['payment_id']);
    if (id.isEmpty) return null;
    final provider = str(p['provider'] ?? d['provider']).toLowerCase();
    return ClickPayment(
      id: id,
      status: PayStatus.ofPayment(
        str(p['status'] ?? d['payment_status']),
        PayStatus.cancelReasonIn(p) ?? PayStatus.cancelReasonIn(d),
      ),
      amount: intOf(p['amount'] ?? d['amount']),
      currency: strOrNull(p['currency'] ?? d['currency']) ?? 'UZS',
      provider: provider,
      url: checkoutUrlOf(p['payment_url'] ?? d['payment_url'], provider: provider),
    );
  }

  /// Bo'limlar o'qigan [PaymentInfo] dan (havola — o'sha, o'zgarmagan holda).
  /// [provider] — javobda provayder bo'lmasa, bo'lim tanlagani (xarid so'rovi).
  factory ClickPayment.fromInfo(PaymentInfo p, {String provider = ''}) {
    final via = p.provider.isNotEmpty ? p.provider : provider.trim().toLowerCase();
    return ClickPayment(
      id: p.id,
      status: PayStatus.ofPayment(p.status, p.cancelReason),
      amount: p.amount,
      currency: p.currency,
      provider: via,
      url: checkoutUrlOf(p.paymentUrl, provider: via),
    );
  }

  /// Bildirishnoma ma'lumotidan (SOS yoki qo'shimcha to'lov: `payment_id`,
  /// `amount`, `payment_url`, `provider`/`payment_provider`). Provayder Click
  /// yoki ATMOS (bo'sh — Click); havola shu provayderning ruxsat etilgan
  /// hostida bo'lishi shart ([checkoutUrlOf]). Boshqa provayder, id yoki
  /// havola yo'q (yoki begona host) — null.
  static ClickPayment? fromNotification(Map<String, dynamic> data) {
    final id = str(data['payment_id']).trim();
    final named = str(data['provider'] ?? data['payment_provider']).trim().toLowerCase();
    final provider = named.isEmpty ? 'click' : named;
    if (id.isEmpty || !hostedCheckoutProviders.contains(provider)) return null;
    final url = checkoutUrlOf(data['payment_url'], provider: provider);
    if (url == null) return null;
    return ClickPayment(
      id: id,
      status: PayStatus.pending,
      amount: intOf(data['amount']),
      currency: strOrNull(data['currency']) ?? 'UZS',
      provider: provider,
      url: url,
    );
  }
}

/// `GET /payments/{id}` javobi.
class PaymentStatusInfo {
  const PaymentStatusInfo({
    required this.id,
    required this.status,
    required this.amount,
    required this.currency,
    required this.method,
    required this.kind,
    required this.description,
    required this.orderId,
    required this.receiptUrl,
    this.paidAt,
  });

  final String id;
  final PayStatus status;
  final int amount;
  final String currency;
  final String method;

  /// Masalan `marketplace_full`.
  final String kind;
  final String description;
  final String orderId;

  /// To'langandan keyin keladi; chek `GET /payments/{id}/receipt` dan olinadi.
  final String receiptUrl;

  /// To'lov tasdiqlangan vaqt (`paid_at`; eski to'lovda null — chekda sana qatori yo'q).
  final DateTime? paidAt;

  /// Xizmat buyurtmasidan (`GET /marketplace/me/orders/{id}`): to'lov holati —
  /// `payment_status`, bo'lmasa `payment.status`. Buyurtma to'xtatilgan bo'lsa
  /// (bekor, rad, yo'qolgan) va to'lanmagan — bekor.
  factory PaymentStatusInfo.fromOrder(Object? body, {String paymentId = ''}) {
    final d = dict(body);
    final order = dict(d['order']).isNotEmpty ? dict(d['order']) : d;
    final pay = dict(order['payment']);
    var status = PayStatus.ofPayment(
      str(order['payment_status'] ?? pay['status'] ?? d['payment_status']),
      PayStatus.cancelReasonIn(pay) ?? order['payment_cancel_reason'],
    );
    final orderStatus = str(order['status']).toLowerCase();
    if (!status.isTerminal && _stoppedOrder.contains(orderStatus)) status = PayStatus.cancelled;
    // Muddati o'tgan to'lovni backend faqat buyurtma ochiq bo'lsa qayta ochadi (2026-12-02 javobi); yopilgan
    // buyurtmada (yakunlangan, bekor, qaytarilgan…) «Yangi to'lov» taklif qilinmaydi — oddiy bekor.
    if (status == PayStatus.lapsed && _closedOrder.contains(orderStatus)) status = PayStatus.cancelled;
    final ownPay = str(pay['id'] ?? order['payment_id']);
    return PaymentStatusInfo(
      id: ownPay.isNotEmpty ? ownPay : paymentId,
      status: status,
      amount: intOf(pay['amount'] ?? order['price']),
      currency: strOrNull(pay['currency'] ?? order['currency']) ?? 'UZS',
      method: str(pay['provider'] ?? pay['method']).toLowerCase(),
      kind: str(pay['kind']),
      description: str(pay['description']),
      orderId: str(order['id']),
      receiptUrl: str(pay['receipt_url']),
      paidAt: DateTime.tryParse(str(pay['paid_at'] ?? order['paid_at']))?.toLocal(),
    );
  }

  static const _stoppedOrder = {'cancelled', 'canceled', 'declined', 'rejected', 'lost', 'expired'};

  /// Muddati o'tgan to'lov qayta ochilmaydigan buyurtma holatlari (backend 2026-12-02: 409 `payment_not_payable`).
  static const _closedOrder = {
    'completed',
    'rated',
    'cancelled',
    'canceled',
    'declined',
    'refunded',
    'refund_pending',
    'lost',
    'closed',
    'archived',
  };

  factory PaymentStatusInfo.fromJson(Object? body, {String id = ''}) {
    final d = dict(body);
    final own = str(d['id']);
    return PaymentStatusInfo(
      id: own.isNotEmpty ? own : id,
      status: PayStatus.ofPayment(str(d['status']), PayStatus.cancelReasonIn(d)),
      amount: intOf(d['amount']),
      currency: strOrNull(d['currency']) ?? 'UZS',
      method: str(d['method'] ?? d['provider']).toLowerCase(),
      kind: str(d['kind']),
      description: str(d['description']),
      orderId: str(d['order_id']),
      receiptUrl: str(d['receipt_url']),
      // Faqat backend yozgan tasdiq vaqti (MD 2026-11-26 §16: `updated_at` to'lov vaqti emas; eski to'lovda null).
      paidAt: DateTime.tryParse(str(d['paid_at']))?.toLocal(),
    );
  }
}

/// `POST /payments/{id}/{click|atmos}/checkout` — o'sha to'lov uchun yangi havola.
/// Allaqachon to'langan bo'lsa: `status=paid`, havola bo'sh, `idempotent=true`.
class RenewedCheckout {
  const RenewedCheckout({required this.status, required this.url, required this.idempotent, this.rejected = false});

  final PayStatus status;
  final String? url;
  final bool idempotent;

  /// Havola keldi, lekin ruxsat etilgan hostda emas (yoki https emas) — ochilmaydi,
  /// mijozga "yordam" holati (`payment_provider_checkout_url_rejected` kabi).
  final bool rejected;

  factory RenewedCheckout.fromJson(Object? body, {String provider = 'click'}) {
    final d = dict(body);
    // Yuqorida yoki `payment` ichida (web ikkala shaklni ham o'qiydi).
    final p = dict(d['payment']);
    final raw = d['payment_url'] ?? p['payment_url'];
    final url = checkoutUrlOf(raw, provider: provider);
    return RenewedCheckout(
      status: PayStatus.of(str(d['status'] ?? p['status'])),
      url: url,
      idempotent: d['idempotent'] == true,
      rejected: url == null && str(raw).trim().isNotEmpty,
    );
  }
}

/// Kutish jadvali (§4): birinchi daqiqada har 3 s, keyin har 5 s,
/// 20 daqiqadan keyin to'xtaydi (null). 2026-11-21 dan 10 s emas, 5 s: MOBILE
/// §1.2 kutish ekranida holatni "every 3–5 seconds" o'qishni so'raydi
/// (to'lovdan keyin xizmat backendda avtomatik ochiladi — mijoz kutib qolmasin).
abstract final class ClickPolling {
  static const fast = Duration(seconds: 3);
  static const slow = Duration(seconds: 5);
  static const fastFor = Duration(minutes: 1);
  static const giveUpAfter = Duration(minutes: 20);

  /// Havola 20 daqiqa yashaydi; undan biroz oldin yangisi so'raladi
  /// (mijoz o'lik sahifaga yuborilmasin).
  static const checkoutTtl = Duration(minutes: 18);

  static Duration? delayAfter(Duration elapsed) {
    if (elapsed >= giveUpAfter) return null;
    return elapsed < fastFor ? fast : slow;
  }
}

/// To'lov xatolari (§15) — ilova qanday yo'l tutishi bo'yicha.
enum ClickErrorKey {
  auth,
  forbidden,
  notFound,

  /// 409 — shu xizmat bo'yicha ochiq buyurtma bor: o'shani ochish.
  activeOrder,

  /// 409 — to'lov boshqa provayderda: holatni yangilash, provayderni almashtirmaslik.
  mismatch,

  /// 409 — to'lab bo'lmaydi: holatni yangilash.
  notPayable,

  /// 410 — havola eskirgan: yangisini so'rash (buyurtmani emas).
  expired,

  /// 422 — provayder noto'g'ri yoki ruxsat etilmagan
  /// (`marketplace_payment_provider_invalid`, `payment_provider_not_allowed`),
  /// 410 `payment_provider_removed` (Telegram/qo'lda to'lov olib tashlangan):
  /// provayderlar ro'yxatini yangilash.
  providerInvalid,

  /// 422 — faqat UZS.
  currency,

  /// 502 — vaqtincha ishlamayapti: qayta urinish.
  unavailable,

  /// 502 — hisob rad etildi: xavfsiz matn va qayta urinish.
  rejected,

  /// 503 — provayder sozlanmagan: ro'yxatni yangilab, uni yashirish.
  notConfigured,

  /// 502 `payment_provider_checkout_url_rejected` — backend provayder bergan
  /// sahifani rad etdi: havola ochilmaydi, yordam (ATMOS shartnomasi).
  urlRejected,

  /// 422 `atmos_fiscal_items_amount_mismatch` — backenddagi to'lov ma'lumoti
  /// nomuvofiq: avtomatik qayta urinilmaydi, yordam.
  fiscalMismatch,

  /// Internet yo'q yoki javob kelmadi: ID'lar saqlanadi, "Holatni tekshirish".
  network,
  generic;

  /// Bu xatodan keyin provayderlar ro'yxati qayta o'qiladi (Click yo'qolishi mumkin).
  bool get staleProviders => this == notConfigured || this == providerInvalid;

  /// Holatni o'qish bilan hal bo'lmaydigan xato (sozlama, provayder): yordam
  /// matni muvaffaqiyatli o'qishdan keyin ham qoladi.
  bool get sticky =>
      this == notConfigured ||
      this == providerInvalid ||
      this == urlRejected ||
      this == fiscalMismatch ||
      this == currency;

  static ClickErrorKey of(Object error) {
    if (error is! ApiError) return generic;
    final code = error.errorCode;
    if (error.status == 401) return auth;
    if (code == 'marketplace_order_already_active' || code == 'marketplace_package_order_already_active') {
      return activeOrder;
    }
    if (code == 'payment_provider_mismatch') return mismatch;
    if (code == 'payment_not_payable') return notPayable;
    // 2026-11-21: ruxsat etilmagan (422) yoki olib tashlangan (410) provayder —
    // havola eskirgani emas, shuning uchun umumiy "410 → eskirgan" dan oldin.
    if (code == 'payment_provider_not_allowed' || code == 'payment_provider_removed') return providerInvalid;
    if (code == 'click_checkout_expired' || error.status == 410) return expired;
    if (code == 'marketplace_payment_provider_invalid') return providerInvalid;
    if (code == 'payment_currency_not_supported' || code == 'marketplace_currency_not_supported') return currency;
    if (code == 'payment_provider_checkout_url_rejected') return urlRejected;
    if (code == 'atmos_fiscal_items_amount_mismatch') return fiscalMismatch;
    if (code == 'payment_invoice_rejected') return rejected;
    if (code == 'payment_provider_auth_failed') return unavailable;
    if (code == 'payment_provider_not_configured' || error.status == 503) return notConfigured;
    if (code == 'payment_provider_unavailable' || error.status == 502) return unavailable;
    if (error.status == 403) return forbidden;
    if (error.status == 404) return notFound;
    if (error.status == 0 && !error.isAborted) return network;
    return generic;
  }
}

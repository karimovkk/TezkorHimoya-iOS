import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';
import 'package:tezkor_himoya_app/core/payments/payment_info.dart';

import 'package:tezkor_himoya_app/features/documents/data/doc_text.dart';

/// Advokat tekshiruvi (10 betdan oshgan hujjat) yoki pullik advokat so'rovi
/// uchun to'lov "darvozasi": to'lov Click yoki ATMOS orqali o'tmaguncha
/// so'rov advokatlarga bormaydi; to'langach backend uni o'zi yuboradi.
///
/// 2026-11-21 dan (BACKEND §1, FRONTEND §1.3): `payment_gate {id, status,
/// payment_id, amount, currency, page_count, included_pages, extra_pages,
/// provider, payment_url, quote}`; `telegram_sent` yo'q (Telegram orqali
/// tasdiqlash olib tashlangan) va o'qilmaydi.
///
/// Web: `normDocPaymentGate` (`law/lib/services/backend.ts`).
class DocPaymentGate {
  const DocPaymentGate({
    required this.id,
    required this.status,
    required this.paymentId,
    required this.amount,
    required this.currency,
    required this.pageCount,
    required this.includedPages,
    required this.extraPages,
    this.provider = '',
    this.paymentUrl,
    this.quote = const {},
    this.linkAt,
  });

  final String id;

  /// `pending`, ...
  final String status;
  final String paymentId;
  final num amount;
  final String currency;
  final int pageCount;
  final int includedPages;
  final int extraPages;

  /// `click` yoki `atmos` ('' — javobda yo'q).
  final String provider;

  /// To'lov sahifasi — faqat provayderning ruxsat etilgan hostida
  /// ([checkoutUrlOf]). Bir martalik, saqlanmaydi va log qilinmaydi.
  final String? paymentUrl;

  /// Narx hisobi (`quote`) — xom ko'rinishda; ilova uni talqin qilmaydi.
  final Map<String, dynamic> quote;

  /// Havola qachon olingan: faqat hozirgina yuborilgan so'rov javobidagi
  /// darvozada ([DocLawyerSubmit]); `GET` dan o'qilganida null — u havola
  /// ishlatilmaydi (yoshi noma'lum), to'lov kartasi yangisini so'raydi.
  final DateTime? linkAt;

  /// Obyekt bo'lmasa yoki `id`, `payment_id`, `amount`, `payment_url` to'rttasi
  /// ham bo'lmasa — null.
  static DocPaymentGate? tryParse(Object? v) {
    if (v is! Map) return null;
    final d = dict(v);
    bool has(Object? x) => x != null && x != '' && x != 0 && x != false;
    if (!has(d['id']) && !has(d['payment_id']) && !has(d['amount']) && !has(d['payment_url'])) return null;
    final provider = str(d['provider'] ?? d['payment_provider']).trim().toLowerCase();
    return DocPaymentGate(
      id: str(d['id']),
      status: str(d['status']),
      paymentId: str(d['payment_id']),
      amount: uzs(d, const ['amount']),
      currency: str(d['currency'] ?? 'UZS'),
      pageCount: intOf(d['page_count']),
      includedPages: intOf(d['included_pages']),
      extraPages: intOf(d['extra_pages']),
      provider: provider,
      paymentUrl: checkoutUrlOf(d['payment_url'], provider: provider.isEmpty ? 'click' : provider),
      quote: dict(d['quote']),
    );
  }

  /// To'lov darvozasi: javob tepasidagi `payment` bilan to'ldirilgan nusxa
  /// (darvozada yo'q `payment_id`, provayder, havola, summa — to'lovdan).
  /// Darvoza yo'q, lekin to'lov bor — to'lovdan tuzilgan darvoza. [at] —
  /// havola olingan vaqt ([linkAt]).
  static DocPaymentGate? merge(DocPaymentGate? gate, PaymentInfo? payment, {DateTime? at}) {
    if (gate == null && payment == null) return null;
    final p = payment;
    final provider = (gate?.provider.isNotEmpty ?? false) ? gate!.provider : (p?.provider ?? '');
    final via = provider.isEmpty ? 'click' : provider;
    final url = gate?.paymentUrl ?? checkoutUrlOf(p?.paymentUrl, provider: via);
    return DocPaymentGate(
      id: gate?.id ?? '',
      status: (gate?.status.isNotEmpty ?? false) ? gate!.status : 'pending',
      paymentId: (gate?.paymentId.isNotEmpty ?? false) ? gate!.paymentId : (p?.id ?? ''),
      amount: (gate?.amount ?? 0) > 0 ? gate!.amount : (p?.amount ?? 0),
      currency: (gate?.currency.isNotEmpty ?? false) ? gate!.currency : (p?.currency ?? 'UZS'),
      pageCount: gate?.pageCount ?? 0,
      includedPages: gate?.includedPages ?? 0,
      extraPages: gate?.extraPages ?? 0,
      provider: provider,
      paymentUrl: url,
      quote: gate?.quote ?? const {},
      linkAt: url == null ? null : at,
    );
  }

  /// Hodisa yoki qayta o'qishdan kelgan yangi darvoza ([next]) — shu to'lov
  /// bo'lsa, unda yo'q maydonlar (to'lov id si, provayder, summa, sahifalar)
  /// va hozirgina olingan havola shu darvozadan saqlanadi. Boshqa to'lov — [next].
  DocPaymentGate updatedBy(DocPaymentGate next) {
    if (next.paymentId.isNotEmpty && paymentId.isNotEmpty && next.paymentId != paymentId) return next;
    final keepLink = linkAt != null;
    return DocPaymentGate(
      id: next.id.isNotEmpty ? next.id : id,
      status: next.status.isNotEmpty ? next.status : status,
      paymentId: next.paymentId.isNotEmpty ? next.paymentId : paymentId,
      amount: next.amount > 0 ? next.amount : amount,
      currency: next.currency.isNotEmpty ? next.currency : currency,
      pageCount: next.pageCount > 0 ? next.pageCount : pageCount,
      includedPages: next.includedPages > 0 ? next.includedPages : includedPages,
      extraPages: next.extraPages > 0 ? next.extraPages : extraPages,
      provider: next.provider.isNotEmpty ? next.provider : provider,
      paymentUrl: keepLink ? paymentUrl : next.paymentUrl,
      quote: next.quote.isNotEmpty ? next.quote : quote,
      linkAt: keepLink ? linkAt : null,
    );
  }
}

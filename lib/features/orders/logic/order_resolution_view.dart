import 'dart:math';

import 'package:tezkor_himoya_app/core/network/api_error.dart';

import 'package:tezkor_himoya_app/features/orders/data/models/market_order.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_status.dart';

/// Mijoz tanlovi.
abstract final class ResolutionChoice {
  static const reassign = 'reassign';
  static const refund = 'refund';
}

/// Qaytarish qayerda turibdi (server yoki provayder qaysi so'zni ishlatmasin):
/// so'raldi → ko'rib chiqilmoqda → qaytarildi, yoki rad etildi; `none` — pul
/// yechilmagan, qaytariladigan narsa yo'q.
enum RefundStep { requested, processing, refunded, rejected, none }

const _refundStep = {
  'pending': RefundStep.requested,
  'requested': RefundStep.requested,
  'created': RefundStep.requested,
  'refund_pending': RefundStep.requested,
  'processing': RefundStep.processing,
  'in_progress': RefundStep.processing,
  'refund_processing': RefundStep.processing,
  'approved': RefundStep.processing,
  'succeeded': RefundStep.refunded,
  'success': RefundStep.refunded,
  'completed': RefundStep.refunded,
  'refunded': RefundStep.refunded,
  'failed': RefundStep.rejected,
  'rejected': RefundStep.rejected,
  'declined': RefundStep.rejected,
  'cancelled': RefundStep.rejected,
  'canceled': RefundStep.rejected,
  'refund_rejected': RefundStep.rejected,
  'not_charged': RefundStep.none,
};

RefundStep refundStepOf(String status) => _refundStep[status.trim().toLowerCase()] ?? RefundStep.requested;

/// Qaytariladigan summa qayerdan: server aytgan, to'langani yoki hech narsa.
enum RefundSource { backend, paid, none }

typedef RefundPreview = ({num amount, String currency, RefundSource source});

/// Mijoz tasdiqlashidan oldin ko'rsatiladigan summa: serverning o'z summasi
/// (`refund.amount`, `offer.refund_amount`), bo'lmasa shu buyurtma uchun
/// to'langani.
RefundPreview refundPreviewOf(MarketOrder o) {
  final r = o.resolution;
  final rf = r?.refund;
  if (rf != null && rf.amount != null) return (amount: rf.amount!, currency: rf.currency, source: RefundSource.backend);
  final offer = r?.offer;
  if (offer != null && offer.refundAmount != null) {
    return (amount: offer.refundAmount!, currency: offer.currency, source: RefundSource.backend);
  }
  const paid = {'paid', 'succeeded', 'captured', 'completed'};
  if (paid.contains(o.paymentStatus.toLowerCase()) && o.price > 0) {
    return (amount: o.price, currency: 'UZS', source: RefundSource.paid);
  }
  final adv = o.advance;
  if (adv != null && const {'paid', 'succeeded', 'captured'}.contains(adv.status.toLowerCase()) && adv.amount > 0) {
    return (amount: adv.amount, currency: adv.currency.isNotEmpty ? adv.currency : 'UZS', source: RefundSource.paid);
  }
  return (amount: 0, currency: 'UZS', source: RefundSource.none);
}

/// Panel ko'rinishi.
enum ResolutionMode { choose, refund, closed, reassign, expired, working }

/// Qaytarish holatlari.
const resolutionRefundStatuses = {'refund_pending', 'refunded'};

/// Yangi mutaxassis hali qidirilmoqda: buyurtmada avvalgi ijrochi nomi
/// qolgan bo'lishi mumkin, uni yangisi deb ko'rsatmaymiz.
const resolutionAssigningStatuses = {
  'resolution_required',
  'sent_to_seller',
  'seller_selection',
  'awaiting_seller',
  'awaiting_seller_acceptance',
  'pending_assignment',
  'reassigning',
};

/// Taklif yopilgan yoki tanlov allaqachon qilingan: xato emas, buyurtma
/// qayta o'qiladi.
const resolutionClosedCodes = {
  'assignment_escalation_closed',
  'resolution_offer_closed',
  'resolution_already_selected',
};

/// Call-markaz qarori panelining holati (web: `ResolutionPanel`).
class ResolutionView {
  const ResolutionView({
    required this.involved,
    required this.canChoose,
    required this.chosen,
    required this.refunding,
    required this.step,
    required this.mode,
    required this.newSeller,
  });

  /// Panel umuman kerakmi.
  final bool involved;

  /// Tanlov tugmalari ko'rsatiladimi.
  final bool canChoose;

  /// Qilingan tanlov ('' — hali yo'q).
  final String chosen;
  final bool refunding;
  final RefundStep step;
  final ResolutionMode mode;

  /// Tanlangan yangi mutaxassis (faqat u qabul qilgach; '' — hali yo'q).
  final String newSeller;

  bool get closed => mode == ResolutionMode.closed;

  /// [sent] — shu ekranda yuborilgan tanlov (server tasdiqlaguncha tugmalar
  /// qaytmaydi); [refused] — server 403 bilan rad etgan.
  factory ResolutionView.of(MarketOrder o, {String sent = '', bool refused = false}) {
    final r = o.resolution;
    final offer = r?.offer;
    final rf = r?.refund;
    final picked = offer?.selectedChoice ?? '';
    final chosen = sent.isNotEmpty
        ? sent
        : (picked == ResolutionChoice.reassign || picked == ResolutionChoice.refund)
            ? picked
            : (rf != null ? ResolutionChoice.refund : '');
    final refunding = resolutionRefundStatuses.contains(o.status) || rf != null || chosen == ResolutionChoice.refund;
    final step = o.status == 'refunded'
        ? RefundStep.refunded
        : (rf != null ? refundStepOf(rf.status) : RefundStep.requested);
    final canChoose = (r?.canChoose ?? false) && offer != null && chosen.isEmpty && !refused;
    final closed = refunding && (step == RefundStep.refunded || step == RefundStep.none || o.status == 'refunded');
    final mode = canChoose
        ? ResolutionMode.choose
        : refunding
            ? (closed ? ResolutionMode.closed : ResolutionMode.refund)
            : chosen == ResolutionChoice.reassign
                ? ResolutionMode.reassign
                : offer?.status == 'expired'
                    ? ResolutionMode.expired
                    : ResolutionMode.working;
    final newSeller = chosen == ResolutionChoice.reassign &&
            o.lawyerName.isNotEmpty &&
            !awaitingSeller(o) &&
            !resolutionAssigningStatuses.contains(o.status)
        ? o.lawyerName
        : '';
    return ResolutionView(
      involved: r != null || o.status == 'resolution_required' || refunding,
      canChoose: canChoose,
      chosen: chosen,
      refunding: refunding,
      step: step,
      mode: mode,
      newSeller: newSeller,
    );
  }
}

/// So'rov serverga yetgan bo'lishi mumkin, javobi yo'qoldi (tarmoq): o'sha
/// so'rov o'sha kalit bilan, o'zgartirilmasdan qayta yuboriladi.
bool isIdempotencyLost(Object? e) => e is ApiError ? e.status == 0 : e != null;

/// Yangi `Idempotency-Key` (UUID v4 ko'rinishida).
String newIdempotencyKey([Random? random]) {
  final r = random ?? Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}

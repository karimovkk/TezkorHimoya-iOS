import 'package:tezkor_himoya_app/core/payments/click_payment.dart';
import 'package:tezkor_himoya_app/core/utils/person_name.dart';

import 'package:tezkor_himoya_app/features/orders/data/models/market_order.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_resolution_view.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_status.dart';

/// Mijoz uchun buyurtma holati turi — ro'yxat kartasi, tafsilot boshi va
/// qadam halqasi shu bitta jadvaldan (2026-11-20, "Tanish karta").
enum OrderCaseKind {
  /// So'rov qabul qilindi, mutaxassis tanlanmoqda (hali to'lov yo'q).
  request,

  /// To'lov: mijoz o'zi to'laydi (Click/ATMOS yoki to'lov havolasi).
  payNow,

  /// To'lov kutilmoqda, lekin uni ilovada to'lab bo'lmaydi: eski qo'lda to'lov
  /// (`telegram_manual`, 2026-11-21 dan yangisi yo'q) yoki to'lov yozuvi to'liq
  /// emas — neytral "To'lov holati tekshirilmoqda", "Yangilash" va "Yordam".
  payWait,

  /// Mutaxassis javobi kutilmoqda (muddat bilan).
  awaiting,

  /// Mutaxassis qabul qila olmadi — mijoz davomini tanlaydi (muddat bilan).
  choose,

  /// Tezkor Himoya operatori shug'ullanmoqda (qaror, yangi mutaxassis).
  resolving,

  /// To'langan, mutaxassis ishni boshlashi kutilmoqda.
  starting,

  /// Mutaxassis ishlamoqda.
  working,

  /// Bekor qilish so'rovi ko'rib chiqilmoqda (muddat to'xtatilgan).
  review,

  /// Yakunlandi (baholash oynasi ochiq bo'lishi mumkin).
  done,

  /// Yakunlandi va baholandi.
  rated,

  /// Bekor qilindi (yoki pul qaytarildi).
  cancelled,
}

/// Buyurtmaning ko'rinish modeli: holat turi, 4 qadamli yo'ldagi qadam
/// (0..4 — bosh sahifa kartasi bilan bitta jadval, [orderStepOf]) va shu
/// holat muddati — hozirgi qadam doirasi atrofidagi kamayuvchi halqa uchun
/// (mutaxassis javobi, mijoz tanlovi, baholash vaqti).
///
/// Hamma narsa faqat backend bayroqlari va maydonlaridan: halqa — server
/// muddati (`acceptance_deadline_at`, taklif muddati, baholash oynasi).
class OrderCase {
  const OrderCase({required this.order, required this.kind, required this.step, this.deadline, this.window});

  final MarketOrder order;
  final OrderCaseKind kind;
  final int step;

  /// Shu holat muddati (javob, tanlov, baholash); bo'lmasa null.
  final DateTime? deadline;

  /// Muddatning to'liq oralig'i — halqaning to'liq aylanasi.
  final Duration? window;

  /// Mutaxassis javobi uchun standart vaqt (server aytmasa).
  static const acceptWindow = Duration(minutes: 30);

  /// Mijoz tanlovi uchun vaqt.
  static const chooseWindow = Duration(minutes: 30);

  /// Baholash oynasi.
  static const rateWindow = Duration(minutes: 15);

  factory OrderCase.of(MarketOrder o) {
    final phase = marketPhaseOf(o);
    final step = orderStepOf(o);
    OrderCase make(OrderCaseKind kind, {DateTime? deadline, Duration? window}) =>
        OrderCase(order: o, kind: kind, step: step, deadline: deadline, window: window);

    if (phase == MarketPhase.cancelled) return make(OrderCaseKind.cancelled);
    if (phase == MarketPhase.rated) return make(OrderCaseKind.rated);
    if (phase == MarketPhase.completed) {
      return o.rating.canRate && o.rating.expiresAt != null
          ? make(OrderCaseKind.done, deadline: o.rating.expiresAt, window: rateWindow)
          : make(OrderCaseKind.done);
    }
    final resolution = ResolutionView.of(o);
    if (resolution.canChoose) {
      return make(OrderCaseKind.choose, deadline: o.resolution?.offer?.deadlineAt, window: chooseWindow);
    }
    if (phase == MarketPhase.review) return make(OrderCaseKind.review);
    if (o.status == 'resolution_required') return make(OrderCaseKind.resolving);
    // To'langan ish qo'shimcha to'lov tasdiqlanguncha to'xtatilgan — ish holati (to'lov emas).
    if (phase == MarketPhase.pending && o.workPaused && paidOrder(o)) return make(OrderCaseKind.working);
    if (phase == MarketPhase.pending && awaitingSeller(o)) {
      final minutes = o.assignment?.responseMinutes ?? 0;
      return make(
        OrderCaseKind.awaiting,
        deadline: o.assignment?.deadlineAt,
        window: minutes > 0 ? Duration(seconds: (minutes * 60).round()) : acceptWindow,
      );
    }
    if (phase == MarketPhase.pending) return make(selfPay(o) ? OrderCaseKind.payNow : OrderCaseKind.payWait);
    final own = clientStageOf(o.status);
    if (!paidOrder(o) && (own == OrderStage.request || own == OrderStage.matching)) {
      return make(OrderCaseKind.request);
    }
    if (phase == MarketPhase.paid) return make(OrderCaseKind.starting);
    return make(OrderCaseKind.working);
  }

  /// To'lovni mijoz o'zi qiladi: Click/ATMOS hisobi yoki provayder sahifasi
  /// havolasi ([payLinkOf]) bor. 2026-11-21 dan yangi buyurtmalar doim Click
  /// yoki ATMOS (MOBILE §1).
  static bool selfPay(MarketOrder o) {
    final pay = o.payment;
    if (pay == null) return false;
    if (hostedCheckoutProviders.contains(pay.provider) && pay.id.isNotEmpty) return true;
    return payLinkOf(o) != null;
  }

  /// To'lov yozuvisiz (id siz) ochiladigan provayder sahifasi: kutilayotgan
  /// to'lovda, faqat Click/ATMOS va uning ruxsat etilgan hostida
  /// ([checkoutUrlOf]). Provayderi noma'lum yoki boshqa (masalan, eski Payme)
  /// havola — null (neytral holat: "Yangilash" va "Yordam").
  static String? payLinkOf(MarketOrder o) {
    final pay = o.payment;
    if (pay == null || !pay.isPending) return null;
    final named = pay.provider.trim().toLowerCase();
    if (!hostedCheckoutProviders.contains(named)) return null;
    return checkoutUrlOf(pay.paymentUrl, provider: named);
  }

  /// Buyurtma to'langan.
  static bool paidOrder(MarketOrder o) => o.paymentStatus == 'paid';

  /// To'lov allaqachon o'tgan: buyurtma yoki uning to'lovi `paid` (Click/ATMOS
  /// to'lovi o'tib, buyurtma holati hali `pending_payment` bo'lishi mumkin).
  static bool paidNow(MarketOrder o) => paidOrder(o) || (o.payment?.isPaid ?? false);

  /// Muddatgacha qolgan vaqt ([now] ga nisbatan); muddat yo'q — null, o'tgan — zero.
  Duration? leftAt(DateTime now) {
    final d = deadline;
    if (d == null) return null;
    final left = d.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  /// Halqa ulushi (1 — to'liq vaqt, 0 — tugadi); muddat bo'lmasa null.
  double? ringAt(DateTime now) {
    final l = leftAt(now);
    final w = window;
    if (l == null || w == null || w.inSeconds <= 0) return null;
    return (l.inSeconds / w.inSeconds).clamp(0.0, 1.0);
  }

  bool get finished => kind == OrderCaseKind.done || kind == OrderCaseKind.rated || kind == OrderCaseKind.cancelled;

  /// Baholash oynasi ochiq (vaqti o'tmagan).
  bool rateOpenAt(DateTime now) => kind == OrderCaseKind.done && (leftAt(now) ?? Duration.zero) > Duration.zero;

  /// Navbat mijozda: o'zi to'laydi (hali to'lanmagan), davomini tanlaydi yoki
  /// baholaydi (ro'yxatda bular filtr ichida birinchi turadi).
  bool needsYouAt(DateTime now) =>
      (kind == OrderCaseKind.payNow && !paidNow(order)) || kind == OrderCaseKind.choose || rateOpenAt(now);

  /// Chat ochiq (`can_start_chat`).
  bool get chat => order.canStartChat && order.roomId.isNotEmpty;

  /// Faqat o'qish uchun chat (yakunlangan buyurtma).
  bool get chatView => !order.canStartChat && order.roomId.isNotEmpty && order.chatReadOnly;

  /// Ko'rsatiladigan mutaxassis (almashtirilayotganda — '').
  String get seller => personName(sellerNameOf(order));

  /// Ko'rsatiladigan ijrochi ismi. Call-markaz yangi mutaxassis qidirayotganda
  /// buyurtmada avvalgi ijrochi nomi qolishi mumkin — u ko'rsatilmaydi ('').
  static String sellerNameOf(MarketOrder o) =>
      ResolutionView.of(o).involved && resolutionAssigningStatuses.contains(o.status) ? '' : o.lawyerName;
}

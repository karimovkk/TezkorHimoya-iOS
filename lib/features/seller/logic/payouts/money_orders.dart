import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/seller_stats.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/order_phase.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_orders_controller.dart';

/// "Hisob-kitob" sahifasidagi buyurtma qatorining to'lov holati — mijoz
/// to'lovi (advokatga o'tkazma emas; o'tkazmalar bosqichma-bosqich, har
/// buyurtma bo'yicha backendda).
enum MoneyOrderState {
  /// Mijoz to'lagan ("Mijoz to'lagan").
  paid,

  /// Mijoz hali to'lamagan ("Mijoz to'lovi kutilmoqda").
  waiting,
}

/// Buyurtmalar ro'yxatining qatori: buyurtma va mijoz to'lovi holati.
/// Summa — buyurtma narxi (mijoz narxi, advokat ulushi emas — sahifada
/// shunday yozilgan).
@immutable
class MoneyOrder {
  const MoneyOrder({required this.order, required this.state});

  final SellerOrder order;
  final MoneyOrderState state;

  @override
  bool operator ==(Object other) => other is MoneyOrder && identical(other.order, order) && other.state == state;

  @override
  int get hashCode => Object.hash(identityHashCode(order), state);
}

/// Mijoz to'lovi muvaffaqiyatli holatlari (web `MoneyCard` PAID to'plami).
const moneyPaidStatuses = {'paid', 'succeeded', 'success', 'completed', 'captured'};

/// Pul qaytarilgan yoki qaytarilayotgan to'lov — qator ko'rsatilmaydi
/// (hech qachon "kutilmoqda" deyilmaydi).
const moneyRefundStatuses = {'refunded', 'refund_pending', 'partially_refunded', 'chargeback'};

/// Ro'yxat yig'iq turganda shuncha qator ko'rinadi (web `MoneyCard`: 5 ta,
/// "Yana N ta" — hammasi).
const moneyCollapsedRows = 5;

/// "Hisob-kitob" ro'yxati (web `MoneyCard` — narxi bor buyurtmalarning
/// TO'LIQ ro'yxati; [limit] — eng ko'p qatorlar, null — hammasi):
///
/// - narxi bor (> 0);
/// - bekor qilingan, rad etilgan, pul qaytarilgan — yo'q;
/// - advokat hali javob bermagan biriktirish ("Yangi buyurtmalar"da) va boshqa
///   advokatga o'tkazilayotgani — yo'q;
/// - boshqa advokatniki ([viewerId] dan farqli ijrochi) — yo'q;
/// - bir xil id — bir marta;
/// - eng yangisi birinchi (`created_at`; sanasizlar oxirida, asl tartibda).
///
/// Holat: to'lov muvaffaqiyatli yoki buyurtma to'lovdan keyingi bosqichda
/// (qabul qilingan, ish ketyapti, yakunlangan) — [MoneyOrderState.paid];
/// qolgani — [MoneyOrderState.waiting].
List<MoneyOrder> moneyOrdersOf(Iterable<SellerOrder> orders, String viewerId, {int? limit}) {
  final rows = <(int, MoneyOrder)>[];
  final seen = <String>{};
  var i = 0;
  for (final o in orders) {
    final index = i++;
    if (o.id.isEmpty || o.price <= 0 || !seen.add(o.id)) continue;
    final phase = marketPhaseOf(o);
    if (phase == MarketPhase.cancelled || moneyRefundStatuses.contains(o.paymentStatus)) continue;
    if (awaitingSeller(o) || o.waitingReplacement) continue;
    if (o.lawyerUserId.isNotEmpty && viewerId.isNotEmpty && o.lawyerUserId != viewerId) continue;
    final paid = moneyPaidStatuses.contains(o.paymentStatus) || phase != MarketPhase.pending;
    rows.add((index, MoneyOrder(order: o, state: paid ? MoneyOrderState.paid : MoneyOrderState.waiting)));
  }
  rows.sort((a, b) {
    final x = a.$2.order.createdAt;
    final y = b.$2.order.createdAt;
    if (x != null && y != null && x != y) return y.compareTo(x);
    if (x == null && y != null) return 1;
    if (x != null && y == null) return -1;
    return a.$1.compareTo(b.$1);
  });
  final take = limit == null ? rows.length : (limit < 0 ? 0 : limit);
  return [for (final r in rows.take(take)) r.$2];
}

/// Bir oy qatorlari ("Noyabr 2026"); [month] — o'sha oyning 1-kuni (mahalliy
/// vaqt); null — sanasi noma'lum buyurtmalar (ro'yxat oxirida).
@immutable
class MoneyMonth {
  const MoneyMonth({required this.month, required this.rows});

  final DateTime? month;
  final List<MoneyOrder> rows;

  @override
  bool operator ==(Object other) => other is MoneyMonth && other.month == month && listEquals(other.rows, rows);

  @override
  int get hashCode => Object.hash(month, Object.hashAll(rows));
}

/// [rows] ([moneyOrdersOf] tartibida — eng yangisi birinchi) oylar bo'yicha:
/// har oy bir marta, yangisidan eskisiga; sanasizlar — oxirgi guruhda.
List<MoneyMonth> moneyMonthsOf(List<MoneyOrder> rows) {
  final groups = <DateTime?, List<MoneyOrder>>{};
  for (final r in rows) {
    final at = r.order.createdAt?.toLocal();
    final key = at == null ? null : DateTime(at.year, at.month);
    (groups[key] ??= []).add(r);
  }
  final dated = groups.keys.whereType<DateTime>().toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final m in dated) MoneyMonth(month: m, rows: groups[m]!),
    if (groups.containsKey(null)) MoneyMonth(month: null, rows: groups[null]!),
  ];
}

/// "Hisob-kitob" ro'yxati: hamma qatorlar va ro'yxat to'liq o'qilmaganmi
/// ("500+" — [sellerStatsMaxPages] sahifada to'xtatilgan).
@immutable
class MoneyLedger {
  const MoneyLedger({required this.rows, this.capped = false});

  static const empty = MoneyLedger(rows: []);

  final List<MoneyOrder> rows;
  final bool capped;

  @override
  bool operator ==(Object other) => other is MoneyLedger && other.capped == capped && listEquals(other.rows, rows);

  @override
  int get hashCode => Object.hash(capped, Object.hashAll(rows));
}

/// "Hisob-kitob" sahifasidagi buyurtmalar ro'yxati — "Natijalarim" bilan BITTA
/// manba ([watchSellerStatsSource]): bosh sahifa o'qigan sotuvchi
/// buyurtmalari, uzun bo'lsa — to'liq o'qilgani (50 tadan, 10 sahifagacha bir
/// marta) ustiga jonli birinchi sahifa. Tasdiqlanmagan hisobda bo'sh va hech
/// narsa so'ralmaydi.
///
/// ```dart
/// final ledger = ref.watch(sellerMoneyLedgerProvider);
/// // tortib yangilash: ref.read(sellerMoneyLedgerProvider.notifier).refresh()
/// ```
final sellerMoneyLedgerProvider = NotifierProvider.autoDispose<SellerMoneyLedgerController, AsyncValue<MoneyLedger>>(
  SellerMoneyLedgerController.new,
);

class SellerMoneyLedgerController extends Notifier<AsyncValue<MoneyLedger>> {
  @override
  AsyncValue<MoneyLedger> build() {
    final gate = ref.watch(sessionProvider.select(sellerStatsGateOf));
    if (!gate.open) return const AsyncData(MoneyLedger.empty);
    final source = watchSellerStatsSource(ref, gate.viewer);
    final s = source.value;
    if (s == null) {
      return source.hasError ? AsyncError(source.error!, source.stackTrace ?? StackTrace.empty) : const AsyncLoading();
    }
    return AsyncData(MoneyLedger(rows: moneyOrdersOf(s.items, gate.viewer), capped: s.capped));
  }

  /// Tortib yangilash: bosh sahifa ro'yxati va (uzun ro'yxatda) to'liq
  /// ro'yxat qayta o'qiladi; xato chaqiruvchiga tashlanadi (eski ro'yxat qoladi).
  Future<void> refresh() async {
    if (!sellerStatsGateOf(ref.read(sessionProvider)).open) return;
    final head = ref.read(sellerOrdersProvider.notifier).refresh();
    if (!sellerStatsPaged(ref)) return head;
    ref.invalidate(sellerStatsPagesProvider);
    await Future.wait([head, ref.read(sellerStatsPagesProvider.future)]);
  }

  /// Xato holatidagi "Qayta urinish": nima o'qilmagan bo'lsa — o'sha.
  void retry() {
    if (!ref.read(sellerOrdersProvider).hasValue) {
      ref.invalidate(sellerOrdersProvider);
      return;
    }
    if (sellerStatsPaged(ref)) ref.invalidate(sellerStatsPagesProvider);
  }
}

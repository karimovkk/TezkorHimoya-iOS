import 'dart:math' as math;

import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/own_rating.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/seller_stats_report.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/seller_orders_repository.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/cabinet_providers.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/order_phase.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_orders_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_orders_state.dart';

// Advokat/yurist bosh sahifasining eng pastidagi "Natijalarim" (egasi,
// 2026-11-21: "o'zini mijozlar soni, buyurtmalari, backendda shunga o'xshash
// qanaqa ma'lumot bo'lsa shular chiqishi kerak"; namuna — `design/references/
// image copy 49.png`): uchta karta — Mijozlar, Buyurtmalar, Reyting.
// 2026-12-02 (egasi: "natijalarim ko'proq card bo'lsin 5-6 ta, backenddan keladigan ma'lumotlarni tekshir"):
// oltita — Mijozlar, Buyurtmalar, Daromad (yakunlangan buyurtmalar narxi — "Natijalarim → Umumiy"dagi
// "Yig'ilgan summa" bilan bir qoida), Bajarilgan (yakunlangan buyurtmalar), Javob vaqti (backendning o'zi
// hisoblagani — `GET /marketplace/me/rating` → `metrics.average_response_seconds`) va Reyting. Haftalik qatorlar
// buyurtmalardan; backenddan sof daromad va javob vaqtining haftalik qatori so'raldi
// (`TEZKOR_HIMOYA_BACKEND_NATIJALARIM_2026_12_02.md`).
//
// Manbalar:
// - 2026-12-02 dan (backend `4f880c1`, `SELLER_STATS_NATIJALARIM_2026-12-02.md`) Mijozlar, Buyurtmalar, Daromad,
//   Bajarilgan va Javob vaqti — bitta so'rov `GET /marketplace/me/stats?weeks=8` ([sellerStatsReportProvider],
//   [sellerStatsFromReport]): sonlar, haftalik qatorlar va pul backendniki, ilova buyurtmalarni varaqlamaydi. Daromad —
//   `net_amount` (komissiya va to'lov xizmati haqidan keyin advokatga tushadigan summa; balans kartasidagi "Bu oy"
//   bilan bir qoida).
// - Yo'l yo'q (eski backend: 404/405) yoki 403 — avvalgidek buyurtmalardan ([sellerStatsOf]):
//   `GET /marketplace/me/orders?role_view=seller`, bosh sahifa o'qigan ro'yxat to'liq bo'lsa — qo'shimcha so'rov
//   yo'q; uzun bo'lsa — 50 tadan, 10 sahifagacha bir marta (keyin faqat tortib yangilashda); Daromad — yakunlangan
//   buyurtmalar narxi.
// - Reyting — backendning o'zi hisoblagani (`GET /marketplace/me/rating`); ilova bahoni hech qachon o'zi
//   hisoblamaydi.
// Kabinetdagi `stats.performance` va `workload.active_cases` ("Ishlar" moduli) ishlatilmaydi.
// Tasdiqlanmagan hisobda hech narsa so'ralmaydi.

/// Trend chizig'idagi haftalar soni (bugun bilan tugaydigan 8 hafta).
const sellerStatsWeeks = 8;

/// Uzun ro'yxatni o'qish: sahifa hajmi va eng ko'p sahifalar soni (web
/// `findMarketplaceOrder` chegaralari bilan bir xil).
const sellerStatsPageSize = 50;
const sellerStatsMaxPages = 10;

/// Bitta son va uning 8 haftalik trendi.
@immutable
class SellerStatsCount {
  const SellerStatsCount({required this.value, required this.series, required this.recent});

  static const zero = SellerStatsCount(value: 0, series: [0, 0, 0, 0, 0, 0, 0, 0], recent: 0);

  /// Kartadagi katta son.
  final int value;

  /// [sellerStatsWeeks] ta nuqta, eskisidan yangisiga (oxirgisi — shu hafta).
  final List<int> series;

  /// Shu 8 haftada qo'shilgani (ekran o'quvchi uchun).
  final int recent;

  @override
  bool operator ==(Object other) =>
      other is SellerStatsCount && other.value == value && other.recent == recent && listEquals(other.series, series);

  @override
  int get hashCode => Object.hash(value, recent, Object.hashAll(series));
}

/// Reyting kartasining holati.
enum SellerStatsRatingKind {
  /// Hali o'qilmoqda.
  loading,

  /// Baholangan — [SellerStatsRating.value].
  rated,

  /// Hali baholanmagan ("Yangi") yoki sotuvchi profili yo'q (404).
  unrated,

  /// O'qib bo'lmadi — "—" (boshqa kartalarga ta'sir qilmaydi).
  unknown,
}

/// Backend reytingi (`GET /marketplace/me/rating`): `public_rating` faqat
/// `rating_status` "baholangan" bo'lsa — aks holda formulaning boshlang'ich
/// qiymati, ko'rsatilmaydi (web `RatingCard`).
@immutable
class SellerStatsRating {
  const SellerStatsRating._(this.kind, [this.value = 0, this.reviews = 0]);

  const SellerStatsRating.rated(num value, {int reviews = 0}) : this._(SellerStatsRatingKind.rated, value, reviews);

  static const loading = SellerStatsRating._(SellerStatsRatingKind.loading);
  static const unrated = SellerStatsRating._(SellerStatsRatingKind.unrated);
  static const unknown = SellerStatsRating._(SellerStatsRatingKind.unknown);

  final SellerStatsRatingKind kind;

  /// 0..5 (faqat [SellerStatsRatingKind.rated] da).
  final num value;

  /// Baholar soni (ekran o'quvchi uchun).
  final int reviews;

  /// null — sotuvchi profili yo'q (404): "Yangi".
  factory SellerStatsRating.of(OwnRating? r) {
    final v = r?.publicRating;
    if (r == null || !r.rated || v == null || v <= 0) return unrated;
    return SellerStatsRating.rated(v.clamp(0, 5), reviews: r.reviews);
  }

  /// Provayder holatidan ([sellerOwnRatingProvider]): o'qilmoqda, o'qildi
  /// yoki xato. Yangilash xatosida — o'sha hisobning eski qiymati; boshqa
  /// hisobniki (chiqib, boshqasi bilan kirilgan) hech qachon ko'rsatilmaydi.
  factory SellerStatsRating.fromAsync(AsyncValue<SellerOwnRating> a, {required String viewer}) {
    final v = a.value;
    if (v != null && v.viewer == viewer) return SellerStatsRating.of(v.rating);
    return a.hasError && !a.isLoading ? unknown : loading;
  }

  /// To'ldirilgan yulduzlar, yarimtalik aniqlikda (4,3 → 4,5; 4,2 → 4).
  double get stars => kind == SellerStatsRatingKind.rated ? (value.clamp(0, 5) * 2).round() / 2 : 0;

  @override
  bool operator ==(Object other) =>
      other is SellerStatsRating && other.kind == kind && other.value == value && other.reviews == reviews;

  @override
  int get hashCode => Object.hash(kind, value, reviews);
}

/// Javob vaqti kartasining holati.
enum SellerStatsResponseKind {
  /// Hali o'qilmoqda.
  loading,

  /// Backend hisoblagan o'rtacha vaqt bor — [SellerStatsResponse.seconds].
  value,

  /// Hali javob bermagan (yangi advokat, sotuvchi profili yo'q yoki backend bermagan) — "—".
  none,

  /// O'qib bo'lmadi — "—" (boshqa kartalarga ta'sir qilmaydi).
  unknown,
}

/// O'rtacha javob vaqti — backendning o'zi hisoblagani (`GET /marketplace/me/rating` →
/// `metrics.average_response_seconds`); ilova hech narsa hisoblamaydi.
@immutable
class SellerStatsResponse {
  const SellerStatsResponse._(this.kind, [this.seconds = 0]);

  const SellerStatsResponse.of(num seconds) : this._(SellerStatsResponseKind.value, seconds);

  static const loading = SellerStatsResponse._(SellerStatsResponseKind.loading);
  static const none = SellerStatsResponse._(SellerStatsResponseKind.none);
  static const unknown = SellerStatsResponse._(SellerStatsResponseKind.unknown);

  final SellerStatsResponseKind kind;

  /// Soniyada (faqat [SellerStatsResponseKind.value] da).
  final num seconds;

  /// Soniyadan; null, 0 yoki manfiy — hali javob yo'q.
  factory SellerStatsResponse.ofSeconds(num? s) {
    if (s == null || !s.isFinite || s <= 0) return none;
    return SellerStatsResponse.of(s);
  }

  /// Reyting javobidan; 0 yoki manfiy — hali javob yo'q.
  factory SellerStatsResponse.ofRating(OwnRating? r) => SellerStatsResponse.ofSeconds(r?.responseSeconds);

  /// Provayder holatidan ([sellerOwnRatingProvider]) — reyting kartasi bilan bir xil qoida.
  factory SellerStatsResponse.fromAsync(AsyncValue<SellerOwnRating> a, {required String viewer}) {
    final v = a.value;
    if (v != null && v.viewer == viewer) return SellerStatsResponse.ofRating(v.rating);
    return a.hasError && !a.isLoading ? unknown : loading;
  }

  /// Butun daqiqa (kamida 1).
  int get minutes => kind == SellerStatsResponseKind.value ? math.max(1, (seconds / 60).round()) : 0;

  /// Tezlik pog'onasi 0–5: advokat 30 daqiqa ichida bog'lanadi (`ResponseDeadlines.contactMax`) — ≤ 5 daqiqa
  /// — 5, ≤ 10 — 4, ≤ 15 — 3, ≤ 20 — 2, ≤ 30 — 1, undan ko'p — 0.
  int get level {
    if (kind != SellerStatsResponseKind.value) return 0;
    final m = seconds / 60;
    if (m <= 5) return 5;
    if (m <= 10) return 4;
    if (m <= 15) return 3;
    if (m <= 20) return 2;
    if (m <= 30) return 1;
    return 0;
  }

  @override
  bool operator ==(Object other) => other is SellerStatsResponse && other.kind == kind && other.seconds == seconds;

  @override
  int get hashCode => Object.hash(kind, seconds);
}

/// "Natijalarim" kartalari uchun hamma ma'lumot.
@immutable
class SellerStats {
  const SellerStats({
    required this.clients,
    required this.orders,
    required this.rating,
    this.earned = SellerStatsCount.zero,
    this.done = SellerStatsCount.zero,
    this.response = SellerStatsResponse.none,
    this.capped = false,
    this.net = false,
  });

  /// Yangi advokat (yoki tasdiqlanmagan hisob — so'rovsiz).
  static const empty = SellerStats(
    clients: SellerStatsCount.zero,
    orders: SellerStatsCount.zero,
    rating: SellerStatsRating.unrated,
  );

  /// Turli mijozlar soni; trend — har hafta oxiridagi jami (o'sish), oxirgi
  /// nuqtasi aynan [SellerStatsCount.value].
  final SellerStatsCount clients;

  /// Olingan buyurtmalar (faol va yakunlangan); trend — har haftadagi yangilari.
  final SellerStatsCount orders;
  final SellerStatsRating rating;

  /// Daromad, so'm. [net] — backend `net_amount` (to'langan va qabul qilingan buyurtmalardan advokatga tushgani,
  /// komissiyadan keyin; trend — to'lov haftasi bo'yicha); aks holda (eski backend) — yakunlangan buyurtmalar narxi
  /// (mijoz to'lagan; "Yig'ilgan summa"), trend — yakunlangan haftasi bo'yicha.
  final SellerStatsCount earned;

  /// Yakunlangan (va baholangan) buyurtmalar; trend — har haftada yakunlanganlari.
  final SellerStatsCount done;

  /// O'rtacha javob vaqti (backenddan).
  final SellerStatsResponse response;

  /// Ro'yxat [sellerStatsMaxPages] sahifada to'xtatilgan — sonlar kamida
  /// shuncha ("500+").
  final bool capped;

  /// Sonlar backend yig'masidan (`GET /marketplace/me/stats`): [earned] — komissiyadan keyingi summa.
  final bool net;

  /// Hali hech narsa yo'q: buyurtma ham, baho ham.
  bool get isEmpty => clients.value == 0 && orders.value == 0 && rating.kind != SellerStatsRatingKind.rated;

  SellerStats copyWith({SellerStatsRating? rating, SellerStatsResponse? response}) => SellerStats(
    clients: clients,
    orders: orders,
    rating: rating ?? this.rating,
    earned: earned,
    done: done,
    response: response ?? this.response,
    capped: capped,
    net: net,
  );

  @override
  bool operator ==(Object other) =>
      other is SellerStats &&
      other.clients == clients &&
      other.orders == orders &&
      other.rating == rating &&
      other.earned == earned &&
      other.done == done &&
      other.response == response &&
      other.capped == capped &&
      other.net == net;

  @override
  int get hashCode => Object.hash(clients, orders, rating, earned, done, response, capped, net);
}

/// Buyurtma advokatning "olingan" buyurtmasi: u qabul qilgan va mijoz
/// to'lagan (javob yoki to'lov kutayotgani emas), bekor qilinmagan
/// (`cancelled`, `declined`, `refunded` …), boshqa advokatga o'tkazilmagan.
bool sellerStatsTaken(SellerOrder o, String viewerId) {
  final phase = marketPhaseOf(o);
  if (phase == MarketPhase.pending || phase == MarketPhase.cancelled) return false;
  if (o.waitingReplacement) return false;
  return o.lawyerUserId.isEmpty || viewerId.isEmpty || o.lawyerUserId == viewerId;
}

/// Haftalar chegaralari (mahalliy kalendar kunlari, yozgi vaqtga bog'liq
/// emas): [sellerStatsWeeks] + 1 ta — 8 hafta boshi, oxirgisi ertangi 00:00
/// (shu kun ham kiradi). Hafta `[bounds[i], bounds[i + 1])`.
List<DateTime> sellerStatsWeekBounds(DateTime now) {
  final t = now.toLocal();
  return [
    for (var i = 0; i <= sellerStatsWeeks; i++) DateTime(t.year, t.month, t.day + 1 - 7 * (sellerStatsWeeks - i)),
  ];
}

/// Sananing haftasi: -1 — 8 haftadan oldin yoki noma'lum (null); kelajak
/// (soat farqi) — shu hafta.
int _weekOf(DateTime? at, List<DateTime> bounds) {
  if (at == null) return -1;
  final t = at.toLocal();
  if (t.isBefore(bounds.first)) return -1;
  for (var i = 0; i < sellerStatsWeeks; i++) {
    if (t.isBefore(bounds[i + 1])) return i;
  }
  return sellerStatsWeeks - 1;
}

/// Mijozni tanish kaliti: `client_user_id`; bo'lmasa ism (kichik harflarda);
/// u ham bo'lmasa — buyurtmaning o'zi (noma'lum mijoz alohida sanaladi:
/// mijozlar buyurtmalardan ko'p bo'lmaydi, 0 ham chiqmaydi). "Natijalarim"
/// sahifasidagi mijozlar ro'yxati ham shu kalit bilan yig'iladi.
String sellerStatsClientKey(SellerOrder o) {
  final id = o.clientUserId.trim();
  if (id.isNotEmpty) return 'u:$id';
  final name = o.clientName.trim().toLowerCase();
  if (name.isNotEmpty) return 'n:$name';
  return 'o:${o.id}';
}

/// Ma'lumotdan kartalar ([orders] — advokatning marketplace buyurtmalari,
/// [viewerId] — joriy foydalanuvchi, [now] — hozir). Sof funksiya.
SellerStats sellerStatsOf(
  Iterable<SellerOrder> orders, {
  required String viewerId,
  required DateTime now,
  SellerStatsRating rating = SellerStatsRating.loading,
  SellerStatsResponse response = SellerStatsResponse.none,
  bool capped = false,
}) {
  final bounds = sellerStatsWeekBounds(now);
  final seen = <String>{};
  final weekly = List.filled(sellerStatsWeeks, 0);
  final doneWeekly = List.filled(sellerStatsWeeks, 0);
  final earnedWeekly = List.filled(sellerStatsWeeks, 0);
  var taken = 0;
  var done = 0;
  num earned = 0;
  // Mijozning birinchi buyurtmasi haftasi (-1 — 8 haftadan oldin).
  final firstWeek = <String, int>{};
  for (final o in orders) {
    if (o.id.isNotEmpty && !seen.add(o.id)) continue;
    if (!sellerStatsTaken(o, viewerId)) continue;
    taken++;
    final week = _weekOf(o.createdAt, bounds);
    if (week >= 0) weekly[week]++;
    final phase = marketPhaseOf(o);
    if (phase == MarketPhase.completed || phase == MarketPhase.rated) {
      done++;
      final price = o.price.isFinite && o.price > 0 ? o.price : 0;
      earned += price;
      // Yakunlangan hafta (sanasi yo'q bo'lsa — yaratilgani).
      final w = _weekOf(o.completedAt ?? o.createdAt, bounds);
      if (w >= 0) {
        doneWeekly[w]++;
        earnedWeekly[w] += price.round();
      }
    }
    final key = sellerStatsClientKey(o);
    final had = firstWeek[key];
    if (had == null || week < had) firstWeek[key] = week;
  }
  final growth = [for (var i = 0; i < sellerStatsWeeks; i++) firstWeek.values.where((w) => w <= i).length];
  return SellerStats(
    clients: SellerStatsCount(
      value: firstWeek.length,
      series: growth,
      recent: firstWeek.values.where((w) => w >= 0).length,
    ),
    orders: SellerStatsCount(value: taken, series: weekly, recent: weekly.fold(0, (a, b) => a + b)),
    rating: rating,
    earned: SellerStatsCount(
      value: earned.round(),
      series: earnedWeekly,
      recent: earnedWeekly.fold(0, (a, b) => a + b),
    ),
    done: SellerStatsCount(value: done, series: doneWeekly, recent: doneWeekly.fold(0, (a, b) => a + b)),
    response: response,
    capped: capped,
  );
}

/// Backend yig'masidan kartalar ([sellerStatsWeeks] haftalik qator bilan). Mijozlar trendi — har hafta oxiridagi
/// jami: oxirgi nuqta aynan `totals.clients`, oldingilari — keyingi haftalarda qo'shilganlar ayirilgani (0 dan past
/// emas). Javob vaqti — shu yig'madagi (reyting yo'li bilan bir manba). Sof funksiya.
SellerStats sellerStatsFromReport(SellerStatsReport r, {SellerStatsRating rating = SellerStatsRating.loading}) {
  final weeks = r.lastWeeks(sellerStatsWeeks);
  SellerStatsCount count(int value, List<int> series) =>
      SellerStatsCount(value: value, series: series, recent: series.fold(0, (a, b) => a + b));
  final added = [for (final w in weeks) w.newClients];
  final growth = <int>[];
  var later = 0;
  for (var i = weeks.length - 1; i >= 0; i--) {
    growth.insert(0, math.max(0, r.clients - later));
    later += added[i];
  }
  return SellerStats(
    clients: SellerStatsCount(value: r.clients, series: growth, recent: added.fold(0, (a, b) => a + b)),
    orders: count(r.orders, [for (final w in weeks) w.newOrders]),
    rating: rating,
    earned: count(r.net, [for (final w in weeks) w.net]),
    done: count(r.completed, [for (final w in weeks) w.completed]),
    response: SellerStatsResponse.ofSeconds(r.responseSeconds),
    net: true,
  );
}

/// Eski (to'liq o'qilgan) ro'yxat ustiga yangisi: bir xil id — yangisi.
List<SellerOrder> mergeSellerOrders(List<SellerOrder> older, List<SellerOrder> fresh) {
  final byId = <String, SellerOrder>{for (final o in older) o.id: o};
  for (final o in fresh) {
    byId[o.id] = o;
  }
  return byId.values.toList();
}

/// Butun ro'yxat: [sellerStatsPageSize] tadan, [sellerStatsMaxPages]
/// sahifagacha; qisqa sahifa yoki takrorlangan id da to'xtaydi. Javobdagi
/// `count` umumiy son deb olinmaydi. [capped] — oxirgi sahifa ham to'la edi.
Future<({List<SellerOrder> items, bool capped})> readAllSellerOrders(SellerOrdersRepository repo) async {
  final seen = <String>{};
  final items = <SellerOrder>[];
  for (var p = 0; p < sellerStatsMaxPages; p++) {
    final page = await repo.page(offset: p * sellerStatsPageSize, limit: sellerStatsPageSize);
    var repeated = false;
    for (final o in page.items) {
      if (seen.add(o.id)) {
        items.add(o);
      } else {
        repeated = true;
      }
    }
    if (page.items.length < sellerStatsPageSize || repeated) return (items: items, capped: false);
  }
  return (items: items, capped: true);
}

/// Hozirgi vaqt (testlarda almashtiriladi).
final sellerStatsClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Ochiqmi (tasdiqlangan advokat/yurist) va kim.
({bool open, String viewer}) sellerStatsGateOf(SessionState s) =>
    (open: s.isSeller && !s.sellerLimited, viewer: s.user?.id ?? '');

/// Yopiq darvozada (tasdiqlanmagan yoki chiqilgan) provayderlar qaytaradigan qiymat egasi — hech kim. Bu qiymat
/// keshda qoladi (provayderlar avtomatik yopilmaydi, yangi so'rov xatosida Riverpod eski qiymatni ushlab turadi):
/// hisob tasdiqlangach (o'sha id) yoki chiqib qayta kirilgach u «o'qilgan» (yo'l yo'q, reyting yo'q, buyurtma
/// yo'q) deb olinmasin — o'qilmagan hisoblanadi: xato va «Qayta urinish», so'rov qayta yuboriladi.
const sellerStatsNobody = '';

/// Reyting va u qaysi hisobniki ([viewer] — foydalanuvchi id).
typedef SellerOwnRating = ({String viewer, OwnRating? rating});

/// To'liq o'qilgan ro'yxat va u qaysi hisobniki.
typedef SellerStatsPages = ({String viewer, List<SellerOrder> items, bool capped});

/// Advokatning o'z reytingi (`GET /marketplace/me/rating`; 404 — null).
/// Sahifa pastga-tepaga surilganda qayta so'ralmasin — avtomatik yopilmaydi;
/// hisob almashsa (yoki chiqilsa) qaytadan, tasdiqlanmagan hisobda so'rovsiz.
/// Qiymat hisob id si bilan: boshqa hisobniki ko'rsatilmaydi. Yangilash —
/// tortib yangilashda ([SellerStatsController.refresh]).
final sellerOwnRatingProvider = FutureProvider<SellerOwnRating>((ref) async {
  final gate = ref.watch(sessionProvider.select(sellerStatsGateOf));
  if (!gate.open) return (viewer: sellerStatsNobody, rating: null);
  // Tushuntirish (`breakdown`, `rules_text`) ilova tilida (MD 2026-11-26 §7). Til sozlamasi o'qilmasa
  // (sozlamalar ombori ulanmagan muhit) — o'zbekcha: reyting baribir o'qiladi.
  String code;
  try {
    code = ref.watch(langCodeProvider);
  } catch (_) {
    code = 'uz';
  }
  final lang = switch (code) {
    'ru' => 'ru',
    'en' => 'en',
    _ => 'uz',
  };
  return (viewer: gate.viewer, rating: await ref.watch(experienceRepositoryProvider).myRating(lang: lang));
});

/// Backend yig'masi va u qaysi hisobniki; `report` null — yo'l yo'q (404/405) yoki 403: buyurtmalardan yig'iladi.
typedef SellerStatsBackend = ({String viewer, SellerStatsReport? report});

/// «Natijalarim» yig'masi (`GET /marketplace/me/stats?weeks=8`). Avtomatik yopilmaydi (sahifa surilganda qayta
/// so'ralmasin); hisob almashsa — qaytadan, tasdiqlanmagan hisobda so'rovsiz. Yangilash — tortib yangilashda va
/// advokatning buyurtmalari o'zgarganda ([SellerStatsController]).
final sellerStatsReportProvider = FutureProvider<SellerStatsBackend>((ref) async {
  final gate = ref.watch(sessionProvider.select(sellerStatsGateOf));
  if (!gate.open) return (viewer: sellerStatsNobody, report: null);
  return (viewer: gate.viewer, report: await ref.watch(sellerStatsRepositoryProvider).myStats(weeks: sellerStatsWeeks));
});

/// Hozirgi hisob uchun o'qilgan yig'ma ([sellerStatsReportProvider] qiymati shu hisobniki bo'lsa); aks holda null.
SellerStatsBackend? sellerStatsOwnReport(Ref ref) {
  final gate = sellerStatsGateOf(ref.read(sessionProvider));
  final b = ref.read(sellerStatsReportProvider).value;
  return gate.open && b != null && b.viewer == gate.viewer ? b : null;
}

/// Bosh sahifa ro'yxatining "izi": buyurtma qo'shilsa, holati yoki to'lovi o'zgarsa — boshqa; null — hali o'qilmagan.
int? sellerOrdersTrace(AsyncValue<SellerOrdersState> orders) {
  final v = orders.value;
  if (v == null) return null;
  return Object.hashAll([for (final o in v.items) Object.hash(o.id, o.status, o.paymentStatus)]);
}

/// Bosh sahifa ro'yxatidan uzun ro'yxat — bir marta to'liq o'qiladi (faqat
/// kerak bo'lganda yaratiladi; avtomatik yopilmaydi). Yangi o'zgarishlar
/// bosh sahifaning jonli ro'yxatidan ustiga qo'yiladi. Hisob id si bilan.
final sellerStatsPagesProvider = FutureProvider<SellerStatsPages>((ref) async {
  final gate = ref.watch(sessionProvider.select(sellerStatsGateOf));
  if (!gate.open) return (viewer: sellerStatsNobody, items: const <SellerOrder>[], capped: false);
  final all = await readAllSellerOrders(ref.watch(sellerOrdersRepositoryProvider));
  return (viewer: gate.viewer, items: all.items, capped: all.capped);
});

/// Hisoblanadigan buyurtmalar ro'yxati va u to'liq o'qilmaganmi ("500+").
typedef SellerStatsSource = ({List<SellerOrder> items, bool capped});

/// Bosh sahifa ro'yxati ([sellerOrdersProvider]) to'liq bo'lsa — o'zi
/// (qo'shimcha so'rovsiz, jonli); uzun bo'lsa — to'liq o'qilgan ro'yxat
/// ([sellerStatsPagesProvider]) ustiga jonli birinchi sahifa. Boshqa hisobning
/// (chiqib, boshqasi bilan kirilgan) eski ro'yxati qo'shilmaydi. "Natijalarim"
/// kartalari ([sellerStatsProvider]) va sahifasi (`sellerResultsProvider`)
/// bitta manbani o'qiydi — son ham, ro'yxat ham bir xil.
AsyncValue<SellerStatsSource> watchSellerStatsSource(Ref ref, String viewer) {
  final head = ref.watch(sellerOrdersProvider);
  final h = head.value;
  if (h == null) {
    return head.hasError ? AsyncError(head.error!, head.stackTrace ?? StackTrace.empty) : const AsyncLoading();
  }
  if (!h.hasMore) return AsyncData((items: h.items, capped: false));
  final pages = ref.watch(sellerStatsPagesProvider);
  final p = pages.value;
  if (p == null || p.viewer != viewer) {
    return pages.hasError && !pages.isLoading
        ? AsyncError(pages.error!, pages.stackTrace ?? StackTrace.empty)
        : const AsyncLoading();
  }
  return AsyncData((items: mergeSellerOrders(p.items, h.items), capped: p.capped));
}

/// Uzun ro'yxat rejimi (bosh sahifa ro'yxatida keyingi sahifa bor).
bool sellerStatsPaged(Ref ref) => ref.read(sellerOrdersProvider).value?.hasMore ?? false;

/// "Natijalarim" ma'lumoti — [SellerStatsSection] ga shu beriladi:
///
/// ```dart
/// SellerStatsSection(
///   stats: ref.watch(sellerStatsProvider),
///   onRetry: ref.read(sellerStatsProvider.notifier).retry,
/// )
/// // tortib yangilashda: ref.read(sellerStatsProvider.notifier).refresh()
/// ```
///
/// Bosh sahifa ro'yxati ([sellerOrdersProvider]) to'liq bo'lsa — undan,
/// qo'shimcha so'rovsiz va jonli (hodisalar bilan yangilanadi). Uzun bo'lsa
/// — to'liq o'qilgan ro'yxat ([sellerStatsPagesProvider]) ustiga jonli
/// birinchi sahifa. Reyting alohida: o'qilmoqda / xato — faqat o'z kartasida.
/// Ma'lumot bor bo'lsa, yangilash xatosida ham o'sha ko'rinadi.
/// Tasdiqlanmagan hisob — [SellerStats.empty], so'rovsiz.
final sellerStatsProvider = NotifierProvider.autoDispose<SellerStatsController, AsyncValue<SellerStats>>(
  SellerStatsController.new,
);

class SellerStatsController extends Notifier<AsyncValue<SellerStats>> {
  @override
  AsyncValue<SellerStats> build() {
    final gate = ref.watch(sessionProvider.select(sellerStatsGateOf));
    if (!gate.open) return const AsyncData(SellerStats.empty);
    final own = ref.watch(sellerOwnRatingProvider);
    final rating = SellerStatsRating.fromAsync(own, viewer: gate.viewer);
    final backend = ref.watch(sellerStatsReportProvider);
    // Kartalar jonli qolsin: advokatning buyurtmalari o'zgarsa (qabul qildi, yakunlandi, to'landi) — yig'ma qayta
    // so'raladi. Birinchi o'qilishi so'rov emas (yig'ma allaqachon so'ralgan).
    ref.listen(sellerOrdersProvider.select(sellerOrdersTrace), (before, after) {
      if (before == null || after == null || before == after) return;
      // Eski backend (yo'l yo'q) yoki 403: kartalar buyurtmalardan — yig'ma qayta so'ralmaydi.
      if (_fallback) return;
      ref.invalidate(sellerStatsReportProvider);
    });
    final b = backend.value;
    if (b == null || b.viewer != gate.viewer) {
      return backend.hasError && !backend.isLoading
          ? AsyncError(backend.error!, backend.stackTrace ?? StackTrace.empty)
          : const AsyncLoading();
    }
    if (b.report case final report?) return AsyncData(sellerStatsFromReport(report, rating: rating));
    // Eski backend: buyurtmalardan.
    final source = watchSellerStatsSource(ref, gate.viewer);
    final response = SellerStatsResponse.fromAsync(own, viewer: gate.viewer);
    final now = ref.watch(sellerStatsClockProvider)();
    final s = source.value;
    if (s == null) {
      return source.hasError ? AsyncError(source.error!, source.stackTrace ?? StackTrace.empty) : const AsyncLoading();
    }
    return AsyncData(
      sellerStatsOf(s.items, viewerId: gate.viewer, now: now, rating: rating, response: response, capped: s.capped),
    );
  }

  /// Uzun ro'yxat rejimi (bosh sahifa ro'yxatida keyingi sahifa bor).
  bool get _paged => sellerStatsPaged(ref);

  /// Shu hisob uchun o'qilgan yig'ma (yangilash xatosida — o'sha hisobning eski qiymati); boshqa hisobniki yoki yopiq
  /// darvoza qiymati ([sellerStatsNobody]) — null: o'qilmagan.
  SellerStatsBackend? get _own => sellerStatsOwnReport(ref);

  /// Buyurtmalardan yig'iladi (eski backend): shu hisob uchun yig'ma o'qilgan va yo'l yo'q (404/405) yoki 403.
  bool get _fallback {
    final b = _own;
    return b != null && b.report == null;
  }

  /// Tortib yangilash (bosh sahifa ro'yxatini sahifaning o'zi yangilaydi): yig'ma, reyting va (eski backendda, uzun
  /// ro'yxatda) to'liq ro'yxat qayta o'qiladi. Yig'ma yoki ro'yxat xatosi tashlanadi (eski sonlar qoladi); reyting
  /// xatosi — faqat "—".
  Future<void> refresh() async {
    if (!sellerStatsGateOf(ref.read(sessionProvider)).open) return;
    final fallback = _fallback;
    ref.invalidate(sellerOwnRatingProvider);
    ref.invalidate(sellerStatsReportProvider);
    final rating = ref.read(sellerOwnRatingProvider.future).then<void>((_) {}, onError: (Object _) {});
    final report = ref.read(sellerStatsReportProvider.future);
    if (!fallback || !_paged) {
      await Future.wait([report, rating]);
      return;
    }
    ref.invalidate(sellerStatsPagesProvider);
    await Future.wait([report, ref.read(sellerStatsPagesProvider.future), rating]);
  }

  /// Xato kartasidagi "Qayta urinish": nima o'qilmagan bo'lsa — o'sha. Yig'ma shu hisob uchun o'qilmagan bo'lsa
  /// (keshdagisi boshqa hisobniki yoki tasdiqdan oldingisi bo'lsa ham) — yig'ma.
  void retry() {
    if (_own == null) {
      ref.invalidate(sellerStatsReportProvider);
      return;
    }
    if (!_fallback) {
      ref.invalidate(sellerOwnRatingProvider);
      return;
    }
    if (!ref.read(sellerOrdersProvider).hasValue) {
      ref.invalidate(sellerOrdersProvider);
      return;
    }
    ref.invalidate(sellerOwnRatingProvider);
    if (_paged) ref.invalidate(sellerStatsPagesProvider);
  }
}

import 'package:flutter/foundation.dart' show immutable, listEquals;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// `GET /marketplace/me/stats` haftasi (backend `4f880c1`, 2026-12-02): dushanbadan boshlanadi (Toshkent vaqti),
/// bo'sh hafta ham keladi (nollar bilan).
@immutable
class SellerStatsWeek {
  const SellerStatsWeek({
    this.start,
    this.newClients = 0,
    this.newOrders = 0,
    this.completed = 0,
    this.gross = 0,
    this.net = 0,
    this.responseSeconds,
    this.profileViews = 0,
    this.released,
  });

  static const zero = SellerStatsWeek();

  /// Shu haftada o'tkazishga yuborilgan summa (yangi jadval; null — bermagan).
  final int? released;

  /// `week_start` (sana; null — kelmagan).
  final DateTime? start;

  /// Shu haftada birinchi (hisoblanadigan) buyurtmasini bergan mijozlar.
  final int newClients;

  /// Shu haftada yaratilgan buyurtmalar.
  final int newOrders;

  /// Shu haftada yakunlangan buyurtmalar.
  final int completed;

  /// Mijozlar to'lagani (butun so'm), to'lov sanasi bo'yicha.
  final int gross;

  /// Advokatga tushadigani — komissiya va to'lov xizmati haqi ayirilgan (butun so'm), to'lov sanasi bo'yicha.
  final int net;

  /// O'rtacha javob vaqti (soniya); null — shu haftada javob bo'lmagan.
  final num? responseSeconds;

  /// Profil ko'rishlari (kuniga bir kishi bir marta; hisob 2026-12-02 dan).
  final int profileViews;

  factory SellerStatsWeek.fromJson(Object? v) {
    final d = dict(v);
    return SellerStatsWeek(
      start: DateTime.tryParse(str(d['week_start']).trim()),
      newClients: _count(d['new_clients']),
      newOrders: _count(d['new_orders']),
      completed: _count(d['completed_orders']),
      gross: _count(d['gross_amount']),
      net: _count(d['net_amount']),
      responseSeconds: _seconds(d['average_response_seconds']),
      profileViews: _count(d['profile_views']),
      released: _amountOpt(d['payout_released_amount'] ?? d['released_amount']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SellerStatsWeek &&
      other.released == released &&
      other.start == start &&
      other.newClients == newClients &&
      other.newOrders == newOrders &&
      other.completed == completed &&
      other.gross == gross &&
      other.net == net &&
      other.responseSeconds == responseSeconds &&
      other.profileViews == profileViews;

  @override
  int get hashCode =>
      Object.hash(start, newClients, newOrders, completed, gross, net, responseSeconds, profileViews, released);
}

/// «Natijalarim» yig'masi — `GET /marketplace/me/stats?weeks=N` (backend `4f880c1`, 2026-12-02;
/// `SELLER_STATS_NATIJALARIM_2026-12-02.md`). Faqat advokatning to'langan VA qabul qilingan marketplace
/// buyurtmalari sanaladi (bekor, rad, qaytarilgan, to'lanmagan, javob kutayotgan, AI va boshqaga o'tganlari —
/// yo'q). Hammasini backend hisoblaydi: ilova buyurtmalarni varaqlamaydi va pul hisoblamaydi.
@immutable
class SellerStatsReport {
  const SellerStatsReport({
    this.clients = 0,
    this.orders = 0,
    this.completed = 0,
    this.gross = 0,
    this.net = 0,
    this.responseSeconds,
    this.profileViews = 0,
    this.weeks = const [],
    this.currency = 'UZS',
    this.payoutReleased,
    this.payoutPending,
    this.payoutHeld,
    this.authorReleased,
    this.authorPending,
  });

  /// Yangi to'lov jadvali (2026-12-03 MD §1.4): o'tkazishga yuborilgan, kutilayotgan va ushlab turilgan summalar,
  /// muallif ulushi (o'tkazilgan va kutilayotgan). null — eski backend bermagan.
  final int? payoutReleased;
  final int? payoutPending;
  final int? payoutHeld;
  final int? authorReleased;
  final int? authorPending;

  /// Backend yangi to'lov summalarini berdimi.
  /// «To'lovlar holati»da hech bo'lmasa bitta qator chiziladimi (ushlab turilgan va muallif ulushi — faqat > 0).
  bool get hasPayouts =>
      payoutReleased != null ||
      payoutPending != null ||
      (payoutHeld ?? 0) > 0 ||
      (authorReleased ?? 0) > 0 ||
      (authorPending ?? 0) > 0;

  /// Turli mijozlar.
  final int clients;

  /// Hisoblanadigan buyurtmalar.
  final int orders;

  /// Yakunlanganlari.
  final int completed;

  /// Mijozlar to'lagani (butun so'm).
  final int gross;

  /// Advokatga tushgani — komissiya va to'lov xizmati haqidan keyin (butun so'm; `stats.finance` bilan bir qoida).
  final int net;

  /// O'rtacha javob vaqti (soniya); null — hali javob yo'q (reyting yo'li bunda 0 beradi).
  final num? responseSeconds;

  /// Profil ko'rishlari (hisob 2026-12-02 dan boshlangan).
  final int profileViews;

  /// Eskisidan yangisiga; oxirgisi — shu hafta.
  final List<SellerStatsWeek> weeks;
  final String currency;

  factory SellerStatsReport.fromJson(Object? v) {
    final d = dict(v);
    final t = dict(d['totals']);
    return SellerStatsReport(
      clients: _count(t['clients']),
      orders: _count(t['orders']),
      completed: _count(t['completed_orders']),
      gross: _count(t['gross_amount']),
      net: _count(t['net_amount']),
      responseSeconds: _seconds(t['average_response_seconds']),
      profileViews: _count(t['profile_views']),
      weeks: [for (final w in listOf(d['weeks'])) SellerStatsWeek.fromJson(w)],
      currency: strOrNull(d['currency']) ?? 'UZS',
      payoutReleased: _amountOpt(t['payout_released_amount']),
      payoutPending: _amountOpt(t['payout_pending_amount']),
      payoutHeld: _amountOpt(t['payout_held_amount']),
      authorReleased: _amountOpt(t['author_share_released_amount']),
      authorPending: _amountOpt(t['author_share_pending_amount']),
    );
  }

  /// Aynan [count] ta hafta (oxirgisi — shu hafta): ko'p kelsa — eng yangilari, kam kelsa — oldi nol haftalar bilan
  /// to'ldiriladi (chiziq doim bir xil uzunlikda).
  List<SellerStatsWeek> lastWeeks(int count) {
    if (weeks.length >= count) return weeks.sublist(weeks.length - count);
    return [for (var i = weeks.length; i < count; i++) SellerStatsWeek.zero, ...weeks];
  }

  @override
  bool operator ==(Object other) =>
      other is SellerStatsReport &&
      other.clients == clients &&
      other.orders == orders &&
      other.completed == completed &&
      other.gross == gross &&
      other.net == net &&
      other.responseSeconds == responseSeconds &&
      other.profileViews == profileViews &&
      other.currency == currency &&
      other.payoutReleased == payoutReleased &&
      other.payoutPending == payoutPending &&
      other.payoutHeld == payoutHeld &&
      other.authorReleased == authorReleased &&
      other.authorPending == authorPending &&
      listEquals(other.weeks, weeks);

  @override
  int get hashCode => Object.hash(
    clients,
    orders,
    completed,
    gross,
    net,
    responseSeconds,
    profileViews,
    currency,
    Object.hashAll(weeks),
    Object.hash(payoutReleased, payoutPending, payoutHeld, authorReleased, authorPending),
  );
}

/// Son yoki summa: manfiy yoki o'qib bo'lmagani — 0.
int _count(Object? v) {
  final n = intOf(v);
  return n < 0 ? 0 : n;
}

/// Summa yoki null (kalit yo'q yoki o'qib bo'lmadi); manfiy — 0.
int? _amountOpt(Object? v) {
  final n = numOrNull(v);
  return n == null ? null : (n < 0 ? 0 : n.round());
}

/// Soniya: null, o'qib bo'lmagan yoki musbat bo'lmagan — null ("hali javob yo'q").
num? _seconds(Object? v) {
  final n = numOrNull(v);
  return n == null || n <= 0 ? null : n;
}

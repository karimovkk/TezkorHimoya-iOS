import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/cabinet_finance.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/cabinet_stats.dart';

// Advokat/yurist balansi (2026-11-21, egasi talabi: bosh sahifada sarlavha
// ostida "Tezkor Himoyadagi advokatning balansi ekanini sezdiruvchi" karta,
// namuna `design/references/image copy 50.png`) — ko'rinish qoidalari.
//
// Manba — bosh sahifa allaqachon o'qigan kabinet (`GET /lawyers/me/cabinet` →
// `stats.finance`, butun so'mda): yangi so'rov yo'q. Pul faqat o'qiladi —
// ilova hech narsa hisoblamaydi (yig'indi, ulush, komissiya — backendniki),
// yechib olish yoki to'lov tugmasi va endpointi yo'q. `payable` ishlatilmaydi:
// web uni bir joyda "Yechib olish mumkin", boshqasida "Platformaga
// to'lanadigan" deydi — yo'nalishi backend tasdiqlamaguncha ko'rsatilmaydi.
// `GET /payouts/me` ham ishlatilmaydi (eski to'lov modeli, web chaqirmaydi).

/// Kabinet moliyasining pul kalitlari (`stats.finance`; `currency` va
/// `earnings_via_lexgo_period` — pul emas).
const sellerFinanceKeys = ['earnings_today', 'earnings_month', 'pending_payout', 'earnings_via_lexgo', 'payable'];

/// Backend moliya blokini berganmi: biror pul kaliti kelgan bo'lsa —
/// [CabinetFinance] (kelmagan kalit 0 — web qoidasi), umuman kelmagan bo'lsa
/// — null: kartada "—" va "Ma'lumot hozircha yo'q" ("0 so'm" emas).
CabinetFinance? sellerFinanceOf(CabinetStats stats) {
  final f = stats.finance;
  return sellerFinanceKeys.any((k) => uzsOpt(f, [k]) != null) ? stats.earnings : null;
}

/// Balans kartasining holati.
enum SellerBalanceState {
  /// Backend moliya blokini bermagan — "—" va "Ma'lumot hozircha yo'q".
  unknown,

  /// Hamma summa 0 (yangi advokat) — "0 so'm" va "Birinchi to'langan
  /// buyurtmadan keyin shu yerda ko'rinadi"; kapsula yo'q. Karta yashirilmaydi:
  /// bosh sahifa joylashuvi birinchi to'lovda sakramaydi.
  fresh,

  /// Summalar bor: katta raqam — to'lanishi kutilayotgan pul.
  ready,
}

/// Balans kartasi uchun ko'rinish modeli (sof — vidjetsiz test qilinadi).
@immutable
class SellerBalance {
  const SellerBalance._({required this.state, required this.pending, required this.month});

  /// [finance] null — backend moliya blokini bermagan ([sellerFinanceOf]).
  factory SellerBalance.of(CabinetFinance? finance) {
    if (finance == null) return const SellerBalance._(state: SellerBalanceState.unknown, pending: 0, month: 0);
    return SellerBalance._(
      state: finance.isZero ? SellerBalanceState.fresh : SellerBalanceState.ready,
      pending: _whole(finance.pendingPayout),
      month: _whole(finance.month),
    );
  }

  final SellerBalanceState state;

  /// Katta raqam: Tezkor Himoya advokatga hali o'tkazmagan pul
  /// (`pending_payout`, so'm). Manfiy kelsa — 0 (ilova qarz ko'rsatmaydi).
  final int pending;

  /// Shu oy tushumi (`earnings_month`, so'm) — kapsulada.
  final int month;

  /// "Bu oy: …" kapsulasi ko'rsatiladimi (summa bor va 0 emas).
  bool get showMonth => state == SellerBalanceState.ready && month > 0;

  static int _whole(int v) => v < 0 ? 0 : v;

  @override
  bool operator ==(Object other) =>
      other is SellerBalance && other.state == state && other.pending == pending && other.month == month;

  @override
  int get hashCode => Object.hash(state, pending, month);
}

/// "Tezkor Himoya orqali daromad" davri (`earnings_via_lexgo_period`).
enum SellerMoneyPeriod {
  allTime,
  month,
  today,

  /// Noma'lum yoki berilmagan — davr yozuvi chiqmaydi.
  unknown;

  static SellerMoneyPeriod of(String raw) => switch (raw.trim().toLowerCase()) {
    'all_time' || 'all' => SellerMoneyPeriod.allTime,
    'month' => SellerMoneyPeriod.month,
    'today' => SellerMoneyPeriod.today,
    _ => SellerMoneyPeriod.unknown,
  };
}

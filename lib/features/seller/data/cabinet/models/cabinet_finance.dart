import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';

/// Kabinetdagi daromad (`stats.finance`) — bosh sahifadagi balans kartasi va
/// "Hisob-kitob" sahifasi uchun (2026-11-21, `logic/payouts/seller_balance.dart`).
/// Summalar butun so'mda (eski kalitlar; `*_tiyin` o'qilmaydi — web
/// `law/lib/money.ts`).
class CabinetFinance {
  const CabinetFinance({
    required this.month,
    required this.today,
    required this.pendingPayout,
    required this.viaLexgo,
    required this.viaLexgoPeriod,
    required this.payable,
    required this.currency,
  });

  /// Shu oy (`earnings_month`).
  final int month;

  /// Bugun (`earnings_today`).
  final int today;

  /// To'lanishi kutilayotgan (`pending_payout`).
  final int pendingPayout;

  /// Tezkor Himoya orqali (`earnings_via_lexgo`) — [viaLexgoPeriod] davri uchun.
  final int viaLexgo;

  /// [viaLexgo] davri: `all_time`, `month`, `today` yoki boshqa (web
  /// `portal.stats.periods`); '' — backend bermagan.
  final String viaLexgoPeriod;

  /// `payable` — web'da ma'nosi ikki xil ("Yechib olish mumkin" va
  /// "Platformaga to'lanadigan"): yo'nalishini backend tasdiqlamaguncha
  /// ilovada ko'rsatilmaydi va boshqa summaga qo'shilmaydi.
  final int payable;
  final String currency;

  factory CabinetFinance.fromJson(Map<String, dynamic> f) => CabinetFinance(
    month: uzs(f, const ['earnings_month']),
    today: uzs(f, const ['earnings_today']),
    pendingPayout: uzs(f, const ['pending_payout']),
    viaLexgo: uzs(f, const ['earnings_via_lexgo']),
    viaLexgoPeriod: str(f['earnings_via_lexgo_period']).trim(),
    payable: uzs(f, const ['payable']),
    currency: strOrNull(f['currency']) ?? 'UZS',
  );

  /// Hamma summa 0 (yangi advokat): balans kartasi yashirilmaydi — "0 so'm" va
  /// "Birinchi to'langan buyurtmadan keyin shu yerda ko'rinadi" (`SellerBalance`).
  bool get isZero => month == 0 && today == 0 && pendingPayout == 0 && viaLexgo == 0 && payable == 0;
}

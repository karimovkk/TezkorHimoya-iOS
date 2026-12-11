import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/cabinet_json.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/cabinet_finance.dart';

/// Kabinet statistikasi: `stats{workload, finance, performance}`.
/// Yo'q kalit — 0 (web `SellerDashboard.tsx`, `SellerMetrics.tsx`).
class CabinetStats {
  const CabinetStats({required this.workload, required this.finance, required this.performance});

  const CabinetStats.empty() : workload = const {}, finance = const {}, performance = const {};

  final Map<String, dynamic> workload;

  /// Butun so'm (eski kalitlar); `*_tiyin` o'qilmaydi.
  final Map<String, dynamic> finance;
  final Map<String, dynamic> performance;

  factory CabinetStats.fromJson(Object? raw) {
    final d = dict(raw);
    return CabinetStats(
      workload: dict(d['workload']),
      finance: dict(d['finance']),
      performance: dict(d['performance']),
    );
  }

  /// Ish yuki hisoblagichi: `active_cases`, `courts_today`, `deadlines_today`,
  /// `unread_messages`, `documents_to_review`.
  int count(String key) => intOf(workload[key]);

  /// Moliya: `earnings_today`, `earnings_month`, `pending_payout`,
  /// `earnings_via_lexgo`, `payable`.
  int money(String key) => uzs(finance, [key]);

  String get currency => strOrNull(finance['currency']) ?? 'UZS';

  /// Daromad kapsulasi uchun hamma summa bir joyda ([CabinetFinance]).
  CabinetFinance get earnings => CabinetFinance.fromJson(finance);

  /// Ish yuki va moliya hisoblagichlari hammasi 0 (web `isCabinetEmpty`:
  /// `currency` va `earnings_via_lexgo_period` hisobga olinmaydi;
  /// `performance` da backendning boshlang'ich qiymatlari bor — qaralmaydi).
  bool get countersZero => _zero(workload) && _zero(finance);

  static bool _zero(Map<String, dynamic> m) =>
      m.entries.every((e) => e.key == 'currency' || e.key == 'earnings_via_lexgo_period' || numOf(e.value) == 0);

  /// Javob foizi 0..100 (backend 0..1 yoki foiz beradi).
  int get responseRatePercent => _percent(numOf(performance['response_rate']));

  /// Qabul foizi; backend bermasa null.
  int? get acceptanceRatePercent =>
      performance['acceptance_rate'] == null ? null : _percent(numOf(performance['acceptance_rate']));

  num get avgResponseMinutes => numOf(performance['avg_response_minutes']);

  num get rating => numOf(performance['rating']);

  static int _percent(num v) => (v <= 1 ? v * 100 : v).round();
}

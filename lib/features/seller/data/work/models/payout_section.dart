import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// Yangi to'lov jadvali (2026-12-03 MD §1, `schedule_version: "v2_sections"`): qabulda 40 %, qolgan 60 % xizmat
/// konstruktoridagi nazorat bo'limlariga bo'lingan.
const scheduleV2 = 'v2_sections';

/// Nazorat bo'limi (`sections[]`, xizmat rejasi bilan bir shakl): `on_section_complete` — bo'lim bandlari
/// bajarilishi bilan, `after_completion_window` — xizmat yakunlangach 15 daqiqadan keyin to'lanadi.
class PayoutSection {
  const PayoutSection({required this.key, required this.title, required this.percent, required this.delayed});

  final String key;
  final String title;
  final num percent;
  final bool delayed;

  static const afterWindow = 'after_completion_window';

  static PayoutSection? tryParse(Object? v) {
    final d = dict(v);
    final key = trimmed(d['key'] ?? d['section_key']);
    if (key.isEmpty) return null;
    return PayoutSection(
      key: key,
      title: trimmed(d['title'] ?? d['label'] ?? d['name']),
      percent: numOrNull(d['percent'] ?? d['gross_percent']) ?? 0,
      delayed: trimmed(d['release'] ?? d['release_mode']).toLowerCase() == afterWindow,
    );
  }

  /// Kalit bo'yicha bir martadan (backend takror yuborsa — birinchisi): ro'yxatlar va kalitlar ikki marta chiqmaydi.
  static List<PayoutSection> listOfJson(Object? v) {
    final seen = <String>{};
    return [
      for (final x in listOf(v))
        if (tryParse(x) case final s? when seen.add(s.key)) s,
    ];
  }
}

/// To'lov daftari qatorining holati (`payout_ledger[].status`).
enum LedgerStatus {
  scheduled,
  held,
  releasable,
  released,
  cancelled,
  other;

  static LedgerStatus of(Object? v) => switch (trimmed(v).toLowerCase()) {
    'scheduled' || 'pending' => scheduled,
    'held' => held,
    'releasable' => releasable,
    'released' || 'paid' => released,
    'cancelled' || 'canceled' => cancelled,
    _ => other,
  };
}

/// Advokatga to'lov daftari qatori (`GET …/financials` → `payout_ledger[]`, faqat sotuvchiga): bosqich, foiz,
/// yalpi, komissiya va to'lanadigan summa, holat va qachon chiqarilishi. Summa faqat shu yerdan — ilova hisoblamaydi.
class LedgerRow {
  const LedgerRow({
    required this.key,
    required this.title,
    required this.acceptance,
    required this.percent,
    required this.gross,
    required this.commission,
    required this.payable,
    required this.status,
    required this.releaseAt,
    this.delayed,
  });

  /// Bo'lim kaliti ('' — qabul qatori yoki aytilmagan).
  final String key;
  final String title;

  /// Qabul qilinganda to'lanadigan 40 %.
  final bool acceptance;
  final num? percent;
  final num gross;
  final num commission;
  final num payable;
  final LedgerStatus status;

  /// Qachon chiqariladi yoki chiqarildi.
  final DateTime? releaseAt;

  /// Qatorning o'zida aytilgan to'lash tartibi (`release`): true — yakundan keyin, false — bandlar bajarilgach,
  /// null — aytilmagan (bo'limdan olinadi).
  final bool? delayed;

  static LedgerRow? tryParse(Object? v) {
    final d = dict(v);
    if (d.isEmpty) return null;
    final stage = trimmed(d['stage']).toLowerCase();
    final key = trimmed(d['section_key'] ?? d['key']);
    return LedgerRow(
      key: key.isNotEmpty ? key : (stage == 'acceptance' ? '' : stage),
      title: trimmed(d['title'] ?? d['section_title'] ?? d['stage_label'] ?? d['label']),
      acceptance: stage == 'acceptance',
      percent: numOrNull(d['percent'] ?? d['gross_percent']),
      gross: uzs(d, const ['gross_amount', 'gross']),
      commission: uzs(d, const ['commission_amount', 'commission']),
      payable: uzs(d, const ['payable_amount', 'payable', 'net_amount', 'amount']),
      status: LedgerStatus.of(d['status']),
      releaseAt: dateOf(d['released_at'] ?? d['release_at'] ?? d['releasable_at'] ?? d['release_after']),
      delayed: switch (trimmed(d['release'] ?? d['release_mode']).toLowerCase()) {
        '' => null,
        PayoutSection.afterWindow => true,
        _ => false,
      },
    );
  }

  static List<LedgerRow> listOfJson(Object? v) => [for (final x in listOf(v)) ?tryParse(x)];
}

/// Band saqlanganda chiqarilgan bo'lim puli (`PATCH …/checklist/{item}` → `section_payouts[]`).
class SectionRelease {
  const SectionRelease({required this.key, required this.title, required this.amount});

  final String key;
  final String title;
  final num amount;

  static List<SectionRelease> listOfJson(Object? v) => [
    for (final x in listOf(v))
      if (dict(x) case final d when d.isNotEmpty)
        SectionRelease(
          key: trimmed(d['section_key'] ?? d['key']),
          title: trimmed(d['title'] ?? d['section_title'] ?? d['label']),
          amount: uzs(d, const ['payable_amount', 'amount', 'net_amount', 'released_amount']),
        ),
  ];
}

/// Kutilayotgan to'lovlar (`expected_payouts`): bo'lim kaliti → to'lanadigan summa. Ro'yxat yoki xarita bo'lib
/// kelishi mumkin.
Map<String, num> expectedPayoutsOf(Object? v) {
  final out = <String, num>{};
  if (v is Map) {
    for (final e in dict(v).entries) {
      final n = e.value is Map ? uzsOpt(dict(e.value), const ['payable_amount', 'amount']) : numOrNull(e.value);
      if (n != null) out[e.key] = n;
    }
    return out;
  }
  for (final x in listOf(v)) {
    final d = dict(x);
    final stage = trimmed(d['stage']).toLowerCase();
    final key = trimmed(d['section_key'] ?? d['key']);
    final k = key.isNotEmpty ? key : (stage == 'acceptance' ? 'acceptance' : stage);
    final n = uzsOpt(d, const ['payable_amount', 'expected_amount', 'amount', 'net_amount']);
    if (k.isNotEmpty && n != null) out[k] = n;
  }
  return out;
}

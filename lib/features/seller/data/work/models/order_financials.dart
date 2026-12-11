import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/payout_section.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// To'lov bosqichi (backend `stage`): qabul qilinganda (`acceptance`),
/// birinchi nazorat bosqichi (`first_checklist`), yakuniy (`completion`).
///
/// Web: `payoutStageOf` (`law/lib/services/payouts.ts`).
enum PayoutStage {
  accept,
  checklist,
  completion,
  other;

  static PayoutStage of(Object? v) => switch (trimmed(v).toLowerCase()) {
    'acceptance' => accept,
    'first_checklist' => checklist,
    'completion' => completion,
    _ => other,
  };

  /// Reja tartibi: qabul → birinchi bosqich → yakuniy, noma'lumi oxirida.
  int get rank => switch (this) {
    accept => 0,
    checklist => 1,
    completion => 2,
    other => 9,
  };
}

/// Advokatga to'lov qatorining holati. `held` — yakuniy bosqich hisob-kitob
/// ushlab turilgan paytda (backend `settlement.status` dan, o'zimiz
/// hisoblamaymiz).
///
/// Web: `payoutStatusOf` (`payouts.ts`).
enum PayoutStatus {
  due,
  processing,
  failed,
  recovery,
  review,
  held,
  paid,
  other;

  static PayoutStatus of(Object? v) => switch (trimmed(v).toLowerCase()) {
    'operator_required' => due,
    'provider_pending' => processing,
    'provider_failed' => failed,
    'recovery_required' => recovery,
    'under_review' => review,
    'held' => held,
    'paid' || 'recovered' => paid,
    _ => other,
  };

  /// Operator hal qiladigan muammo (o'tkazish xatosi, qaytarish, tekshiruv).
  bool get issue => this == failed || this == recovery || this == review;
}

/// Backend yaratgan to'lov qatori (`payouts[]` yoki `payout_stages[]`):
/// summa faqat shu yerdan — reja (foiz) bilan aralashtirilmaydi.
class PayoutRow {
  const PayoutRow({
    required this.id,
    required this.stage,
    required this.percent,
    required this.gross,
    required this.amount,
    required this.commission,
    required this.status,
    required this.paidAt,
    required this.createdAt,
  });

  final String id;
  final PayoutStage stage;

  /// Yalpi summadan ulush (`gross_percent`), null — aytilmagan.
  final num? percent;
  final num gross;

  /// Advokatga to'lanadigan summa (`payable_amount`).
  final num amount;
  final num commission;
  final PayoutStatus status;
  final DateTime? paidAt;
  final DateTime? createdAt;

  factory PayoutRow.fromJson(Map<String, dynamic> d) {
    final pct = d['gross_percent'];
    return PayoutRow(
      id: trimmed(d['id']),
      stage: PayoutStage.of(d['stage']),
      percent: pct == null || (pct is String && pct.trim().isEmpty) ? null : numOrNull(pct),
      gross: uzs(d, const ['gross_amount']),
      amount: uzs(d, const ['payable_amount']),
      commission: uzs(d, const ['commission_amount']),
      status: PayoutStatus.of(d['status']),
      paidAt: dateOf(d['paid_at']),
      createdAt: dateOf(d['created_at']),
    );
  }

  PayoutRow withStatus(PayoutStatus s) => PayoutRow(
    id: id,
    stage: stage,
    percent: percent,
    gross: gross,
    amount: amount,
    commission: commission,
    status: s,
    paidAt: paidAt,
    createdAt: createdAt,
  );
}

/// Rejadagi bosqich (`snapshot.payment.payout_stages[]`): faqat foiz.
typedef PlannedStage = ({PayoutStage stage, num percent});

/// Hisob-kitob holati (`settlement`) — matn yoki obyekt bo'lib keladi.
///
/// Web: `settlementOf` (`payouts.ts`), `getOrderFinancials` (`marketplace.ts`).
class Settlement {
  const Settlement({
    required this.status,
    required this.heldAmount,
    required this.holdReason,
    required this.releaseAfter,
  });

  static const none = Settlement(status: '', heldAmount: 0, holdReason: '', releaseAfter: null);

  /// Ushlab turish holatlari.
  static const holds = {'held', 'complaint_hold', 'rework_hold'};

  /// Kichik harflarda (`held`, `complaint_hold`, `rework_hold`, `released`, ...).
  final String status;
  final num heldAmount;
  final String holdReason;

  /// Taxminan qachondan keyin chiqariladi (faqat `held` uchun aytiladi).
  final DateTime? releaseAfter;

  bool get held => holds.contains(status);

  /// Ushlab turish sababi: shikoyat, qayta bajarish yoki baholash oynasi.
  bool get complaint => status == 'complaint_hold' || holdReason.trim().toLowerCase() == 'complaint_open';
  bool get rework => status == 'rework_hold';

  factory Settlement.of(Object? v) {
    if (v is String) {
      return Settlement(status: v.trim().toLowerCase(), heldAmount: 0, holdReason: '', releaseAfter: null);
    }
    final s = dict(v);
    if (s.isEmpty) return none;
    return Settlement(
      status: trimmed(s['status']).toLowerCase(),
      heldAmount: uzs(s, const ['held_amount']),
      holdReason: trimmed(s['hold_reason']),
      releaseAfter: dateOf(s['release_after']),
    );
  }
}

/// Mijoz to'lovi qatori (`payments[]`) — provayder aytgan holat bilan.
class PaymentRow {
  const PaymentRow({
    required this.id,
    required this.stage,
    required this.status,
    required this.amount,
    required this.paid,
  });

  final String id;

  /// Kichik harflarda (`full`, `supplemental`, ...).
  final String stage;

  /// Kichik harflarda (`paid`, `pending`, `failed`, ...).
  final String status;
  final num amount;
  final num paid;

  factory PaymentRow.fromJson(Map<String, dynamic> d) => PaymentRow(
    id: trimmed(d['id']),
    stage: trimmed(d['stage']).toLowerCase(),
    status: trimmed(d['status']).toLowerCase(),
    amount: uzs(d, const ['amount']),
    paid: uzs(d, const ['paid_amount']),
  );
}

/// Buyurtmaning puli (advokat ko'rinishi):
/// `GET /marketplace/me/orders/{id}/financials`.
///
/// - [rows] — backend yaratgan to'lov qatorlari, bosqichiga bittadan
///   (`payouts` avval, bo'lmasa `payout_stages`); hisob-kitob ushlab
///   turilganda yakuniy qator `held`.
/// - [plan] — o'zgarmas snapshotdagi reja (`snapshot.payment.payout_stages`,
///   `gross_percent`) — faqat foiz, hech qachon summa.
/// - [settlement] — ushlab turish holati, sababi va "… dan keyin".
/// - [payments] — mijoz to'lovlari.
///
/// Ilova hech narsani o'zi hisoblamaydi. Web: `orderPayoutDataOf`
/// (`payouts.ts`), `getOrderFinancials` (`marketplace.ts`).
class OrderFinancials {
  const OrderFinancials({
    required this.payments,
    required this.rows,
    required this.plan,
    required this.settlement,
    this.ledger = const [],
    this.scheduleVersion = '',
  });

  static const empty = OrderFinancials(payments: [], rows: [], plan: [], settlement: Settlement.none);

  final List<PaymentRow> payments;
  final List<PayoutRow> rows;
  final List<PlannedStage> plan;
  final Settlement settlement;

  /// Yangi jadval (2026-12-03 MD §1.4): to'lov daftari — qabul va har nazorat bo'limi.
  final List<LedgerRow> ledger;
  final String scheduleVersion;

  /// Yangi jadval: daftar bo'yicha ko'rsatiladi (eski 30/30/40 emas).
  /// Jadval turi aytilgan bo'lsa — u hal qiladi; aytilmagan bo'lsa — daftar bor-yo'qligi (daftar faqat yangisida).
  bool get sectioned => scheduleVersion.isNotEmpty ? scheduleVersion == scheduleV2 : ledger.isNotEmpty;

  bool get isEmpty => payments.isEmpty && rows.isEmpty && plan.isEmpty && ledger.isEmpty;

  /// Bo'lim (yoki qabul — `null`) qatori.
  LedgerRow? ledgerOf(String? key) {
    for (final r in ledger) {
      if (key == null ? r.acceptance : (!r.acceptance && r.key == key)) return r;
    }
    return null;
  }

  /// Bosqich qatori (yo'q bo'lsa null).
  PayoutRow? rowOf(PayoutStage stage) {
    for (final r in rows) {
      if (r.stage == stage) return r;
    }
    return null;
  }

  /// Rejadagi foiz (yo'q bo'lsa null).
  num? plannedPercent(PayoutStage stage) {
    for (final p in plan) {
      if (p.stage == stage) return p.percent;
    }
    return null;
  }

  factory OrderFinancials.fromJson(Map<String, dynamic> d) {
    final settlement = Settlement.of(d['settlement']);
    List<PayoutRow> actual(Object? v) => mapList(v, PayoutRow.fromJson)
        .where((p) => p.stage != PayoutStage.other || p.amount > 0)
        .map(
          (p) => settlement.held && p.stage == PayoutStage.completion && p.status != PayoutStatus.paid
              ? p.withStatus(PayoutStatus.held)
              : p,
        )
        .toList();
    final rows = actual(d['payouts']);
    for (final r in actual(d['payout_stages'])) {
      if (r.stage == PayoutStage.other || !rows.any((p) => p.stage == r.stage)) rows.add(r);
    }
    return OrderFinancials(
      payments: mapList(d['payments'], PaymentRow.fromJson),
      rows: _byStage(rows, (r) => r.stage),
      plan: planOf(d),
      settlement: settlement,
      ledger: LedgerRow.listOfJson(d['payout_ledger']),
      scheduleVersion: trimmed(d['schedule_version']),
    );
  }

  /// Snapshotdagi reja: har bosqich bir marta, musbat foiz bilan.
  static List<PlannedStage> planOf(Map<String, dynamic> d) {
    final snapshot = dict(d['snapshot'] ?? d['financial_snapshot']);
    final payment = dict(snapshot['payment']);
    final out = <PlannedStage>[];
    for (final x in listOf(payment['payout_stages'])) {
      final r = dict(x);
      final stage = PayoutStage.of(r['stage']);
      final pct = numOrNull(r['gross_percent']);
      if (stage == PayoutStage.other || pct == null || pct <= 0 || out.any((p) => p.stage == stage)) continue;
      out.add((stage: stage, percent: pct));
    }
    return _byStage(out, (p) => p.stage);
  }

  /// Bosqich tartibi bo'yicha (tenglari asl tartibda).
  static List<T> _byStage<T>(List<T> items, PayoutStage Function(T) stageOf) {
    final indexed = [for (var i = 0; i < items.length; i++) (i, items[i])]
      ..sort((a, b) {
        final c = stageOf(a.$2).rank.compareTo(stageOf(b.$2).rank);
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    return [for (final x in indexed) x.$2];
  }
}

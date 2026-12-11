/// To'lov bosqichlari (30/30/40) — advokatning nazorat ro'yxati va
/// "Sizning to'lovlaringiz" qatorlari uchun. Summa va to'lov holati faqat
/// backend qatorlaridan (`GET …/financials`); reja — faqat foizda; ilova
/// hech narsani hisoblamaydi.
///
/// Web: `components/marketplace/order/payStages.ts`.
library;

import 'package:tezkor_himoya_app/features/seller/data/work/models/checklist_item.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_checklist.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_financials.dart';

/// Nazorat bosqichining pul holati:
/// - `open` — bandlar hali bajarilmoqda (30%) / hali to'lanmagan (40%);
/// - `recording` — 30% bandlari bajarildi, to'lov qatori hali yo'q;
/// - `sending` — to'lanadi yoki yo'lda (to'lanmaguncha "to'landi" demaydi);
/// - `paid` — backend to'landi dedi;
/// - `issue` — o'tkazishda muammo yoki tekshiruv (operator hal qiladi);
/// - `held` — hisob-kitob ushlab turilgan (shikoyat, qayta bajarish, oyna).
enum StageState { open, recording, sending, paid, issue, held }

/// Har bosqichning nomli ulushi (backend qatori yoki rejasi boshqa foiz
/// bersa — o'shanisi).
const _namedPercent = {ChecklistPayoutStage.firstChecklist: 30, ChecklistPayoutStage.finalCompletion: 40};

/// Nazorat bosqichini to'laydigan to'lov qatori.
PayoutStage payoutStageOfChecklist(ChecklistPayoutStage s) =>
    s == ChecklistPayoutStage.firstChecklist ? PayoutStage.checklist : PayoutStage.completion;

/// Nazorat ro'yxatining bitta to'lov bosqichi.
class StageGroup {
  const StageGroup({
    required this.stage,
    required this.items,
    required this.done,
    required this.left,
    required this.skipped,
    required this.unstaged,
    required this.payout,
    required this.percent,
    required this.state,
  });

  final ChecklistPayoutStage stage;
  final List<ChecklistItem> items;

  /// Bajarilgan yoki sabab bilan o'tkazilgan bandlar.
  final int done;

  /// Hali kutilayotgan bandlar (bosqich hammasini kutadi).
  final int left;

  /// Sabab bilan o'tkazilganlari (bajarilgan hisoblanadi, sababi qoladi).
  final int skipped;

  /// `payout_stage` siz bandlar (eski snapshot) — yakuniy bosqichda.
  final int unstaged;
  final PayoutRow? payout;
  final num percent;
  final StageState state;

  int get total => items.length;
  bool get complete => total > 0 && left == 0;
  bool get first => stage == ChecklistPayoutStage.firstChecklist;

  /// Bosqichga yetildimi (birinchisida — bajarildi; yakuniysida — yo'lda,
  /// to'langan, ushlab turilgan yoki muammo).
  bool get reached => first
      ? state != StageState.open
      : state == StageState.sending ||
            state == StageState.paid ||
            state == StageState.held ||
            state == StageState.issue;

  /// Bosqichning summasi — faqat backend qatoridan (null — foizning o'zi).
  num? get amount {
    final p = payout;
    return p != null && p.amount > 0 ? p.amount : null;
  }
}

StageState _stateOf(ChecklistPayoutStage stage, bool complete, PayoutRow? payout, bool orderDone) {
  final s = payout?.status;
  if (s == PayoutStatus.paid) return StageState.paid;
  if (s == PayoutStatus.held) return StageState.held;
  if (s != null && s.issue) return StageState.issue;
  if (stage == ChecklistPayoutStage.firstChecklist) {
    // Backend to'lovni yuborgan bo'lsa — ixtiyoriy band qolgan bo'lsa ham.
    if (!complete && s != PayoutStatus.processing) return StageState.open;
    return payout != null ? StageState.sending : StageState.recording;
  }
  // Yakuniy 40% — buyurtma yakunlanib, 15 daqiqalik oyna yopilgach.
  if (s == PayoutStatus.processing || (orderDone && s == PayoutStatus.due)) return StageState.sending;
  return StageState.open;
}

/// Bandlarni to'lov bosqichlariga ajratadi (bo'sh bosqich chiqmaydi).
/// [financials] — to'lov qatorlari va reja (null — hali yuklanmagan);
/// [orderDone] — buyurtma yakunlangan.
List<StageGroup> stageGroups(List<ChecklistItem> items, OrderFinancials? financials, {bool orderDone = false}) {
  final sorted = OrderChecklist.sorted(items);
  final out = <StageGroup>[];
  for (final stage in ChecklistPayoutStage.values) {
    final own = sorted.where((i) => i.payoutStage == stage).toList();
    if (own.isEmpty) continue;
    final left = own.where((i) => i.status == ChecklistStatus.pending).length;
    final row = financials?.rowOf(payoutStageOfChecklist(stage));
    out.add(
      StageGroup(
        stage: stage,
        items: own,
        done: own.length - left,
        left: left,
        skipped: own.where((i) => i.status == ChecklistStatus.skipped).length,
        unstaged: own.where((i) => i.payoutStageMissing).length,
        payout: row,
        percent: row?.percent ?? financials?.plannedPercent(payoutStageOfChecklist(stage)) ?? _namedPercent[stage]!,
        state: _stateOf(stage, left == 0, row, orderDone),
      ),
    );
  }
  return out;
}

/// Bosqichlarga ajratish kerakmi: bandlardan biri bosqichini aniq aytgan
/// yoki buyurtmada to'lov rejasi/qatorlari bor (30/30/40 modeli). Aks holda
/// (eski buyurtma) — oddiy ro'yxat.
bool usesPayStages(List<ChecklistItem> items, OrderFinancials? financials) =>
    items.any((i) => !i.payoutStageMissing) ||
    (financials != null && (financials.plan.isNotEmpty || financials.rows.isNotEmpty));

/// Birinchi bosqich belgisi (bandlar soni, bajarildimi) — "hozirgina
/// bajarildi" tabrigi uchun.
typedef StageMark = ({int total, bool complete});

StageMark? firstStageMark(List<StageGroup> groups) {
  for (final g in groups) {
    if (g.first) return (total: g.total, complete: g.complete);
  }
  return null;
}

/// Birinchi bosqich advokat ko'z oldida bajarildimi (avval bajarilgan
/// ro'yxatning birinchi yuklanishi — yo'q).
bool justCompleted(StageMark? before, StageMark? now) =>
    before != null && now != null && before.total > 0 && !before.complete && now.complete;

/// "Sizning to'lovlaringiz" qatori holati: yaratilgan qatordan (to'langan,
/// yo'lda, to'lanadi, muammo, ushlab turilgan) yoki qatorsiz — shartini
/// kutmoqda / avtomatik ishga tushmaydi / ushlab turilgan.
enum PlanState { paid, sending, due, issue, held, waiting, manual }

/// Rejadagi bosqich va unga backend yaratgan qator.
typedef PlanStep = ({PayoutStage stage, num percent, PayoutRow? payout, PlanState state});

PlanState _rowState(PayoutRow p) => switch (p.status) {
  PayoutStatus.paid => PlanState.paid,
  PayoutStatus.held => PlanState.held,
  PayoutStatus.processing => PlanState.sending,
  PayoutStatus.due => PlanState.due,
  PayoutStatus.failed || PayoutStatus.recovery || PayoutStatus.review => PlanState.issue,
  PayoutStatus.other => PlanState.waiting,
};

/// Reja (bo'lmasa — yaratilgan qatorlarning foizi) va qatorlar.
/// [items] — nazorat ro'yxati bandlari (null — hali noma'lum).
List<PlanStep> planSteps(OrderFinancials f, {List<ChecklistItem>? items}) {
  final plan = f.plan.isNotEmpty
      ? f.plan
      : [
          for (final r in f.rows)
            if (r.stage != PayoutStage.other && r.percent != null) (stage: r.stage, percent: r.percent!),
        ];
  final out = <PlanStep>[];
  for (final p in plan) {
    final row = f.rowOf(p.stage);
    final PlanState state;
    if (row != null) {
      state = _rowState(row);
    } else if (p.stage == PayoutStage.checklist &&
        items != null &&
        !items.any((i) => i.payoutStage == ChecklistPayoutStage.firstChecklist)) {
      state = PlanState.manual;
    } else if (p.stage == PayoutStage.completion && f.settlement.held) {
      state = PlanState.held;
    } else {
      state = PlanState.waiting;
    }
    out.add((stage: p.stage, percent: row?.percent ?? p.percent, payout: row, state: state));
  }
  return out;
}

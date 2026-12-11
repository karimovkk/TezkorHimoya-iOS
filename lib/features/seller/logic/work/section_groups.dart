/// Yangi to'lov jadvali (2026-12-03 MD §1, `v2_sections`): nazorat ro'yxati bandlari xizmat konstruktoridagi
/// bo'limlarga guruhlanadi. Har bo'limning foizi va qachon to'lanishi — bo'limdan, summa va holat — backend
/// daftaridan (`payout_ledger`, bo'lmasa `expected_payouts`). Ilova hech narsani hisoblamaydi.
library;

import 'package:tezkor_himoya_app/features/seller/data/work/models/checklist_item.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_checklist.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_financials.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/payout_section.dart';

/// Bo'lim pulining holati: `open` — kutilmoqda, `sending` — o'tkazishga tayyor, `released` — o'tkazishga
/// yuborildi, `held` — ushlab turilgan (shikoyat), `cancelled` — bekor.
enum SectionState { open, sending, released, held, cancelled }

/// Nazorat ro'yxatining bitta bo'limi.
class SectionGroup {
  const SectionGroup({
    required this.section,
    required this.items,
    required this.done,
    required this.left,
    required this.skipped,
    required this.row,
    required this.amount,
    required this.state,
  });

  /// null — bo'limi aytilmagan bandlar (oxirida, pulsiz).
  final PayoutSection? section;
  final List<ChecklistItem> items;
  final int done;
  final int left;
  final int skipped;
  final LedgerRow? row;

  /// To'lanadigan summa: daftardan, bo'lmasa kutilayotgandan (null — faqat foiz).
  final num? amount;
  final SectionState state;

  int get total => items.length;

  /// Bo'lim puli uchun yetarli: majburiy bandlar bajarilgan.
  bool get complete => total > 0 && left == 0;
  bool get delayed => section?.delayed ?? false;
  String get key => section?.key ?? '';

  /// Pul bosqichiga yetildi (yuborildi, tayyor, ushlab turilgan yoki bekor).
  bool get reached => state != SectionState.open;
}

/// Bo'lim pulini to'sib turgan bandlar: bajarilmagan MAJBURIY bandlar; bo'limda majburiy band umuman bo'lmasa —
/// bajarilmagan hamma bandlar.
List<ChecklistItem> sectionPending(List<ChecklistItem> own) {
  final pending = own.where((i) => i.status == ChecklistStatus.pending);
  return own.any((i) => i.required) ? pending.where((i) => i.required).toList() : pending.toList();
}

SectionState sectionStateOf(LedgerRow? row) => switch (row?.status) {
  LedgerStatus.released => SectionState.released,
  LedgerStatus.releasable => SectionState.sending,
  LedgerStatus.held => SectionState.held,
  LedgerStatus.cancelled => SectionState.cancelled,
  _ => SectionState.open,
};

/// Bandlarni bo'limlar tartibida guruhlaydi (bo'sh bo'lim ham chiqadi — uning puli bor). Bo'limi aytilmagan yoki
/// noma'lum bandlar — oxirgi, sarlavhasiz guruhda.
List<SectionGroup> sectionGroups(OrderChecklist c, OrderFinancials? f) {
  final sorted = OrderChecklist.sorted(c.items);
  final keys = {for (final s in c.sections) s.key};
  SectionGroup group(PayoutSection? s, List<ChecklistItem> own) {
    // MD §1: bo'lim puli MAJBURIY bandlar bajarilgach (yoki o'tkazib yuborilgach) chiqadi — ixtiyoriylari kutilmaydi.
    final left = sectionPending(own).length;
    final row = s == null ? null : f?.ledgerOf(s.key);
    // Daftarda qator bor bo'lsa — faqat uning summasi (bekor/0 — summa yo'q), aks holda kutilayotgani.
    final amount = s == null
        ? null
        : row != null
        ? (row.payable > 0 ? row.payable : null)
        : c.expected[s.key];
    return SectionGroup(
      section: s,
      items: own,
      done: own.where((i) => i.status != ChecklistStatus.pending).length,
      left: left,
      skipped: own.where((i) => i.status == ChecklistStatus.skipped).length,
      row: row,
      amount: amount,
      state: sectionStateOf(row),
    );
  }

  // Takror kalit (backend xatosi) — bo'lim bir marta: aks holda bandlar ikki guruhda chiqardi.
  final seen = <String>{};
  final out = [
    for (final s in c.sections)
      if (seen.add(s.key)) group(s, sorted.where((i) => i.sectionKey == s.key).toList()),
  ];
  final loose = sorted.where((i) => !keys.contains(i.sectionKey)).toList();
  if (loose.isNotEmpty) out.add(group(null, loose));
  return out;
}

/// Bo'lim hozirgina, advokat ko'z oldida bajarildimi (tabrik uchun): avval bajarilmagan, endi bajarilgan va
/// darhol to'lanadigan bo'limlar kalitlari.
Set<String> justCompletedSections(OrderChecklist? before, OrderChecklist? now) {
  if (before == null || now == null || !now.sectioned) return const {};
  bool complete(OrderChecklist c, String key) {
    final own = c.items.where((i) => i.sectionKey == key).toList();
    return own.isNotEmpty && sectionPending(own).isEmpty;
  }

  return {
    for (final s in now.sections)
      if (!s.delayed && !complete(before, s.key) && complete(now, s.key)) s.key,
  };
}

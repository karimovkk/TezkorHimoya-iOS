import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/checklist_item.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/checklist_progress.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/checklist_upload.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/payout_section.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/work_json.dart';

/// Buyurtmaning nazorat ro'yxati: bandlar, bajarilish, dalil yuklash.
///
/// Web: `normOrderChecklist` (`marketRuntime.ts`).
class OrderChecklist {
  const OrderChecklist({
    required this.orderId,
    required this.items,
    required this.progress,
    required this.upload,
    required this.snapshotLocked,
    this.sections = const [],
    this.expected = const {},
    this.scheduleVersion = '',
    this.completionNotice = '',
  });

  final String orderId;

  /// `sort_order` bo'yicha tartiblangan.
  final List<ChecklistItem> items;
  final ChecklistProgress progress;

  /// Dalil fayllari yo'li (yo'q bo'lsa — buyurtma chatiga yuklanadi).
  final ChecklistUpload? upload;
  final bool? snapshotLocked;

  /// Yangi jadval (2026-12-03 MD §1.2, faqat sotuvchiga): nazorat bo'limlari, kutilayotgan to'lovlar (bo'lim
  /// kaliti → summa), jadval turi va yakunlash ogohlantirishi.
  final List<PayoutSection> sections;
  final Map<String, num> expected;
  final String scheduleVersion;
  final String completionNotice;

  /// Bandlar bo'limlarga guruhlanadi — faqat yangi jadvalda (MD §1: "`schedule_version` bilan ajrating"). Eski
  /// buyurtmaga ham xizmatning hozirgi bo'limlari kelishi mumkin — ular eski 30/30/40 ni almashtirmaydi.
  bool get sectioned => sections.isNotEmpty && scheduleVersion == scheduleV2;

  /// Yangi jadval (bo'limlari kelmagan bo'lsa ham) — eski 30/40 bosqichlari chizilmaydi.
  bool get v2 => scheduleVersion == scheduleV2;

  factory OrderChecklist.fromJson(Object? v, {String orderId = ''}) {
    final d = dict(v);
    final nested = dict(d['checklist']);
    final src = nested.isNotEmpty ? nested : d;
    final rawItems = v is List
        ? v
        : [src['items'], d['checklist'], src['checklist_items']].firstWhere((x) => x is List, orElse: () => const []);
    final items = listOf(rawItems)
        .whereType<Map>()
        .map((m) => ChecklistItem.fromJson(dict(m)))
        .where((i) => i.id.isNotEmpty || i.title.isNotEmpty)
        .toList();
    final locked = src['snapshot_locked'] ?? d['snapshot_locked'];
    final own = trimmed(src['order_id'] ?? d['order_id']);
    return OrderChecklist(
      orderId: own.isNotEmpty ? own : orderId,
      items: sorted(items),
      progress: ChecklistProgress.parse(src['progress'] ?? d['progress'], items, src),
      upload: ChecklistUpload.tryParse(src['file_upload'] ?? d['file_upload']),
      snapshotLocked: locked is bool ? locked : null,
      sections: PayoutSection.listOfJson(src['sections'] ?? d['sections']),
      expected: expectedPayoutsOf(src['expected_payouts'] ?? d['expected_payouts']),
      scheduleVersion: trimmed(src['schedule_version'] ?? d['schedule_version']),
      completionNotice: trimmed(src['completion_notice'] ?? d['completion_notice']),
    );
  }

  /// `sort_order` bo'yicha, teng bo'lsa asl tartibda.
  static List<ChecklistItem> sorted(List<ChecklistItem> items) {
    final indexed = [for (var i = 0; i < items.length; i++) (i, items[i])];
    indexed.sort((a, b) {
      final c = a.$2.sortOrder.compareTo(b.$2.sortOrder);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
    return [for (final x in indexed) x.$2];
  }

  /// Saqlash javobidagi ro'yxat ([next]) — yangi jadval maydonlari unda bo'lmasa, avvalgisidan olinadi (PATCH faqat
  /// bandlarni qaytarishi mumkin: aks holda bo'limlar, kutilayotgan summalar va jadval turi yo'qolardi).
  OrderChecklist keepScheduleOf(OrderChecklist? before) {
    if (before == null) return this;
    return OrderChecklist(
      orderId: orderId,
      items: items,
      progress: progress,
      upload: upload ?? before.upload,
      snapshotLocked: snapshotLocked ?? before.snapshotLocked,
      sections: sections.isNotEmpty ? sections : before.sections,
      expected: expected.isNotEmpty ? expected : before.expected,
      scheduleVersion: scheduleVersion.isNotEmpty ? scheduleVersion : before.scheduleVersion,
      completionNotice: completionNotice.isNotEmpty ? completionNotice : before.completionNotice,
    );
  }

  /// Bitta bandni almashtiradi (yoki qo'shadi) va bajarilishni qayta hisoblaydi.
  OrderChecklist withItem(ChecklistItem item) {
    final at = items.indexWhere((x) => x.id == item.id);
    final list = at >= 0 ? [for (var i = 0; i < items.length; i++) i == at ? item : items[i]] : [...items, item];
    final next = sorted(list);
    return OrderChecklist(
      orderId: orderId,
      items: next,
      progress: ChecklistProgress.ofItems(next),
      upload: upload,
      snapshotLocked: snapshotLocked,
      sections: sections,
      expected: expected,
      scheduleVersion: scheduleVersion,
      completionNotice: completionNotice,
    );
  }
}

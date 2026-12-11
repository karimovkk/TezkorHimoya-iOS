import 'dart:math' as math;

import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';

/// Backend tekshiradigan qoidalar (LexGO `service_proposals.py` — `clean_field`, `clean_checklist_items`;
/// `service_contribution.py` — `normalize_payout_plan`; 2026-12-04 da o'qilgan). Forma ularni yuborishdan oldin o'zi
/// tekshiradi — xato aynan o'z maydoni ostida chiqadi, backendning umumiy "422" i emas.
abstract final class ProposalRules {
  /// `title`: 3–255 belgi.
  static const titleMin = 3;

  /// `description`: 20–10 000 belgi (yaxshilashda ham).
  static const descriptionMin = 20;

  /// `base_price`: 1 … 1 000 000 000.
  static const priceMax = 1000000000;

  /// `duration_value` ≤ 1000 va `delivery_minutes` ≤ 525 600 (365 kun).
  static const durationValueMax = 1000;
  static const deliveryMinutesMax = 525600;

  /// Nazorat ro'yxati: 1–50 band, band nomi 2–300 belgi.
  static const checklistMax = 50;
  static const itemTitleMin = 2;

  /// To'lov rejasi: 1–10 bosqich.
  static const sectionsMax = 10;

  /// Kerakli hujjatlar va qidiruv so'zlari: ko'pi bilan 30 ta.
  static const listMax = 30;

  /// Yaxshilash sababi: kamida 10 belgi.
  static const rationaleMin = 10;

  /// Matn uzunligi backenddagidek: ketma-ket bo'shliq va tablar bitta, chetlari kesiladi ([newlines] — qator
  /// ko'chishi ham, band nomlarida), belgilar — Unicode kod nuqtalari (Python `len`, Dart `length` emas).
  static int length(String text, {bool newlines = false}) =>
      text.replaceAll(newlines ? RegExp(r'\s+') : RegExp(r'[ \t]+'), ' ').trim().runes.length;

  /// Shu birlikdagi eng katta muddat: daqiqa va soat — 1000, kun — 365.
  static int durationMax(DurationUnit unit) => math.min(durationValueMax, deliveryMinutesMax ~/ unit.minutes);

  /// Bandi yo'q bosqichlar (backend `payout_plan_section_empty`): bandlar bo'lsa, har bosqichda kamida bittasi.
  static List<PayoutSectionDraft> emptySections(List<PayoutSectionDraft> sections, List<ChecklistDraft> checklist) =>
      checklist.isEmpty
      ? const []
      : [
          for (final s in sections)
            if (!checklist.any((c) => c.sectionKey == s.key)) s,
        ];

  /// Mavjud bo'lmagan bosqichga bog'langan yoki bosqichsiz bandlar (indekslari) — rejada bosqich bo'lsa.
  static List<int> orphanItems(List<PayoutSectionDraft> sections, List<ChecklistDraft> checklist) => sections.isEmpty
      ? const []
      : [
          for (final (i, c) in checklist.indexed)
            if (!sections.any((s) => s.key == c.sectionKey)) i,
        ];

  /// Yangi band qaysi bosqichga tushadi: hali bandi yo'q birinchi bosqich (boshlang'ich reja — 2 bosqich — ikkinchi
  /// band bilan o'zi to'g'ri bo'ladi), hammasida band bo'lsa — oxirgi bandning bosqichi.
  static String defaultSection(List<PayoutSectionDraft> sections, List<ChecklistDraft> checklist) {
    if (sections.isEmpty) return '';
    for (final s in sections) {
      if (!checklist.any((c) => c.sectionKey == s.key)) return s.key;
    }
    final last = checklist.lastOrNull?.sectionKey ?? '';
    return sections.any((s) => s.key == last) ? last : sections.first.key;
  }
}

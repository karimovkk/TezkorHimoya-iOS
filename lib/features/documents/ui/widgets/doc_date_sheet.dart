import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';

import 'package:tezkor_himoya_app/features/documents/logic/doc_answers.dart';

/// Sana tanlash oynasini pastdan ochadi (2026-11-20 — Material
/// `showDatePicker` o'rniga, ilova uslubidagi oyna): kun, oy va yil
/// g'ildiraklari. Natija — tanlangan sana ("Tayyor"), null — yopildi.
///
/// [first] / [last] — eng erta va eng kech sana (standart: 1900-yil va
/// 50 yildan keyin); g'ildirak shu oraliqdan chiqsa, sana chegaraga qaytadi.
Future<DateTime?> showDocDateSheet(
  BuildContext context, {
  required String title,
  DateTime? initial,
  DateTime? first,
  DateTime? last,
}) {
  final now = DateTime.now();
  return showActionSheet<DateTime>(
    context,
    builder: (_) => DocDateSheet(
      title: title,
      initial: initial ?? DateTime(now.year, now.month, now.day),
      first: first ?? DateTime(1900),
      last: last ?? DateTime(now.year + 50, 12, 31),
    ),
  );
}

/// Sana oynasining tarkibi: sarlavha (maydon yorlig'i), ostida tanlangan
/// sana hujjatdagi ko'rinishida (`21.09.2026`), kun · oy · yil g'ildiraklari
/// (tanlangan qator — och ko'k tasma; oy nomlari ilova tilida), pastda
/// "Tayyor" va "Bekor qilish".
///
/// - Oy almashganda kun shu oydagi kunlar soniga moslashadi (31 → 30/29/28).
/// - Har g'ildirak ekran o'quvchida — sozlanadigan qiymat ("Oy: Sentabr",
///   oshirish/kamaytirish), g'ildirak harakati yengil tebranish bilan.
/// - Katta matnda g'ildirak qatorlari ×1,6 gacha o'sadi; uzun oy nomi joyga
///   sig'masa kichrayadi — kesilmaydi.
class DocDateSheet extends StatefulWidget {
  const DocDateSheet({super.key, required this.title, required this.initial, required this.first, required this.last});

  final String title;
  final DateTime initial;
  final DateTime first;
  final DateTime last;

  /// Bitta g'ildirak qatorining balandligi (matn ×1 da).
  static const rowHeight = 40.0;

  /// Ko'rinadigan qatorlar soni.
  static const visibleRows = 5;

  @override
  State<DocDateSheet> createState() => _DocDateSheetState();
}

class _DocDateSheetState extends State<DocDateSheet> {
  late DateTime _date = _clamp(DateTime(widget.initial.year, widget.initial.month, widget.initial.day));
  late final _day = FixedExtentScrollController(initialItem: _date.day - 1);
  late final _month = FixedExtentScrollController(initialItem: _date.month - 1);
  late final _year = FixedExtentScrollController(initialItem: _date.year - widget.first.year);

  @override
  void dispose() {
    _day.dispose();
    _month.dispose();
    _year.dispose();
    super.dispose();
  }

  static int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

  DateTime _clamp(DateTime d) {
    final first = DateTime(widget.first.year, widget.first.month, widget.first.day);
    final last = DateTime(widget.last.year, widget.last.month, widget.last.day);
    if (d.isBefore(first)) return first;
    if (d.isAfter(last)) return last;
    return d;
  }

  /// G'ildirak o'zgardi: kun oydagi kunlar soniga, sana esa oraliqqa
  /// moslashtiriladi; mos kelmagan g'ildirak shu sanaga suriladi.
  void _set({int? year, int? month, int? day}) {
    final y = year ?? _date.year;
    final m = month ?? _date.month;
    final d = math.min(day ?? _date.day, _daysIn(y, m));
    final next = _clamp(DateTime(y, m, d));
    if (next == _date) return;
    HapticFeedback.selectionClick();
    setState(() => _date = next);
    // Foydalanuvchi aylantirgan g'ildirakdan boshqasi (yoki chegaraga qaytgani) — kadrdan keyin.
    WidgetsBinding.instance.addPostFrameCallback((_) => _followAll());
  }

  /// G'ildiraklar tanlangan sanani ko'rsatadi (surilayotganidan tashqari —
  /// u to'xtaganda qayta tekshiriladi).
  void _followAll() {
    if (!mounted) return;
    _follow(_day, _date.day - 1);
    _follow(_month, _date.month - 1);
    _follow(_year, _date.year - widget.first.year);
  }

  void _follow(FixedExtentScrollController c, int item) {
    if (!c.hasClients || c.selectedItem == item) return;
    // Foydalanuvchi hali surayotgan g'ildirakka tegilmaydi.
    if (c.position.isScrollingNotifier.value) return;
    c.jumpToItem(item);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final names = l.documentsDateMonths.split(',').map((m) => m.trim()).toList();
    final months = names.length == 12 ? names : [for (var m = 1; m <= 12; m++) m.toString().padLeft(2, '0')];
    final years = widget.last.year - widget.first.year + 1;
    final shown = docDate(
      '${_date.year.toString().padLeft(4, '0')}-${_date.month.toString().padLeft(2, '0')}-'
      '${_date.day.toString().padLeft(2, '0')}',
    );
    return ActionSheet(
      title: widget.title,
      confirmLabel: l.commonDone,
      onConfirm: () => Navigator.of(context).pop(_date),
      cancelLabel: l.commonCancel,
      onCancel: () => Navigator.of(context).pop(),
      children: [
        // Hujjatga aynan shu ko'rinishda yoziladi.
        Semantics(
          liveRegion: true,
          child: FitText(
            shown,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall!.copyWith(
              color: cs.primary,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 14),
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.6,
          child: Builder(
            builder: (context) {
              final row = MediaQuery.textScalerOf(context).scale(DocDateSheet.rowHeight);
              return SizedBox(
                height: row * DocDateSheet.visibleRows,
                child: Stack(
                  children: [
                    // Tanlangan qator tasmasi (uchala g'ildirak bo'ylab).
                    Center(
                      child: Container(
                        height: row,
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: theme.brightness == Brightness.dark ? 0.18 : 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    NotificationListener<ScrollEndNotification>(
                      onNotification: (_) {
                        WidgetsBinding.instance.addPostFrameCallback((_) => _followAll());
                        return false;
                      },
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _Wheel(
                              key: const ValueKey('doc-date-day'),
                              controller: _day,
                              label: l.documentsDateDay,
                              itemExtent: row,
                              count: _daysIn(_date.year, _date.month),
                              selected: _date.day - 1,
                              text: (i) => '${i + 1}',
                              onChanged: (i) => _set(day: i + 1),
                            ),
                          ),
                          Expanded(
                            flex: 5,
                            child: _Wheel(
                              key: const ValueKey('doc-date-month'),
                              controller: _month,
                              label: l.documentsDateMonth,
                              itemExtent: row,
                              count: 12,
                              selected: _date.month - 1,
                              text: (i) => months[i],
                              onChanged: (i) => _set(month: i + 1),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: _Wheel(
                              key: const ValueKey('doc-date-year'),
                              controller: _year,
                              label: l.documentsDateYear,
                              itemExtent: row,
                              count: years,
                              selected: _date.year - widget.first.year,
                              text: (i) => '${widget.first.year + i}',
                              onChanged: (i) => _set(year: widget.first.year + i),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Bitta g'ildirak: tanlangan qator — to'q va qalin, qolganlari kulrang;
/// ekran o'quvchi uchun sozlanadigan qiymat.
class _Wheel extends StatelessWidget {
  const _Wheel({
    super.key,
    required this.controller,
    required this.label,
    required this.itemExtent,
    required this.count,
    required this.selected,
    required this.text,
    required this.onChanged,
  });

  final FixedExtentScrollController controller;
  final String label;
  final double itemExtent;
  final int count;
  final int selected;
  final String Function(int index) text;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final at = selected.clamp(0, count - 1);
    return Semantics(
      label: label,
      value: text(at),
      increasedValue: at < count - 1 ? text(at + 1) : null,
      decreasedValue: at > 0 ? text(at - 1) : null,
      onIncrease: at < count - 1 ? () => onChanged(at + 1) : null,
      onDecrease: at > 0 ? () => onChanged(at - 1) : null,
      child: ExcludeSemantics(
        child: ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: itemExtent,
          diameterRatio: 1.7,
          perspective: 0.003,
          physics: const FixedExtentScrollPhysics(),
          onSelectedItemChanged: onChanged,
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: count,
            builder: (context, i) {
              final on = i == at;
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  // Uzun oy nomi joyga sig'masa kichrayadi — kesilmaydi.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      text(i),
                      maxLines: 1,
                      softWrap: false,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: on ? cs.onSurface : cs.onSurfaceVariant,
                        fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

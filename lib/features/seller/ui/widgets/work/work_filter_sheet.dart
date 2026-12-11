import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/capsule_filter_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

/// Filtrlar oynasidagi bitta guruh ("Kim olgan", "Xizmat turi", "Davr",
/// "Saralash" …): nomi, variantlar (qiymat — matn kalit) va standart qiymat.
class WorkFilterGroup {
  const WorkFilterGroup({required this.key, required this.title, required this.options, this.initial = ''});

  /// Natija xaritasidagi kalit.
  final String key;
  final String title;

  /// Variantlar: qiymat va nomi (son — ixtiyoriy).
  final List<CapsuleFilter<String>> options;

  /// Standart ("Hammasi") qiymat — "Filtrlarni tozalash" shunga qaytaradi.
  final String initial;
}

/// Ish ro'yxatlarining filtrlar oynasi (2026-11-23, web `WorkFilterBar`):
/// pastdan chiqadi, har guruh — yorliqli tanlash qatori ([FormSelect]: bosilsa pastdan ro'yxat, variant yonida son;
/// 2026-12-03, egasi: oynada o'ralgan kapsulalar emas — select),
/// pastda "Natijalarni ko'rsatish" va "Filtrlarni tozalash" (yoki "Yopish").
/// Oyna yopilsa — null (o'zgarish qo'llanmaydi); aks holda yangi tanlovlar
/// (guruh kaliti → qiymat). [count] — variant yonidagi son (joriy tanlovlar
/// bilan, null — son yo'q).
Future<Map<String, String>?> showWorkFilterSheet(
  BuildContext context, {
  required List<WorkFilterGroup> groups,
  required Map<String, String> selected,
  int? Function(String group, String value, Map<String, String> selection)? count,
}) => showActionSheet<Map<String, String>>(
  context,
  builder: (_) => _FilterSheet(groups: groups, selected: selected, count: count),
);

/// Standart qiymatdan farq qiladigan guruhlar soni ("Filtrlar" tugmasidagi son).
int workFilterCount(List<WorkFilterGroup> groups, Map<String, String> selected) =>
    groups.where((g) => (selected[g.key] ?? g.initial) != g.initial).length;

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.groups, required this.selected, required this.count});

  final List<WorkFilterGroup> groups;
  final Map<String, String> selected;
  final int? Function(String group, String value, Map<String, String> selection)? count;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late final Map<String, String> _value = {for (final g in widget.groups) g.key: widget.selected[g.key] ?? g.initial};

  Map<String, String> get _defaults => {for (final g in widget.groups) g.key: g.initial};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final dirty = workFilterCount(widget.groups, _value) > 0;
    return ActionSheet(
      title: l.aiWorkFilters,
      confirmLabel: l.aiWorkFilterShow,
      onConfirm: () => Navigator.of(context).pop(Map<String, String>.of(_value)),
      cancelLabel: dirty ? l.aiWorkFilterReset : l.commonClose,
      onCancel: () => Navigator.of(context).pop(dirty ? _defaults : null),
      children: [
        for (var i = 0; i < widget.groups.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          _GroupSelect(
            group: widget.groups[i],
            value: _value[widget.groups[i].key] ?? widget.groups[i].initial,
            count: (v) => widget.count?.call(widget.groups[i].key, v, _value),
            onChanged: (v) => setState(() => _value[widget.groups[i].key] = v),
          ),
        ],
      ],
    );
  }
}

/// Bitta guruh — yorliqli tanlash qatori; ro'yxatda har variant yonida son (bo'lsa).
class _GroupSelect extends StatelessWidget {
  const _GroupSelect({required this.group, required this.value, required this.count, required this.onChanged});

  final WorkFilterGroup group;
  final String value;
  final int? Function(String value) count;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => FormSelect<String>(
    key: ValueKey('work-filter-${group.key}'),
    label: group.title,
    value: value,
    options: [
      for (final o in group.options)
        SelectOption(value: o.value, label: o.label, trailing: (o.count ?? count(o.value))?.toString()),
    ],
    onChanged: onChanged,
  );
}

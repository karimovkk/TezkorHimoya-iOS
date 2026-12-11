import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/capsule_filter_bar.dart';

/// Bitta yo'nalish kapsulasi: qiymat, nom va son (null — sonsiz).
typedef TemplateAreaPill = ({String value, String label, int? count});

/// Yo'nalish kapsulalari — ro'yxat filtri ([CapsuleFilterBar]): doim BITTA qatorda (2026-12-03, egasi: "yetim
/// element bo'lmasin" — avvalgi `Wrap` ikkinchi qatorga 1–2 kapsula tushirardi); sig'masa qator suriladi, cheti
/// so'nadi. Tanlangani to'liq ko'k, nom yonida son.
class TemplateAreaPills extends StatelessWidget {
  const TemplateAreaPills({super.key, required this.items, required this.value, required this.onChanged, this.label});

  final List<TemplateAreaPill> items;
  final String value;
  final ValueChanged<String> onChanged;

  /// Guruh nomi (ekran o'quvchi uchun).
  final String? label;

  @override
  Widget build(BuildContext context) => CapsuleFilterBar<String>(
    semanticLabel: label,
    value: value,
    onChanged: onChanged,
    items: [for (final i in items) CapsuleFilter(value: i.value, label: i.label, count: i.count)],
  );
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

/// Matnlar ro'yxati (kerakli hujjatlar, qidiruv so'zlari): har biri qator va "×", ostida maydon — yozib
/// klaviaturadagi "Tayyor" yoki «+» bilan qo'shiladi. Takror va bo'sh matn qo'shilmaydi.
class StringListEditor extends StatefulWidget {
  const StringListEditor({
    super.key,
    required this.label,
    required this.hint,
    required this.items,
    required this.onChanged,
    this.enabled = true,
    this.maxLength = 120,
    this.maxItems = 30,
    this.error,
    this.fieldKey,
  });

  final String label;
  final String hint;
  final List<String> items;
  final ValueChanged<List<String>> onChanged;
  final bool enabled;
  final int maxLength;

  /// Ko'pi bilan nechta (backend: 30) — to'lgach yangisi qo'shilmaydi, maydon ostida aytiladi.
  final int maxItems;
  final String? error;
  final Key? fieldKey;

  @override
  State<StringListEditor> createState() => _StringListEditorState();
}

class _StringListEditorState extends State<StringListEditor> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    final text = _input.text.trim();
    if (text.isEmpty || widget.items.length >= widget.maxItems) return;
    _input.clear();
    if (widget.items.any((s) => s.toLowerCase() == text.toLowerCase())) return;
    widget.onChanged([...widget.items, text]);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in widget.items.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Icon(AppIcons.check, size: 18, color: cs.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(item, style: theme.textTheme.bodyMedium)),
                IconButton(
                  tooltip: l.sellerProposalsRemove,
                  onPressed: widget.enabled ? () => widget.onChanged([...widget.items]..removeAt(i)) : null,
                  icon: Icon(AppIcons.close, size: 18, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        FormInput(
          key: widget.fieldKey,
          controller: _input,
          label: widget.label,
          hint: widget.hint,
          enabled: widget.enabled,
          error:
              widget.error ??
              (widget.items.length >= widget.maxItems ? l.sellerProposalsListMax(widget.maxItems) : null),
          maxLength: widget.maxLength,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _add(),
          suffix: IconButton(
            tooltip: l.sellerProposalsAdd,
            onPressed: widget.enabled ? _add : null,
            icon: Icon(AppIcons.add, color: cs.primary),
          ),
        ),
      ],
    );
  }
}

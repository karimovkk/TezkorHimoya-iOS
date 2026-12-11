import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/tick_checkbox.dart';
import 'package:tezkor_himoya_app/core/widgets/motion_size.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_config.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/rule_text.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_style.dart';

/// "Qo'shimcha qoidalar" (web `RuleChoice`): Tezkor Himoya ruxsat bergan
/// ixtiyoriy qoidalardan sotuvchi o'z xizmatiga qo'shadiganlari — har biri
/// katakcha, nomi va versiyasi, qisqa mazmuni va "Qoida matnini o'qish"
/// (to'liq matn, kesilmaydi). Saqlashda `selected_rule_ids` bo'lib ketadi.
///
/// [invalidIds] — backend rad etgan qoidalar (`rule_not_selectable`):
/// ularning chegarasi qizil, [error] — xabar.
class RuleChoiceList extends StatelessWidget {
  const RuleChoiceList({
    super.key,
    required this.rules,
    required this.selected,
    required this.onToggle,
    this.invalidIds = const [],
    this.error = '',
  });

  final List<SelectableRule> rules;
  final List<String> selected;
  final ValueChanged<String> onToggle;
  final List<String> invalidIds;
  final String error;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final count = selected.where((id) => rules.any((r) => r.id == id)).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const IconTile(icon: AppIcons.scales, size: 30),
            const SizedBox(width: 8),
            Expanded(child: Text(l.sellerServicesCfgRulesTitle, style: theme.textTheme.labelLarge)),
          ],
        ),
        const SizedBox(height: 6),
        Text(l.sellerServicesCfgRulesLead, style: muted),
        for (final r in rules) ...[
          const SizedBox(height: 10),
          _RuleOption(
            rule: r,
            checked: selected.contains(r.id),
            invalid: invalidIds.contains(r.id),
            onTap: () => onToggle(r.id),
          ),
        ],
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(l.sellerServicesCfgRulesCount(count), style: muted),
        ),
        if (error.isNotEmpty) ...[
          const SizedBox(height: 8),
          StateBar(icon: AppIcons.warning, title: '', text: error, tone: StateBarTone.danger),
        ],
      ],
    );
  }
}

class _RuleOption extends StatefulWidget {
  const _RuleOption({required this.rule, required this.checked, required this.invalid, required this.onTap});

  final SelectableRule rule;
  final bool checked;
  final bool invalid;
  final VoidCallback onTap;

  @override
  State<_RuleOption> createState() => _RuleOptionState();
}

class _RuleOptionState extends State<_RuleOption> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final r = widget.rule;
    final body = r.body.trim();
    final plain = body.isNotEmpty && !RegExp('<[a-z]', caseSensitive: false).hasMatch(body) && body.length <= 160;
    final preview = r.preview.isNotEmpty ? r.preview : (plain ? body : '');
    final showBody = body.isNotEmpty && body != preview;
    final paragraphs = showBody ? ruleParagraphs(body).map((p) => serverText(context, p)).toList() : const <String>[];
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final title = r.title.isNotEmpty ? serverText(context, r.title) : l.sellerServicesCfgRulesUntitled;
    final border = widget.invalid ? cs.error : (widget.checked ? cs.primary : insetColorOf(theme));
    return AnimatedContainer(
      duration: motionDurationOf(context, const Duration(milliseconds: 200)),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      decoration: BoxDecoration(
        color: widget.checked ? cs.primary.withValues(alpha: dark ? 0.14 : 0.06) : insetColorOf(theme),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TickCheckbox(
            value: widget.checked,
            error: widget.invalid,
            onChanged: (_) => widget.onTap(),
            label: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                if (preview.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(serverText(context, preview), style: muted),
                ],
              ],
            ),
          ),
          if (showBody) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _open = !_open),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            _open ? l.sellerServicesV3RuleHide : l.sellerServicesCfgRulesRead,
                            style: theme.textTheme.labelLarge?.copyWith(color: blue, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: _open ? 0.5 : 0,
                          duration: motionDurationOf(context, const Duration(milliseconds: 220)),
                          child: Icon(AppIcons.expand, size: 18, color: blue),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            MotionSize(
              duration: const Duration(milliseconds: 240),
              child: !_open
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, p) in paragraphs.indexed) ...[
                            if (i > 0) const SizedBox(height: 8),
                            Text(p, style: theme.textTheme.bodyMedium?.copyWith(height: 1.45)),
                          ],
                        ],
                      ),
                    ),
            ),
          ] else
            const SizedBox(height: 4),
        ],
      ),
    );
  }
}

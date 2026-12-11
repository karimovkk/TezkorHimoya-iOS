import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/even_actions.dart';

/// Karta ichidagi bosiladigan qator (band, bosqich, «+ qo'shish»): belgi, nom, ostida kulrang izoh, "›".
class ProposalTapRow extends StatelessWidget {
  const ProposalTapRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle = '',
    this.trailing = '',
    this.color,
    this.subtitleColor,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// O'ng chetdagi qisqa qiymat (masalan, "30%").
  final String trailing;
  final Color? color;

  /// Izoh rangi (masalan, xato — qizil); berilmasa kulrang.
  final Color? subtitleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: color),
        ),
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: subtitleColor ?? cs.onSurfaceVariant,
              fontWeight: subtitleColor == null ? null : FontWeight.w600,
            ),
          ),
      ],
    );
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color ?? cs.primary),
                const SizedBox(width: 12),
                Expanded(
                  // Qiymat ("30%") nom yonida sig'masa (tor ekran, katta matn) — nom ostiga tushadi, so'z bo'linmaydi.
                  child: trailing.isEmpty
                      ? texts
                      : RowOrStack(
                          lead: texts,
                          trail: Text(
                            trailing,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                ),
                if (color == null && onTap != null) Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

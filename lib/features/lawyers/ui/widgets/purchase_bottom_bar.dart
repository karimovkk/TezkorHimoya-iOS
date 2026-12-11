import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/app_button.dart';

import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_style.dart';

/// Xarid pastidagi qotirilgan panel: chapda jami summa (yoki "Narx
/// hisoblanmoqda…"), o'ngda asosiy tugma.
class PurchaseBottomBar extends StatelessWidget {
  const PurchaseBottomBar({
    super.key,
    required this.caption,
    required this.amount,
    required this.pendingText,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String caption;

  /// null — hisob kutilmoqda.
  final String? amount;
  final String pendingText;
  final String label;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? cs.surfaceContainerLow : cs.surface,
        border: dark ? Border(top: BorderSide(color: cs.outlineVariant)) : null,
        boxShadow: dark
            ? null
            : [BoxShadow(color: cs.shadow.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(caption, style: theme.textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
                    const SizedBox(height: 2),
                    AnimatedSwitcher(
                      duration: motionOf(context),
                      layoutBuilder: (current, previous) =>
                          Stack(alignment: AlignmentDirectional.centerStart, children: [...previous, ?current]),
                      child: amount == null
                          ? Row(
                              key: const ValueKey('pending'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox.square(
                                  dimension: 14,
                                  child: CircularProgressIndicator(strokeWidth: 2, strokeCap: StrokeCap.round),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    pendingText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              amount!,
                              key: ValueKey(amount),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(label: label, loading: loading, onPressed: onPressed),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

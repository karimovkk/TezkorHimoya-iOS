import 'package:material_ui/material_ui.dart';

/// Ikkinchi darajali "och" tugma: ko'kning och foni, ko'k matn (tema hamma
/// `FilledButton` ni to'q ko'k qiladi). [loading] paytida aylana.
class TonalButton extends StatelessWidget {
  const TonalButton({super.key, required this.label, required this.onPressed, this.icon, this.loading = false});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: cs.primary.withValues(alpha: 0.1),
          foregroundColor: cs.primary,
        ),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                  Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                ],
              ),
      ),
    );
  }
}

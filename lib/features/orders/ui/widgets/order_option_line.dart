import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Opsiya qatori: chapda kichik ko'k belgi (✓ yoki +), nomi va o'ngda summasi.
/// Nom va summa yonma-yon sig'masa (tor ekran, katta matn) — summa nom ostiga
/// tushadi; nom so'z o'rtasidan bo'linmaydi, hech narsa kesilmaydi.
class OrderOptionLine extends StatelessWidget {
  const OrderOptionLine({super.key, required this.icon, required this.label, this.amount = ''});

  final IconData icon;
  final String label;

  /// "+50 000 so'm" ('' — summasiz).
  final String amount;

  static const _lead = 24.0;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final labelStyle = theme.textTheme.bodyMedium;
    final amountStyle = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    return LayoutBuilder(
      builder: (context, c) {
        final scaler = MediaQuery.textScalerOf(context);
        final direction = Directionality.of(context);
        double measure(String s, TextStyle? st, {bool word = false}) {
          final p = TextPainter(
            text: TextSpan(text: s, style: st),
            textDirection: direction,
            textScaler: scaler,
          )..layout();
          final w = word ? p.minIntrinsicWidth : p.width;
          p.dispose();
          return w;
        }

        final amountW = amount.isEmpty ? 0.0 : measure(amount, amountStyle);
        // Yonma-yon — nomning eng uzun so'zi ham summa yonida sig'sa.
        final side =
            amount.isEmpty ||
            _lead + measure(label, labelStyle, word: true) + _gap + amountW <= math.max(0, c.maxWidth);
        final name = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: _lead,
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(icon, size: 16, color: cs.primary),
              ),
            ),
            Expanded(child: Text(label, style: labelStyle)),
            if (side && amount.isNotEmpty) ...[const SizedBox(width: _gap), Text(amount, style: amountStyle)],
          ],
        );
        if (side) return name;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            name,
            Padding(
              padding: const EdgeInsetsDirectional.only(start: _lead, top: 2),
              child: Text(amount, style: amountStyle),
            ),
          ],
        );
      },
    );
  }
}

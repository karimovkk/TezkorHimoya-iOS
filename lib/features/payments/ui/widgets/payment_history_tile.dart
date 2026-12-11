import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/payment_record.dart';
import 'package:tezkor_himoya_app/features/payments/ui/payments_text.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/payment_status_chip.dart';

/// To'lovlar tarixidagi qator: holat belgisi, tavsif, sana va PAY-raqam,
/// ostida holat yorlig'i ([PaymentStatusChip]) va summa. Summa hamma qatorda
/// o'ng chetda: yorliq bilan bir qatorga sig'masa (tor ekran, katta matn) —
/// yorliq ostida, yana o'ng chetda.
class PaymentHistoryTile extends StatelessWidget {
  const PaymentHistoryTile({super.key, required this.payment});

  final PaymentRecord payment;

  /// Yorliq va summa orasidagi eng kam oraliq.
  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final p = payment;
    final kind = paymentStatusKind(p.displayStatus);
    final meta = [formatDate(p.createdAt), p.workId].where((x) => x.isNotEmpty).join(' · ');
    // To'lov tavsifi — backend matni (ilova yozuvida); ish raqami o'zgarmaydi.
    final title = p.description.isNotEmpty
        ? serverText(context, p.description)
        : (p.workId.isNotEmpty ? p.workId : '—');
    // Summa bo'linmaydi (raqamlar orasidagi bo'shliq — bo'linmas).
    final amountText = keepDigitsTogether(formatSom(p.amount, lang));
    final amountStyle = theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fonsiz, bir rangli: ko'k; xato — qizil, bekor/qaytarilgan — kulrang.
          IconTile(
            icon: PaymentStatusChip.iconOf(p.displayStatus),
            size: 40,
            color: switch (kind) {
              PaymentStatusKind.failed => cs.error,
              PaymentStatusKind.closed => cs.onSurfaceVariant,
              _ => null,
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(meta, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                ],
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, c) {
                    final amount = Text(amountText, textAlign: TextAlign.end, style: amountStyle);
                    final chip = PaymentStatusChip(status: p.displayStatus);
                    final painter = TextPainter(
                      text: TextSpan(text: amountText, style: amountStyle),
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                      maxLines: 1,
                    )..layout();
                    final amountWidth = painter.width;
                    painter.dispose();
                    final oneRow =
                        PaymentStatusChip.widthOf(context, p.displayStatus) + _gap + amountWidth <= c.maxWidth;
                    if (oneRow) {
                      return Row(children: [chip, const Spacer(), amount]);
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(alignment: AlignmentDirectional.centerStart, child: chip),
                        const SizedBox(height: 6),
                        Align(alignment: AlignmentDirectional.centerEnd, child: amount),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

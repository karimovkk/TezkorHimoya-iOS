import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/status_chip.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/payment_record.dart';
import 'package:tezkor_himoya_app/features/payments/ui/payments_text.dart';

/// To'lov holati yorlig'i (rang lug'ati, 2026-11-20): to'langan — to'q "✓",
/// kutilmoqda — och ko'k qum soat, muvaffaqiyatsiz — qizil "×", bekor
/// qilingan / qaytarilgan — kulrang. Yashil va sariq yo'q. Yozuv sig'masa
/// keyingi qatorga o'tadi ("…" yo'q).
class PaymentStatusChip extends StatelessWidget {
  const PaymentStatusChip({super.key, required this.status});

  final String status;

  /// Holat belgisi (ro'yxat qatoridagi katta belgi ham shu).
  static IconData iconOf(String status) => switch (paymentStatusKind(status)) {
    PaymentStatusKind.paid => AppIcons.success,
    PaymentStatusKind.pending => AppIcons.hourglass,
    PaymentStatusKind.failed => AppIcons.cancel,
    PaymentStatusKind.closed => switch (status.trim().toLowerCase()) {
      'refunded' || 'partially_refunded' => AppIcons.refund,
      PaymentRecord.lapsedStatus => AppIcons.hourglass,
      _ => AppIcons.cancel,
    },
  };

  /// Bir qatordagi eni (summa bilan bir qatorga sig'adimi — oldindan bilish uchun).
  static double widthOf(BuildContext context, String status) =>
      StatusChip.widthOf(context, paymentStatusLabel(AppLocalizations.of(context), status), icon: true);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final kind = paymentStatusKind(status);
    return StatusChip(
      label: paymentStatusLabel(l, status),
      wrap: true,
      icon: switch (kind) {
        PaymentStatusKind.paid => AppIcons.check,
        PaymentStatusKind.pending => AppIcons.hourglass,
        PaymentStatusKind.failed || PaymentStatusKind.closed => AppIcons.close,
      },
      colors: switch (kind) {
        // Bajarildi — to'q yozuv ("✓" bilan); `AppTone` da bunday ohang yo'q.
        PaymentStatusKind.paid => (cs.secondaryContainer, cs.onSurface),
        PaymentStatusKind.pending => AppTone.info.colors(cs),
        PaymentStatusKind.failed => AppTone.danger.colors(cs),
        PaymentStatusKind.closed => AppTone.neutral.colors(cs),
      },
    );
  }
}

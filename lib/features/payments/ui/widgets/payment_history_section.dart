import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/section_header.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/features/payments/logic/payment_history_controller.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/payment_history_tile.dart';

/// Tarif to'lovlari tarixi (kutilayotgan to'lovlar ham shu yerda):
/// bitta kartada qatorlar; yuklanayotganda — skelet, xato — "Qayta urinish",
/// bo'sh — ixcham izoh.
class PaymentHistorySection extends ConsumerWidget {
  const PaymentHistorySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final history = ref.watch(paymentHistoryProvider);
    // To'lov bo'lmasa bo'lim umuman chizilmaydi (C1, 2026-11-23 — egasi: "keraksiz textlarni olib tashla"):
    // to'lovlar tarixi tugmasi sahifa tepasida baribir bor.
    if (history.hasValue && !history.hasError && history.value!.isEmpty) return const SizedBox.shrink();
    final line = Divider(height: 1, indent: 68, color: cs.outlineVariant.withValues(alpha: 0.6));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l.paymentsHistoryTitle),
        history.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => AppCard(
            padding: EdgeInsets.zero,
            child: Column(children: [const _RowSkeleton(), line, const _RowSkeleton()]),
          ),
          error: (e, _) => AppCard(
            child: Row(
              children: [
                IconTile(icon: AppIcons.warning, size: 40, color: cs.error),
                const SizedBox(width: 12),
                Expanded(child: Text(errorText(context, e), style: theme.textTheme.bodyMedium)),
                TextButton(onPressed: () => ref.invalidate(paymentHistoryProvider), child: Text(l.commonRetry)),
              ],
            ),
          ),
          data: (rows) => rows.isEmpty
              ? AppCard(
                  child: Row(
                    children: [
                      IconBadge(icon: AppIcons.receipt, size: 46, color: cs.onSurfaceVariant),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Katta matnda uzun so'z ham sig'adi (shrift biroz kichrayadi, bo'linmaydi).
                            FitText(l.paymentsHistoryEmpty, style: theme.textTheme.titleSmall ?? const TextStyle()),
                            const SizedBox(height: 2),
                            FitText(l.paymentsHistoryEmptyText, style: muted ?? const TextStyle()),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < rows.length; i++) ...[if (i > 0) line, PaymentHistoryTile(payment: rows[i])],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _RowSkeleton extends StatelessWidget {
  const _RowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Skeleton(width: 40, height: 40, radius: 12),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Skeleton(width: 170, height: 14), SizedBox(height: 8), Skeleton(width: 110, height: 11)],
            ),
          ),
          Skeleton(width: 70, height: 14),
        ],
      ),
    );
  }
}

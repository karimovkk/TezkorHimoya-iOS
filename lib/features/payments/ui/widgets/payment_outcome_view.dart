import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/process_sheet.dart';
import 'package:tezkor_himoya_app/features/payments/logic/payment_outcome.dart';

/// To'lov holati — sahifa boshidagi katta belgi, sarlavha va izoh:
/// kutilmoqda (hamyon), to'landi (yashil "✓" chizilib chiqadi), o'tmadi yoki
/// topilmadi. Holat almashganda yumshoq almashadi.
class PaymentOutcomeView extends StatelessWidget {
  const PaymentOutcomeView({super.key, required this.outcome, this.manual = false});

  final PaymentOutcome outcome;

  /// Eskirgan, ishlatmang: 2026-11-21 dan operator/Telegram tasdig'i yo'q —
  /// hech narsani o'zgartirmaydi. `test_preview/state_icons_preview_test.dart`
  /// dan olib tashlangach o'chiriladi.
  final bool manual;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final (badge, title, text) = switch (outcome) {
      PaymentOutcome.waiting => (
        const IconBadge(icon: AppIcons.duoWallet, size: 84),
        l.paymentsWaitingTitle,
        l.paymentsWaitingText,
      ),
      PaymentOutcome.paid => (const ProcessBadge(size: 96), l.paymentsPaidTitle, l.paymentsPaidText),
      PaymentOutcome.failed => (
        IconBadge(icon: AppIcons.duoWarning, color: cs.error, size: 84),
        l.paymentsFailedTitle,
        l.paymentsFailedText,
      ),
      PaymentOutcome.gone => (
        IconBadge(icon: AppIcons.duoSearch, color: cs.onSurfaceVariant, size: 84),
        l.paymentsGoneTitle,
        l.paymentsGoneText,
      ),
    };
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
      child: Column(
        key: ValueKey(outcome.name),
        mainAxisSize: MainAxisSize.min,
        children: [
          badge,
          // Belgining shaffof hoshiyasi hisobga olinadi (sarlavhadan uzilmasin).
          SizedBox(height: IconBadge.gapBelow(84)),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/price_quote.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_style.dart';

/// To'lov tafsilotlari: asosiy narx, tanlangan opsiyalar, jami (100% to'lov)
/// va izoh. Hisob kutilayotganda jami o'rnida kichik aylana.
class PriceSummaryCard extends StatelessWidget {
  const PriceSummaryCard({
    super.key,
    required this.quote,
    required this.basePrice,
    required this.total,
    required this.pending,
    this.note,
  });

  /// Pastdagi izoh (null — "to'lov kafolati" matni).
  final String? note;

  /// Oxirgi muvaffaqiyatli hisob (null — hali yo'q).
  final PriceQuote? quote;

  /// Hisob bo'lmasa — xizmat narxi.
  final num basePrice;
  final num total;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final q = quote;
    final line = theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant);
    final value = theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600);

    Widget row(String label, String amount) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: line)),
          const SizedBox(width: 12),
          Text(amount, style: value),
        ],
      ),
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(AppIcons.receipt, size: 20, color: cs.primary),
              const SizedBox(width: 8),
              Text(l.lawyersBuySummary, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          row(l.lawyersOptionsBase, formatSom(q?.basePrice ?? basePrice, lang)),
          for (final x in q?.breakdown ?? const [])
            row(
              x.label.isNotEmpty ? serverText(context, x.label) : l.lawyersOptionsOption,
              '+${formatSom(x.amount, lang)}',
            ),
          const SizedBox(height: 8),
          Divider(height: 1, color: cs.outlineVariant),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.lawyersBuyTotalFull,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              AnimatedSwitcher(
                duration: motionOf(context),
                child: pending
                    ? const SizedBox.square(
                        key: ValueKey('pending'),
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.2, strokeCap: StrokeCap.round),
                      )
                    : Text(
                        total > 0 ? formatSom(total, lang) : l.lawyersPriceAsk,
                        key: ValueKey(total),
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: cs.primary),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(AppIcons.shieldCheck, size: 16, color: cs.primary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  note ?? l.lawyersBuyTotalNote,
                  style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

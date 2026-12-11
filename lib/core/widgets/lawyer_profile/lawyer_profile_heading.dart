import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/balanced_text.dart';

/// Mutaxassis profilidagi bo'lim sarlavhasi: oddiy qalin yozuv (kulrang KATTA
/// HARF emas) va ixtiyoriy son — nom yonida och ko'k kapsulada ("Xizmatlar  7").
/// [lead] — sarlavha ostidagi bir gapli izoh.
class LawyerProfileHeading extends StatelessWidget {
  const LawyerProfileHeading({super.key, required this.title, this.count = 0, this.lead = ''});

  final String title;
  final int count;
  final String lead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final style = theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            label: count > 0 ? '$title, $count' : title,
            excludeSemantics: true,
            // Eng uzun so'z sig'masa (tor ekran, katta matn) — shrift kichrayadi.
            child: LayoutBuilder(
              builder: (context, box) {
                final k = FitText.fit(
                  title,
                  DefaultTextStyle.of(context).style.merge(style),
                  scaler: MediaQuery.textScalerOf(context),
                  direction: Directionality.of(context),
                  maxWidth: box.maxWidth,
                  minScale: 0.6,
                ).scale;
                return Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: title),
                      if (count > 0)
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(start: 8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: dark ? cs.primaryContainer : cs.primary.withValues(alpha: 0.09),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$count',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: dark ? cs.onPrimaryContainer : cs.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  style: style == null ? null : FitText.scaled(style, k),
                );
              },
            ),
          ),
          if (lead.isNotEmpty) ...[
            const SizedBox(height: 2),
            BalancedText(
              lead,
              textAlign: TextAlign.start,
              minScale: 0.8,
              style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

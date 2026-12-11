import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/feature_access.dart';
import 'package:tezkor_himoya_app/features/payments/ui/payments_text.dart';
import 'package:tezkor_himoya_app/features/payments/ui/plans_motion.dart';

/// "Mening tarifim" dagi imkoniyat: nomi, ishlatilishi, to'lib boradigan
/// chiziq (limit bo'lsa; ko'k, limit tugagan bo'lsa — qizil: bloklovchi holat)
/// va keyingi yangilanish. Hisob backendniki — ilova hech narsani sanamaydi.
class FeatureUsageTile extends StatelessWidget {
  const FeatureUsageTile({super.key, required this.feature});

  final FeatureAccess feature;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final f = feature;
    final limit = f.limit;
    final limited = f.allowed && f.isLimited;
    final progress = limited && limit != null && limit > 0 ? ((f.used ?? 0) / limit).clamp(0.0, 1.0) : null;
    final barColor = progress != null && progress >= 1 ? cs.error : cs.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Nom va ishlatilishi bir qatorda (ishlatilishi o'ng chetda); sig'masa (katta matn)
          // ishlatilishi nom ostiga tushadi — so'z bo'linmaydi.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 2,
            children: [
              Text(
                featureLabel(l, f.key, f.titleFor(lang)),
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              Text(
                featureUsage(l, f),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: f.allowed ? cs.onSurface : cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 8),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: plansDuration(context, const Duration(milliseconds: 700)),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  color: barColor,
                  backgroundColor: cs.surfaceContainerHighest,
                ),
              ),
            ),
          ],
          if (limited)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                f.resetsAt != null ? l.paymentsResetsNext(formatDate(f.resetsAt)) : l.paymentsResetsEvery30,
                style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}

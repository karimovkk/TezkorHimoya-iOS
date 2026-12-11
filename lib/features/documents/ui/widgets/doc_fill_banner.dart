import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';

/// Hujjat ko'ruvchisidagi to'ldirish qatori (2026-11-20, tanlangan "Varaq +
/// O'qish" ko'rinishi): "57% to'ldirildi", o'ngda nechta majburiy maydon
/// qolgani va bir rangli (ko'k) chiziq. Matnlar sig'masa o'raladi — "…" yo'q.
class DocFillBanner extends StatelessWidget {
  const DocFillBanner({super.key, required this.percent, required this.missing});

  /// 0..100.
  final int percent;

  /// To'ldirilmagan majburiy maydonlar soni (0 — hammasi to'ldirilgan).
  final int missing;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final value = (percent.clamp(0, 100)) / 100;
    return Semantics(
      container: true,
      child: ColoredBox(
        color: dark ? cs.surfaceContainerLow : cs.surface,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Sig'masa (tor ekran, katta matn) — ikkinchi yozuv pastki qatorda.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 2,
                children: [
                  Text(
                    l.documentsRequestFilled(percent.clamp(0, 100)),
                    style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    missing > 0 ? l.documentsRequestLeft(missing) : l.documentsAllFilled,
                    style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ExcludeSemantics(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: value),
                  duration: motionDurationOf(context, const Duration(milliseconds: 420)),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: v,
                      minHeight: 6,
                      color: cs.primary,
                      backgroundColor: cs.primary.withValues(alpha: dark ? 0.22 : 0.12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

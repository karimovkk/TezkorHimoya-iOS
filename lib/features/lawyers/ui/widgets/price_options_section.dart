import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/status_chip.dart';
import 'package:tezkor_himoya_app/core/widgets/tick_checkbox.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/price_option.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/price_quote_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_labels.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/purchase_step_card.dart';

/// Xizmatning ixtiyoriy narx opsiyalari (qadam kartasi): animatsiyali
/// belgilash katakchalari va qo'shimcha narx. Opsiyalar bo'lmasa (404) —
/// hech narsa chizilmaydi. Hisob (`priceQuoteProvider`) har tanlovdan keyin
/// so'raladi; hisob xatosi shu yerda "Qayta hisoblash" bilan chiqadi.
class PriceOptionsSection extends ConsumerWidget {
  const PriceOptionsSection({
    super.key,
    required this.quoteKey,
    this.enabled = true,
    this.step,
    this.padding = EdgeInsets.zero,
  });

  final QuoteKey quoteKey;
  final bool enabled;
  final int? step;

  /// Bo'lim ko'rinsagina qo'llanadigan tashqi oraliq.
  final EdgeInsetsGeometry padding;

  /// Opsiyalar bo'limi ko'rinadimi (yuklanmoqda, xato yoki opsiyalar bor).
  static bool visibleFor(AsyncValue<Object?> options, bool hasSections) =>
      (options.isLoading && !options.hasValue) || (options.hasError && !options.hasValue) || hasSections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final optionsAsync = ref.watch(priceOptionsProvider(quoteKey.serviceId));
    final q = ref.watch(priceQuoteProvider(quoteKey));
    final ctrl = ref.read(priceQuoteProvider(quoteKey).notifier);

    // Opsiyalar qayta yuklansa, endi mavjud bo'lmagan tanlovlar olib tashlanadi.
    ref.listen(priceOptionsProvider(quoteKey.serviceId), (_, next) {
      final form = next.value;
      if (form != null) ctrl.prune(form.optionIds);
    });

    final sections = optionsAsync.value?.sections ?? const [];
    if (!visibleFor(optionsAsync, sections.isNotEmpty)) return const SizedBox.shrink();
    final loading = optionsAsync.isLoading && !optionsAsync.hasValue;
    final failed = optionsAsync.hasError && !optionsAsync.hasValue;
    final errorStyle = theme.textTheme.bodySmall?.copyWith(color: cs.error);
    String add(PriceOption o) => priceOptionAddLabel(l, lang, o);

    return Padding(
      padding: padding,
      child: PurchaseStepCard(
        step: step,
        title: l.lawyersOptionsTitle,
        subtitle: l.lawyersOptionsOptional,
        trailing: q.picked.isEmpty
            ? null
            : StatusChip(label: l.lawyersOptionsPicked(q.picked.length), tone: AppTone.info),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (loading)
              for (var i = 0; i < 2; i++)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Skeleton(width: 22, height: 22, radius: 6),
                      SizedBox(width: 12),
                      Expanded(child: Skeleton(height: 14)),
                      SizedBox(width: 24),
                      Skeleton(width: 70, height: 14),
                    ],
                  ),
                ),
            if (failed)
              Row(
                children: [
                  Expanded(child: Text(l.lawyersOptionsFailed, style: errorStyle)),
                  TextButton(
                    onPressed: () => ref.invalidate(priceOptionsProvider(quoteKey.serviceId)),
                    child: Text(l.commonRetry),
                  ),
                ],
              ),
            for (final s in sections) ...[
              if (s != sections.first) const SizedBox(height: 8),
              if (s.title.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 2),
                  // Oddiy qalin yozuv — kulrang KATTA HARF emas (dizayn qoidasi 4).
                  child: Semantics(
                    header: true,
                    child: Text(
                      serverText(context, s.title),
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurface),
                    ),
                  ),
                ),
              if (s.description.isNotEmpty)
                Text(
                  serverText(context, s.description),
                  style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              for (final o in s.options)
                TickCheckbox(
                  value: q.picked.contains(o.id),
                  onChanged: enabled ? (_) => ctrl.toggle(o.id) : null,
                  label: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              serverText(context, o.label),
                              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500, height: 1.45),
                            ),
                            if (o.description.isNotEmpty)
                              Text(
                                serverText(context, o.description),
                                style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(add(o), style: theme.textTheme.labelLarge?.copyWith(color: cs.primary, height: 1.6)),
                    ],
                  ),
                ),
            ],
            if (q.error != null && sections.isNotEmpty)
              Row(
                children: [
                  Expanded(
                    child: Text(errorText(context, q.error, codes: marketErrorCodes(l)), style: errorStyle),
                  ),
                  TextButton(onPressed: ctrl.retry, child: Text(l.lawyersOptionsRecalc)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

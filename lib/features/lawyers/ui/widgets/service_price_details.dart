import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_service.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/price_quote_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_labels.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_fact_list.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_fact_row.dart';

/// "Xizmat narxi" qatorining ichi: asosiy narx (chegaraga tushirilgan bo'lsa —
/// izoh), mutaxassis tanlanmagan xaridda narxni kim belgilashi, ixtiyoriy
/// qo'shimcha opsiyalar (faqat ko'rish uchun — tanlov buyurtma formasida) va
/// "Xavfsiz xarid" kafolatlari.
///
/// Opsiyalar (`GET .../price-options`) faqat qator ochilganda so'raladi; 404
/// yoki xato — opsiyalar ko'rsatilmaydi (forma o'zi qayta so'raydi). Narx
/// hisobi (`POST .../quote`) bu yerda SO'RALMAYDI.
class ServicePriceDetails extends ConsumerWidget {
  const ServicePriceDetails({super.key, required this.service, required this.auto});

  final MarketService service;

  /// Mutaxassisni Tezkor Himoya tanlaydi (yakuniy narxni ham u belgilaydi).
  final bool auto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4);
    final heading = theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);
    final options = ref.watch(priceOptionsProvider(service.id));
    final sections = options.value?.sections ?? const [];
    final loading = options.isLoading && !options.hasValue;

    Widget point(IconData icon, String text, {Color? color}) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 15, color: color ?? cs.onSurfaceVariant),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: muted)),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ServiceFactList(
          facts: [(l.lawyersOptionsBase, service.price > 0 ? formatSom(service.price, lang) : l.lawyersPriceAsk)],
        ),
        if (service.priceCapped) point(AppIcons.info, l.lawyersPriceCapped),
        if (auto) point(AppIcons.info, l.lawyersBuyAutoNote),
        if (loading)
          const Padding(
            padding: EdgeInsets.only(top: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Skeleton(width: 160, height: 14), SizedBox(height: 10), Skeleton(height: 14)],
            ),
          ),
        if (sections.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(l.lawyersOptionsTitle, style: heading),
          const SizedBox(height: 2),
          Text(l.lawyersServiceOptionsHint, style: muted),
          for (final s in sections) ...[
            if (s.title.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 2),
                // Oddiy qalin yozuv — kulrang KATTA HARF emas (dizayn qoidasi 4).
                child: Semantics(
                  header: true,
                  child: Text(
                    serverText(context, s.title),
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurface),
                  ),
                ),
              ),
            // Nomi chapda, qo'shimcha narx o'ng chetda (sig'masa — nom ostida, yana o'ngda).
            for (final o in s.options)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: ServiceFactRow(
                  label: serverText(context, o.label),
                  note: o.description.isEmpty ? '' : serverText(context, o.description),
                  value: priceOptionAddLabel(l, lang, o),
                  labelStyle: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500, height: 1.4),
                  noteStyle: muted,
                  valueStyle: theme.textTheme.labelLarge?.copyWith(color: cs.primary, height: 1.4),
                ),
              ),
          ],
        ],
        const SizedBox(height: 14),
        Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.7)),
        const SizedBox(height: 12),
        Text(l.lawyersSafeTitle, style: heading),
        for (final t in [l.lawyersSafe1, l.lawyersSafe2, l.lawyersSafe3]) point(AppIcons.check, t, color: cs.primary),
      ],
    );
  }
}

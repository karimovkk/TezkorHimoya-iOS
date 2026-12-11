import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/info_capsule.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_service.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_style.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/category_names.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_glyph.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_limits_card.dart';

/// "Mijozga qanday ko'rinadi" (web `MarketPreviewModal` — xizmat kartasi):
/// profilingizdagi xizmat kartasi ilova uslubida, formadagi HALI
/// SAQLANMAGAN narx va tajriba izohi bilan — kategoriya belgisi, nom
/// (kesilmaydi), toifa, narx (bo'lmasa — "Narx kelishiladi"), izoh va
/// "Buyurtma berish" ko'rinishi (bosilmaydi — bu faqat ko'rinish).
///
/// Ochiladigan kapsula (forma ixcham qolsin); sarlavha ostida — narx.
class ServiceCardPreview extends StatelessWidget {
  const ServiceCardPreview({
    super.key,
    required this.service,
    required this.price,
    this.note = '',
    this.negotiation = false,
  });

  final CatalogService service;

  /// Kiritilgan narx (0 — kiritilmagan).
  final int price;
  final String note;

  /// Narx kelishuvi yoqilgan (kartada izoh qatori).
  final bool negotiation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final priceText = price > 0 ? somNb(price, lang) : l.sellerServicesCfgPreviewNoPrice;
    return InfoCapsule(
      icon: AppIcons.visibility,
      title: l.sellerServicesCfgPreviewTitle,
      summary: priceText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.sellerServicesCfgPreviewLead,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.35),
          ),
          const SizedBox(height: 10),
          ServicePreviewCard(service: service, priceText: priceText, note: note, negotiation: negotiation),
        ],
      ),
    );
  }
}

/// Kartaning o'zi (mijoz ko'radigan ko'rinish).
class ServicePreviewCard extends StatelessWidget {
  const ServicePreviewCard({
    super.key,
    required this.service,
    required this.priceText,
    this.note = '',
    this.negotiation = false,
  });

  final CatalogService service;
  final String priceText;
  final String note;
  final bool negotiation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final category = service.categoryTitle.isEmpty ? '' : categoryLabel(l, lang, title: service.categoryTitle);
    final text = note.trim();
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: cardColorOf(theme),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ServiceGlyph(service: service, width: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LineFitText(
                      catalogServiceName(l, service),
                      maxLines: 3,
                      style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600, height: 1.25),
                    ),
                    if (category.isNotEmpty) ...[const SizedBox(height: 2), Text(category, style: muted)],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            priceText,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: cs.onSurface),
          ),
          if (negotiation) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(AppIcons.handshake, size: 15, color: cs.onSurfaceVariant),
                const SizedBox(width: 6),
                Flexible(child: Text(l.sellerServicesCfgNegOn, style: muted)),
              ],
            ),
          ],
          if (text.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              decoration: BoxDecoration(color: insetColorOf(theme), borderRadius: BorderRadius.circular(12)),
              child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
            ),
          ],
          const SizedBox(height: 12),
          // Tugma ko'rinishi (bosilmaydi).
          Container(
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: dark ? cs.primary.withValues(alpha: 0.85) : cs.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              l.sellerServicesCfgPreviewOrder,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

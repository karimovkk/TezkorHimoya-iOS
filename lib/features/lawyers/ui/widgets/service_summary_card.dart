import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_seller.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_service.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/display_names.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_labels.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/category_glyph.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/seller_avatar.dart';

/// Xarid sahifasi tepasidagi xizmat kartasi: nom, muddat va kategoriya,
/// pastda mutaxassis (avatar, ism) va asosiy narx. [seller] null bo'lsa —
/// mutaxassisni Tezkor Himoya tanlaydi (belgi va izoh).
///
/// [showMeta] false — muddat va kategoriya yo'q (2026-11-19: ular xizmat
/// sahifasida; xarid formasida karta faqat buyurtma eslatmasi). [image] —
/// xizmat sahifasi boshidagi kategoriya belgisi (sahifadan formaga o'tganda
/// belgi o'zgarmasin); '' — umumiy hujjat belgisi.
class ServiceSummaryCard extends StatelessWidget {
  const ServiceSummaryCard({
    super.key,
    required this.service,
    required this.seller,
    this.showMeta = true,
    this.image = '',
    this.icon = AppIcons.document,
  });

  final MarketService service;
  final MarketSeller? seller;
  final bool showMeta;
  final String image;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final eta = showMeta ? deliveryLabel(l, service.deliveryMinutes) : '';
    final raw = !showMeta || service.categoryTitle.isEmpty ? '' : categoryLabel(l, service.categoryTitle);
    final category = serverText(context, raw);
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);

    Widget meta(IconData icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: cs.onSurfaceVariant),
        const SizedBox(width: 4),
        Flexible(child: Text(text, style: muted)),
      ],
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (image.isEmpty)
                const IconTile(icon: AppIcons.document, size: 46)
              else
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: CategoryGlyph(image: image, icon: icon, width: 50, height: 40),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      serverText(context, service.title),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
                    ),
                    if (eta.isNotEmpty || category.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          if (eta.isNotEmpty) meta(AppIcons.schedule, eta),
                          if (category.isNotEmpty) meta(AppIcons.layers, category),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.7)),
          const SizedBox(height: 12),
          Row(
            children: [
              if (seller case final s?)
                // 44 pt: kichikroq doirada tasdiq muhri bosh harflarni yopadi.
                SellerAvatar(name: s.name, size: 44, verified: s.verified)
              else
                const IconTile(icon: AppIcons.aiFill, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.lawyersBuySeller, style: theme.textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                    Text(
                      seller == null ? l.lawyersBuyAutoSeller : personName(seller!.name),
                      maxLines: seller == null ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                service.price > 0 ? formatSom(service.price, lang) : l.lawyersPriceAsk,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

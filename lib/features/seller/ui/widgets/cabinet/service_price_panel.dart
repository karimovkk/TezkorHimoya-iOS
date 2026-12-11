import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/menu_tile.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_service.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_band.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_coefficient.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_requirement.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_pricing.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_style.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/managed_service_tile.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_limits_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_link_row.dart';

/// Xizmat kartasi ochilganda "Narx" bloki (2026-11-23, SERVICE_PRICING):
/// och kulrang panelda nom — qiymat qatorlari: "Sizning narxingiz", (farq
/// qilsa) "Mijoz to'laydi", "Tizim narxi" (`max_allowed`, shift) va "Eng past
/// narx (50%)" (`min_allowed`); narxga ta'sir qilgan omillar; narx
/// kelishuvi; "Narxni oshirish uchun" — bajarilmagan koeffitsientlar (foizi
/// bilan) va hammasi bajarilsa tizim narxi (`potential_max_price`); pastda
/// "Narxni o'zgartirish" ([onEditPrice]).
///
/// Faqat sotuvchiga: mijoz sahifalarida tizim narxi ham, `potential_max_price`
/// ham ko'rsatilmaydi. Hamma summa va hukm backenddan.
class ServicePricePanel extends StatelessWidget {
  const ServicePricePanel({
    super.key,
    required this.item,
    this.fallback,
    this.onEditPrice,
    this.showNegotiation = true,
    this.catalogNote = true,
    this.framed = true,
  });

  /// true — och kulrang panelda, "Narx" sarlavhasi bilan (ro'yxat ichida); false — xizmat sahifasidagi oq karta
  /// ichida (sarlavha kartadan tashqarida): sarlavha va fon yo'q, "Narxni o'zgartirish" — kartaning pastki
  /// qatori (chiziq bilan ajratilgan).
  final bool framed;

  final ManagedService item;

  /// "Katalogda narx yo'q" izohi (holat qatori uni allaqachon aytgan bo'lsa — false).
  final bool catalogNote;

  /// Oshirish yo'li uchun zaxira chegara (xizmat sozlamasidan).
  final PriceBand? fallback;

  /// "Narxni o'zgartirish" (null — tugma yo'q).
  final VoidCallback? onEditPrice;

  /// "Narx kelishuvi yoqilgan" qatori (egasi rejimida — yo'q).
  final bool showNegotiation;

  /// Koeffitsient nomi: backend nomi, bo'lmasa mezon turi bo'yicha ilova nomi.
  static String coefficientLabel(BuildContext context, PriceCoefficient c) {
    if (c.title.isNotEmpty) return serverText(context, c.title);
    final l = AppLocalizations.of(context);
    return RequirementTile.labelOf(
      l,
      context,
      PriceRequirement(
        key: c.criterionType,
        label: '',
        current: null,
        required: null,
        anyOf: null,
        unit: '',
        met: c.met,
        progress: null,
        note: '',
      ),
    );
  }

  /// Foiz ilova tilida ("12,5" — vergul bilan; inglizchada nuqta).
  static String pct(num v, String lang) => decimalOf((v * 10).round() / 10, lang);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final p = ServicePricing.of(item, fallback: fallback);
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final noCatalogPrice = item.limits?.isZero == true;
    final modifiers = ManagedServiceTile.modifiersLine(context, item.limits?.modifiers ?? const []);
    String som(int v) => somNb(v, lang);
    final facts = <Widget>[
      if (p.own > 0) _Fact(label: l.sellerServicesV3PriceOwn, value: som(p.own), strong: true),
      if (p.capped || p.catalogPriced) _Fact(label: l.sellerServicesV3PriceClientPays, value: som(p.clientPays)),
      if (p.hasBand) ...[
        _Fact(label: l.sellerServicesCfgSystemPrice, value: som(p.system), strong: true),
        if (p.floor > 0) _Fact(label: l.sellerServicesCfgFloorPrice, value: som(p.floor)),
      ],
    ];
    final notes = <String>[
      if (noCatalogPrice && catalogNote) l.sellerServicesV3PriceCatalogText,
      if (p.catalogPriced) l.sellerServicesV3PriceCatalogOwn,
      if (modifiers.isNotEmpty) modifiers,
      if (showNegotiation && item.negotiationAllowed == true) l.sellerServicesCfgNegOn,
    ];
    final growth = p.growth.take(3).toList();
    final current = p.currentIncrease;
    final body = <Widget>[
      if (framed)
        Text(l.sellerServicesV3PriceTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
      if (facts.isNotEmpty) ...[if (framed) const SizedBox(height: 4), ...facts],
      for (final n in notes) ...[const SizedBox(height: 6), Text(n, style: muted)],
      if (p.canGrow) ...[
        const SizedBox(height: 10),
        Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.7)),
        const SizedBox(height: 10),
        Row(
          children: [
            const IconTile(icon: AppIcons.trendingUp, size: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l.sellerServicesCfgGrowthTitle,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        if (current != null && current > 0) ...[
          const SizedBox(height: 4),
          Text(l.sellerServicesCfgGrowthCurrent(pct(current, lang)), style: muted),
        ],
        for (final c in growth) ...[const SizedBox(height: 8), PriceGrowthRow(coefficient: c)],
        if (p.potentialMax > 0) ...[
          const SizedBox(height: 8),
          Text(
            l.sellerServicesCfgGrowthUpTo(som(p.potentialMax)),
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, height: 1.35),
          ),
        ],
      ],
      if (onEditPrice != null && framed) ...[
        const SizedBox(height: 6),
        ServiceLinkRow(label: l.sellerServicesV3PriceChange, icon: AppIcons.edit, onPressed: onEditPrice),
      ],
    ];
    if (!framed) {
      final edit = onEditPrice;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: body),
          ),
          if (edit != null) ...[
            Divider(height: 1, thickness: 1, color: cs.outlineVariant.withValues(alpha: 0.6)),
            MenuTile(
              key: const ValueKey('svc-page-price-edit'),
              line: true,
              icon: AppIcons.edit,
              color: cs.primary,
              title: l.sellerServicesV3PriceChange,
              onTap: edit,
            ),
          ],
        ],
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(color: insetColorOf(theme), borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: body),
      ),
    );
  }
}

/// Nom — qiymat: nom chapda (kulrang), qiymat o'ngda; sig'masa qiymat
/// keyingi qatorga tushadi (hech narsa kesilmaydi).
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: MergeSemantics(
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 2,
          children: [
            Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
            FitText(
              value,
              minScale: 0.6,
              style: theme.textTheme.bodyMedium!.copyWith(
                fontWeight: strong ? FontWeight.w700 : FontWeight.w600,
                color: strong ? cs.onSurface : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bitta bajarilmagan koeffitsient: nomi, "Hozir … · Kerak …" va o'ngda
/// narxga qo'shiladigan foiz (ko'k). Xizmat kartasida va formadagi "Narx
/// chegaralari" ichida.
class PriceGrowthRow extends StatelessWidget {
  const PriceGrowthRow({super.key, required this.coefficient});

  final PriceCoefficient coefficient;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final c = coefficient;
    final unit = c.criterionType.contains('year') ? 'years' : '';
    final now = RequirementTile.valueOf(l, context, c.current, unit, lang);
    final need = RequirementTile.valueOf(l, context, c.threshold, unit, lang);
    final detail = [
      if (now.isNotEmpty) '${l.sellerServicesCfgLimitsNow}: $now',
      if (need.isNotEmpty) '${l.sellerServicesCfgLimitsNeed}: $need',
    ].join(' · ');
    final plus = c.increasePercent;
    final title = ServicePricePanel.coefficientLabel(context, c);
    final titleStyle = theme.textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600, height: 1.3);
    final plusText = plus != null && plus > 0 ? l.sellerServicesCfgGrowthPlus(ServicePricePanel.pct(plus, lang)) : '';
    final plusStyle = theme.textTheme.titleSmall!.copyWith(color: blue, fontWeight: FontWeight.w700);
    final detailText = detail.isEmpty
        ? null
        : Text(detail, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35));
    return MergeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          // Foiz nom yonida; nomning eng uzun so'zi uning yonida sig'masa
          // (tor ekran, katta matn) — foiz nom ostiga tushadi (so'z bo'linmaydi).
          var beside = plusText.isNotEmpty;
          if (beside) {
            final scaler = MediaQuery.textScalerOf(context);
            final direction = Directionality.of(context);
            double measure(String text, TextStyle style, {bool word = false}) {
              final p = TextPainter(
                text: TextSpan(text: text, style: style),
                textDirection: direction,
                textScaler: scaler,
              )..layout();
              final w = word ? p.minIntrinsicWidth : p.width;
              p.dispose();
              return w;
            }

            beside = measure(title, titleStyle, word: true) + measure(plusText, plusStyle) + 10 <= box.maxWidth;
          }
          final plusWidget = Text(plusText, style: plusStyle);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FitText(title, minScale: 0.7, style: titleStyle),
                    if (detailText != null) ...[const SizedBox(height: 2), detailText],
                    if (!beside && plusText.isNotEmpty) ...[const SizedBox(height: 2), plusWidget],
                  ],
                ),
              ),
              if (beside) ...[const SizedBox(width: 10), plusWidget],
            ],
          );
        },
      ),
    );
  }
}

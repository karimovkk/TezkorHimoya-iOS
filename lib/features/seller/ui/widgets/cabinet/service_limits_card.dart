import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/info_capsule.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/app_switch.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_service.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_config.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_requirement.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_statuses.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_config_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_style.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/digit_groups.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/managed_service_tile.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/rule_choice_list.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_card_preview.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_price_panel.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_terms_preview.dart';

/// "Narx chegaralari" (web `PriceLimits`, `GET …/configuration`): kiritilgan
/// narx chegaradan chiqsa — saqlashdan oldin qizil izoh (`seller_price_below`
/// / `seller_price_above`); ostida ochiladigan kapsula — e'lon narxi oralig'i,
/// tavsiya, siz uchun hozirgi va xizmatning umumiy maksimumi, chegirma
/// qoidasi, o'sish foizi va "Ochish mumkin: …" — yuqori narx mezonlari
/// (bajarilgan / bajarilmagan / hisoblanmagan, backend foizi bilan).
///
/// Hamma summa, foiz va hukm — backenddan; bu yerda faqat chiziladi.
/// Chegara ham, mezon ham bo'lmasa — hech narsa chizilmaydi.
class ServiceLimitsCard extends StatelessWidget {
  const ServiceLimitsCard({super.key, required this.config, required this.price});

  final ServiceConfig config;

  /// Formada kiritilgan (hali saqlanmagan) narx; 0 — kiritilmagan.
  final int price;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final c = config;
    if (!c.hasLimits && c.requirements.isEmpty) return const SizedBox.shrink();
    String som(int v) => somNb(v, lang);
    final summary = c.minimumListingPrice > 0 && c.maximumPrice > 0
        ? l.sellerServicesCfgLimitsRange(keepDigitGroups(formatAmount(c.minimumListingPrice)), som(c.maximumPrice))
        : c.maximumPrice > 0
        ? l.sellerServicesCfgLimitsUpTo(som(c.maximumPrice))
        : c.minimumListingPrice > 0
        ? l.sellerServicesCfgLimitsFrom(som(c.minimumListingPrice))
        : '';
    final verdict = priceVerdictOf(price, c);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (verdict != PriceVerdict.ok) ...[
          StateBar(
            icon: AppIcons.warning,
            title: '',
            text: verdict == PriceVerdict.belowMin
                ? l.sellerServicesCfgPriceBelowFloor(som(c.minimumListingPrice))
                : l.sellerServicesCfgPriceAboveSystem(som(c.maximumPrice)),
            tone: StateBarTone.danger,
          ),
          const SizedBox(height: 10),
        ],
        InfoCapsule(
          icon: AppIcons.price,
          title: l.sellerServicesCfgLimitsTitle,
          summary: summary,
          emphasize: summary.isNotEmpty,
          child: _LimitsBody(config: c),
        ),
      ],
    );
  }
}

class _LimitsBody extends StatelessWidget {
  const _LimitsBody({required this.config});

  final ServiceConfig config;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final c = config;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    String som(int v) => somNb(v, lang);
    String pct(num v) => _num(v, lang);
    final locked = c.serviceMaximumPrice > c.maximumPrice && c.maximumPrice > 0;
    final reqs = c.requirements;
    final growth = c.coefficients.where((g) => g.met == false).toList();
    final known = reqs.any((r) => r.met != null);
    final met = reqs.where((r) => r.met == true).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.sellerServicesCfgLimitsLead, style: muted),
        const SizedBox(height: 10),
        _Fact(
          label: l.sellerServicesCfgLimitsMin,
          value: c.minimumListingPrice > 0 ? som(c.minimumListingPrice) : l.sellerServicesCfgLimitsNoMin,
          strong: c.minimumListingPrice > 0,
        ),
        _Fact(
          label: l.sellerServicesCfgLimitsMine,
          value: c.maximumPrice > 0 ? som(c.maximumPrice) : l.sellerServicesCfgLimitsNoMax,
          strong: c.maximumPrice > 0,
        ),
        if (c.serviceMaximumPrice > 0)
          _Fact(label: l.sellerServicesCfgLimitsService, value: som(c.serviceMaximumPrice), strong: true),
        // Tavsiya = tizim narxi (2026-11-23) — teng bo'lsa takrorlanmaydi.
        if (c.recommendedPrice > 0 && c.recommendedPrice != c.maximumPrice)
          _Fact(label: l.sellerServicesCfgLimitsRecommended, value: som(c.recommendedPrice), strong: true),
        if (c.minimumListingPrice > 0 && c.belowRecommendedAllowed == false)
          _Note(icon: AppIcons.info, text: l.sellerServicesCfgLimitsNoBelow)
        else if (c.minimumListingPrice > 0 && (c.maxListingDiscountPercent ?? 0) > 0 && c.recommendedPrice > 0)
          _Note(icon: AppIcons.info, text: l.sellerServicesCfgLimitsDiscount(pct(c.maxListingDiscountPercent!))),
        if ((c.maxIncreasePercent ?? 0) > 0)
          _Note(icon: AppIcons.trendingUp, text: l.sellerServicesCfgLimitsGrowth(pct(c.maxIncreasePercent!))),
        // Narxni oshiruvchi koeffitsientlar (2026-11-23) — bajarilmaganlari, foizi bilan.
        if (growth.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            l.sellerServicesCfgGrowthTitle,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          if ((c.currentIncreasePercent ?? 0) > 0) ...[
            const SizedBox(height: 2),
            Text(l.sellerServicesCfgGrowthCurrent(pct(c.currentIncreasePercent!)), style: muted),
          ],
          for (final g in growth) ...[const SizedBox(height: 10), PriceGrowthRow(coefficient: g)],
        ],
        if (reqs.isNotEmpty && growth.isEmpty) ...[
          const SizedBox(height: 14),
          Text(
            locked ? l.sellerServicesCfgLimitsUnlock(som(c.serviceMaximumPrice)) : l.sellerServicesCfgLimitsReqTitle,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (known) ...[
            const SizedBox(height: 2),
            Text(l.sellerServicesCfgLimitsReqCount(met, reqs.length), style: muted),
          ],
          for (final r in reqs) ...[const SizedBox(height: 10), RequirementTile(requirement: r)],
        ],
      ],
    );
  }
}

final _lastSpace = RegExp(r' (?=\S+$)');

/// Summa: raqam guruhlari va valyuta bir-biridan ajralmaydi ("240 000 so'm"
/// qatorlar orasida bo'linmaydi).
String somNb(int v, String lang) => keepDigitGroups(formatSom(v, lang)).replaceFirst(_lastSpace, '\u00a0');

/// Raqam ilova tilida (o'nli kasr — vergul bilan, ingliz tilida — nuqta).
String _num(num v, String lang) {
  final r = (v * 10).round() / 10;
  final s = r == r.roundToDouble() ? '${r.round()}' : '$r';
  return lang == 'en' ? s : s.replaceAll('.', ',');
}

/// Bitta yuqori narx mezoni (web `svcap__req`): belgi (✓ / ⚠ / —), nomi va
/// holati, backend foizi chizig'i, "Hozir" va "Kerak" qiymatlari, muqobil
/// variantlar va izoh. Rang — faqat ko'k va kulrang (bajarilmagan — to'q).
class RequirementTile extends StatelessWidget {
  const RequirementTile({super.key, required this.requirement});

  final PriceRequirement requirement;

  static String labelOf(AppLocalizations l, BuildContext context, PriceRequirement r) {
    if (r.label.isNotEmpty) return serverText(context, r.label);
    return switch (r.key) {
      'verified' || 'verification' => l.sellerServicesCfgReqVerified,
      'experience' || 'experience_years' || 'minimum_experience_years' => l.sellerServicesCfgReqExperience,
      'lawyer_experience' => l.sellerServicesCfgReqLawyerExperience,
      'sector_experience' => l.sellerServicesCfgReqSectorExperience,
      'seller_performance' => l.sellerServicesCfgReqPerformance,
      'client_rating' => l.sellerServicesCfgReqClientRating,
      'rating' || 'minimum_rating' => l.sellerServicesCfgReqRating,
      'completed_orders' || 'orders' => l.sellerServicesCfgReqOrders,
      _ => l.sellerServicesCfgReqOther,
    };
  }

  static String _fieldLabel(AppLocalizations l, String k) => switch (k) {
    'wins' => l.sellerServicesCfgFieldWins,
    'success_rate' => l.sellerServicesCfgFieldSuccessRate,
    'total_cases' => l.sellerServicesCfgFieldTotalCases,
    'rating' => l.sellerServicesCfgReqRating,
    'reviews' => l.sellerServicesCfgFieldReviews,
    'years' => l.sellerServicesCfgFieldYears,
    'partial_wins' => l.sellerServicesCfgFieldPartialWins,
    'orders' => l.sellerServicesCfgFieldOrders,
    'completed_orders' => l.sellerServicesCfgReqOrders,
    _ => l.sellerServicesCfgFieldOther,
  };

  static String _scalar(AppLocalizations l, BuildContext context, Object? v, String unit, String lang) {
    if (v == null) return '';
    if (v is bool) return v ? l.sellerServicesCfgLimitsYes : l.sellerServicesCfgLimitsNo;
    if (v is num) {
      return unit == 'year' || unit == 'years' ? l.sellerServicesCfgLimitsYears(_num(v, lang)) : _num(v, lang);
    }
    return serverText(context, '$v');
  }

  /// Qiymat: bitta so'z, yoki nomlangan qiymatlar ("Reyting 4,6 · Sharhlar 12").
  static String valueOf(AppLocalizations l, BuildContext context, Object? v, String unit, String lang) {
    if (v is Map) {
      final pairs = v.entries
          .where((e) => e.key != 'any_of' && e.value != null && e.value is! Map && e.value is! List)
          .map(
            (e) =>
                '${_fieldLabel(l, '${e.key}')} ${_scalar(l, context, e.value, e.key == 'years' ? 'year' : '', lang)}',
          )
          .toList();
      // "·" oldingi bo'lakdan ajralmaydi (qator boshida yolg'iz qolmasin).
      return pairs.join('\u00a0· ');
    }
    return _scalar(l, context, v, unit, lang);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final r = requirement;
    final (icon, stateText, color) = switch (r.met) {
      true => (AppIcons.check, l.sellerServicesCfgLimitsReqMet, blue),
      false => (AppIcons.warning, l.sellerServicesCfgLimitsReqUnmet, cs.onSurface),
      null => (AppIcons.hourglass, l.sellerServicesCfgLimitsReqUnknown, cs.onSurfaceVariant),
    };
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final current = valueOf(l, context, r.current, r.unit, lang);
    final need = r.anyOf == null ? valueOf(l, context, r.required, r.unit, lang) : '';
    final bar = r.bar;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(color: insetColorOf(theme), borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 20, color: r.met == true ? blue : cs.onSurfaceVariant),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FitText(
                  labelOf(l, context, r),
                  minScale: 0.7,
                  style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                FitText(
                  stateText,
                  minScale: 0.7,
                  style: theme.textTheme.labelMedium!.copyWith(color: color, fontWeight: FontWeight.w600),
                ),
                if (bar != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: bar,
                            minHeight: 6,
                            color: blue,
                            backgroundColor: cs.onSurface.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l.sellerServicesCfgLimitsProgress(_num(r.progress ?? 0, lang)),
                        style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 6),
                FitText(
                  '${l.sellerServicesCfgLimitsNow}: ${current.isNotEmpty ? current : l.sellerServicesCfgLimitsNoCurrent}',
                  minScale: 0.7,
                  style: muted,
                ),
                if (need.isNotEmpty) FitText('${l.sellerServicesCfgLimitsNeed}: $need', minScale: 0.7, style: muted),
                if (r.anyOf != null && r.anyOf!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  FitText(l.sellerServicesCfgLimitsAnyOf, minScale: 0.7, style: muted),
                  for (final (i, alt) in r.anyOf!.indexed)
                    FitText(
                      '${l.sellerServicesCfgLimitsAlt(i + 1)}: ${valueOf(l, context, alt, '', lang)}',
                      minScale: 0.7,
                      style: muted,
                    ),
                ],
                if (r.note.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  FitText(serverText(context, r.note), minScale: 0.7, style: muted),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Nom — qiymat qatori: nom chapda (kulrang), qiymat o'ngda; sig'masa
/// qiymat keyingi qatorga o'raladi (hech narsa kesilmaydi).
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 2,
        children: [
          Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
              color: strong ? cs.onSurface : cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Belgi va izoh (kulrang) — chegara qoidasi yoki o'sish foizi.
class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 16, color: cs.onSurfaceVariant),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35)),
          ),
        ],
      ),
    );
  }
}

/// "Narx izohi" (web `config.explanationTitle`): oxirgi saqlashda backend
/// bergan izoh — matn, qatorlar va omillar. Izoh bo'lmasa — hech narsa.
class ServicePriceExplanation extends StatelessWidget {
  const ServicePriceExplanation({super.key, required this.explanation});

  final PriceExplanation explanation;

  @override
  Widget build(BuildContext context) {
    final e = explanation;
    if (e.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final body = theme.textTheme.bodyMedium?.copyWith(height: 1.4);
    // Matn qatorlarning o'zi bo'lsa (birlashtirilgan) — ikki marta yozilmaydi.
    final showText = e.text.isNotEmpty && !(e.lines.length > 1 && e.text == e.lines.join(' '));
    return InfoCapsule(
      icon: AppIcons.lightbulb,
      title: l.sellerServicesCfgExplanationTitle,
      summary: l.sellerServicesCfgExplanationHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showText) Text(serverText(context, e.text), style: body),
          for (final line in e.lines) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(AppIcons.check, size: 16, color: cs.primary),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(serverText(context, line), style: body)),
              ],
            ),
          ],
          for (final f in e.factors) ...[
            const SizedBox(height: 6),
            _Fact(
              label: serverText(context, f.label),
              value: ManagedServiceTile.effectText(f.effect, Localizations.localeOf(context).languageCode),
              strong: true,
            ),
          ],
        ],
      ),
    );
  }
}

/// "Narx kelishuviga ruxsat" kaliti (web `config.negotiation`): butun qator
/// bosiladi (≥ 48 pt), ostida — kelishuvdagi eng past narx, faqat faol
/// xizmatda ishlashi va (tanlov noma'lum bo'lsa) izoh; pastda chegara qoidasi.
class NegotiationSwitch extends StatelessWidget {
  const NegotiationSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.known = true,
    this.active = true,
    this.minPrice = 0,
    this.maxPrice = 0,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  /// Joriy tanlov ma'lum (sozlamada bor yoki sotuvchi tegdi).
  final bool known;

  /// Xizmat holati "faol" (kelishuv faqat faol xizmatda ishlaydi).
  final bool active;

  /// Kelishuvdagi eng past narx (0 — aytilmagan).
  final int minPrice;

  /// Hozirgi eng yuqori narx (0 — belgilanmagan).
  final int maxPrice;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final notes = [
      if (minPrice > 0) l.sellerServicesCfgNegMin(somNb(minPrice, lang)),
      if (!active) l.sellerServicesCfgNegActiveOnly,
      // "Joriy tanlov noma'lum" ko'rsatilmaydi (2026-11-24 — tushunarsiz edi; kalit yoqilmagan holda turadi).
    ];
    // Oq karta (forma bo'limlari kabi): yoqilganda — ingichka ko'k chegara.
    final shape = BorderRadius.circular(18);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: AnimatedContainer(
            duration: motionDurationOf(context, const Duration(milliseconds: 200)),
            decoration: BoxDecoration(
              color: cardColorOf(theme),
              borderRadius: shape,
              border: Border.all(
                color: value
                    ? cs.primary.withValues(alpha: dark ? 0.6 : 0.35)
                    : (dark ? cs.outlineVariant : cs.surface.withValues(alpha: 0)),
                width: 1.2,
              ),
              boxShadow: dark
                  ? null
                  : [
                      BoxShadow(color: cs.shadow.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 6)),
                      BoxShadow(color: cs.shadow.withValues(alpha: 0.03), blurRadius: 3, offset: const Offset(0, 1)),
                    ],
            ),
            child: Material(
              type: MaterialType.transparency,
              borderRadius: shape,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onChanged(!value),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 6, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Nom va kalit bir qatorda; izohlar ostida to'liq enida (tor ekranda ham sig'sin).
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Row(
                          children: [
                            IconTile(icon: AppIcons.handshake, size: 34, color: value ? null : cs.onSurfaceVariant),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FitText(
                                l.sellerServicesCfgNegTitle,
                                minScale: 0.7,
                                style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 6),
                            ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 60, minHeight: 48),
                              child: Center(
                                widthFactor: 1,
                                heightFactor: 1,
                                child: AppSwitch(value: value, onChanged: onChanged),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 4, end: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.sellerServicesCfgNegHint, style: muted),
                            for (final n in notes) ...[const SizedBox(height: 4), Text(n, style: muted)],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            maxPrice > 0 ? l.sellerServicesCfgNegRange(somNb(maxPrice, lang)) : l.sellerServicesCfgNegRangeNoMax,
            style: muted,
          ),
        ),
      ],
    );
  }
}

/// [ServiceConfigSection] ning qaysi qismi: hammasi, narx qismi ("Narx
/// chegaralari", "Narx izohi", "Narx kelishuviga ruxsat") yoki mijoz qismi
/// ("Qo'shimcha qoidalar", "Mijozga va'da", "Mijozga qanday ko'rinadi").
enum ServiceConfigPart { all, pricing, client }

/// Formaga qo'shiladigan sozlama bo'limi: "Narx chegaralari" va saqlashdan
/// oldingi narx izohi, "Narx izohi", "Narx kelishuviga ruxsat",
/// "Qo'shimcha qoidalar", "Mijozga va'da" va "Mijozga qanday ko'rinadi".
/// Xizmat formasi (2026-11-24) uni ikkiga bo'ladi ([part]): narx qismi —
/// "Narx" kartasi ostida, mijoz qismi — izohdan keyin.
///
/// Sozlama (`GET …/configuration`) faqat sotuvchining o'zida ([self]);
/// egasi rejimida — faqat shartlar va ko'rinish. Kelishuv va qoidalar
/// tanlovi [serviceConfigDraftProvider] da turadi — saqlashda
/// `ManagedServicesController` uni sozlama bilan birga yuboradi.
/// Ko'rsatadigan narsa yo'q bo'lsa — hech narsa (va [padding] ham) chizilmaydi.
class ServiceConfigSection extends ConsumerWidget {
  const ServiceConfigSection({
    super.key,
    required this.service,
    required this.price,
    this.note = '',
    this.status = ServiceStatuses.active,
    this.initialNegotiation,
    this.self = true,
    this.part = ServiceConfigPart.all,
    this.padding = EdgeInsets.zero,
  });

  final ServiceConfigPart part;

  /// Tashqi bo'shliq — faqat nimadir chizilganda.
  final EdgeInsetsGeometry padding;

  final CatalogService service;

  /// Kiritilgan (saqlanmagan) narx; 0 — yo'q.
  final int price;
  final String note;

  /// Formada tanlangan holat (kelishuv faqat faol xizmatda ishlaydi).
  final String status;

  /// Saqlangan xizmatdagi kelishuv tanlovi (sozlamada aytilmasa).
  final bool? initialNegotiation;
  final bool self;

  static const _gap = SizedBox(height: 14);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final id = service.id;
    final cfg = self ? ref.watch(serviceConfigProvider(id)).value : null;
    final terms = ref.watch(serviceTermsProvider((serviceId: id, lang: lang))).value;
    final draft = ref.watch(serviceConfigDraftProvider(id));
    final draftCtrl = ref.read(serviceConfigDraftProvider(id).notifier);
    final negAvailable = self && (cfg?.negotiationAvailable ?? terms?.negotiationAvailable ?? false);
    final negInitial = cfg?.negotiationAllowed ?? initialNegotiation;
    final negOn = draft.negotiation ?? negInitial ?? false;
    final rules = cfg?.selectableRules ?? const <SelectableRule>[];
    final chosen = draft.ruleIds ?? cfg?.selectedRuleIds ?? const <String>[];
    String ruleError() {
      if (!draft.ruleError) return '';
      final names = [
        for (final rid in draft.invalidRuleIds)
          rules.where((r) => r.id == rid && r.title.isNotEmpty).map((r) => serverText(context, r.title)).firstOrNull ??
              '',
      ].where((s) => s.isNotEmpty).toList();
      return names.isEmpty
          ? l.sellerServicesCfgRulesNotSelectable
          : l.sellerServicesCfgRulesNotSelectableNamed(names.join(', '));
    }

    final pricing = part != ServiceConfigPart.client;
    final client = part != ServiceConfigPart.pricing;
    final children = <Widget>[
      if (pricing && cfg != null && (cfg.hasLimits || cfg.requirements.isNotEmpty))
        ServiceLimitsCard(config: cfg, price: price),
      if (pricing && cfg != null && !cfg.explanation.isEmpty) ServicePriceExplanation(explanation: cfg.explanation),
      if (pricing && negAvailable)
        NegotiationSwitch(
          value: negOn,
          known: draft.negotiation != null || negInitial != null,
          active: status == ServiceStatuses.active,
          minPrice: cfg?.negotiationMinimumPrice ?? terms?.pricing.negotiationMinimum ?? 0,
          maxPrice: cfg?.maximumPrice ?? 0,
          onChanged: draftCtrl.setNegotiation,
        ),
      if (client && rules.isNotEmpty)
        RuleChoiceList(
          rules: rules,
          selected: chosen,
          invalidIds: draft.invalidRuleIds,
          error: ruleError(),
          onToggle: (rid) => draftCtrl.toggleRule(rid, current: cfg?.selectedRuleIds ?? const []),
        ),
      if (client && terms != null && terms.hasAny) ServiceTermsCapsule(terms: terms),
      if (client) ServiceCardPreview(service: service, price: price, note: note, negotiation: negAvailable && negOn),
    ];
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, w) in children.indexed) ...[if (i > 0) _gap, w],
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/feature_access.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_features.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_subscription.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/plan_quote.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_pricing.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_quote_controller.dart';
import 'package:tezkor_himoya_app/features/payments/ui/payments_text.dart';
import 'package:tezkor_himoya_app/features/payments/ui/plans_motion.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_cards_pager.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_pill.dart';

/// Tarif kartasi (tariflar vitrinasi, 2026-11-20 — "Vitrina" varianti): tungi
/// shisha karta. Tepadan pastga:
///
/// - yorliq: tavsiya etilgani — ko'k "TAVSIYA ETILADI", joriy tarif — oq-shaffof
///   "✓ Joriy tarif";
/// - tarif nomi va qisqa satr (backend imkoniyatlarining birinchisi);
/// - katta oylik narx va chegirma ("−10%"; aksiyada — aksiya ulushi), ostida
///   aksiya qatori (oylik eski narx chizilgan · aksiya nomi) va ko'p oylik
///   muddatda "6 oy — jami …" (to'lanadigan summa); summalar bo'linmaydi;
/// - bitta oq "Tarifni tanlash" tugmasi ([onChoose]); bepul tarifda tugma yo'q.
///
/// Joriy tarif ([current]) — ixcham holat: keyingi to'lov sanasi, bitta limit
/// chizig'i (`/subscriptions/me/features`) va "Tarifni boshqarish" ([onManage]).
///
/// Kartalar bir qatorda bir xil balandlikka tenglashadi (`IntrinsicHeight`) —
/// shuning uchun ichida `LayoutBuilder` li vidjet yo'q; matn o'raladi, "…" yo'q.
/// Narx AI tariflarida backend `quote` sidan ([quoted]), boshqalarida tarifning
/// o'z davr narxi.
class PlanOfferCard extends ConsumerWidget {
  const PlanOfferCard({
    super.key,
    required this.plan,
    required this.period,
    required this.quoted,
    required this.featured,
    required this.current,
    required this.onChoose,
    this.onManage,
    this.subscription,
    this.features,
    this.ctaKey,
  });

  final SubscriptionPlan plan;
  final BillingPeriod period;
  final bool quoted;
  final bool featured;
  final bool current;
  final VoidCallback onChoose;
  final VoidCallback? onManage;
  final MySubscription? subscription;
  final MyFeatures? features;

  /// Kartaning asosiy tugmasi (pastki panel shu tugma ko'rinishiga qarab chiqadi).
  final Key? ctaKey;

  /// Karta ichki cheti (yon tomonlar).
  static const _padding = 18.0;

  /// Chegara qalinligi: ajratilgan karta va oddiy karta (`Container` uni ichki chetga qo'shadi).
  static const _heroBorder = 1.6;
  static const _border = 1.0;

  /// Narx yorlig'i: aksiyada — aksiya ulushi, aks holda tejash foizi ("−10%").
  static String? discountOf(SubscriptionPlan plan, PlanPricing pricing, PlanQuote? promo) {
    if (plan.isFree) return null;
    if (promo != null && promo.baseAmount > 0) {
      final pct = (promo.discountAmount / promo.baseAmount * 100).round();
      if (pct > 0) return '−$pct%';
    }
    return pricing.savePct > 0 ? '−${pricing.savePct}%' : null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final lang = ref.watch(langCodeProvider);
    final reduce = plansStill(context);
    final quote = quoted && !plan.isFree ? ref.watch(planQuoteProvider((planId: plan.id, period: period))).value : null;
    final pricing = quoted ? PlanPricing.of(plan, period, quote) : PlanPricing.listed(plan, period);
    final promo = quote != null && quote.hasDiscount ? quote : null;
    final white = cs.onPrimary;
    Color w(double a) => white.withValues(alpha: a);
    final hero = featured && !current;
    final border = hero ? _heroBorder : _border;
    // Karta ichida `LayoutBuilder` yo'q (balandlik tenglashtiriladi) — eng uzun so'z karta eniga sig'ishi
    // oldindan o'lchanadi (katta matnda shrift biroz kichrayadi, so'z bo'linmaydi). Chegara ham ichki joyni oladi.
    final content = PlanCardsPager.cardWidthOf(MediaQuery.sizeOf(context).width) - 2 * (_padding + border);
    final base = DefaultTextStyle.of(context).style;
    TextStyle fit(String text, TextStyle style) {
      final k = FitText.fit(
        text,
        base.merge(style),
        scaler: MediaQuery.textScalerOf(context),
        direction: Directionality.of(context),
        maxWidth: content,
        minScale: 0.6,
      ).scale;
      return FitText.scaled(style, k);
    }

    final chip = current
        ? PlanPill(label: l.paymentsCurrent, icon: AppIcons.success, fill: w(0.14), foreground: white)
        : featured
        ? Semantics(
            label: l.paymentsRecommended,
            child: ExcludeSemantics(
              child: PlanPill(
                label: l.paymentsRecommended.toUpperCase(),
                icon: AppIcons.starFill,
                fill: AppColors.brandBlue,
                foreground: white,
              ),
            ),
          )
        : null;

    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(_padding, 16, _padding, 16),
        decoration: BoxDecoration(
          color: AppColors.nightCard(cs),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: hero ? cs.primary : w(0.12), width: border),
          boxShadow: hero
              ? [BoxShadow(color: cs.primary.withValues(alpha: 0.38), blurRadius: 30, offset: const Offset(0, 12))]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Yorliq joyi hamma kartada bir xil — nomlar bir chiziqda turadi.
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 26),
              child: Align(alignment: AlignmentDirectional.centerStart, child: chip),
            ),
            const SizedBox(height: 10),
            Text(
              planNameOf(l, plan),
              style: fit(
                planNameOf(l, plan),
                TextStyle(
                  fontFamily: AppText.display,
                  fontSize: 22,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  color: white,
                ),
              ),
            ),
            // Nom ostidagi izoh (imkoniyatlarning birinchisi) olib tashlandi (2026-11-23, C1 — egasi: "keraksiz
            // textlarni olib tashla"): u pastdagi "… tarifiga nimalar kiradi" ro'yxatida baribir bor.
            const Spacer(),
            const SizedBox(height: 12),
            Divider(height: 1, color: w(0.12)),
            const SizedBox(height: 12),
            if (current)
              ..._current(l, cs, lang)
            else
              AnimatedSwitcher(
                duration: reduce ? Duration.zero : const Duration(milliseconds: 220),
                layoutBuilder: (now, before) =>
                    Stack(alignment: AlignmentDirectional.topStart, children: [...before, ?now]),
                child: KeyedSubtree(
                  key: ValueKey('${period.wire}|${pricing.perMonth}|${pricing.total}|${promo?.amount}'),
                  child: _price(context, l, lang, pricing, promo),
                ),
              ),
            const SizedBox(height: 14),
            _action(l, cs),
          ],
        ),
      ),
    );
  }

  /// Oylik narx (katta) va chegirma, ostida aksiya qatori (oylik eski narx) va ko'p oylik muddatda jami.
  Widget _price(BuildContext context, AppLocalizations l, String lang, PlanPricing pricing, PlanQuote? promo) {
    final cs = Theme.of(context).colorScheme;
    final white = cs.onPrimary;
    final muted = white.withValues(alpha: 0.6);
    // Summalar bo'linmaydi (katta matnda qator raqam o'rtasidan uzilmasin).
    String som(int v) => keepDigitsTogether(formatSom(v, lang));
    final amount = som(pricing.perMonth);
    final (before, big, after) = splitAround(l.paymentsPerMonth(amount), amount);
    final discount = discountOf(plan, pricing, promo);
    const bigStyle = TextStyle(fontFamily: AppText.display, fontSize: 26, fontWeight: FontWeight.w700);
    // Jami — doim to'lanadigan summa (aksiyada ham): katta oylik narx bilan adashmasin.
    final note = plan.isFree || pricing.months <= 1 ? '' : l.paymentsTotalNote(pricing.months, som(pricing.total));
    // Aksiyada chizilgan eski narx — katta narx bilan bir birlikda (oyiga).
    final months = pricing.months > 0 ? pricing.months : 1;
    final promoBefore = promo == null ? '' : som((promo.baseAmount / months).round());
    final promoTitle = promo == null
        ? ''
        : ((promo.campaign?.title ?? '').isNotEmpty
              ? serverText(context, promo.campaign!.title)
              : l.paymentsPromoTitle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Narx va chegirma bir qatorda (chegirma o'ng chetda); sig'masa chegirma narx ostiga tushadi,
        // narx o'zi ham sig'masa — kichrayadi (bitta qator, kesilmaydi).
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: plan.isFree
                    ? Text(l.paymentsFree, style: bigStyle.copyWith(color: white))
                    : Text.rich(
                        TextSpan(
                          children: [
                            if (before.isNotEmpty) TextSpan(text: before),
                            TextSpan(
                              text: big,
                              style: bigStyle.copyWith(color: white),
                            ),
                            if (after.isNotEmpty) TextSpan(text: after),
                          ],
                        ),
                        maxLines: 1,
                        style: TextStyle(fontFamily: AppText.body, fontSize: 15, color: white.withValues(alpha: 0.72)),
                      ),
              ),
              if (discount != null)
                PlanPill(
                  label: discount,
                  fill: white.withValues(alpha: 0),
                  foreground: white,
                  border: white.withValues(alpha: 0.7),
                ),
            ],
          ),
        ),
        if (promo != null) ...[
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: promoBefore,
                  style: const TextStyle(decoration: TextDecoration.lineThrough),
                ),
                TextSpan(text: '  ·  $promoTitle'),
              ],
            ),
            style: TextStyle(fontFamily: AppText.body, fontSize: 13, color: muted),
          ),
        ],
        if (note.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            note,
            style: TextStyle(fontFamily: AppText.body, fontSize: 13, color: muted),
          ),
        ],
      ],
    );
  }

  /// Joriy tarif: keyingi to'lov (yoki amal qilish muddati) va bitta limit chizig'i.
  List<Widget> _current(AppLocalizations l, ColorScheme cs, String lang) {
    final white = cs.onPrimary;
    final s = subscription;
    final usage = (features?.items ?? const <FeatureAccess>[])
        .where((f) => f.allowed && f.isLimited && (f.limit ?? 0) > 0)
        .firstOrNull;
    final date = s?.renewsAt;
    return [
      if (date != null)
        Text(
          s?.autoRenew == false ? l.paymentsActiveUntil(formatDate(date)) : l.paymentsNextCharge(formatDate(date)),
          style: TextStyle(fontFamily: AppText.body, fontSize: 13, color: white.withValues(alpha: 0.7)),
        ),
      if (usage != null) ...[
        if (date != null) const SizedBox(height: 10),
        // Nom va hisob bir qatorda (hisob o'ng chetda); sig'masa hisob nom ostiga tushadi.
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 2,
            children: [
              Text(
                featureLabel(l, usage.key, usage.titleFor(lang)),
                style: TextStyle(fontFamily: AppText.body, fontSize: 14, color: white),
              ),
              Text(
                '${usage.used ?? 0} / ${usage.limit}',
                style: TextStyle(fontFamily: AppText.display, fontSize: 14, fontWeight: FontWeight.w700, color: white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        _UsageBar(used: usage.used ?? 0, limit: usage.limit!),
      ],
    ];
  }

  Widget _action(AppLocalizations l, ColorScheme cs) {
    final white = cs.onPrimary;
    const label = TextStyle(fontFamily: AppText.display, fontSize: 16, fontWeight: FontWeight.w700);
    if (current) {
      return OutlinedButton(
        key: ctaKey,
        onPressed: onManage,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          foregroundColor: white,
          side: BorderSide(color: white.withValues(alpha: 0.4)),
          shape: const StadiumBorder(),
        ),
        child: Text(l.paymentsManage, textAlign: TextAlign.center, style: label),
      );
    }
    // Bepul tarifda tugma yo'q: "To'lov talab qilinmaydi" yozuvi olib tashlandi (C1) — narx o'rnida "Bepul"
    // turibdi. Joy saqlanadi: kartalar bir xil balandlikda qoladi.
    if (plan.isFree) return const SizedBox(height: 50);
    return FilledButton(
      key: ctaKey,
      onPressed: onChoose,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        backgroundColor: white,
        foregroundColor: AppColors.brandInk,
        shape: const StadiumBorder(),
      ),
      child: Text(l.paymentsChoose, textAlign: TextAlign.center, style: label),
    );
  }
}

/// Limit chizig'i: ko'k; limit tugagan bo'lsa — qizil (bloklovchi holat).
class _UsageBar extends StatelessWidget {
  const _UsageBar({required this.used, required this.limit});

  final int used;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final value = (used / limit).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 6,
        color: value >= 1 ? cs.error : cs.primary,
        backgroundColor: cs.onPrimary.withValues(alpha: 0.12),
      ),
    );
  }
}

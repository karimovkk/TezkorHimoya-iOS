import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/order_financials.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/order_pricing.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/payout_section.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/order_checklist_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/order_financials_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/order_phase.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/pay_stages.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/profile_options.dart' show regionLabel;
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_fact_row.dart';

/// Foiz matni: `30`, `15.5` (ortiqcha nolsiz).
String moneyPercent(num p) {
  final r = (p * 10).round() / 10;
  return r == r.roundToDouble() ? r.round().toString() : r.toString();
}

/// Ishorali summa: `+100 000 so'm`, `−50 000 so'm`.
String signedSom(num v, String lang) => '${v < 0 ? '−' : '+'}${formatSom(v.abs(), lang)}';

/// "To'lov" kapsulasidagi pul bo'limlari (advokat ko'rinishi) — ilova hech
/// narsani hisoblamaydi, faqat backend qatorlari:
///
/// 1. «Narx tarkibi» ([OrderPriceBreakdown]) — buyurtma berilganda qayd
///    etilgan narx: qismlar backend tartibida, narx chegarasini belgilagan
///    omillar, ruxsat etilgan oraliq, siz belgilagan va yakuniy narx;
///    "cheklangan" va "eski buyurtma" izohlari; «Tezkor Himoya komissiyasi
///    N%» va «Sizga tushadi».
/// 2. «Sizning to'lovlaringiz» ([OrderPayoutsView]) — reja (30/30/40, faqat
///    foiz) va backend yaratgan to'lov qatorlari (summa, holat, sana);
///    hisob-kitob ushlab turilganda yakuniy qator "Ushlab turilgan", sababi
///    va "… dan keyin".
///
/// Web: `components/marketplace/order/OrderPricing.tsx`, `PayoutStages.tsx`.
class OrderPriceBreakdown extends StatelessWidget {
  const OrderPriceBreakdown({super.key, required this.pricing});

  final OrderPricing pricing;

  static String _modifierLabel(BuildContext context, AppLocalizations l, PriceModifier m) {
    if (m.label.isNotEmpty) return serverText(context, m.label);
    switch (m.code) {
      case 'region':
        final key = m.key.trim();
        final name = key.isEmpty || key == 'default' ? '' : regionLabel(l, key);
        return name.isNotEmpty ? name : l.orderMoneyModRegion;
      case 'experience':
        final min = m.minYears;
        final max = m.maxYears;
        if (min != null && max != null) {
          return max >= 99
              ? l.orderMoneyModExperienceFrom(min.round())
              : l.orderMoneyModExperienceRange(min.round(), max.round());
        }
        final years = m.years;
        return years != null ? l.orderMoneyModExperienceYears(years.round()) : l.orderMoneyModExperience;
      case 'seller_premium':
        return l.orderMoneyModSellerPremium;
      case 'client_rating_premium':
        return l.orderMoneyModClientRating;
      case 'sector_experience_premium':
        return l.orderMoneyModSector;
      case 'referral':
        return l.orderMoneyModReferral;
      case 'discount':
        return l.orderMoneyModDiscount;
    }
    return l.orderMoneyModOther;
  }

  static String _componentLabel(AppLocalizations l, PriceComponent c, String own) {
    if (own.isNotEmpty) return own;
    return switch (c.code) {
      'base_price' => l.orderMoneyPartBase,
      'selected_option' => l.orderMoneyPartOption,
      'discount' => l.orderMoneyPartDiscount,
      _ => l.orderMoneyPartOther,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final p = pricing;
    final mods = p.modifiers(lang);
    final commission = p.commission;
    String pct(num? n) => n == null ? '' : ' · ${moneyPercent(n)}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MoneyGroupTitle(text: l.orderMoneyPriceTitle),
        for (var i = 0; i < p.components.length; i++)
          SellerFactRow(
            label:
                '${_componentLabel(l, p.components[i], serverText(context, p.components[i].labelFor(lang)))}'
                '${pct(p.components[i].percent)}',
            // Birinchi qator — o'zi, keyingilari ishorali (backend yig'indisi).
            value: i > 0 || p.components[i].amount < 0
                ? signedSom(p.components[i].amount, lang)
                : formatSom(p.components[i].amount, lang),
          ),
        if (p.base > 0 && p.components.isEmpty) SellerFactRow(label: l.orderMoneyBase, value: formatSom(p.base, lang)),
        if (p.components.isEmpty)
          for (final o in p.options)
            SellerFactRow(
              label:
                  '${serverText(context, o.label)}${o.percent == null ? '' : ' · ${o.percent! > 0 ? '+' : ''}${moneyPercent(o.percent!)}%'}',
              value: signedSom(o.amount, lang),
            ),
        if (mods.isNotEmpty) ...[
          const SizedBox(height: 6),
          MoneyGroupTitle(text: l.orderMoneyFactors, small: true),
          for (final m in mods)
            SellerFactRow(
              label: _modifierLabel(context, l, m),
              value: [
                if (m.effect != null) m.effect!.text,
                if ((m.amount ?? 0) != 0) signedSom(m.amount!, lang),
              ].join(' · '),
            ),
        ],
        if (p.min > 0 && p.max > 0)
          SellerFactRow(label: l.orderMoneyRange, value: '${formatAmount(p.min)} – ${formatSom(p.max, lang)}'),
        if (p.selected > 0) SellerFactRow(label: l.orderMoneySelected, value: formatSom(p.selected, lang)),
        if (p.finalPrice > 0)
          SellerFactRow(label: l.orderMoneyFinal, value: formatSom(p.finalPrice, lang), emphasize: true),
        if (p.capped) MoneyNote(text: l.orderMoneyCapped),
        if (p.historical) MoneyNote(text: l.orderMoneyHistorical),
        if (commission != null) ...[
          const SizedBox(height: 12),
          MoneyGroupTitle(text: l.orderMoneyYours),
          SellerFactRow(
            label: commission.percent == null
                ? l.orderMoneyCommission
                : l.orderMoneyCommissionPct(moneyPercent(commission.percent!)),
            value: commission.platform > 0 ? '−${formatSom(commission.platform, lang)}' : formatSom(0, lang),
          ),
          if (commission.net > 0)
            SellerFactRow(label: l.orderMoneyNet, value: formatSom(commission.net, lang), emphasize: true),
        ],
      ],
    );
  }
}

/// «Sizning to'lovlaringiz»: buyurtma puli (`GET …/financials`) bo'yicha.
/// Yuklanayotganda — skelet; xato — shu yerda "Qayta urinish" (sahifa
/// buzilmaydi); reja ham qator ham yo'q — chizilmaydi.
class OrderPayoutsView extends ConsumerWidget {
  const OrderPayoutsView({super.key, required this.order});

  final SellerOrder order;

  /// Buyurtma puli so'raladimi: to'lov qilingan (yoki qaytarilgan) yoki ish
  /// kutish bosqichidan o'tgan. To'lovdan oldin — so'rov yo'q.
  static bool wanted(SellerOrder o) =>
      const {'paid', 'refunded', 'refund_pending'}.contains(o.paymentStatus) || marketPhaseOf(o) != MarketPhase.pending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(orderFinancialsProvider(order.id));
    if (value.isLoading && !value.hasValue) {
      return const Padding(
        padding: EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Skeleton(height: 14, width: 160),
            SizedBox(height: 12),
            Skeleton(height: 14),
            SizedBox(height: 10),
          ],
        ),
      );
    }
    if (value.hasError && !value.hasValue) {
      return MoneyRetry(
        title: l.orderMoneyPayoutsTitle,
        text: l.orderMoneyLoadError,
        onRetry: () => ref.invalidate(orderFinancialsProvider(order.id)),
      );
    }
    final f = value.value;
    if (f == null) return const SizedBox.shrink();
    if (f.sectioned) return _sectioned(context, ref, l, f);
    // Bandlar noma'lum (yuklanmagan) — "avtomatik ishga tushmaydi" taxmin qilinmaydi.
    final items = ref.watch(orderChecklistProvider(order.id).select((v) => v.value?.items));
    final steps = planSteps(f, items: items);
    final payments = _payments(f);
    final settle = _settlementText(l, f.settlement);
    if (steps.isEmpty && payments.isEmpty && settle.isEmpty) return const SizedBox.shrink();
    final noPlan = f.plan.isEmpty && steps.isNotEmpty;
    final manual = steps.any((s) => s.state == PlanState.manual);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (steps.isNotEmpty) ...[
            MoneyGroupTitle(text: l.orderMoneyPayoutsTitle),
            for (final s in steps) PayoutStepRow(step: s, settlement: f.settlement),
            if (manual) MoneyNote(text: l.orderMoneyManualNote),
            if (noPlan) MoneyNote(text: l.orderMoneyNoPlan),
          ],
          if (settle.isNotEmpty) SellerFactRow(label: l.orderMoneySettlement, value: settle),
          if (payments.isNotEmpty) ...[
            const SizedBox(height: 12),
            MoneyGroupTitle(text: l.orderMoneyPayments),
            for (final p in payments) _PaymentRowView(row: p),
          ],
        ],
      ),
    );
  }

  /// Yangi jadval (2026-12-03 MD §1.4): to'lov daftari — qabul (40 %) va har nazorat bo'limi, summa va holat
  /// backenddan. Bo'lim nomi va qachon to'lanishi — nazorat ro'yxatidagi bo'limdan.
  Widget _sectioned(BuildContext context, WidgetRef ref, AppLocalizations l, OrderFinancials f) {
    final sections = ref.watch(orderChecklistProvider(order.id).select((v) => v.value?.sections)) ?? const [];
    final payments = _payments(f);
    final rows = [...f.ledger.where((r) => r.acceptance), ...f.ledger.where((r) => !r.acceptance)];
    if (rows.isEmpty && payments.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rows.isNotEmpty) ...[
            MoneyGroupTitle(text: l.orderMoneyPayoutsTitle),
            for (final (i, r) in rows.indexed)
              LedgerRowView(
                // Kalit noyob: bir bo'lim ikki marta kelsa ham (backend xatosi) daraxt buzilmaydi.
                key: ValueKey(_ledgerKey(rows, i)),
                row: r,
                section: sections.where((s) => s.key == r.key && !r.acceptance).firstOrNull,
              ),
          ],
          if (payments.isNotEmpty) ...[
            const SizedBox(height: 12),
            MoneyGroupTitle(text: l.orderMoneyPayments),
            for (final p in payments) _PaymentRowView(row: p),
          ],
        ],
      ),
    );
  }

  /// Mijoz to'lovlari — bittagina to'langan qator (summa va qalqon yuqorida
  /// bor) takrorlanmaydi.
  List<PaymentRow> _payments(OrderFinancials f) {
    final rows = f.payments;
    if (rows.length == 1 && rows.first.status == 'paid') return const [];
    return rows;
  }

  /// Hisob-kitob holati (ushlab turilgani — yakuniy qatorda aytiladi).
  static String _settlementText(AppLocalizations l, Settlement s) => switch (s.status) {
    'released' => l.orderMoneySettleReleased,
    'settled' => l.orderMoneySettleSettled,
    'refunded' => l.orderMoneySettleRefunded,
    'refund_required' => l.orderMoneySettleRefundRequired,
    'ready_for_release' => l.orderMoneySettleReady,
    _ => '',
  };
}

/// "Sizning to'lovlaringiz" qatori: holat belgisi, "Birinchi bosqich · 30%"
/// va summa (yo'q bo'lsa — "Rejalashtirilgan"), ostida holat (to'langan
/// sanasi bilan) va (qator hali yo'q bo'lsa) nimani kutayotgani.
class PayoutStepRow extends StatelessWidget {
  const PayoutStepRow({super.key, required this.step, required this.settlement});

  final PlanStep step;
  final Settlement settlement;

  static String stageName(AppLocalizations l, PayoutStage s) => switch (s) {
    PayoutStage.accept => l.orderMoneyStageAccept,
    PayoutStage.checklist => l.orderMoneyStageChecklist,
    PayoutStage.completion => l.orderMoneyStageCompletion,
    PayoutStage.other => l.orderMoneyStageOther,
  };

  static String _when(AppLocalizations l, PayoutStage s) => switch (s) {
    PayoutStage.accept => l.orderMoneyWhenAccept,
    PayoutStage.checklist => l.orderMoneyWhenChecklist,
    PayoutStage.completion => l.orderMoneyWhenCompletion,
    PayoutStage.other => '',
  };

  /// Ushlab turish sababi va "taxminan … dan keyin".
  static String holdText(AppLocalizations l, Settlement s) {
    final why = s.rework ? l.orderMoneyHeldRework : (s.complaint ? l.orderMoneyHeldComplaint : l.orderMoneyHeldWindow);
    final after = s.releaseAfter != null && s.status == 'held'
        ? l.orderMoneyReleaseAfter(formatDateTime(s.releaseAfter))
        : '';
    return after.isEmpty ? why : '$why $after.';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final s = step;
    final p = s.payout;
    final (IconData icon, Color color) = switch (s.state) {
      PlanState.paid => (AppIcons.successFill, blue),
      PlanState.sending => (AppIcons.coins, blue),
      PlanState.due => (AppIcons.hourglass, blue),
      PlanState.issue => (AppIcons.warning, cs.error),
      PlanState.held => (AppIcons.lock, cs.onSurfaceVariant),
      PlanState.waiting => (AppIcons.hourglassEmpty, cs.onSurfaceVariant),
      PlanState.manual => (AppIcons.remove, cs.onSurfaceVariant),
    };
    final status = p != null
        ? switch (p.status) {
            PayoutStatus.paid =>
              p.paidAt != null ? l.orderMoneyStatusPaidAt(formatDateTime(p.paidAt)) : l.orderMoneyStatusPaid,
            PayoutStatus.processing => l.orderMoneyStatusProcessing,
            PayoutStatus.due => l.orderMoneyStatusDue,
            PayoutStatus.failed => l.orderMoneyStatusFailed,
            PayoutStatus.recovery => l.orderMoneyStatusRecovery,
            PayoutStatus.review => l.orderMoneyStatusReview,
            PayoutStatus.held => l.orderMoneyStatusHeld,
            PayoutStatus.other => l.orderMoneyStatusOther,
          }
        : switch (s.state) {
            PlanState.manual => l.orderMoneyPlanManual,
            PlanState.held => l.orderMoneyPlanHeld,
            _ => l.orderMoneyPlanWaiting,
          };
    final held = s.state == PlanState.held && s.stage == PayoutStage.completion && settlement.held;
    final when = p == null && s.state != PlanState.held ? _when(l, s.stage) : '';
    final statusColor = switch (s.state) {
      PlanState.issue => cs.error,
      PlanState.paid || PlanState.sending || PlanState.due => blue,
      _ => cs.onSurfaceVariant,
    };
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: TintedGlyph(icon: icon, size: 20, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MoneySides(
                  left: l.orderMoneyStagePct(stageName(l, s.stage), moneyPercent(s.percent)),
                  right: p != null ? formatSom(p.amount, lang) : l.orderMoneyPlanned,
                  rightMuted: p == null,
                ),
                const SizedBox(height: 2),
                FitText(
                  status,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
                if (held) ...[const SizedBox(height: 2), FitText(holdText(l, settlement), style: muted!)],
                if (when.isNotEmpty) ...[const SizedBox(height: 2), FitText(when, style: muted!)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// To'lov daftari qatori (yangi jadval): holat belgisi, "Qabul qilinganda · 40%" yoki "1-bosqich · 30%" va
/// to'lanadigan summa, ostida holat (yuborilgan sanasi bilan) yoki qachon to'lanishi, komissiya bo'lsa — yalpi va
/// komissiya.
class LedgerRowView extends StatelessWidget {
  const LedgerRowView({super.key, required this.row, this.section});

  final LedgerRow row;
  final PayoutSection? section;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final r = row;
    // To'lash tartibi bo'limdan yoki qatorning o'zidan; ikkalasi ham noma'lum bo'lsa (nazorat ro'yxati hali
    // yuklanmagan) — "qachon" yozilmaydi: taxmin noto'g'ri vaqt aytardi.
    final delayed = section?.delayed ?? r.delayed;
    final name = r.acceptance
        ? l.orderMoneyStageAccept
        : r.title.isNotEmpty
        ? serverText(context, r.title)
        : section != null && section!.title.isNotEmpty
        ? serverText(context, section!.title)
        : l.orderMoneySectionUntitled;
    final pct = r.percent ?? section?.percent;
    final (IconData icon, Color color) = switch (r.status) {
      LedgerStatus.released => (AppIcons.successFill, blue),
      LedgerStatus.releasable => (AppIcons.coins, blue),
      LedgerStatus.held => (AppIcons.lock, cs.onSurfaceVariant),
      LedgerStatus.cancelled => (AppIcons.remove, cs.onSurfaceVariant),
      LedgerStatus.scheduled || LedgerStatus.other => (AppIcons.hourglassEmpty, cs.onSurfaceVariant),
    };
    final status = switch (r.status) {
      LedgerStatus.released =>
        r.releaseAt != null ? l.orderMoneySectionReleasedAt(formatDateTime(r.releaseAt)) : l.orderMoneySectionReleased,
      LedgerStatus.releasable => l.orderMoneySectionSending,
      LedgerStatus.held => l.orderMoneySectionHeld,
      LedgerStatus.cancelled => l.orderMoneySectionCancelled,
      LedgerStatus.scheduled || LedgerStatus.other => l.orderMoneyPlanWaiting,
    };
    final share = l.orderMoneyShare(moneyPercent(pct ?? 0));
    final when = r.status != LedgerStatus.scheduled && r.status != LedgerStatus.other
        ? ''
        : r.acceptance
        ? l.orderMoneyWhenAccept
        : delayed == null
        ? ''
        : delayed
        ? l.orderMoneySectionWhenDelayed(share)
        : l.orderMoneySectionWhenDone(share);
    final statusColor = switch (r.status) {
      LedgerStatus.released || LedgerStatus.releasable => blue,
      _ => cs.onSurfaceVariant,
    };
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: TintedGlyph(icon: icon, size: 20, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MoneySides(
                  left: pct == null ? name : l.orderMoneyStagePct(name, moneyPercent(pct)),
                  right: r.payable > 0 ? formatSom(r.payable, lang) : l.orderMoneyPlanned,
                  rightMuted: r.payable <= 0,
                ),
                const SizedBox(height: 2),
                Text(
                  status,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
                if (r.commission > 0 && r.gross > 0) ...[
                  const SizedBox(height: 2),
                  Text(l.orderMoneyLedgerGross(formatSom(r.gross, lang), formatSom(r.commission, lang)), style: muted),
                ],
                if (when.isNotEmpty) ...[const SizedBox(height: 2), Text(when, style: muted)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mijoz to'lovi qatori: "To'lov" / "Qo'shimcha to'lov", summa va holati.
class _PaymentRowView extends StatelessWidget {
  const _PaymentRowView({required this.row});

  final PaymentRow row;

  static String _status(AppLocalizations l, String s) {
    if (const {'paid', 'succeeded', 'success', 'completed', 'captured', 'confirmed'}.contains(s)) {
      return l.orderMoneyPayPaid;
    }
    if (const {'pending', 'created', 'processing', 'requires_action', 'awaiting', 'waiting'}.contains(s)) {
      return l.orderMoneyPayPending;
    }
    return switch (s) {
      'failed' => l.orderMoneyPayFailed,
      'cancelled' || 'reversed' => l.orderMoneyPayCancelled,
      'refunded' => l.orderMoneyPayRefunded,
      'partially_refunded' => l.orderMoneyPayPartlyRefunded,
      'expired' => l.orderMoneyPayExpired,
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final extra = row.stage.contains('supplement') || row.stage.contains('additional');
    final status = _status(l, row.status);
    return SellerFactRow(
      label: extra ? l.orderMoneyPaySupplemental : l.orderMoneyPayment,
      value: [formatSom(row.amount, lang), if (status.isNotEmpty) status].join(' · '),
    );
  }
}

/// Bo'lim sarlavhasi (kapsula ichida).
class MoneyGroupTitle extends StatelessWidget {
  const MoneyGroupTitle({super.key, required this.text, this.small = false});

  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 2),
      child: Semantics(
        header: true,
        child: FitText(
          text,
          style: (small ? theme.textTheme.labelMedium : theme.textTheme.titleSmall)!.copyWith(
            fontWeight: FontWeight.w700,
            color: small ? theme.colorScheme.onSurfaceVariant : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Kichik izoh (ⓘ belgisi bilan, kulrang).
class MoneyNote extends StatelessWidget {
  const MoneyNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: TintedGlyph(icon: AppIcons.info, size: 16, color: cs.onSurfaceVariant),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FitText(text, style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35)),
          ),
        ],
      ),
    );
  }
}

/// Xato qatori va "Qayta urinish" (≥ 48 pt) — faqat shu bo'lim ichida.
class MoneyRetry extends StatelessWidget {
  const MoneyRetry({super.key, required this.text, required this.onRetry, this.title = ''});

  final String title;
  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty) MoneyGroupTitle(text: title),
          FitText(text, style: theme.textTheme.bodySmall!.copyWith(color: cs.error, height: 1.35)),
          TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: onRetry,
            icon: const Icon(AppIcons.refresh, size: 18),
            label: Text(l.commonRetry),
          ),
        ],
      ),
    );
  }
}

/// Chapda nom, o'ngda qiymat — bir qatorga sig'sa yonma-yon, aks holda
/// ustma-ust (hech narsa kesilmaydi).
class MoneySides extends StatelessWidget {
  const MoneySides({super.key, required this.left, required this.right, this.rightMuted = false});

  final String left;
  final String right;
  final bool rightMuted;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final a = theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, height: 1.35);
    final b = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: rightMuted ? FontWeight.w500 : FontWeight.w700,
      color: rightMuted ? cs.onSurfaceVariant : cs.onSurface,
      height: 1.35,
    );
    return LayoutBuilder(
      builder: (context, c) {
        final scaler = MediaQuery.textScalerOf(context);
        final direction = Directionality.of(context);
        double width(String s, TextStyle? st) {
          final p = TextPainter(
            text: TextSpan(text: s, style: st),
            textDirection: direction,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final w = p.width;
          p.dispose();
          return w;
        }

        if (width(left, a) + _gap + width(right, b) > c.maxWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FitText(left, style: a!),
              const SizedBox(height: 2),
              FitText(right, style: b!),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(left, style: a)),
            const SizedBox(width: _gap),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: math.max(0, c.maxWidth - _gap)),
              child: Text(right, textAlign: TextAlign.end, style: b),
            ),
          ],
        );
      },
    );
  }
}

/// Daftar qatorining kaliti: `ledger-acceptance` / `ledger-<bo'lim>`; takrorlansa — `…-2`, `…-3`.
String _ledgerKey(List<LedgerRow> rows, int i) {
  String base(LedgerRow r) => 'ledger-${r.acceptance ? 'acceptance' : r.key}';
  final b = base(rows[i]);
  final before = rows.take(i).where((r) => base(r) == b).length;
  return before == 0 ? b : '$b-${before + 1}';
}

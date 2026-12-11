import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

import 'package:tezkor_himoya_app/features/seller/logic/work/pay_stages.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/order_money_section.dart';

/// Nazorat ro'yxatining bitta to'lov bosqichi (advokat): "Birinchi bosqich ·
/// 30%" (hamma band bajarilgach yoki sabab bilan o'tkazilgach to'lanadi)
/// yoki "Yakuniy · 40%" (buyurtma yakunlanib, mijozning 15 daqiqalik oynasi
/// yopilgach). Boshida — nom, izoh va pul holati (rangli chip emas: belgi va
/// matn — ko'k, kulrang, muammoda qizil), bosqich chizig'i va soni, nima
/// qolgani; ostida bandlar ([children]); bosqichga yetilganda — holat qatori
/// ([StateBar]): to'lov qayd etiladi / yuborilmoqda / hisobingizda /
/// kechikmoqda / ushlab turilgan.
///
/// [celebrate] — birinchi bosqich hozirgina, advokat ko'z oldida bajarildi:
/// holat qatori bir marta yumshoq kattalashib chiqadi ("Harakatni
/// kamaytirish"da — darhol). Summa — faqat backend qatoridan (bo'lmasa
/// foizning o'zi).
///
/// Web: `components/marketplace/order/ChecklistStageGroup.tsx`.
class ChecklistStageGroup extends StatelessWidget {
  const ChecklistStageGroup({super.key, required this.group, required this.children, this.celebrate = false});

  final StageGroup group;
  final List<Widget> children;
  final bool celebrate;

  /// Pul holati matni.
  static String badge(AppLocalizations l, StageGroup g) => switch (g.state) {
    StageState.open => g.first ? l.orderMoneyBadgeOpenFirst : l.orderMoneyBadgeOpenFinal,
    StageState.recording => l.orderMoneyBadgeRecording,
    StageState.sending => l.orderMoneyBadgeSending,
    StageState.paid => l.orderMoneyBadgePaid,
    StageState.issue => l.orderMoneyBadgeIssue,
    StageState.held => l.orderMoneyBadgeHeld,
  };

  /// Ulush: "30%" yoki backend summasi bilan "30% (165 750 so'm)".
  static String share(AppLocalizations l, StageGroup g, String lang) {
    final amount = g.amount;
    final pct = moneyPercent(g.percent);
    return amount == null ? l.orderMoneyShare(pct) : l.orderMoneyShareWith(pct, formatSom(amount, lang));
  }

  /// Bosqichga yetilgandagi holat qatori: sarlavha va izoh.
  static (String, String) cheer(AppLocalizations l, StageGroup g, String lang) {
    final s = share(l, g, lang);
    final pct = moneyPercent(g.percent);
    final stageDone = g.first ? l.orderMoneyCheerStageDone(pct) : l.orderMoneyCheerFinalDone;
    return switch (g.state) {
      StageState.sending => (
        l.orderMoneyCheerSending(s),
        g.first ? l.orderMoneyCheerSendingText : l.orderMoneyCheerFinalSendingText,
      ),
      StageState.paid => (
        l.orderMoneyCheerPaid(s),
        g.first ? l.orderMoneyCheerPaidText : l.orderMoneyCheerFinalPaidText,
      ),
      StageState.issue => (g.first ? stageDone : l.orderMoneyCheerFinalIssue, l.orderMoneyCheerIssueText),
      StageState.held => (
        g.first ? stageDone : l.orderMoneyCheerFinalHeld,
        g.first ? l.orderMoneyCheerHeldText : l.orderMoneyCheerFinalHeldText,
      ),
      StageState.recording || StageState.open => (stageDone, l.orderMoneyCheerRecordingText),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final g = group;
    final pct = moneyPercent(g.percent);
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final (IconData stateIcon, Color stateColor) = switch (g.state) {
      StageState.paid || StageState.sending => (AppIcons.coins, blue),
      StageState.recording => (AppIcons.successFill, blue),
      StageState.issue => (AppIcons.warning, cs.error),
      StageState.held => (AppIcons.lock, cs.onSurfaceVariant),
      StageState.open => (AppIcons.hourglass, cs.onSurfaceVariant),
    };
    final progress = g.total == 0 ? 0.0 : (g.done / g.total).clamp(0, 1).toDouble();
    final hints = [
      if (g.first && !g.reached && g.left > 0) l.orderMoneyGroupTodo(g.left, share(l, g, lang)),
      if (!g.first && !g.reached) l.orderMoneyGroupFinalWhen(share(l, g, lang)),
      if (g.unstaged > 0) l.orderMoneyGroupUnstaged(g.unstaged),
    ];
    final (cheerTitle, cheerText) = cheer(l, g, lang);
    Widget? reached;
    if (g.reached) {
      reached = StateBar(
        // Tabrik paytida — kubok (bir marta), keyin holat belgisi.
        icon: celebrate && g.state != StageState.issue && g.state != StageState.held ? AppIcons.trophy : stateIcon,
        title: cheerTitle,
        text: cheerText,
        tone: switch (g.state) {
          StageState.issue => StateBarTone.danger,
          StageState.held => StateBarTone.neutral,
          _ => StateBarTone.info,
        },
      );
      if (celebrate) reached = _Celebrate(child: reached);
    }
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: TintedGlyph(icon: g.first ? AppIcons.coins : AppIcons.wallet, size: 22, color: blue),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: FitText(
                        g.first ? l.orderMoneyGroupFirst(pct) : l.orderMoneyGroupFinal(pct),
                        style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700, height: 1.3),
                      ),
                    ),
                    // Qachon to'lanishi — pastdagi bitta izohda (har bosqichda
                    // takrorlanuvchi tavsif qatori yo'q, tekshiruv 2026-11-23).
                    const SizedBox(height: 4),
                    // Pul holati — rangli chip emas: belgi va matn.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: TintedGlyph(icon: stateIcon, size: 14, color: stateColor),
                        ),
                        const SizedBox(width: 6),
                        // 2026-11-27 (A4): holat — izoh darajasida (sarlavhadan yengil), rangi o'zida.
                        Expanded(
                          child: FitText(
                            badge(l, g),
                            style: theme.textTheme.bodySmall!.copyWith(color: stateColor, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: motionDurationOf(context, const Duration(milliseconds: 700)),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 6,
                color: cs.primary,
                backgroundColor: cs.onSurface.withValues(alpha: 0.08),
              ),
            ),
          ),
          const SizedBox(height: 6),
          FitText(
            [
              l.sellerWorkChecklistProgress(g.done, g.total),
              if (g.skipped > 0) l.orderMoneyGroupSkipped(g.skipped),
            ].join(' · '),
            style: muted!,
          ),
          for (final h in hints) MoneyNote(text: h),
          const SizedBox(height: 4),
          ...children,
          if (reached != null) ...[const SizedBox(height: 10), reached],
        ],
      ),
    );
  }
}

/// Bir martalik tabrik: holat qatori yumshoq kattalashib, ko'rinib chiqadi.
/// Animatsiya tugagach kadr so'ralmaydi; "Harakatni kamaytirish"da darhol.
class _Celebrate extends StatelessWidget {
  const _Celebrate({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = motionDurationOf(context, const Duration(milliseconds: 650));
    if (duration == Duration.zero) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1).toDouble(),
        child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
      ),
      child: child,
    );
  }
}

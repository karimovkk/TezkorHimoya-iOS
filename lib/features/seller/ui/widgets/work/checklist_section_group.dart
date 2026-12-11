import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

import 'package:tezkor_himoya_app/features/seller/logic/work/section_groups.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/order_money_section.dart';

/// Nazorat ro'yxatining bitta bo'limi (yangi jadval, 2026-12-03 MD §1): boshida bo'lim nomi va ulushi
/// ("1-bosqich · 30%"), pul holati (belgi va matn, rangli chip emas), bajarilish chizig'i va soni, qachon
/// to'lanishi; ostida bandlar ([children]). Bo'limi aytilmagan bandlar — sarlavha "Boshqa bandlar", pulsiz.
/// Summa — faqat backenddan (daftar yoki kutilayotgan to'lov), bo'lmasa foizning o'zi.
class ChecklistSectionGroup extends StatelessWidget {
  const ChecklistSectionGroup({super.key, required this.group, required this.children, this.celebrate = false});

  final SectionGroup group;
  final List<Widget> children;

  /// Bo'lim hozirgina bajarildi: holat qatori bir marta yumshoq kattalashib chiqadi.
  final bool celebrate;

  /// Ulush: "30%" yoki summa bilan "30% (300 000 so'm)".
  static String share(AppLocalizations l, SectionGroup g, String lang) {
    final pct = moneyPercent(g.section?.percent ?? 0);
    final amount = g.amount;
    return amount == null || amount <= 0 ? l.orderMoneyShare(pct) : l.orderMoneyShareWith(pct, formatSom(amount, lang));
  }

  /// Pul holati matni.
  static String status(AppLocalizations l, SectionGroup g) => switch (g.state) {
    SectionState.released =>
      g.row?.releaseAt != null
          ? l.orderMoneySectionReleasedAt(formatDateTime(g.row!.releaseAt))
          : l.orderMoneySectionReleased,
    SectionState.sending => l.orderMoneySectionSending,
    SectionState.held => l.orderMoneySectionHeld,
    SectionState.cancelled => l.orderMoneySectionCancelled,
    SectionState.open => g.delayed ? l.orderMoneyBadgeOpenFinal : l.orderMoneySectionOpen,
  };

  /// Bo'lim nomi ("1-bosqich · 30%").
  static String title(BuildContext context, AppLocalizations l, SectionGroup g) {
    final s = g.section;
    if (s == null) return l.orderMoneySectionLoose;
    final name = s.title.isNotEmpty ? serverText(context, s.title) : l.orderMoneySectionUntitled;
    return l.orderMoneySectionTitle(name, moneyPercent(s.percent));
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
    final money = g.section != null;
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final (IconData stateIcon, Color stateColor) = switch (g.state) {
      SectionState.released => (AppIcons.successFill, blue),
      SectionState.sending => (AppIcons.coins, blue),
      SectionState.held => (AppIcons.lock, cs.onSurfaceVariant),
      SectionState.cancelled => (AppIcons.remove, cs.onSurfaceVariant),
      SectionState.open => (AppIcons.hourglass, cs.onSurfaceVariant),
    };
    final progress = g.total == 0 ? 0.0 : (g.done / g.total).clamp(0, 1).toDouble();
    final hint = !money || g.reached
        ? ''
        : g.delayed
        ? l.orderMoneySectionWhenDelayed(share(l, g, lang))
        : g.left > 0
        ? l.orderMoneySectionTodo(g.left, share(l, g, lang))
        : l.orderMoneySectionWhenDone(share(l, g, lang));
    Widget statusLine = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: TintedGlyph(icon: stateIcon, size: 14, color: stateColor),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            [status(l, g), if (g.reached && g.amount != null && g.amount! > 0) formatSom(g.amount!, lang)].join(' · '),
            style: muted.copyWith(color: stateColor, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
    if (celebrate) statusLine = _Pop(child: statusLine);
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
                // Hamma bo'lim boshida bitta belgi (bir xil narsa); holat — ostidagi qatorda.
                child: TintedGlyph(icon: AppIcons.checklist, size: 22, color: blue),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: FitText(
                        title(context, l, g),
                        style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700, height: 1.3),
                      ),
                    ),
                    if (money) ...[const SizedBox(height: 4), statusLine],
                  ],
                ),
              ),
            ],
          ),
          if (g.total > 0) ...[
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
              style: muted,
            ),
          ],
          if (hint.isNotEmpty) MoneyNote(text: hint),
          const SizedBox(height: 4),
          ...children,
        ],
      ),
    );
  }
}

/// Bir martalik yumshoq kattalashish ("Harakatni kamaytirish"da — darhol). Tugagach kadr so'ralmaydi.
class _Pop extends StatelessWidget {
  const _Pop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.92, end: 1),
    duration: motionDurationOf(context, const Duration(milliseconds: 420)),
    curve: Curves.easeOutBack,
    builder: (context, v, c) => Transform.scale(scale: v, alignment: AlignmentDirectional.centerStart, child: c),
    child: child,
  );
}

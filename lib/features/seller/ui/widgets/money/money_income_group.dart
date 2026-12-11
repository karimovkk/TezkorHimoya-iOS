import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/cabinet_finance.dart';
import 'package:tezkor_himoya_app/features/seller/logic/payouts/seller_balance.dart';

/// "Daromad" ("Hisob-kitob" sahifasi, 2026-11-21): kabinet moliyasining
/// qolgan summalari — bugungi daromad, shu oy tushumi va Tezkor Himoya orqali
/// daromad (davri bilan: "Butun davr" / "Shu oy" / "Bugun"; noma'lum davr —
/// yozuvsiz). To'lanishi kutilayotgan pul — sahifa tepasidagi kartada.
///
/// Menyu guruhi uslubi (oq karta, qatorlar orasida ingichka chiziq): fonsiz
/// glif, nom, o'ngda summa (Onest). Faqat o'qish — bosilmaydi. Backend
/// moliyani bermagan ([finance] null) — summalar o'rnida "—". Joy yetmasa
/// (tor ekran, katta matn) summa nom ostiga tushadi; hech narsa kesilmaydi.
class MoneyIncomeGroup extends StatelessWidget {
  const MoneyIncomeGroup({super.key, required this.finance});

  /// [sellerFinanceOf]; null — backend bermagan.
  final CabinetFinance? finance;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final f = finance;
    String money(int Function(CabinetFinance) of) => f == null ? '—' : formatSom(of(f), lang);
    final period = switch (SellerMoneyPeriod.of(f?.viaLexgoPeriod ?? '')) {
      SellerMoneyPeriod.allTime => l.sellerMoneyPeriodAllTime,
      SellerMoneyPeriod.month => l.sellerMoneyPeriodMonth,
      SellerMoneyPeriod.today => l.sellerMoneyPeriodToday,
      SellerMoneyPeriod.unknown => '',
    };
    final divider = Divider(height: 1, thickness: 1, indent: 68, color: cs.outlineVariant.withValues(alpha: 0.6));
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AmountRow(icon: AppIcons.calendar, label: l.sellerMoneyToday, value: money((f) => f.today)),
          divider,
          _AmountRow(icon: AppIcons.coins, label: l.sellerMoneyMonth, value: money((f) => f.month)),
          divider,
          _AmountRow(
            icon: AppIcons.trendingUp,
            label: l.sellerMoneyViaLexgo,
            note: period,
            value: money((f) => f.viaLexgo),
          ),
        ],
      ),
    );
  }
}

/// «To'lovlar holati» (yangi to'lov jadvali, 2026-12-03 MD §1.4): o'tkazishga yuborilgan, kutilayotgan, ushlab
/// turilgan va muallif ulushi — `GET /marketplace/me/stats` yig'masidan. Backend bermagan qator chizilmaydi.
class MoneyPayoutStateGroup extends StatelessWidget {
  const MoneyPayoutStateGroup({
    super.key,
    this.released,
    this.pending,
    this.held,
    this.authorReleased,
    this.authorPending,
  });

  final int? released;
  final int? pending;
  final int? held;
  final int? authorReleased;
  final int? authorPending;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final rows = [
      if (released != null)
        _AmountRow(icon: AppIcons.sealCheckFill, label: l.sellerMoneyReleased, value: formatSom(released!, lang)),
      if (pending != null)
        _AmountRow(icon: AppIcons.hourglass, label: l.sellerMoneyPending, value: formatSom(pending!, lang)),
      if (held != null && held! > 0)
        _AmountRow(icon: AppIcons.lock, label: l.sellerMoneyHeld, value: formatSom(held!, lang)),
      if ((authorReleased ?? 0) > 0 || (authorPending ?? 0) > 0)
        _AmountRow(
          icon: AppIcons.lightbulb,
          label: l.sellerMoneyAuthor,
          note: (authorPending ?? 0) > 0 ? l.sellerMoneyAuthorPending(formatSom(authorPending!, lang)) : '',
          value: formatSom(authorReleased ?? 0, lang),
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    final divider = Divider(height: 1, thickness: 1, indent: 68, color: cs.outlineVariant.withValues(alpha: 0.6));
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[if (i > 0) divider, rows[i]],
        ],
      ),
    );
  }
}

/// Qator: glif, nom (va izoh), o'ngda summa — sig'masa summa nom ostida.
class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.icon, required this.label, required this.value, this.note = ''});

  final IconData icon;
  final String label;
  final String value;
  final String note;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final labelStyle = theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w500, color: cs.onSurface);
    final noteStyle = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant);
    final valueStyle = TextStyle(
      fontFamily: AppText.display,
      fontSize: 16,
      height: 1.3,
      fontWeight: FontWeight.w700,
      color: cs.onSurface,
    );
    // Summa bo'linmaydi (guruhlar orasida bo'linmas bo'shliq).
    final amount = value.replaceAll(' ', '\u00A0');
    final labelCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FitText(label, style: labelStyle, minScale: 0.8),
        if (note.isNotEmpty) ...[const SizedBox(height: 2), FitText(note, style: noteStyle, minScale: 0.8)],
      ],
    );
    return Semantics(
      container: true,
      // "—" (summa noma'lum) o'qilmaydi — sahifa tepasidagi karta sababini aytadi.
      label: [label, if (note.isNotEmpty) note, if (value != '—') value].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            IconTile(icon: icon, size: 38),
            const SizedBox(width: 14),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) {
                  final scaler = MediaQuery.textScalerOf(context);
                  final direction = Directionality.of(context);
                  final p = TextPainter(textDirection: direction, textScaler: scaler, maxLines: 1)
                    ..text = TextSpan(text: amount, style: valueStyle)
                    ..layout();
                  final valueW = p.width;
                  p
                    ..maxLines = null
                    ..text = TextSpan(text: label, style: labelStyle)
                    ..layout();
                  final labelWord = p.minIntrinsicWidth;
                  p.dispose();
                  final side = valueW <= c.maxWidth * 0.55 && labelWord + _gap + valueW <= c.maxWidth;
                  final valueText = Text(amount, style: valueStyle, maxLines: 1, softWrap: false);
                  if (side) {
                    return Row(
                      children: [
                        Expanded(child: labelCol),
                        const SizedBox(width: _gap),
                        valueText,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      labelCol,
                      const SizedBox(height: 4),
                      FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: valueText),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

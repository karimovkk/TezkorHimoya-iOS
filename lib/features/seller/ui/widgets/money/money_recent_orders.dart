import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';

import 'package:tezkor_himoya_app/features/seller/logic/payouts/money_orders.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/inline_error.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/seller_home_header.dart';

/// "So'nggi buyurtmalar" ("Hisob-kitob" sahifasi; web `MoneyCard`): narxi bor
/// buyurtmalarning TO'LIQ ro'yxati ([sellerMoneyLedgerProvider] —
/// "Natijalarim" bilan bitta manba), oylar bo'yicha ("NOYABR 2026" va o'sha
/// oyning kartasi). Avval eng yangi [moneyCollapsedRows] tasi, ostida "Yana
/// N ta" — hammasi, "Yig'ish" — yana beshta. Ro'yxat to'liq o'qilmagan bo'lsa
/// ("500+") — oxirida izoh.
///
/// Har qator: xizmat nomi (2 qatorgacha, "…" yo'q), "ISH #raqam", sana va
/// mijoz to'lovi holati ("Mijoz to'lagan" / "Mijoz to'lovi kutilmoqda" —
/// kulrang, rangli chip yo'q), o'ngda summa. Summa — buyurtmaning to'liq
/// narxi (advokat ulushi emas — sarlavha ostida aytilgan). Bosilsa —
/// buyurtma sahifasi. "Yechib olish mumkin" (`payable`) ko'rsatilmaydi —
/// backend ma'nosini tasdiqlamaguncha.
///
/// Sahifa ro'yxatining bo'lagi — **sliver** (`SliverList`): oy kartalari
/// faqat ekranga yaqinlashganda quriladi (uzun ro'yxatda ham sahifa
/// qotmaydi). Yuklanayotganda — skelet, xatoda — "Qayta urinish", bo'sh —
/// tugmasiz qisqa izoh.
class MoneyRecentOrders extends ConsumerStatefulWidget {
  const MoneyRecentOrders({super.key});

  @override
  ConsumerState<MoneyRecentOrders> createState() => _MoneyRecentOrdersState();
}

class _MoneyRecentOrdersState extends ConsumerState<MoneyRecentOrders> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final async = ref.watch(sellerMoneyLedgerProvider);
    final ledger = async.value;
    final rows = ledger?.rows ?? const <MoneyOrder>[];
    final items = <WidgetBuilder>[
      (_) => SellerHomeHeader(title: l.sellerMoneyRecent),
      if (rows.isNotEmpty)
        (_) => Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 10),
          child: Text(
            l.sellerMoneyRecentLead,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
    ];
    if (ledger == null) {
      items.add(
        (_) => async.hasError
            ? AppCard(
                child: InlineError(error: async.error, onRetry: ref.read(sellerMoneyLedgerProvider.notifier).retry),
              )
            : const _OrdersSkeleton(),
      );
    } else if (rows.isEmpty) {
      items.add((_) => const _NoOrders());
    } else {
      final more = rows.length > moneyCollapsedRows;
      final shown = _all || !more ? rows : rows.sublist(0, moneyCollapsedRows);
      for (final (i, m) in moneyMonthsOf(shown).indexed) {
        items.add(
          (_) =>
              _MonthCard(key: ValueKey('money-month-${m.month?.toIso8601String() ?? 'none'}'), month: m, first: i == 0),
        );
      }
      if (more) {
        items.add(
          (_) => _MoreButton(
            label: _all ? l.sellerMoneyLess : l.sellerMoneyMore(rows.length - moneyCollapsedRows),
            expanded: _all,
            onTap: () => setState(() => _all = !_all),
          ),
        );
      }
      if (ledger.capped && (_all || !more)) {
        items.add(
          (_) => Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              l.sellerStatsPageCappedNote(rows.length),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        );
      }
    }
    return SliverList.builder(itemCount: items.length, itemBuilder: (context, i) => items[i](context));
  }
}

/// Bir oy: kichik katta harfli sarlavha ("NOYABR 2026"; sanasizlar —
/// "Sanasi ko'rsatilmagan") va oq karta — qatorlar orasida ingichka chiziq.
class _MonthCard extends StatelessWidget {
  const _MonthCard({super.key, required this.month, required this.first});

  final MoneyMonth month;

  /// Birinchi oy — sarlavha ustida bo'shliq yo'q.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final m = month.month;
    final caption = m == null ? l.sellerMoneyNoDate : formatDatePattern(m, 'LLLL y', l.localeName);
    final divider = Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: cs.outlineVariant.withValues(alpha: 0.6),
    );
    return Padding(
      padding: EdgeInsets.only(top: first ? 0 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Semantics(
              header: true,
              // Oy nomi — oddiy yozuvda, qalin (2026-11-27, dizayn qoidasi 4: kulrang KATTA HARF yo'q).
              child: FitText(
                caption.isEmpty ? caption : caption[0].toUpperCase() + caption.substring(1),
                minScale: 0.7,
                style: theme.textTheme.titleSmall!.copyWith(color: cs.onSurface, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              // Har qator kartaning to'liq enida (tor joyda ustma-ust qator o'rtaga siljimasin).
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, r) in month.rows.indexed) ...[
                  if (i > 0) divider,
                  _OrderRow(key: ValueKey('money-order-${r.order.id}'), row: r),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Yana N ta" / "Yig'ish": o'rtada, ko'k matn va o'q (≥ 48 pt).
class _MoreButton extends StatelessWidget {
  const _MoreButton({required this.label, required this.expanded, required this.onTap});

  final String label;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? cs.onPrimaryContainer : cs.primary;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(
        child: Semantics(
          button: true,
          expanded: expanded,
          label: label,
          excludeSemantics: true,
          child: InkWell(
            key: const ValueKey('money-more'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge?.copyWith(color: blue, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(expanded ? AppIcons.collapse : AppIcons.expand, size: 18, color: blue),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Buyurtma qatori: chapda nom, raqam, sana va holat; o'ngda summa (sig'masa
/// nom ostida). Bosish maydoni — butun qator.
class _OrderRow extends StatelessWidget {
  const _OrderRow({super.key, required this.row});

  final MoneyOrder row;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final o = row.order;
    final title = o.title.isNotEmpty ? serverText(context, o.title) : l.sellerWorkOrderTitle;
    final amount = formatSom(o.price, lang).replaceAll(' ', ' ');
    final state = row.state == MoneyOrderState.paid ? l.sellerMoneyClientPaid : l.sellerMoneyClientWaiting;
    final date = formatDate(o.createdAt);
    // Nuqta sanaga yopishadi — tor joyda yolg'iz "·" qolmaydi.
    final meta = date.isEmpty ? state : '$date · $state';
    final id = o.workId.trim();
    final titleStyle = theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600);
    final muted = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant);
    final amountStyle = TextStyle(
      fontFamily: AppText.display,
      fontSize: 15,
      height: 1.3,
      fontWeight: FontWeight.w700,
      color: cs.onSurface,
    );
    void open() => openRoute(context, Routes.sellerOrder(o.id));

    final idLine = id.isEmpty
        ? null
        : FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '${l.sellerOrdersCase} '),
                  // Raqam — ma'lumot uchun: kulrang, jadval raqamlari (2026-11-27, A1; avval ko'k qalin edi).
                  TextSpan(
                    text: '#$id',
                    style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
                  ),
                ],
              ),
              style: muted.copyWith(fontWeight: FontWeight.w500, letterSpacing: 0.2),
              maxLines: 1,
              softWrap: false,
            ),
          );
    final amountText = Text(amount, style: amountStyle, maxLines: 1, softWrap: false);

    return Semantics(
      button: true,
      label: [title, if (id.isNotEmpty) '${l.sellerOrdersCase} #$id', amount, meta].join(', '),
      onTap: open,
      excludeSemantics: true,
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: LayoutBuilder(
            builder: (context, c) {
              final p =
                  TextPainter(textDirection: Directionality.of(context), textScaler: MediaQuery.textScalerOf(context))
                    ..text = TextSpan(text: amount, style: amountStyle)
                    ..layout();
              final amountW = p.width;
              p
                ..text = TextSpan(text: title, style: titleStyle)
                ..layout();
              final titleWord = p.minIntrinsicWidth;
              p.dispose();
              final side = amountW <= c.maxWidth * 0.45 && titleWord + _gap + amountW <= c.maxWidth;
              final details = <Widget>[
                if (idLine != null) ...[const SizedBox(height: 4), idLine],
                const SizedBox(height: 2),
                FitText(meta, style: muted, minScale: 0.8),
              ];
              if (side) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LineFitText(title, style: titleStyle),
                          ...details,
                        ],
                      ),
                    ),
                    const SizedBox(width: _gap),
                    amountText,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LineFitText(title, style: titleStyle),
                  const SizedBox(height: 4),
                  FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: amountText),
                  ...details,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Buyurtma yo'q: jonli belgi, sarlavha va bir qator izoh (tugmasiz).
class _NoOrders extends StatelessWidget {
  const _NoOrders();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconBadge(icon: AppIcons.receipt, size: 48),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FitText(l.sellerMoneyRecentEmptyTitle, style: theme.textTheme.titleSmall!, minScale: 0.8),
                const SizedBox(height: 2),
                FitText(
                  l.sellerMoneyRecentEmptyText,
                  style: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  minScale: 0.8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Yuklanish: uchta qator shaklida (nom, raqam, holat va o'ngda summa).
class _OrdersSkeleton extends StatelessWidget {
  const _OrdersSkeleton();

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        for (var i = 0; i < 3; i++)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Skeleton(width: 180, height: 15),
                      SizedBox(height: 8),
                      Skeleton(width: 130),
                      SizedBox(height: 6),
                      Skeleton(width: 150),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                Skeleton(width: 84, height: 16),
              ],
            ),
          ),
      ],
    ),
  );
}

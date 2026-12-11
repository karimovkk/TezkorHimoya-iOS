import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/utils/person_name.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/person_avatar.dart';

/// Advokat va yurist ish kartalarining boshi — hamma kartada BITTA tuzilma
/// (2026-11-27, dizayn tahlili A1–A2: avval ko'k qalin raqam kartaning eng
/// kuchli elementi edi, kartalar mijoz ismi uzunligiga qarab 3 xil joylashardi):
///
/// 1. kichik kulrang "ISH #MP-…" (raqam bo'lmasa — [fallback], masalan
///    "Taklif"); [onCopy] berilsa — bosilsa nusxalanadi (≥ 48 pt, belgi bilan);
/// 2. [title] — xizmat nomi (`titleMedium` w700, 2 qatorgacha, "…" yo'q);
/// 3. bitta qator: chapda avatar va mijoz ismi, o'ngda narx (to'q, w700).
///    Ism noma'lum — faqat narx; narx yo'q — [budget] yoki faqat mijoz. Ikkalasi
///    bir qatorga sig'masa (320 pt × katta matn) — narx keyingi qatorga tushadi.
///
/// Mijozning ish kartasi ([CaseHeader]) o'zgarmaydi — bu faqat advokat tomoni.
class SellerCaseHeader extends StatelessWidget {
  const SellerCaseHeader({
    super.key,
    required this.workId,
    required this.price,
    required this.client,
    this.fallback = '',
    this.budget = '',
    this.title = '',
    this.titleWidget,
    this.onCopy,
  });

  final String workId;

  /// So'm; 0 yoki manfiy — narx yo'q.
  final num price;

  /// Mijoz ismi ('' — noma'lum).
  final String client;

  /// Raqam bo'lmasa tepadagi kichik yozuv (ilova matni).
  final String fallback;

  /// Narx o'rnida mijoz byudjeti (server matni).
  final String budget;

  /// Xizmat nomi (allaqachon ilova yozuviga o'girilgan); '' — yo'q (sahifada
  /// nom sarlavhada turadi).
  final String title;

  /// [title] o'rnida tayyor vidjet (masalan, kirill qo'shma so'zni chiziqchadan
  /// bo'luvchi `HyphenWrapText`).
  final Widget? titleWidget;

  /// Raqamni nusxalash (sahifada).
  final VoidCallback? onCopy;

  static const avatarSize = 30.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final id = workId.trim();
    final name = client.trim().isEmpty ? '' : personName(client.trim());
    final money = price > 0 ? price : 0;
    final eyebrow = id.isNotEmpty ? '${l.sellerOrdersCase} #$id' : fallback.trim();
    final eyebrowStyle = theme.textTheme.bodySmall!.copyWith(
      color: cs.onSurfaceVariant,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final copy = onCopy;
    Widget? top;
    if (eyebrow.isNotEmpty) {
      top = FitText(eyebrow, style: eyebrowStyle, minScale: 0.7);
      if (copy != null && id.isNotEmpty) {
        top = Semantics(
          button: true,
          label: '$eyebrow, ${l.commonCopy}',
          excludeSemantics: true,
          child: InkWell(
            key: const ValueKey('seller-case-copy'),
            onTap: copy,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Flexible(child: top),
                  const SizedBox(width: 6),
                  Icon(AppIcons.copy, size: 16, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ),
        );
      }
    }
    final head = title.trim();
    final Widget? name0 =
        titleWidget ??
        (head.isEmpty
            ? null
            : LineFitText(
                head,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.3),
              ));
    final meta = _Meta(name: name, price: money, budget: money > 0 ? '' : budget.trim());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?top,
        if (name0 != null) ...[SizedBox(height: top == null || copy != null ? 0 : 6), name0],
        if (!meta.isEmpty) ...[SizedBox(height: name0 == null ? (top == null ? 0 : 6) : 12), meta],
      ],
    );
  }
}

/// Mijoz (avatar va ism) va narx bir qatorda; sig'masa narx pastda.
class _Meta extends StatelessWidget {
  const _Meta({required this.name, required this.price, required this.budget});

  final String name;
  final num price;
  final String budget;

  bool get isEmpty => name.isEmpty && price <= 0 && budget.isEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final nameStyle = theme.textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600, color: cs.onSurface);
    final priceStyle = theme.textTheme.titleSmall!.copyWith(
      fontWeight: FontWeight.w700,
      color: cs.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final Widget? who = name.isEmpty
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PersonAvatar(name: name, size: SellerCaseHeader.avatarSize),
              const SizedBox(width: 10),
              Flexible(child: FitText(name, style: nameStyle, minScale: 0.7)),
            ],
          );
    final Widget? cost = price > 0
        ? FitText(formatSom(price, lang), style: priceStyle, minScale: 0.7)
        : budget.isNotEmpty
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.coins, size: 15, color: cs.onSurfaceVariant),
              const SizedBox(width: 5),
              Flexible(
                child: FitText(
                  budget,
                  style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w600),
                  minScale: 0.7,
                ),
              ),
            ],
          )
        : null;
    if (who == null) return Align(alignment: AlignmentDirectional.centerStart, child: cost);
    if (cost == null) return Align(alignment: AlignmentDirectional.centerStart, child: who);
    return LayoutBuilder(
      builder: (context, c) {
        final scaler = MediaQuery.textScalerOf(context);
        final direction = Directionality.of(context);
        double width(String s, TextStyle st) {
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

        final need =
            SellerCaseHeader.avatarSize +
            10 +
            width(name, nameStyle) +
            16 +
            (price > 0 ? width(formatSom(price, lang), priceStyle) : width(budget, theme.textTheme.bodySmall!) + 20);
        if (need <= c.maxWidth) {
          return Row(
            children: [
              Expanded(
                child: Align(alignment: AlignmentDirectional.centerStart, child: who),
              ),
              const SizedBox(width: 16),
              cost,
            ],
          );
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [who, const SizedBox(height: 8), cost]);
      },
    );
  }
}

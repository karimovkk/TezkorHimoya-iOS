import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/utils/measure_cache.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/duo_icon.dart';
import 'package:tezkor_himoya_app/core/widgets/grid_rows.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';

/// [ServiceGrid] dagi bitta karta: belgi (rasm yoki Phosphor), nom va bosilganda.
class ServiceItem {
  const ServiceItem({
    required this.label,
    required this.onTap,
    this.image,
    this.icon,
    this.badge,
    this.tag,
    this.caption,
    this.accent = false,
    this.count = 0,
    this.iconColor,
    this.key,
  });

  final String label;
  final VoidCallback onTap;

  /// Nom ostidagi kichik ko'k yozuv — kimning xizmati (2026-11-19: Xizmatlar
  /// sahifasidagi Tezkor xizmatlari kartalarida "Navbatchi advokat"). Nom bilan
  /// birga o'sha qatorlarga sig'adi — kartalar bir xil balandlikda qoladi.
  final String? caption;

  /// Bir rangli PNG ("Xizmatlar" uslubidagi belgi) — tema rangiga bo'yaladi.
  /// Bo'lmasa (yoki rasm yuklanmasa) — [icon].
  final String? image;
  final IconData? icon;

  /// Burchakdagi yozuv: oddiy kartada qiya lenta ("yangi"), [accent] kartada —
  /// oq kapsula ("24/7"); null — yo'q.
  final String? badge;

  /// Chap yuqoridagi kichik kapsula — [accent] kartadagi «24/7» ning oq kartadagi juftligi (2026-12-05, egasi: Xizmatlar
  /// sahifasidagi navbatchi advokat xizmatlarida "Navbatchi advokat" yozuvi o'rniga): och ko'k fon, ko'k yozuv.
  final String? tag;

  /// Ajratilgan karta (2026-11-18, "Tezkor navbatchi advokat"): brend ko'k
  /// gradient, oq belgi va nom.
  final bool accent;

  /// Belgi ustidagi kichik son (2026-11-21, advokat bosh sahifasidagi
  /// "Yangi buyurtmalar" kartasi): qizil doira, oq raqam (99 dan ko'pi —
  /// "99+"); ekran o'quvchiga nom bilan birga o'qiladi. 0 — yo'q (karta
  /// avvalgidek).
  final int count;

  /// Belgi rangi: null — brend ko'ki (yoki [accent] kartada oq). 2026-11-21, egasi:
  /// "SOS cardi iconi qizilroq bo'lsin, e'tibor tortuvchi, shoshilinchligi bilinsin".
  final Color? iconColor;

  /// Testlar va qayta qurish uchun (masalan, yo'nalish kaliti).
  final Key? key;
}

/// "Xizmatlar" uslubidagi kartalar to'ri (foydalanuvchi namunasi, 2026-11-15;
/// bosh sahifa va Xizmatlar sahifasi bir xil): 3 ustunli oq kartalar
/// (`AppCard`, kamida 1.06 nisbatda — deyarli kvadrat), tepada belgi, ostida
/// nomi karta ichida o'rtada.
///
/// Nom uchun joy hamma kartada bir xil (katta matnda o'sadi): eng ko'p qatorli
/// nomga teng — kamida [labelLines], ko'pi bilan [maxLabelLines] qator
/// (bosh sahifada "Tezkor navbatchi advokat" kabi uzun nomlar, Xizmatlar
/// sahifasida backend kategoriyalari). Qator tejash uchun shrift
/// kichraytirilmaydi — kartalarda shrift bir xil qoladi; faqat eng uzun so'z
/// karta eniga sig'masa (yoki nom [maxLabelLines] qatorga sig'masa) shrift
/// biroz kichrayadi — so'z o'rtasidan bo'linmaydi.
/// Mutanosib to'r hisobi ([ServiceGrid.tilePlan]): karta eni, ichki chet, belgi balandligi, nom shrifti (pt, tizim
/// matni ko'paytuvchisisiz), karta bo'yi uchun nom qatorlari (2–3, hamma kartada bir xil), har nomning o'z qatorlari
/// ([labels] tartibida) va hammasi butunmi.
typedef TilePlan = ({double card, double pad, double icon, double font, int lines, List<int> each, bool whole});

class ServiceGrid extends StatelessWidget {
  const ServiceGrid({
    super.key,
    required this.items,
    this.columns = 3,
    this.gap = 12,
    this.labelLines = 2,
    this.maxLabelLines,
    this.lineFitScale = 0.8,
    this.iconScale = 1,
    this.padding = _ServiceCard.defaultPadding,
    this.narrowColumns,
    this.uniformScale = false,
    this.labelTop = false,
    this.proportional = false,
  });

  final List<ServiceItem> items;

  /// Bosh sahifa kartalari (2026-11-28, egasi namunasi: "card dizayni mana bunaqa — razmerini, iconi qanchalik
  /// katta yoki kichik — shularni ko'r; kichik ekranli telefonda cho'zilib qolmasin, har qanday telefonda bir xil
  /// ko'rinsin"): karta eni:bo'yi [tileAspect] (kvadratga yaqin), belgi va nom shrifti karta eniga mutanosib — har
  /// telefonda bir xil ko'rinish, faqat kattaroq yoki kichikroq. Karta bo'yi eng ko'p qatorli nomga (2–3) yetadi va
  /// hamma kartada bir xil; har kartada belgi va nom bitta guruh bo'lib o'rtada — nom belgi ostidan boshlanadi
  /// (2026-12-04, egasi rasm bilan: bir qatorli «Xizmatlar» uch qatorlik joyning o'rtasiga tushib, belgi bilan nom
  /// orasida bo'shliq qolardi); hamma kartada bir xil shrift; eng uzun so'z zaxira bilan sig'adi (so'z
  /// o'rtasidan bo'linmaydi, "…" yo'q). Sig'masa — [narrowColumns]. Bu rejimda [labelLines], [maxLabelLines],
  /// [lineFitScale], [iconScale], [uniformScale], [labelTop] va [padding] ishlatilmaydi; izoh
  /// ([ServiceItem.caption]) yo'q.
  final bool proportional;

  /// Mutanosib karta: eni / bo'yi (namunada ~1,1).
  static const tileAspect = 1.1;

  /// Mutanosib karta o'lchamlari karta eniga nisbatan: ichki chet, belgi, nom shrifti (oddiy matnda) va oraliq.
  static const _tilePad = 0.06;
  static const _tileIcon = 0.3;
  static const _tileFont = 0.116;
  static const _tileGap = 0.07;
  static const _tileLineHeight = 1.2;

  /// Nom shrifti shungacha kichrayishi mumkin (eng uzun so'z sig'sin); undan ham kichik kerak bo'lsa — kam ustun.
  static const _tileMinScale = 0.55;

  /// Kam ustun ham yo'q (eng tor ekran va juda katta tizim matni): so'z bo'linmasin deb shrift shungacha kichrayadi.
  static const _tileHardMin = 0.4;

  /// Eng uzun so'z ichki enning shu ulushidan oshmaydi — haqiqiy telefonda shrift biroz kengroq chizilsa ham so'z
  /// bo'linmaydi (2026-11-28: 375 pt da «Qo'ng'iroqlarim» 0,7 pt zaxira bilan turardi va telefonda oxirgi «m»
  /// keyingi qatorga tushardi).
  static const _tileWordRoom = 0.95;

  /// Mutanosib to'r hisobi: [width] enli joyda [n] ustun — karta eni, ichki chet, belgi balandligi, nom shrifti
  /// (pt, tizim matni ko'paytuvchisisiz), nom qatorlari va hammasi butunmi (eng kichik shriftda ham so'z sig'adi,
  /// nom 3 qatorga sig'adi).
  static TilePlan tilePlan(
    List<String> labels,
    double width,
    int n, {
    required double gap,
    required TextStyle base,
    required TextScaler scaler,
    required TextDirection direction,
  }) {
    final card = math.max(0.0, (width - gap * (n - 1)) / n);
    final pad = (card * _tilePad).clamp(5.0, 9.0);
    final inner = math.max(1.0, card - 2 * pad);
    final font0 = (card * _tileFont).clamp(11.5, 14.5);
    return _planCache.get((labels.join('\u0000'), card, base, scaler, direction), () {
      final painter = TextPainter(textDirection: direction, textScaler: scaler);
      double word(String label, double size) {
        painter
          ..text = TextSpan(
            text: label,
            style: base.copyWith(fontSize: size),
          )
          ..layout();
        return painter.minIntrinsicWidth;
      }

      int linesOf(String label, double size) {
        painter
          ..text = TextSpan(
            text: label,
            style: base.copyWith(fontSize: size),
          )
          ..layout(maxWidth: inner);
        return painter.computeLineMetrics().length;
      }

      final room = inner * _tileWordRoom;
      var k = 1.0;
      for (final label in labels) {
        // Harflar orasi kichraymaydi — ikki marta yaqinlashtiriladi.
        var lk = k;
        for (var pass = 0; pass < 3; pass++) {
          final w = word(label, font0 * lk);
          if (w <= room) break;
          lk = lk * room / w * 0.995;
        }
        k = math.min(k, lk);
      }
      final whole = k >= _tileMinScale;
      k = math.max(k, _tileHardMin);
      final each = [for (final label in labels) linesOf(label, font0 * k)];
      final most = each.fold(2, math.max);
      painter.dispose();
      return (
        card: card,
        pad: pad,
        icon: (card * _tileIcon).clamp(24.0, 42.0),
        font: font0 * k,
        lines: math.min(most, 3),
        each: [for (final n in each) n.clamp(1, 3)],
        whole: whole && most <= 3,
      );
    });
  }

  static final _planCache = MeasureCache<(String, double, TextStyle, TextScaler, TextDirection), TilePlan>(
    capacity: 64,
  );

  /// Mutanosib karta nomi uslubi (shrift o'lchami — [tilePlan] dan).
  static TextStyle tileLabelStyle(ThemeData theme) =>
      (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(fontWeight: FontWeight.w500, height: _tileLineHeight);
  final int columns;
  final double gap;

  /// Hamma kartada nom shrifti bir xil (2026-11-23, advokat bosh sahifasi):
  /// biror karta nomi kichraysa — qolganlari ham o'sha o'lchamda (bir qatorda
  /// turli kattalikdagi nomlar notekis ko'rinardi). Nom baribir sig'adi.
  final bool uniformScale;

  /// Nom joyi ichida nom tepadan boshlanadi (2026-11-27, advokat «Bo'limlar»):
  /// bir va ikki qatorli nomlar bir chiziqdan boshlanadi (o'rtaga tekislanganda
  /// bir qatorli nom qo'shnilaridan pastroq turardi). false — o'rtada (avvalgidek).
  final bool labelTop;

  /// Tor joy va katta tizim matni (2026-11-21, bosh sahifa): [columns] ustunli
  /// kartada biror nomning eng uzun so'zi eng kichik shriftda ham sig'masa (so'z
  /// o'rtasidan bo'linardi) yoki nom [maxLabelLines] qatorga sig'masa ("…"
  /// chiqardi) — to'r shuncha ustunli bo'ladi (tartib o'sha, qatorlar ko'payadi);
  /// null — doim [columns].
  final int? narrowColumns;

  /// Nom uchun kamida shuncha qator (backend kategoriyalari uzun — 3).
  final int labelLines;

  /// Nom uchun ko'pi bilan shuncha qator (null — [labelLines]).
  final int? maxLabelLines;

  /// Nom bir qator kamroqqa sig'ishi uchun shrift shungacha kichrayishi mumkin
  /// (Xizmatlar sahifasidagi 33 ta uzun kategoriya ixcham tursin). `1` — qator
  /// tejash uchun kichraymaydi (bosh sahifa: kartalarda shrift bir xil).
  final double lineFitScale;

  /// Belgi joyi ([iconSize] × [iconWidth]) shu ko'paytuvchi bilan (bosh sahifa
  /// kartalarida kattaroq belgi — 2026-11-19).
  final double iconScale;

  /// Karta ichidagi joy (nom eni shu bo'yicha o'lchanadi).
  final EdgeInsets padding;

  /// Kartadagi belgi joyi: balandligi va eni (5:4 — keng belgilar kichik ko'rinmasin).
  static const iconSize = 40.0;
  static const iconWidth = 50.0;

  @override
  Widget build(BuildContext context) {
    if (proportional) return LayoutBuilder(builder: (context, c) => _tileGrid(context, c.maxWidth));
    final most = math.max(labelLines, maxLabelLines ?? labelLines);
    final captions = items.any((it) => it.caption?.isNotEmpty ?? false);
    if (most <= labelLines && !captions && narrowColumns == null && !uniformScale) return _grid(columns, labelLines);
    return LayoutBuilder(
      builder: (context, c) {
        if (!c.hasBoundedWidth) return _grid(columns, labelLines);
        final theme = Theme.of(context);
        final scaler = MediaQuery.textScalerOf(context);
        final direction = Directionality.of(context);

        /// [n] ustunda: nom qatorlari va kartalar butunmi (so'z bo'linmaydi, "…" yo'q).
        ({int lines, bool whole}) plan(int n) {
          final width = (c.maxWidth - gap * (n - 1)) / n - padding.horizontal;
          final reserved = [for (final it in items) _ServiceCard.captionLines(it, theme, width, scaler, direction)];
          // Joy — hamma nom (izohi bilan) sig'adigan eng kam qator ([labelLines]
          // dan [most] gacha; izoh tor ekranda ikki qatorga o'tsa — uning qatorlari
          // ham qo'shilishi mumkin); qator tejash uchun shrift ko'pi bilan
          // [lineFitScale] gacha kichrayadi.
          bool fits(int lines) => [
            for (var i = 0; i < items.length; i++)
              _ServiceCard.fit(
                items[i],
                _ServiceCard.labelStyle(theme, items[i]),
                width,
                scaler,
                direction,
                lines - reserved[i],
                minLineScale: lineFitScale,
              ).fits,
          ].every((ok) => ok);
          final limit = most + reserved.fold(0, math.max);
          var lines = labelLines;
          while (lines < limit && !fits(lines)) {
            lines++;
          }
          if (narrowColumns == null) return (lines: lines, whole: true);
          // Karta o'zi hisoblaganidek (shrift eng kichigigacha): eng uzun so'z sig'adimi va nom o'z qatorlariga.
          final whole = [
            for (var i = 0; i < items.length; i++)
              _ServiceCard.fit(
                items[i],
                _ServiceCard.labelStyle(theme, items[i]),
                width,
                scaler,
                direction,
                math.max(1, lines - reserved[i]),
              ),
          ].every((r) => r.fits && r.whole);
          return (lines: lines, whole: whole);
        }

        /// [uniformScale]: [n] ustunda, nom joyi [lines] qatorda — eng kichik
        /// kartaning shrift ko'paytuvchisi (hamma kartaga shu).
        double cap(int n, int lines) {
          if (!uniformScale) return 1;
          final width = (c.maxWidth - gap * (n - 1)) / n - padding.horizontal;
          var k = 1.0;
          for (final it in items) {
            final reserved = _ServiceCard.captionLines(it, theme, width, scaler, direction);
            final r = _ServiceCard.fit(
              it,
              _ServiceCard.labelStyle(theme, it),
              width,
              scaler,
              direction,
              math.max(1, lines - reserved),
              minLineScale: lineFitScale,
            );
            k = math.min(k, r.k);
          }
          return k;
        }

        final wide = plan(columns);
        final narrow = narrowColumns;
        if (wide.whole || narrow == null || narrow >= columns || narrow < 1) {
          return _grid(columns, wide.lines, cap(columns, wide.lines));
        }
        final lines = plan(narrow).lines;
        return _grid(narrow, lines, cap(narrow, lines));
      },
    );
  }

  /// Mutanosib kartalar to'ri ([proportional]).
  Widget _tileGrid(BuildContext context, double width) {
    final theme = Theme.of(context);
    final base = tileLabelStyle(theme);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final labels = [for (final it in items) it.label];
    var n = columns;
    var plan = tilePlan(labels, width, n, gap: gap, base: base, scaler: scaler, direction: direction);
    final narrow = narrowColumns;
    if (!plan.whole && narrow != null && narrow >= 1 && narrow < columns) {
      n = narrow;
      plan = tilePlan(labels, width, n, gap: gap, base: base, scaler: scaler, direction: direction);
    }
    // Qatorlar doim to'la (2026-12-02, egasi: yetim element yo'q, [gridRows]): to'lmagan qatordagi kartalar qatorni
    // teng bo'lib oladi — balandligi, belgi va shrift oddiy katakdagidek ([plan]).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in gridRowSpans(items.length, n)) ...[
          if (row.start > 0) SizedBox(height: gap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = row.start; i < row.start + row.count; i++) ...[
                if (i > row.start) SizedBox(width: gap),
                Expanded(
                  child: _TileCard(key: items[i].key, item: items[i], plan: plan, style: base, lines: plan.each[i]),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  /// [n] ustunli to'r, nom joyi [lines] qator, nom shrifti ko'pi bilan [scaleCap].
  ///
  /// Qatorlar doim to'la (2026-12-02, egasi: yetim element yo'q, [gridRows]): to'lmagan qatordagi kartalar qatorni
  /// teng bo'lib oladi, balandligi va shrifti oddiy katakdagidek ([_ServiceCard.sizeWidth]).
  Widget _grid(int n, int lines, [double scaleCap = 1]) => LayoutBuilder(
    builder: (context, c) {
      final cell = c.hasBoundedWidth ? (c.maxWidth - gap * (n - 1)) / n - padding.horizontal : null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final row in gridRowSpans(items.length, n)) ...[
            if (row.start > 0) SizedBox(height: gap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = row.start; i < row.start + row.count; i++) ...[
                  if (i > row.start) SizedBox(width: gap),
                  Expanded(
                    child: _ServiceCard(
                      key: items[i].key,
                      item: items[i],
                      labelLines: lines,
                      iconScale: iconScale,
                      padding: padding,
                      scaleCap: scaleCap,
                      labelTop: labelTop,
                      sizeWidth: row.count < n ? cell : null,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      );
    },
  );
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    super.key,
    required this.item,
    required this.labelLines,
    this.iconScale = 1,
    this.padding = _ServiceCard.defaultPadding,
    this.scaleCap = 1,
    this.labelTop = false,
    this.sizeWidth,
  });

  final ServiceItem item;
  final bool labelTop;

  /// Cho'zilgan karta (to'lmagan qator, [gridRows]): balandlik va shrift shu ichki en bo'yicha — oddiy katakdagidek.
  final double? sizeWidth;
  final int labelLines;
  final double iconScale;
  final EdgeInsets padding;

  /// Nom shrifti ko'paytuvchisining yuqori chegarasi ([ServiceGrid.uniformScale]).
  final double scaleCap;

  /// Nom shrifti va qator balandligi.
  static const _fontSize = 13.0;
  static const _lineHeight = 1.2;

  /// Uzun so'z (yoki ruxsat etilgan qatorlarga sig'magan nom) uchun shrift
  /// shungacha kichrayadi — so'z o'rtasidan bo'linmasin, "…" bo'lmasin.
  static const _minScale = 0.55;

  /// Karta kamida shu nisbatda (eni / bo'yi) — namunadagidek deyarli kvadrat.
  /// Katta matnda karta undan ham baland bo'ladi (nom kesilmaydi).
  static const _aspect = 1.06;
  static const defaultPadding = EdgeInsets.fromLTRB(6, 16, 6, 10);

  static TextStyle? labelStyle(ThemeData theme, ServiceItem item) => theme.textTheme.bodyMedium?.copyWith(
    fontSize: _fontSize,
    fontWeight: item.accent ? FontWeight.w600 : FontWeight.w500,
    height: _lineHeight,
    color: item.accent ? AppColors.light.onPrimary : null,
  );

  /// Izoh ([ServiceItem.caption]) shrifti: nomdan kichik, brend ko'kida.
  static TextStyle? captionStyle(ThemeData theme, ServiceItem item) => theme.textTheme.labelSmall?.copyWith(
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    height: _lineHeight,
    letterSpacing: 0,
    color: item.accent ? AppColors.light.onPrimary : theme.colorScheme.primary,
  );

  /// Izoh egallaydigan qatorlar (har biri nomning bir qatori o'rnida —
  /// izoh qatori pastroq, shuning uchun joy doim yetadi); izoh yo'q — 0.
  static int captionLines(
    ServiceItem item,
    ThemeData theme,
    double maxWidth,
    TextScaler scaler,
    TextDirection direction,
  ) {
    final caption = item.caption;
    if (caption == null || caption.isEmpty) return 0;
    final style = captionStyle(theme, item);
    return _captionCache.get((caption, style, maxWidth, scaler, direction), () {
      final painter = TextPainter(
        text: TextSpan(text: caption, style: style),
        textDirection: direction,
        textScaler: scaler,
        textAlign: TextAlign.center,
      )..layout(maxWidth: math.max(0, maxWidth));
      final n = painter.computeLineMetrics().length;
      painter.dispose();
      return math.max(1, n);
    });
  }

  /// O'lchovlar keshi: to'r ([ServiceGrid.build]) hisoblagan qiymatni karta
  /// yana so'raganda va qayta qurilgan to'rda (surib qaytarilganda, Xizmatlar
  /// tabidagi 40 kartada) matn qayta o'lchanmaydi.
  static final _captionCache = MeasureCache<(String, TextStyle?, double, TextScaler, TextDirection), int>();
  static final _fitCache =
      MeasureCache<
        (String, TextStyle?, double, TextScaler, TextDirection, int, double),
        ({double k, bool fits, bool whole})
      >(capacity: 1024);

  /// Shrift ko'paytuvchisi: eng uzun so'z karta eniga sig'sin ([_minScale]
  /// gacha) va nom [lines] qatorga sig'sin ([minLineScale] gacha). Harflar
  /// orasidagi masofa kichraymaydi, shuning uchun har safar qayta o'lchanadi.
  /// `fits` — shu ko'paytuvchida nom [lines] qatorga sig'adimi; `whole` — eng
  /// uzun so'z karta eniga sig'adimi (aks holda so'z o'rtasidan bo'linadi).
  static ({double k, bool fits, bool whole}) fit(
    ServiceItem item,
    TextStyle? base,
    double maxWidth,
    TextScaler scaler,
    TextDirection direction,
    int lines, {
    double minLineScale = _minScale,
  }) => _fitCache.get((
    item.label,
    base,
    maxWidth,
    scaler,
    direction,
    lines,
    minLineScale,
  ), () => _measureFit(item.label, base, maxWidth, scaler, direction, lines, minLineScale));

  static ({double k, bool fits, bool whole}) _measureFit(
    String label,
    TextStyle? base,
    double maxWidth,
    TextScaler scaler,
    TextDirection direction,
    int lines,
    double minLineScale,
  ) {
    ({double word, int lines}) measure(double k) {
      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: base?.copyWith(fontSize: _fontSize * k),
        ),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      // Eng uzun so'z — cheklanmagan joylashuvda (cheklangan joylashuvdan
      // keyingi `minIntrinsicWidth` so'z bo'laklarini o'lchaydi).
      final word = painter.minIntrinsicWidth;
      painter.layout(maxWidth: math.max(0, maxWidth));
      final out = (word: word, lines: painter.computeLineMetrics().length);
      painter.dispose();
      return out;
    }

    var k = 1.0;
    var m = measure(k);
    for (var pass = 0; pass < 3 && m.word > maxWidth && k > _minScale; pass++) {
      k = (k * maxWidth / m.word * 0.99).clamp(_minScale, 1.0);
      m = measure(k);
    }
    final floor = math.min(k, minLineScale);
    while (m.lines > lines && k > floor) {
      k = math.max(floor, k - 0.04);
      m = measure(k);
    }
    return (k: k, fits: m.lines <= lines, whole: m.word <= maxWidth);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final fg = item.accent ? AppColors.light.onPrimary : (item.iconColor ?? theme.colorScheme.primary);
    final base = labelStyle(theme, item);
    // Nom uchun joy hamma kartada bir xil ([labelLines] qator, matn
    // kattalashtirilsa u ham kattalashadi): kartalar bir xil balandlikda.
    final labelBox = scaler.scale(_fontSize) * _lineHeight * labelLines + 2;
    final icon = _ServiceIcon(item: item, color: fg, scale: iconScale);
    final content = Stack(
      children: [
        Padding(
          padding: padding,
          child: LayoutBuilder(
            builder: (context, c) {
              final direction = Directionality.of(context);
              final w = math.min(sizeWidth ?? c.maxWidth, c.maxWidth);
              final reserved = captionLines(item, theme, w, scaler, direction);
              final nameLines = math.max(1, labelLines - reserved);
              final k = math.min(fit(item, base, w, scaler, direction, nameLines).k, scaleCap);
              final minHeight = (w + padding.horizontal) / _aspect - padding.vertical;
              final label = Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.label,
                    maxLines: nameLines,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: base?.copyWith(fontSize: _fontSize * k),
                  ),
                  if (item.caption case final caption? when reserved > 0)
                    Text(
                      caption,
                      maxLines: reserved,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: captionStyle(theme, item),
                    ),
                ],
              );
              // Karta bo'yi hamma kartada bir xil (nom joyi — [labelLines] qator). Belgi va nom bitta guruh bo'lib
              // karta o'rtasida (2026-12-04, egasi rasm bilan: bir qatorli nom uch qatorlik joyning o'rtasiga
              // tushib, belgi bilan nom orasida bo'shliq qolardi); [labelTop] — nomlar bir chiziqdan, avvalgidek.
              final height = math.max(minHeight, ServiceGrid.iconSize * iconScale + 8 + labelBox);
              // Eni — butun karta: aks holda ustun mazmun enida qolib, Stack uni chap tepaga qo'yadi (qisqa, bir
              // qatorli nomli karta — «Meros», «Kiberjinoyat» — chapga surilib turardi).
              return SizedBox(
                width: c.maxWidth,
                height: height,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (item.count > 0) _CountBadge(count: item.count, child: icon) else icon,
                    const SizedBox(height: 8),
                    if (labelTop)
                      SizedBox(
                        height: labelBox,
                        child: Align(alignment: Alignment.topCenter, child: label),
                      )
                    else
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: labelBox),
                        child: label,
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        if (item.badge case final badge?)
          item.accent
              // Chap yuqorida: o'ngda advokat belgisining boshi bor — tor ekranda
              // (320–375 pt) yorliq uni yopib qo'yardi; belgining chap tepasi bo'sh.
              ? PositionedDirectional(top: 7, start: 7, child: _Pill(text: badge))
              : Positioned(top: 0, right: 0, child: _CornerRibbon(text: badge)),
        if (item.tag case final tag? when !item.accent)
          PositionedDirectional(top: 7, start: 7, child: _Pill(text: tag, tinted: true)),
      ],
    );
    final card = item.accent
        ? _AccentCard(onTap: item.onTap, child: content)
        // Lenta karta burchagigacha chiqishi uchun ichki joy ichkarida beriladi;
        // karta shakli (burchak 20) lentani o'zi kesadi.
        : AppCard(padding: EdgeInsets.zero, onTap: item.onTap, child: content);
    if (item.count <= 0) return Semantics(button: true, child: card);
    // Son bilan: ekran o'quvchi "Yangi buyurtmalar, 2" deb bitta tugma sifatida o'qiydi.
    return Semantics(
      button: true,
      label: '${item.label}, ${_CountBadge.text(item.count)}',
      onTap: item.onTap,
      excludeSemantics: true,
      child: card,
    );
  }
}

/// Mutanosib karta ([ServiceGrid.proportional]): kartaga mos belgi va darhol ostida nom (o'z qatorlari, 1–3) — bitta
/// guruh, karta o'rtasida. Hamma karta bir xil balandlikda (eng ko'p qatorli nom sig'adi).
class _TileCard extends StatelessWidget {
  const _TileCard({super.key, required this.item, required this.plan, required this.style, required this.lines});

  final ServiceItem item;
  final TilePlan plan;
  final TextStyle style;

  /// Shu kartadagi nom qatorlari: belgi, oraliq va nom bitta guruh bo'lib karta o'rtasida turadi.
  final int lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final fg = item.accent ? AppColors.light.onPrimary : (item.iconColor ?? theme.colorScheme.primary);
    final textStyle = style.copyWith(
      fontSize: plan.font,
      fontWeight: item.accent ? FontWeight.w600 : FontWeight.w500,
      color: item.accent ? AppColors.light.onPrimary : null,
    );
    final line = scaler.scale(plan.font) * ServiceGrid._tileLineHeight;
    final gap = plan.card * ServiceGrid._tileGap;
    final vpad = plan.pad * 1.3;
    // Karta bo'yi hamma kartada bir xil: eni:bo'yi [ServiceGrid.tileAspect], eng ko'p qatorli nom ham sig'adi.
    final inner = math.max(plan.card / ServiceGrid.tileAspect - 2 * vpad, plan.icon + gap + line * plan.lines + 2);
    final icon = _TileIcon(item: item, color: fg, size: plan.icon);
    final content = Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: plan.pad, vertical: vpad),
          child: SizedBox(
            height: inner,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (item.count > 0) _CountBadge(count: item.count, child: icon) else icon,
                SizedBox(height: gap),
                SizedBox(
                  height: line * lines + 2,
                  child: Center(
                    child: Text(item.label, maxLines: lines, textAlign: TextAlign.center, style: textStyle),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (item.badge case final badge?)
          item.accent
              ? PositionedDirectional(top: 7, start: 7, child: _Pill(text: badge))
              : Positioned(top: 0, right: 0, child: _CornerRibbon(text: badge)),
        if (item.tag case final tag? when !item.accent)
          PositionedDirectional(top: 7, start: 7, child: _Pill(text: tag, tinted: true)),
      ],
    );
    final card = item.accent
        ? _AccentCard(onTap: item.onTap, child: content)
        : AppCard(padding: EdgeInsets.zero, onTap: item.onTap, child: content);
    if (item.count <= 0) return Semantics(button: true, child: card);
    return Semantics(
      button: true,
      label: '${item.label}, ${_CountBadge.text(item.count)}',
      onTap: item.onTap,
      excludeSemantics: true,
      child: card,
    );
  }
}

/// Mutanosib karta belgisi: balandligi [size], eni 1,25 baravar (keng belgilar kichik ko'rinmasin).
class _TileIcon extends StatelessWidget {
  const _TileIcon({required this.item, required this.color, required this.size});

  final ServiceItem item;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final width = size * 1.25;
    final icon = item.icon;
    final fallback = SizedBox(
      width: width,
      height: size,
      child: icon == null
          ? null
          : Center(
              child: DuoIcon(icon, size: size - 2, color: color),
            ),
    );
    final image = item.image;
    if (image == null) return fallback;
    return Image.asset(
      image,
      width: width,
      height: size,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

/// Belgi ustidagi kichik son (pastki menyu nishoni bilan bir xil — qizil doira,
/// oq raqam). Katta tizim matnida ×1,3 dan oshmaydi — belgini yopib qo'ymaydi.
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.child});

  final int count;
  final Widget child;

  static String text(int count) => count > 99 ? '99+' : '$count';

  @override
  Widget build(BuildContext context) => Badge(
    label: Text(text(count), textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3)),
    offset: const Offset(2, -4),
    child: child,
  );
}

/// Ajratilgan karta foni: brend ko'k gradient (yon menyu paneli bilan bir
/// xil — oq matn ikkala temada ham o'qiladi), yorug' temada ko'k soya.
/// Bosilganda biroz kichrayadi, to'lqin gradient ustida ko'rinadi.
class _AccentCard extends StatelessWidget {
  const _AccentCard({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final shape = BorderRadius.circular(20);
    return PressScale(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: shape,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppColors.menuGradient(cs),
          ),
          boxShadow: theme.brightness == Brightness.dark
              ? null
              : [BoxShadow(color: cs.primary.withValues(alpha: 0.26), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: child),
        ),
      ),
    );
  }
}

/// Ajratilgan kartadagi oq-shaffof kapsula ("24/7").
class _Pill extends StatelessWidget {
  const _Pill({required this.text, this.tinted = false});

  final String text;

  /// Oq kartada ([ServiceItem.tag]): brend ko'kining och foni va ko'k yozuv; aks holda — ko'k kartada oq-shaffof.
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final on = tinted ? cs.primary : AppColors.light.onPrimary;
    final fill = tinted
        ? cs.primary.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.22 : 0.1)
        : on.withValues(alpha: 0.2);
    return DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(999)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
        child: Text(
          text,
          maxLines: 1,
          textScaler: TextScaler.noScaling,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: on, fontSize: 10, fontWeight: FontWeight.w700, height: 1.2),
        ),
      ),
    );
  }
}

/// Karta o'ng yuqori burchagidagi qiya lenta (foydalanuvchi namunasi,
/// 2026-11-16): qizil, ichida oq kichik yozuv ("yangi"). Burchakdagi kvadrat
/// ichida kesiladi, karta burchagi esa uni yumaloq qilib kesadi.
class _CornerRibbon extends StatelessWidget {
  const _CornerRibbon({required this.text});

  final String text;

  /// Burchakdagi kvadrat, lenta qalinligi va uning burchakdan masofasi
  /// (diagonal bo'ylab).
  static const _box = 58.0;
  static const _thickness = 18.0;
  static const _offset = 17.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox.square(
      dimension: _box,
      child: ClipRect(
        // min 0: aks holda lenta burchak kvadrati balandligiga cho'zilib ketadi.
        child: OverflowBox(
          minWidth: 0,
          minHeight: 0,
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: Transform.translate(
            // Lenta markazi: o'ng yuqori burchakdan diagonal bo'ylab [_offset].
            offset: const Offset(_box / 2 - _offset, _offset - _box / 2),
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: _box * 2,
                height: _thickness,
                alignment: Alignment.center,
                // Ikkala temada ham bir xil: och qizil, oq yozuv (namunadagidek).
                color: AppColors.ribbon,
                child: Text(
                  text,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.light.onPrimary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Karta belgisi: bir rangli PNG tema ko'kiga bo'yaladi (qorong'i temada
/// ochroq ko'k; ajratilgan kartada — oq), rasm bo'lmasa yoki yuklanmasa —
/// Phosphor belgisi. Hamma kartada belgi joyi bir xil — kartalar bir xil
/// balandlikda.
class _ServiceIcon extends StatelessWidget {
  const _ServiceIcon({required this.item, required this.color, this.scale = 1});

  final ServiceItem item;
  final Color color;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final size = ServiceGrid.iconSize * scale;
    final width = ServiceGrid.iconWidth * scale;
    final icon = item.icon;
    final fallback = SizedBox(
      width: width,
      height: size,
      child: icon == null
          ? null
          : Center(
              child: DuoIcon(icon, size: size - 4, color: color),
            ),
    );
    final image = item.image;
    if (image == null) return fallback;
    return Image.asset(
      image,
      width: width,
      height: size,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

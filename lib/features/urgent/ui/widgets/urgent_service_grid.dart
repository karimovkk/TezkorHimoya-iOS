import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/grid_rows.dart';
import 'package:tezkor_himoya_app/core/widgets/hyphen_wrap_text.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_service.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/urgent_labels.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/urgent_price.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_glyphs.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_service_tile.dart';

/// "Xizmatni tanlang" — navbatchi advokat xizmatlari kartalari to'ri
/// (2026-11-21, egasi tanlagan v3: 2 ustun, har xizmat alohida karta —
/// [UrgentServiceTile]). Tartibni sahifa beradi.
///
/// Hamma kartada bir xil shrift va balandlik: nom va narx joyi eng ko'p
/// qatorlisiga teng, 2 ustunda karta deyarli kvadrat (1,06). Hech narsa "…"
/// bilan kesilmaydi va so'z o'rtasidan bo'linmaydi:
/// - chiziqchali uzun so'z joyga sig'masa — chiziqchadan keyin bo'linadi
///   ("Экспресс-" / "видеоконсультация", [HyphenWrapText.breakHyphens]);
/// - 4+ so'zli nomda oxirgi ikki so'z birga turadi ("Ikkinchi fikr —" /
///   "yakka advokat" — qatorda yolg'iz "advokat" qolmaydi), juftlik sig'sa;
/// - eng uzun so'z sig'guncha hamma nom bir xil kichrayadi; 2 ustunda
///   [twoColumnScale] dan ko'proq kichrayishi kerak bo'lsa (320 pt va katta
///   matn) — 1 ustun (SOS vaziyat kartalaridagi qoida kabi), karta yotiq qator
///   ([UrgentServiceTile.row]: chapda glif, o'ngda nom va narx) — sahifa
///   cho'zilib ketmaydi, matn katta qoladi;
/// - narx bo'linmaydi ("150 000 so'mdan" bir qatorda).
///
/// Toq sonda (2 ustun) BIRINCHI karta butun qatorda (2026-12-05: birlashgan «Shoshilinch yuridik maslahat video
/// qo'ng'iroq orqali» — eng muhimi va nomi eng uzuni); uning nomi butun en bo'yicha o'lchanadi, balandligi boshqalar
/// bilan bir xil. Qolgan qatorlar to'la juft — yetim karta yo'q.
///
/// [upcoming] — backendda hali yo'q xizmatlar ([UrgentServiceTile.onTap] yo'q): glif va nom, narxsiz, bosilmaydi,
/// "tez orada" kabi yozuvsiz; [services] dan keyin.
///
/// Kartalar ketma-ket yumshoq chiqadi ("Harakatni kamaytirish"da darhol).
class UrgentServiceGrid extends StatelessWidget {
  const UrgentServiceGrid({super.key, required this.services, required this.onOpen, this.upcoming = const []});

  final List<UrgentService> services;
  final ValueChanged<UrgentService> onOpen;

  /// Bosilmaydigan kartalar turlari (`service_kind`).
  final List<String> upcoming;

  static const gap = 12.0;

  /// 2 ustunda nom shu ulushgacha kichraysa ham mayli; ko'proq kerak bo'lsa — 1 ustun.
  static const twoColumnScale = 0.85;

  /// Kartaning eni / bo'yi (2 ustunda): Xizmatlar kartalaridagi kabi deyarli kvadrat.
  static const aspect = 1.06;

  /// Testlar uchun: kartaning kaliti (xizmat turi bo'yicha).
  static Key tileKey(String kind) => ValueKey('urgent-service-$kind');

  /// Narx bir qatorda qolsin ("150 000" / "so'mdan" bo'linmasin).
  static String noBreak(String s) => s.replaceAll(' ', '\u00A0');

  /// Qatorlar: hammasi [columns] tadan; 2 ustunda toq sonda birinchi qatorda bitta karta (butun qator).
  static List<({int start, int count})> rowsOf(int count, int columns) {
    if (columns == 2 && count.isOdd && count > 1) {
      return [(start: 0, count: 1), for (final r in gridRowSpans(count - 1, 2)) (start: r.start + 1, count: r.count)];
    }
    return gridRowSpans(count, columns).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final kinds = [for (final s in services) s.key, ...upcoming];
    final names = [
      for (final s in services) UrgentLabels.kind(l, s.key, s.title),
      for (final k in upcoming) UrgentLabels.kind(l, k),
    ];
    final prices = [
      for (final s in services) noBreak(urgentPriceLabel(l, lang, [s])),
      for (final _ in upcoming) '',
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final measure = _Measure(context);
        var rows = rowsOf(kinds.length, 2);
        var plan = measure.plan(names, prices, c.maxWidth, 2, wide: _wide(rows));
        if (plan.nameScale < twoColumnScale && kinds.length > 1) {
          rows = rowsOf(kinds.length, 1);
          plan = measure.plan(names, prices, c.maxWidth, 1);
        }
        final columns = plan.columns;
        Widget tile(int i) {
          final service = i < services.length ? services[i] : null;
          return FadeSlideIn(
            key: ValueKey('urgent-service-in-${kinds[i]}'),
            // Faqat birinchi ekrandagilar ketma-ket (30 ms oraliq, ko'pi bilan 6 qadam).
            delay: Duration(milliseconds: 30 * math.min(i, 6)),
            child: UrgentServiceTile(
              key: tileKey(kinds[i]),
              name: names[i],
              shownName: plan.shown[i],
              price: prices[i],
              glyph: UrgentGlyphs.kind(kinds[i]),
              nameScale: plan.nameScale,
              priceScale: plan.priceScale,
              textHeight: plan.textHeight,
              minHeight: plan.minHeight,
              row: columns == 1,
              onTap: service == null ? null : () => onOpen(service),
            ),
          );
        }

        // Qatorlar doim to'la (2026-12-02, egasi: yetim element yo'q).
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final row in rows) ...[
              if (row.start > 0) const SizedBox(height: gap),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var j = row.start; j < row.start + row.count; j++) ...[
                    if (j > row.start) const SizedBox(width: gap),
                    Expanded(child: tile(j)),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Butun qatorni egallaydigan kartalar (2 ustunli to'rda bittalik qatorlar).
Set<int> _wide(List<({int start, int count})> rows) => {
  for (final r in rows)
    if (r.count == 1) r.start,
};

/// To'r o'lchami: ustunlar, ekrandagi nomlar, shrift ulushlari va balandliklar.
class _Plan {
  const _Plan({
    required this.columns,
    required this.shown,
    required this.nameScale,
    required this.priceScale,
    required this.textHeight,
    required this.minHeight,
  });

  final int columns;
  final List<String> shown;
  final double nameScale;
  final double priceScale;
  final double textHeight;
  final double minHeight;
}

/// Matn o'lchovlari (ilova shrifti, tizim matni kattaligi va yo'nalishi bilan).
class _Measure {
  _Measure(BuildContext context)
    : _theme = Theme.of(context),
      _base = DefaultTextStyle.of(context).style,
      _scaler = MediaQuery.textScalerOf(context),
      _direction = Directionality.of(context);

  final ThemeData _theme;
  final TextStyle _base;
  final TextScaler _scaler;
  final TextDirection _direction;

  /// Juda tor holatda ham shrift shundan kichraymaydi.
  static const _minScale = 0.5;

  /// Kartadagi matn bilan bir xil o'lchansin (`Text` uslubni shu bilan birlashtiradi).
  TextStyle get _name => _base.merge(UrgentServiceTile.nameStyle(_theme));
  TextStyle get _price => _base.merge(UrgentServiceTile.priceStyle(_theme));

  double _width(String text, TextStyle style) {
    final p = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: _direction,
      textScaler: _scaler,
      maxLines: 1,
    )..layout();
    final w = p.width;
    p.dispose();
    return w;
  }

  double _height(String text, TextStyle style, double maxWidth) {
    final p = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: _direction,
      textScaler: _scaler,
    )..layout(maxWidth: maxWidth);
    final h = p.height;
    p.dispose();
    return h;
  }

  double _fit(String text, TextStyle style, double maxWidth) =>
      FitText.fit(text, style, scaler: _scaler, direction: _direction, maxWidth: maxWidth, minScale: _minScale).scale;

  /// Bo'linmas bo'shliq.
  static const _nbsp = '\u00A0';

  /// Bir-ikki harfli so'z va undan keyingi oddiy bo'shliq ("с ", "по ", "an ").
  static final _shortWord = RegExp(r'(?<=^|\s)(\p{L}{1,2}) ', unicode: true);

  /// Ekrandagi nom: chiziqchali uzun so'z chiziqchadan bo'linadi; bir-ikki
  /// harfli so'z ("с", "по", "в") keyingisiga yopishadi — qator oxirida yolg'iz
  /// qolmaydi; 4+ so'zli nomning oxirgi ikki so'zi (juftlik [inner] ga sig'sa)
  /// birga turadi ("Ikkinchi fikr —" / "yakka advokat").
  String _prepare(String name, double inner) {
    var s = HyphenWrapText.breakHyphens(name, _name, scaler: _scaler, direction: _direction, maxWidth: inner);
    s = s.replaceAllMapped(_shortWord, (m) => '${m[1]}$_nbsp');
    if (s.contains('\n') || s.trim().split(' ').length < 4) return s;
    final last = s.lastIndexOf(' ');
    final pair = s.substring(s.lastIndexOf(' ', last - 1) + 1);
    if (_width(pair, _name) > inner) return s;
    return '${s.substring(0, last)}$_nbsp${s.substring(last + 1)}';
  }

  /// [wide] — butun qatorni egallaydigan kartalar indekslari (2 ustunda): ularning matni butun en bo'yicha o'lchanadi.
  _Plan plan(List<String> names, List<String> prices, double width, int columns, {Set<int> wide = const {}}) {
    final tileWidth = math.max(0.0, (width - UrgentServiceGrid.gap * (columns - 1)) / columns);
    // Bitta ustunda — yotiq qator: matn glif yonida.
    final row = columns == 1;
    final inner = math.max(
      1.0,
      row ? UrgentServiceTile.rowTextWidth(tileWidth) : tileWidth - UrgentServiceTile.padding.horizontal,
    );
    final wideInner = math.max(1.0, width - UrgentServiceTile.padding.horizontal);
    double innerOf(int i) => !row && wide.contains(i) ? wideInner : inner;
    final shown = [for (var i = 0; i < names.length; i++) _prepare(names[i], innerOf(i))];
    var k = 1.0;
    for (var i = 0; i < shown.length; i++) {
      k = math.min(k, _fit(shown[i], _name, innerOf(i)));
    }
    // Narx nomdan kichik qoladi (ierarxiya teskari bo'lmasin): nom kichraysa — narx ham.
    var kp = k;
    for (var i = 0; i < prices.length; i++) {
      if (prices[i].isNotEmpty) kp = math.min(kp, _fit(prices[i], _price, innerOf(i)));
    }
    final name = FitText.scaled(_name, k);
    final price = FitText.scaled(_price, kp);
    var text = 0.0;
    for (var i = 0; i < shown.length; i++) {
      final h =
          _height(shown[i], name, innerOf(i)) +
          (prices[i].isEmpty ? 0 : UrgentServiceTile.priceGap + _height(prices[i], price, innerOf(i)));
      text = math.max(text, h);
    }
    return _Plan(
      columns: columns,
      shown: shown,
      nameScale: k,
      priceScale: kp,
      // O'lchov yaxlitlashidan zaxira: matn joyidan hech qachon oshmaydi.
      textHeight: text + 2,
      minHeight: row
          ? UrgentServiceTile.rowGlyphHeight
          : math.max(0.0, tileWidth / UrgentServiceGrid.aspect - UrgentServiceTile.padding.vertical),
    );
  }
}

/// Xizmatlar yuklanayotganda: 2 ustunda 6 ta karta shakli (glif, nom, narx) —
/// ma'lumot kelganda joylar sakramaydi. "Harakatni kamaytirish"da to'lqinsiz.
class UrgentServiceGridSkeleton extends StatelessWidget {
  const UrgentServiceGridSkeleton({super.key});

  static const count = 6;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const gap = UrgentServiceGrid.gap;
      final tileWidth = math.max(0.0, (c.maxWidth - gap) / 2);
      final height = math.max(0.0, tileWidth / UrgentServiceGrid.aspect - UrgentServiceTile.padding.vertical);
      final inner = math.max(0.0, tileWidth - UrgentServiceTile.padding.horizontal);
      Widget tile() => AppCard(
        padding: UrgentServiceTile.padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Skeleton(width: UrgentServiceTile.glyphWidth, height: UrgentServiceTile.glyphHeight, radius: 14),
              const SizedBox(height: 12),
              Skeleton(width: math.min(104, inner), height: 12),
              const SizedBox(height: 6),
              Skeleton(width: math.min(64, inner), height: 10),
            ],
          ),
        ),
      );
      return Column(
        children: [
          for (var i = 0; i < count; i += 2) ...[
            if (i > 0) const SizedBox(height: gap),
            Row(
              children: [
                Expanded(child: tile()),
                const SizedBox(width: gap),
                Expanded(child: tile()),
              ],
            ),
          ],
        ],
      );
    },
  );
}

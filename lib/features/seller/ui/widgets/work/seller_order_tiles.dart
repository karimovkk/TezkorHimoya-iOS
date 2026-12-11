import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/info_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';

/// Buyurtma sahifasidagi bitta karta: [label] — nomi, [art] — 3D rasm (`assets/images/order_tiles/…`), [icon] — rasm
/// o'qilmasa; bosilsa [summary] va [content] pastdan oynada ([InfoSheet]).
typedef SellerOrderTile = ({String id, String art, IconData icon, String label, String summary, Widget content});

/// Advokat buyurtma sahifasining asosiy bo'limlari — 4 karta (2026-12-03, egasi: «Buyurtma tafsilotlari»,
/// «Mijozdan hujjatlar», «To'lov», «Jarayon tarixi» "mana bunaqa ko'rinishda tursin", belgilar — ChatGPT'da 3D,
/// `design/yonalishlar/` uslubida; bosilsa — pastdan oyna, joyida ochilmaydi):
///
/// - 2 × 2 to'r (uzun nomlar — "Buyurtma tafsilotlari", "Документы клиента" — bir qatorda to'rttasiga sig'maydi);
/// - karta: och ko'k gradient ([fillOf]; 2026-12-03, egasi: "card rangi ko'rinmayapti" — yorug'da oq ustida brend
///   ko'kining 8 % → 16 %i, chap tepadan o'ng pastga, ingichka ko'k chegara; qorong'ida — `surfaceContainerHigh`
///   ustida 12 % → 24 %), burchak 20; amallar qatorining doiralari ham shu oiladan,
///   o'ng tepada 3D rasm — ataylab karta chetidan [artLift] chiqib turadi (karta ustidagi oraliq undan katta: tepadagi
///   karta bilan ustma-ust tushmaydi), chap pastda qalin nom — ko'pi bilan 2 qator, so'z bo'linmaydi (sig'masa shrift
///   kichrayadi);
/// - to'rdagi kartalar bir xil balandlikda: tizim matni bilan o'sadi, matn uzunligiga qarab sakramaydi (eng uzun nom
///   ham sig'adi);
/// - kartalar 3 ta bo'lsa — oxirgisi to'liq enda va ixcham (yetim karta yo'q, bo'sh kvadrat ham yo'q): 92 pt, nom
///   chapda o'rtada, rasm ([wideArt]) o'ngda, karta ichida;
/// - bosilganda yengil kichrayadi, ekran o'quvchida — tugma.
class SellerOrderTiles extends StatelessWidget {
  const SellerOrderTiles({super.key, required this.tiles});

  final List<SellerOrderTile> tiles;

  static const gap = 10.0;
  static const radius = 20.0;

  /// Rasm: o'lchami va karta tepasidan chiqib turgani.
  static const artSize = 58.0;
  static const artLift = 6.0;
  static const _pad = 14.0;

  /// Karta chegarasi ([fillOf]) — ichkariga chiziladi, nom joyi shuncha tor.
  static const _border = 1.0;

  /// Yolg'iz to'liq enli karta: balandligi (kamida) va rasmi.
  static const wideHeight = 92.0;
  static const wideArt = 64.0;

  /// Karta (yoki [circle] — amal doirasi) foni: och ko'k gradient va ingichka ko'k chegara — sahifa fonidan ham, oq
  /// kartadan ham aniq ajralib turadi, nom kontrasti AA dan yuqori (yorug'da ~13:1, qorong'ida ~11:1).
  static ShapeDecoration fillOf(BuildContext context, {bool circle = false}) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final base = dark ? cs.surfaceContainerHigh : cs.surface;
    Color tint(double a) => Color.alphaBlend(cs.primary.withValues(alpha: a), base);
    final side = BorderSide(color: cs.primary.withValues(alpha: dark ? 0.30 : 0.12));
    return ShapeDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dark ? [tint(0.12), tint(0.24)] : [tint(0.08), tint(0.16)],
      ),
      shape: circle
          ? CircleBorder(side: side)
          : RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius), side: side),
    );
  }

  /// Gradient fon ustidagi belgi rangi (yorug'da — brend ko'ki, qorong'ida — ochroq ko'k).
  static Color inkOf(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return theme.brightness == Brightness.dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
  }

  /// Nom matni va uning ikki qatorga sig'adigan o'lchami ([width] — karta ichidagi en).
  static ({TextStyle style, double height}) labelFit(
    String text,
    TextStyle base,
    double width,
    TextScaler scaler,
    TextDirection direction,
  ) {
    final size = base.fontSize ?? 15;
    final painter = TextPainter(textDirection: direction, textScaler: scaler);
    TextStyle at(double k) => base.copyWith(fontSize: size * k);
    void layout(double k, [double max = double.infinity]) {
      painter
        ..text = TextSpan(text: text, style: at(k))
        ..layout(maxWidth: max);
    }

    var k = 1.0;
    // Ikki qatorga sig'sin (0,7 gacha), keyin eng uzun so'z ham (0,5 gacha).
    while (k > 0.7) {
      layout(k, width);
      if (painter.computeLineMetrics().length <= 2) break;
      k = math.max(0.7, k - 0.03);
    }
    for (var pass = 0; pass < 4; pass++) {
      layout(k);
      final w = painter.minIntrinsicWidth;
      if (w <= width || k <= 0.5) break;
      k = math.max(0.5, k * width / w * 0.99);
    }
    layout(k, width);
    final height = painter.height;
    painter.dispose();
    return (style: at(k), height: height);
  }

  @override
  Widget build(BuildContext context) {
    if (tiles.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final base = theme.textTheme.titleSmall!.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.25,
      color: theme.colorScheme.onSurface,
    );
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final half = (c.maxWidth - gap) / 2;
        final inner = half - _pad * 2 - _border * 2;
        // Bir xil balandlik: ikki qatorli nom joyi (tizim matni bilan o'sadi), eng uzun nom undan oshsa — o'shancha.
        final twoLines = scaler.scale(base.fontSize!) * base.height! * 2;
        var label = twoLines;
        var wideLabel = 0.0;
        final styles = <TextStyle>[];
        for (var i = 0; i < tiles.length; i++) {
          final wide = tiles.length.isOdd && i == tiles.length - 1;
          final width = wide ? c.maxWidth - _pad * 2 - _border * 2 - wideArt - 12 : inner;
          final fit = labelFit(tiles[i].label, base, width, scaler, direction);
          styles.add(fit.style);
          if (wide) {
            wideLabel = fit.height;
          } else {
            label = math.max(label, fit.height);
          }
        }
        final height = (artSize - artLift) + 6 + label + _pad;
        final rows = <Widget>[];
        for (var i = 0; i < tiles.length; i += 2) {
          final pair = tiles.length - i >= 2;
          rows.add(
            Padding(
              // Birinchi qatorda — rasm chiqib turgan joy; keyingilarda oraliq ([gap] > [artLift]).
              padding: EdgeInsets.only(top: i == 0 ? (pair ? artLift : 0) : gap),
              child: SizedBox(
                height: pair ? height : math.max(wideHeight, wideLabel + 32),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _Tile(tile: tiles[i], style: styles[i], wide: !pair),
                    ),
                    if (pair) ...[
                      const SizedBox(width: gap),
                      Expanded(
                        child: _Tile(tile: tiles[i + 1], style: styles[i + 1]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
      },
    );
  }
}

class _Tile extends StatefulWidget {
  const _Tile({required this.tile, required this.style, this.wide = false});

  final SellerOrderTile tile;
  final TextStyle style;

  /// To'liq enli ixcham karta: nom chapda o'rtada, rasm o'ngda (karta ichida).
  final bool wide;

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  final _sheet = LiveInfoSheet();

  InfoSheet _sheetOf(SellerOrderTile t) =>
      InfoSheet(art: t.art, icon: t.icon, title: t.label, summary: t.summary, child: t.content);

  @override
  void didUpdateWidget(_Tile old) {
    super.didUpdateWidget(old);
    _sheet.update(_sheetOf(widget.tile));
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tile;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(SellerOrderTiles.radius));
    final size = widget.wide ? SellerOrderTiles.wideArt : SellerOrderTiles.artSize;
    final art = IgnorePointer(
      child: ExcludeSemantics(
        child: Image.asset(
          t.art,
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => SizedBox.square(
            dimension: size,
            child: Center(child: IconTile(icon: t.icon, size: 40)),
          ),
        ),
      ),
    );
    return PressScale(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: MergeSemantics(
              child: Semantics(
                button: true,
                child: Material(
                  key: ValueKey('order-tile-${t.id}'),
                  type: MaterialType.transparency,
                  shape: shape,
                  clipBehavior: Clip.antiAlias,
                  child: Ink(
                    decoration: SellerOrderTiles.fillOf(context),
                    child: InkWell(
                      onTap: () => _sheet.open(context, _sheetOf(t)),
                      child: widget.wide
                          ? Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 12, 0),
                              child: Row(
                                children: [
                                  Expanded(child: Text(t.label, style: widget.style)),
                                  const SizedBox(width: 12),
                                  art,
                                ],
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                              child: Align(
                                alignment: AlignmentDirectional.bottomStart,
                                child: Text(t.label, style: widget.style),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // To'rdagi kartada rasm ataylab karta chetidan chiqib turadi (3D "tepaga chiqqan" ko'rinish).
          if (!widget.wide) PositionedDirectional(top: -SellerOrderTiles.artLift, end: 8, child: art),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_glyphs.dart';

/// Navbatchi advokat xizmati kartasi — "Xizmatni tanlang" (2026-11-21, egasi
/// tasdiqlagan v3 — `build/previews/urgent_v3/landing_2col*.png`).
///
/// Xizmatlar tabidagi navbatchi advokat kartalari uslubi: oq karta
/// ([AppCard]), tepada bir rangli glif (Xizmatlar tabidagi duty belgilari,
/// tema ko'kiga bo'yaladi, fonsiz), ostida o'rtada xizmat nomi va ko'k narx
/// ("220 000 so'm", "150 000 so'mdan"). Har xizmat alohida karta — bosilsa
/// shu xizmat sahifasi (forma) ochiladi; "NAVBATCHI ADVOKAT" yorlig'i, chip
/// qatorlari va tur tanlash oynasi yo'q (qaytarilmaydi).
///
/// Nom va narx "…" bilan kesilmaydi. Shrift ulushi ([nameScale],
/// [priceScale]), matn joyi ([textHeight]) va karta balandligi ([minHeight])
/// [UrgentServiceGrid] da hamma karta uchun bir xil hisoblanadi — kartalar
/// bir xil balandlikda, nomlar bir xil shriftda.
///
/// [row] — bitta ustunli to'r (320 pt va katta matn): karta yotiq qator —
/// chapda glif, o'ngda nom va narx (chapga tekislangan); sahifa cho'zilib
/// ketmaydi, matn katta qoladi.
class UrgentServiceTile extends StatelessWidget {
  const UrgentServiceTile({
    super.key,
    required this.name,
    required this.price,
    required this.glyph,
    required this.onTap,
    this.shownName,
    this.nameScale = 1,
    this.priceScale = 1,
    this.textHeight,
    this.minHeight = 0,
    this.row = false,
  });

  /// Xizmat nomi (ekran o'quvchi shuni o'qiydi).
  final String name;

  /// Ekrandagi nom: [name] ga qator bo'linishlari qo'yilgani
  /// ("Экспресс-\nвидеоконсультация"; oxirgi ikki so'z bo'linmas bo'shliq
  /// bilan); null — [name].
  final String? shownName;

  /// Narx yozuvi ('' — narx yo'q).
  final String price;

  /// [UrgentGlyphs] dagi rasm.
  final String glyph;

  /// null — backendda hali yo'q xizmat: karta bosilmaydi (bosilish effekti ham yo'q), ekran o'quvchi tugma demaydi.
  final VoidCallback? onTap;
  final double nameScale;
  final double priceScale;

  /// Nom va narx uchun joy (hamma kartada bir xil); null — o'z balandligi.
  final double? textHeight;

  /// Kartaning ichki eng kichik balandligi (deyarli kvadrat bo'lsin).
  final double minHeight;

  /// Yotiq qator (bitta ustun).
  final bool row;

  static const padding = EdgeInsets.fromLTRB(6, 16, 6, 12);

  /// Yotiq qatordagi ichki joy, glif joyi va glif bilan matn orasi.
  static const rowPadding = EdgeInsetsDirectional.fromSTEB(14, 14, 16, 14);
  static const rowGlyphWidth = 56.0;
  static const rowGlyphHeight = 45.0;
  static const rowGap = 14.0;

  /// Yotiq qatorda matn eni ([tileWidth] — karta eni).
  static double rowTextWidth(double tileWidth) => tileWidth - rowPadding.horizontal - rowGlyphWidth - rowGap;

  /// Glif joyi: Xizmatlar tabidagi belgi joyi (50 × 40, 5:4) × 1,45 — v3 da
  /// tasdiqlangan kattalik.
  static const glyphWidth = 72.0;
  static const glyphHeight = 58.0;
  static const glyphGap = 8.0;
  static const priceGap = 2.0;

  /// Nom shrifti (Xizmatlar kartalari bilan bir xil).
  static TextStyle nameStyle(ThemeData theme) =>
      theme.textTheme.bodyMedium!.copyWith(fontSize: 13, fontWeight: FontWeight.w500, height: 1.2);

  /// Narx shrifti: nomdan kichik, qalin, brend ko'kida.
  static TextStyle priceStyle(ThemeData theme) => theme.textTheme.labelSmall!.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: 0,
    color: theme.colorScheme.primary,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final align = row ? TextAlign.start : TextAlign.center;
    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: row ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(shownName ?? name, textAlign: align, style: FitText.scaled(nameStyle(theme), nameScale)),
        if (price.isNotEmpty) ...[
          const SizedBox(height: priceGap),
          Text(price, textAlign: align, style: FitText.scaled(priceStyle(theme), priceScale)),
        ],
      ],
    );
    final height = textHeight;
    final Widget content = row
        ? ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Row(
              children: [
                UrgentGlyph(glyph, width: rowGlyphWidth, height: rowGlyphHeight),
                const SizedBox(width: rowGap),
                Expanded(
                  child: height == null
                      ? texts
                      : SizedBox(
                          height: height,
                          child: Align(alignment: AlignmentDirectional.centerStart, child: texts),
                        ),
                ),
              ],
            ),
          )
        // Karta bo'yi hamma kartada bir xil (matn joyi — eng balandiga). Glif, nom va narx bitta guruh bo'lib karta
        // o'rtasida (2026-12-04, egasi rasm bilan: qisqa nom matn joyining o'rtasiga tushib, glif bilan nom orasida
        // bo'shliq qolardi).
        : SizedBox(
            height: height == null ? null : (glyphHeight + glyphGap + height).clamp(minHeight, double.infinity),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  UrgentGlyph(glyph, width: glyphWidth, height: glyphHeight),
                  const SizedBox(height: glyphGap),
                  texts,
                ],
              ),
            ),
          );
    return Semantics(
      button: onTap != null,
      // Asl nom (qo'yilgan qator bo'linishisiz) va narx bitta yozuv bo'lib o'qiladi.
      label: price.isEmpty ? name : '$name, $price',
      onTap: onTap,
      excludeSemantics: true,
      child: AppCard(onTap: onTap, padding: row ? rowPadding : padding, child: content),
    );
  }
}

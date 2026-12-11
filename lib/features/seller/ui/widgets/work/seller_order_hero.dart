import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/application_card.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/person_avatar.dart';

/// Advokat buyurtma sahifasining boshi (2026-12-02, egasi: "to'liq o'zgartirish, joylashuvga qarash kerak, yetim yoki
/// sig'may qolib pastga tushib ketish bo'lmasin"; 2026-12-03 — ixcham, egasi: "bu card dizayni juda juda katta,
/// kichikroq qilish kerak", "Tezkor Himoya kafolatida" yozuvi olib tashlangan). Bitta oq karta, yuqoridan pastga —
/// hech qayerda ikki matn ustuni yonma-yon siqilmaydi:
///
/// 1. "№ ADV-…" kapsulasi (bosilsa nusxalanadi) va o'ngda sana — ro'yxatdagi ariza kartasining boshi
///    ([ApplicationNumber]); bir qatorga sig'masa — sana raqam ostida. Holat bu yerda yo'q: u sahifada bir marta,
///    ostidagi holat kartasida (sanog'i bilan).
/// 2. Xizmat nomi — qalin (`titleMedium`), to'liq en; qatorlari teng bo'linadi (oxirgi qatorda yolg'iz so'z qolmaydi).
/// 3. Narx — bitta qator (`titleLarge`; sig'masa shrift biroz kichrayadi). To'lov holati — "To'lov" kartasida.
/// 4. Chiziq va mijoz qatori: avatar (36), ism, "Mijoz", "›" (bosilsa — mijoz kartasi, ≥ 52 pt).
class SellerOrderHero extends StatelessWidget {
  const SellerOrderHero({
    super.key,
    required this.number,
    required this.date,
    required this.title,
    required this.price,
    required this.client,
    this.onClient,
  });

  /// Ish raqami ('' — kapsula yo'q).
  final String number;

  /// Buyurtma sanasi (null — yo'q).
  final DateTime? date;
  final String title;

  /// Narx matni ('' — narx qatori yo'q).
  final String price;

  /// Mijoz ismi ('' — mijoz qatori yo'q).
  final String client;

  /// Mijoz kartasi (null — qator bosilmaydi, "›" ham yo'q).
  final VoidCallback? onClient;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final name = client.trim();
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TopRow(number: number, date: date),
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: BalancedText(
              keepTogether(title),
              loose: keepTogether(title, tail: false),
              style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700, height: 1.3),
            ),
          ),
          if (price.isNotEmpty) ...[
            const SizedBox(height: 6),
            LineFitText(
              price,
              maxLines: 1,
              minScale: 0.6,
              style: theme.textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
          const SizedBox(height: 10),
          if (name.isNotEmpty) ...[
            Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.7)),
            _ClientRow(name: name, role: l.sellerWorkFactClient, open: l.sellerOrderPageClientOpen, onTap: onClient),
          ] else
            const SizedBox(height: 2),
        ],
      ),
    );
  }
}

/// Raqam va sana: bir qatorga sig'sa — raqam chapda, sana o'ngda; sig'masa — sana raqam ostida.
class _TopRow extends StatelessWidget {
  const _TopRow({required this.number, required this.date});

  final String number;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final d = date;
    final day = d == null ? '' : ApplicationCard.dayOf(context, d);
    final dayStyle = theme.textTheme.bodySmall!.copyWith(color: muted, fontWeight: FontWeight.w600);
    final when = day.isEmpty
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.calendar, size: 15, color: muted),
              const SizedBox(width: 5),
              Text(day, style: dayStyle),
            ],
          );
    if (number.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: when == null ? const SizedBox.shrink() : Align(alignment: AlignmentDirectional.centerStart, child: when),
      );
    }
    if (when == null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: ApplicationNumber(number: number),
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        double widthOf(String text, TextStyle style) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          final w = painter.width;
          painter.dispose();
          return w;
        }

        // Kapsuladagi uslubning o'zi (raqamlar jadval enida — `tabularFigures`; avval hisobda yo'q edi va qator
        // ba'zi sanalarda 3 pt toshardi).
        final numberStyle = theme.textTheme.bodySmall!.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        // Raqam kapsulasi: ichki joy (18) + nusxa belgisi (20); sana: belgi (15) + oraliq (5); 2 pt — yaxlitlash zaxirasi.
        final need = widthOf('№ $number', numberStyle) + 38 + 12 + 20 + widthOf(day, dayStyle) + 2;
        if (need <= c.maxWidth) {
          return Row(
            children: [
              ApplicationNumber(number: number),
              const Spacer(),
              when,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ApplicationNumber(number: number),
            when,
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}

/// Mijoz qatori: avatar, ism (qalin, bir qator — sig'masa shrift kichrayadi) va ostida "Mijoz", o'ngda "›".
class _ClientRow extends StatelessWidget {
  const _ClientRow({required this.name, required this.role, required this.open, this.onTap});

  final String name;
  final String role;
  final String open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tap = onTap;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            PersonAvatar(name: name, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  LineFitText(
                    name,
                    maxLines: 1,
                    minScale: 0.6,
                    style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 1),
                  LineFitText(
                    role,
                    maxLines: 1,
                    minScale: 0.6,
                    style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (tap != null) ...[
              const SizedBox(width: 8),
              Icon(AppIcons.chevronRight, size: 20, color: cs.onSurfaceVariant),
            ],
          ],
        ),
      ),
    );
    if (tap == null) return MergeSemantics(child: row);
    return Semantics(
      button: true,
      hint: open,
      child: InkWell(
        key: const ValueKey('seller-order-client'),
        borderRadius: BorderRadius.circular(14),
        onTap: tap,
        child: row,
      ),
    );
  }
}

/// Qatorlari teng bo'lingan matn (CSS `text-wrap: balance` kabi): matn eng kam qatorda turadigan eng tor enga
/// joylanadi — oxirgi qatorda yolg'iz qisqa so'z ("so'm") qolmaydi. Matn chapdan boshlanadi, hech narsa kesilmaydi;
/// eng uzun so'z ham sig'masa — shrift sig'guncha kichrayadi (0,6 gacha).
class BalancedText extends StatelessWidget {
  const BalancedText(this.text, {super.key, required this.style, this.loose});

  final String text;
  final TextStyle style;

  /// Yopishtirilgan bo'lagi kamroq matn — [text] dagi bo'linmas bo'lak bir qatorga sig'masa shu ishlatiladi.
  final String? loose;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final max = c.maxWidth;
        TextPainter paint(String t, TextStyle s, [double width = double.infinity]) => TextPainter(
          text: TextSpan(text: t, style: s),
          textDirection: direction,
          textScaler: scaler,
        )..layout(maxWidth: width);
        // Eng uzun bo'linmas bo'lak — cheksiz enda o'lchanadi (tor enda dvigatel uni bo'lib, kichikroq beradi).
        double word(String t, TextStyle s) {
          final p = paint(t, s);
          final w = p.minIntrinsicWidth;
          p.dispose();
          return w;
        }

        // Yopishtirilgan bo'lak sig'masa — yengilrog'i ([loose]); u ham sig'masa — shrift sig'guncha kichrayadi.
        var t = text;
        final base = style.fontSize ?? 22;
        if (word(t, style) > max && loose != null) t = loose!;
        var s = style;
        for (var k = 1.0; k >= 0.6; k -= 0.05) {
          s = style.copyWith(fontSize: base * k);
          if (word(t, s) <= max) break;
        }
        final w = word(t, s);
        final full = paint(t, s, max);
        final lines = full.computeLineMetrics().length;
        full.dispose();
        var width = max;
        if (lines > 1) {
          // Qatorlar soni o'zgarmaydigan eng tor en (ikkilik qidiruv).
          var lo = math.max(max / 2, w);
          var hi = max;
          for (var i = 0; i < 12 && lo < hi; i++) {
            final mid = (lo + hi) / 2;
            final p = paint(t, s, mid);
            final ok = p.computeLineMetrics().length <= lines;
            p.dispose();
            if (ok) {
              hi = mid;
            } else {
              lo = mid;
            }
          }
          width = math.min(hi + 1, max);
        }
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: width,
            child: Text(t, style: s),
          ),
        );
      },
    );
  }
}

/// Qator oxirida yetim qolmasin (2026-12-02, egasi: "yetim yoki sig'may qolib pastga tushib ketish bo'lmasin"):
/// birga turishi kerak bo'laklar bo'linmas bo'shliq bilan yopishtiriladi — matn o'zgarmaydi, faqat qayerdan
/// bo'linishi:
///
/// - " - " / " — " va " · " oldidagi so'zga yopishadi (yangi qator tire yoki nuqta bilan boshlanmaydi);
/// - raqam guruhlari ("1 000") va "TH AI" ajralmaydi;
/// - [tail] bo'lsa — sana va vaqt ("25.11.2026, 20:36") ham, uch va undan ko'p so'zli matnda oxirgi ikki so'z
///   (birgalikda ≤ 20 belgi) ham birga ko'chadi — oxirgi qatorda bitta so'z ("so'rash", "AI") yolg'iz qolmaydi.
///   Katta tizim matnida (×1,3 dan katta) bu bo'laklar qatorga sig'maydi va shriftni kichraytirib yuborardi —
///   u yerda [tail] o'chiriladi ([keepTailOf]).
String keepTogether(String text, {bool tail = true}) {
  var s = text
      .replaceAllMapped(RegExp(r' ([-–—·]) '), (m) => '\u00A0${m[1]} ')
      .replaceAllMapped(RegExp(r'(\d) (?=\d{3}\b)'), (m) => '${m[1]}\u00A0')
      .replaceAll('TH AI', 'TH\u00A0AI');
  if (!tail) return s;
  s = s.replaceAllMapped(RegExp(r'(\d{2}\.\d{2}\.\d{4}), (\d{1,2}:\d{2})'), (m) => '${m[1]},\u00A0${m[2]}');
  final words = s.split(' ');
  if (words.length >= 3) {
    final tail = '${words[words.length - 2]} ${words.last}';
    if (tail.length <= 20) {
      s = '${words.sublist(0, words.length - 2).join(' ')} ${tail.replaceAll(' ', '\u00A0')}';
    }
  }
  return s;
}

/// [keepTogether] ning `tail` qiymati: oddiy va ×1,3 gacha matnda — bor, kattaroqda — yo'q.
bool keepTailOf(BuildContext context) => MediaQuery.textScalerOf(context).scale(100) <= 131;

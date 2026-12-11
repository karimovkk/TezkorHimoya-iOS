import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_ask_field.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/press_scale.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/cabinet_finance.dart';
import 'package:tezkor_himoya_app/features/seller/logic/payouts/seller_balance.dart';

/// Advokat/yurist balansi — bosh sahifada sarlavha ostidagi karta.
///
/// 2026-12-02, ikkinchi qayta qurish (egasi namunasi `design/references/2026-12-02/6.png`: "mana shu rasmdagidek
/// chiqishi kerak"; avvalgi variant namunaga o'xshamadi). Namunadagi tuzilma, ranglar o'zimizniki:
/// - butun karta — och ko'k tasma ([AppColors.balanceBand]), ichida tepada to'q ko'k panel (yon menyu gradienti,
///   ortida xira TH qalqoni); panelning to'rt burchagi dumaloq va ostidagi tasmaga yumshoq soya tushadi — namunadagi
///   ikki qavat aynan shunday ajralib turadi;
/// - panel tepasida: chapda oq doirada TH belgisi (namunadagi avatar o'rnida — bank kartasidagi emitent belgisi
///   kabi), o'ngda shisha kapsula — ko'z (summani yashirish, [onToggleHidden]) va "Hisob-kitob" ([onHistory]);
/// - o'rtada "Tezkor Himoya balansi" va katta summa (birinchi ko'rinishda 0 dan o'sadi, keyin panel ustidan bir
///   marta nur o'tadi); ostida faqat qisqa holat ("To'lanishi kutilmoqda") va "Bu oy +3,4 mln" kapsulasi. Yangi
///   advokatga uzun izoh yozilmaydi (egasi: "shu textni olib tashla");
/// - pastki tasmada [ai] — TH AI maydoni (namunadagi to'rt dumaloq tugma o'rnida, egasining 2026-12-02 qarori).
///
/// Faqat o'qish: yechib olish yoki to'lov tugmasi yo'q, ilova hech narsa hisoblamaydi ([SellerBalance]). Panel
/// bosilsa — [onTap] ("Hisob-kitob"; null — bosilmaydi). Tor ekran yoki katta matnda hech narsa kesilmaydi.
///
/// **Bosh sahifa boshi ([header] berilsa, 2026-12-03)** — egasi: "card ko'rinishida bo'lib qolmasin, to'liq
/// egallasin header va balance turgan joyni". Karta emas, sahifaning o'zi: ko'k panel ekran tepasidan (status bar
/// ostidan) chetdan chetga boshlanadi, faqat pastki burchaklari dumaloq va ostidagi och tasmaga soya tushadi; tasma
/// ham chetdan chetga, pastki burchaklari dumaloq, ichida TH AI maydoni. Panel tepasida — [header] (burger va oq
/// belgilar shisha kapsulada, `HomeTopBar(onBlue: true)`) TH belgisi va kapsula o'rnida; ko'z — "Tezkor Himoya
/// balansi" yozuvining yonida; "Hisob-kitob" — summa qismining o'zi (bosilsa; [onHistory] bu rejimda
/// ishlatilmaydi). Status bar yozuvlari oq. [loading] — kabinet o'qilmoqda: summa o'rnida xira chiziqlar.
class SellerBalanceCard extends StatelessWidget {
  const SellerBalanceCard({
    super.key,
    required this.finance,
    this.accountId = '',
    this.onTap,
    this.onHistory,
    this.hidden = false,
    this.onToggleHidden,
    this.ai,
    this.panelKey,
    this.header,
    this.loading = false,
  });

  /// Kabinet moliyasi ([sellerFinanceOf]); null — backend bermagan.
  final CabinetFinance? finance;

  /// Tezkor Himoya ID'si (`lexgo_id`). Kartada ko'rsatilmaydi (2026-11-27, B1: yon menyu va profilda bor).
  final String accountId;

  /// Panel bosilganda; null — bosilmaydi.
  final VoidCallback? onTap;

  /// Kapsuladagi "Hisob-kitob" belgisi; null — belgi yo'q (masalan, "Hisob-kitob" sahifasining o'zida).
  final VoidCallback? onHistory;

  /// Summa yashirilgan ("• • • • •"; ekran o'quvchiga ham aytilmaydi).
  final bool hidden;

  /// Kapsuladagi ko'z belgisi; null — belgi yo'q.
  final VoidCallback? onToggleHidden;

  /// Pastki tasmadagi maydon (TH AI); null — tasma yo'q.
  final Widget? ai;

  /// Panel kaliti — tanishtiruvda faqat balans qismi ko'rsatiladi (AI maydonining o'z nishoni bor).
  final Key? panelKey;

  /// Bosh sahifa boshi rejimi: panel tepasidagi sarlavha qatori; null — oddiy karta ("Hisob-kitob" sahifasi).
  final Widget? header;

  /// Kabinet hali o'qilmagan (faqat [header] rejimida): summa o'rnida xira chiziqlar, ko'z yo'q.
  final bool loading;

  static const radius = 30.0;
  static const panelPadding = EdgeInsets.fromLTRB(14, 14, 14, 26);

  /// Tasma: maydon atrofidagi oraliq (tepada — ko'proq: panel soyasi ustida maydon siqilib qolmasin). Juda katta
  /// matnda (> ×1,5) — torroq: maydon yo'riqnomasining eng qisqasi ham bir qatorga sig'sin.
  static const bandPadding = EdgeInsets.fromLTRB(12, 16, 12, 14);
  static const bandPaddingTight = EdgeInsets.fromLTRB(6, 14, 6, 10);

  /// Tasma balandligi (bir qatorli AI maydoni bilan).
  static const bandHeight = AiAskField.height + 30;

  /// Yuklanish skeleti: oddiy matnda "Bu oy" kapsulali panelning o'z balandligi (375–430 pt bir xil).
  static const skeletonHeight = 236.0;

  /// Tepa qator: belgi va kapsula balandligi (bosish maydoni 48 pt).
  static const topRowHeight = 50.0;

  /// Katta raqam va qisqa yozuvlar matn kattaligi bilan shu chegaragacha o'sadi.
  static const _amountScale = 1.3;
  static const _chipScale = 1.5;

  static Color _on(ColorScheme cs) => cs.onPrimary;

  /// Ko'k panel ustidagi ikkilamchi matn: 92 % oq (#0055F0 ustida ~5:1 — AA).
  static Color _soft(ColorScheme cs) => cs.onPrimary.withValues(alpha: 0.92);

  static TextStyle captionStyle(ThemeData t) => t.textTheme.bodyLarge!.copyWith(
    color: _soft(t.colorScheme),
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.25,
  );

  /// Katta raqam: proporsional raqamlar (jadval raqamlarida tor "1" dan keyin
  /// bo'shliq kattadek ko'rinadi — "1  250 000"); summa joyida o'zgarmaydi.
  static TextStyle amountStyle(ThemeData t) => TextStyle(
    fontFamily: AppText.display,
    fontSize: 42,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.9,
    color: _on(t.colorScheme),
  );

  static TextStyle unitStyle(ThemeData t) =>
      TextStyle(fontFamily: AppText.display, fontSize: 20, fontWeight: FontWeight.w600, color: _soft(t.colorScheme));

  static TextStyle subStyle(ThemeData t) =>
      t.textTheme.bodyMedium!.copyWith(color: _soft(t.colorScheme), fontWeight: FontWeight.w500, height: 1.3);

  static TextStyle chipStyle(ThemeData t) =>
      t.textTheme.labelMedium!.copyWith(color: _on(t.colorScheme), fontWeight: FontWeight.w600);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final lang = Localizations.localeOf(context).languageCode;
    final balance = SellerBalance.of(finance);
    final caption = l.sellerMoneyBalance;
    final known = balance.state != SellerBalanceState.unknown;
    final money = known ? formatSom(balance.pending, lang) : null;
    // Yangi advokat (hamma summa 0) — "0 so'm"ning o'zi yetadi, izoh yo'q (egasi, 2026-12-02).
    final sub = switch (balance.state) {
      SellerBalanceState.unknown => l.sellerMoneyNoData,
      SellerBalanceState.fresh => null,
      SellerBalanceState.ready => l.sellerMoneyPending,
    };
    // Ekran o'quvchi uchun to'liq summa ("Bu oy: 3 400 000 so'm"), kapsulada — qisqasi ("Bu oy +3,4 mln").
    final showPill = balance.showMonth && !hidden;
    final pill = showPill ? l.sellerMoneyMonthPill(formatSom(balance.month, lang).replaceAll(' ', '\u00A0')) : null;
    final pillShort = showPill ? l.sellerMoneyMonthShort(compactSom(l, balance.month)) : null;
    final tappable = onTap != null;
    final band = ai;
    final on = _on(cs);
    final shape = BorderRadius.circular(radius);
    final lift = dark
        ? null
        : [BoxShadow(color: cs.primary.withValues(alpha: 0.22), blurRadius: 20, offset: const Offset(0, 8))];
    // Panel ostidagi soya — tasmaga tushadi (namunadagidek: ikki qavat, bitta karta). To'q ko'kdan, yumshoq va qisqa.
    final panelShade = [
      BoxShadow(
        color: Color.lerp(AppColors.menuGradient(cs).last, Colors.black, 0.45)!.withValues(alpha: dark ? 0.5 : 0.32),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ];

    final head = header;
    if (head != null) {
      return _hero(
        context,
        head: head,
        caption: caption,
        amount: money == null ? null : _AmountText.split(money, balance.pending),
        known: known,
        sub: sub,
        pillShort: pillShort,
        semantics: [caption, if (hidden && known) l.sellerMoneyHidden else ?money, ?sub, ?pill].join('. '),
        shine: money != null && !hidden && !loading,
      );
    }

    final content = Padding(
      padding: panelPadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: topRowHeight,
            child: Row(
              children: [
                const _BrandMark(),
                const Spacer(),
                if (onToggleHidden != null || onHistory != null)
                  _GlassCapsule(
                    children: [
                      if (onToggleHidden != null)
                        _CapsuleButton(
                          key: const ValueKey('seller-balance-eye'),
                          icon: hidden ? AppIcons.visibilityOff : AppIcons.visibility,
                          tooltip: hidden ? l.sellerMoneyShow : l.sellerMoneyHide,
                          onTap: onToggleHidden!,
                        ),
                      if (onHistory != null)
                        _CapsuleButton(
                          key: const ValueKey('seller-balance-history'),
                          icon: AppIcons.receipt,
                          tooltip: l.sellerMoneyTitle,
                          onTap: onHistory!,
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _PanelContent(
            caption: caption,
            amount: money == null ? null : _AmountText.split(money, balance.pending),
            hidden: hidden && known,
            sub: sub,
            pill: pillShort,
          ),
        ],
      ),
    );

    Widget panel = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: AppColors.menuGradient(cs),
        ),
        boxShadow: band == null ? lift : panelShade,
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: Stack(
          children: [
            // Xira TH qalqoni (bezak) — yon menyu, profil boshi, Tezkor banneri kabi.
            PositionedDirectional(
              end: -44,
              bottom: -40,
              child: ExcludeSemantics(
                child: Image.asset(
                  'assets/images/logo/mark_dark.png',
                  width: 196,
                  color: on.withValues(alpha: 0.08),
                  colorBlendMode: BlendMode.srcIn,
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: const ValueKey('seller-balance-panel'),
                onTap: onTap,
                splashColor: on.withValues(alpha: 0.12),
                highlightColor: on.withValues(alpha: 0.06),
                child: content,
              ),
            ),
            // Summa o'sib bo'lgach — panel ustidan bir marta yorug' nur o'tadi (2026-11-28, egasi: "wow effekt").
            if (money != null && !hidden) const Positioned.fill(child: IgnorePointer(child: _Shine())),
          ],
        ),
      ),
    );
    if (tappable) panel = PressScale(enabled: !reduceMotionOf(context), child: panel);
    // Ekran o'quvchi: panel — bitta tugma (nima, qancha, nimani anglatadi); kapsuladagi belgilar va tasmadagi
    // maydon — o'zicha (ular panel tugmasining ichida e'lon qilinmaydi).
    final shown = hidden && known ? l.sellerMoneyHidden : money;
    panel = Semantics(
      container: true,
      button: tappable,
      label: [caption, ?shown, ?sub, ?pill].join('. '),
      hint: tappable ? l.sellerMoneyOpenHint : null,
      onTap: onTap,
      child: KeyedSubtree(key: panelKey, child: panel),
    );
    if (band == null) return panel;
    return DecoratedBox(
      decoration: BoxDecoration(color: AppColors.balanceBand(cs), borderRadius: shape, boxShadow: lift),
      child: ClipRRect(
        borderRadius: shape,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            panel,
            Padding(
              padding: MediaQuery.textScalerOf(context).scale(1) > 1.5 ? bandPaddingTight : bandPadding,
              child: band,
            ),
          ],
        ),
      ),
    );
  }

  /// Bosh sahifa boshi: chetdan chetga ko'k panel (tepada [head]) va ostida och tasma (TH AI) — [header] rejimi.
  Widget _hero(
    BuildContext context, {
    required Widget head,
    required String caption,
    required _AmountText? amount,
    required bool known,
    required String? sub,
    required String? pillShort,
    required String semantics,
    required bool shine,
  }) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final on = _on(cs);
    final top = MediaQuery.paddingOf(context).top;
    final band = ai;
    const corner = BorderRadius.vertical(bottom: Radius.circular(radius));
    final tappable = onTap != null && !loading;
    final eye = onToggleHidden == null || loading
        ? null
        : _CapsuleButton(
            key: const ValueKey('seller-balance-eye'),
            icon: hidden ? AppIcons.visibilityOff : AppIcons.visibility,
            tooltip: hidden ? l.sellerMoneyShow : l.sellerMoneyHide,
            onTap: onToggleHidden!,
            size: 20,
          );

    // Summa qismi (bosilsa — "Hisob-kitob"): ekran o'quvchiga bitta tugma; ko'z — o'zicha.
    Widget money = InkWell(
      key: const ValueKey('seller-balance-panel'),
      onTap: tappable ? onTap : null,
      borderRadius: BorderRadius.circular(22),
      splashColor: on.withValues(alpha: 0.12),
      highlightColor: on.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 2, 4, 6),
        child: _PanelContent(
          caption: caption,
          amount: amount,
          hidden: hidden && known,
          sub: loading ? null : sub,
          pill: loading ? null : pillShort,
          eye: eye,
          loading: loading,
        ),
      ),
    );
    money = Semantics(
      container: true,
      button: tappable,
      label: loading ? caption : semantics,
      hint: tappable ? l.sellerMoneyOpenHint : null,
      onTap: tappable ? onTap : null,
      child: KeyedSubtree(key: panelKey, child: money),
    );

    final panel = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corner,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: AppColors.menuGradient(cs),
        ),
        // Tasmaga tushadigan soya (namunadagidek ikki qavat); tasma bo'lmasa — sahifaga yengil soya.
        boxShadow: [
          BoxShadow(
            color: Color.lerp(
              AppColors.menuGradient(cs).last,
              Colors.black,
              0.45,
            )!.withValues(alpha: band == null ? (dark ? 0.35 : 0.18) : (dark ? 0.5 : 0.32)),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: corner,
        child: Stack(
          children: [
            // Xira TH qalqoni (bezak) — yon menyu va profil boshidagidek.
            PositionedDirectional(
              end: -44,
              bottom: -40,
              child: ExcludeSemantics(
                child: Image.asset(
                  'assets/images/logo/mark_dark.png',
                  width: 196,
                  color: on.withValues(alpha: 0.08),
                  colorBlendMode: BlendMode.srcIn,
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: Padding(
                padding: EdgeInsets.fromLTRB(12, top + 4, 12, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: topRowHeight),
                      child: head,
                    ),
                    const SizedBox(height: 6),
                    money,
                  ],
                ),
              ),
            ),
            // Summa o'sib bo'lgach — panel ustidan bir marta yorug' nur o'tadi (2026-11-28).
            if (shine) const Positioned.fill(child: IgnorePointer(child: _Shine())),
          ],
        ),
      ),
    );

    final body = band == null
        ? panel
        : DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.balanceBand(cs),
              borderRadius: corner,
              boxShadow: dark
                  ? null
                  : [BoxShadow(color: cs.primary.withValues(alpha: 0.14), blurRadius: 18, offset: const Offset(0, 6))],
            ),
            child: ClipRRect(
              borderRadius: corner,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  panel,
                  Padding(
                    padding: MediaQuery.textScalerOf(context).scale(1) > 1.5
                        ? const EdgeInsets.fromLTRB(10, 14, 10, 14)
                        : const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: band,
                  ),
                ],
              ),
            ),
          );
    return AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light, child: body);
  }
}

/// Panel ichi — hammasi o'rtada (namunadagidek): nom, katta summa (yoki yashirilgan nuqtalar), qisqa holat va
/// "Bu oy" kapsulasi. Uzun matn so'z bo'yicha o'raladi; hech narsa kesilmaydi. Panel ichidagi matnlar ekran
/// o'quvchiga panel yorlig'i orqali aytiladi.
class _PanelContent extends StatelessWidget {
  const _PanelContent({
    required this.caption,
    required this.amount,
    required this.hidden,
    required this.sub,
    required this.pill,
    this.eye,
    this.loading = false,
  });

  final String caption;

  /// Yozuv yonidagi ko'z tugmasi (bosh sahifa boshi); null — yo'q. Yozuv o'rtada qoladi: chapda teng bo'sh joy.
  final Widget? eye;

  /// Summa o'rnida xira chiziq (kabinet o'qilmoqda).
  final bool loading;

  /// null — summa noma'lum ("—").
  final _AmountText? amount;
  final bool hidden;
  final String? sub;
  final String? pill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = sub;
    final title = ExcludeSemantics(
      // Brend nomi ikki qatorga bo'linmaydi (320 pt, katta matnda "Himoya" yolg'iz qolardi).
      child: FitText(
        caption.replaceAll('Tezkor Himoya', 'Tezkor\u00A0Himoya'),
        style: SellerBalanceCard.captionStyle(theme),
        textAlign: TextAlign.center,
        minScale: 0.8,
      ),
    );
    final mark = eye;
    final Widget amountView = loading
        ? const _LoadingAmount()
        : hidden
        ? const _HiddenAmount()
        : _Amount(amount: amount);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (mark == null)
          title
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 48),
              Flexible(child: title),
              mark,
            ],
          ),
        ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: mark == null ? 4 : 0),
              amountView,
              if (text != null) ...[
                const SizedBox(height: 4),
                Text(
                  text,
                  style: SellerBalanceCard.subStyle(theme),
                  textAlign: TextAlign.center,
                  textWidthBasis: TextWidthBasis.longestLine,
                ),
              ],
              if (pill != null) ...[const SizedBox(height: 12), _MonthPill(text: pill!)],
            ],
          ),
        ),
      ],
    );
  }
}

/// Kabinet o'qilmoqda: katta raqam joyida xira oq chiziq (balandligi summa bilan bir xil — sahifa sakramaydi).
class _LoadingAmount extends StatelessWidget {
  const _LoadingAmount();

  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        width: 190,
        height: 32,
        decoration: BoxDecoration(color: on.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

/// Yashirilgan summa: katta raqam balandligidagi besh oq nuqta (joy summa ko'rinib turgandagidek — karta sakramaydi).
class _HiddenAmount extends StatelessWidget {
  const _HiddenAmount();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = SellerBalanceCard.amountStyle(theme);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: SellerBalanceCard._amountScale,
      child: Text(
        '•••••',
        style: style.copyWith(letterSpacing: 6),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.visible,
      ),
    );
  }
}

/// Panelning chap tepasidagi belgi: oq doirada ko'k TH qalqoni (namunadagi avatar o'rnida — kartaning "egasi"
/// Tezkor Himoya; bank kartasidagi emitent belgisidek). Bezak, bosilmaydi.
class _BrandMark extends StatelessWidget {
  const _BrandMark();

  static const size = 44.0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: cs.onPrimary,
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 3)),
          ],
        ),
        child: Image.asset('assets/images/logo/mark.png', fit: BoxFit.contain),
      ),
    );
  }
}

/// Shisha kapsula (namunadagi o'ng tepadagi oq-shaffof kapsula): ichida oq belgilar, har biri 48 pt bosish joyi.
class _GlassCapsule extends StatelessWidget {
  const _GlassCapsule({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onPrimary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: on.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: on.withValues(alpha: 0.24)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

/// Kapsula ichidagi oq belgi-tugma (48 × 48 pt bosish joyi).
class _CapsuleButton extends StatelessWidget {
  const _CapsuleButton({super.key, required this.icon, required this.tooltip, required this.onTap, this.size = 22});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onPrimary;
    return Semantics(
      button: true,
      label: tooltip,
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        containedInkWell: false,
        highlightShape: BoxShape.circle,
        splashColor: on.withValues(alpha: 0.16),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Icon(
              icon,
              size: size,
              color: on.withValues(alpha: size < 22 ? 0.92 : 1),
            ),
          ),
        ),
      ),
    );
  }
}

/// Qisqa summa: "3,4 mln", "850 ming" (ru "3,4 млн"/"тыс.", en "3.4M"/"K" — o'nlik nuqta); 1000 dan kam — o'zi.
String compactSom(AppLocalizations l, int som) {
  // Avval minglarga yaxlitlanadi: 999 500 so'm — "1 mln" ("1000 ming" emas).
  final thousands = (som / 1000).round();
  if (som >= 1000000 || thousands >= 1000) {
    final v = som / 1000000;
    final text = (v >= 10 ? v.toStringAsFixed(0) : v.toStringAsFixed(1)).replaceAll(RegExp(r'\.0$'), '');
    return l.sellerMoneyCompactMln(l.localeName.startsWith('en') ? text : text.replaceAll('.', ','));
  }
  if (som >= 1000) return l.sellerMoneyCompactK('$thousands');
  return '$som';
}

/// Summa matni: raqam (guruhlari bo'linmas bo'shliq bilan) va pul birligi
/// (`so'm` / `сўм` / `söm` / `сум` / `UZS` — [formatSom] dan).
class _AmountText {
  const _AmountText(this.number, this.unit, this.value);

  /// [formatSom] natijasini raqam va birlikka ajratadi ([formatAmount] bilan
  /// bir xil guruhlash — natija shu raqam bilan boshlanadi).
  factory _AmountText.split(String formatted, int amount) {
    final number = formatAmount(amount);
    final unit = formatted.startsWith(number) ? formatted.substring(number.length).trim() : '';
    return _AmountText(number.replaceAll(' ', '\u00A0'), unit, amount);
  }

  final String number;
  final String unit;

  /// So'm (butun) — raqamning o'sib chiqishi uchun.
  final int value;
}

/// Katta raqam: doim bir qatorda; joy yetmasa butunlay kichrayadi ("…" yo'q).
///
/// Birinchi ko'rinishda summa 0 dan o'sib chiqadi (2026-11-28 UI/UX audit: pul — kartaning asosiy ma'nosi; 0,9 s,
/// sekinlashib to'xtaydi). Joy yakuniy summa bo'yicha oldindan o'lchanadi — o'sish paytida karta va kichrayish
/// o'zgarmaydi. "Harakatni kamaytirish"da — darhol yakuniy summa.
class _Amount extends StatelessWidget {
  const _Amount({required this.amount});

  final _AmountText? amount;

  static const countUp = Duration(milliseconds: 900);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = amount;
    final style = SellerBalanceCard.amountStyle(theme);
    final unitStyle = SellerBalanceCard.unitStyle(theme);
    TextSpan span(String number) => TextSpan(
      children: [
        TextSpan(text: number),
        if (a != null && a.unit.isNotEmpty) TextSpan(text: '\u00A0${a.unit}', style: unitStyle),
      ],
    );
    Widget text(String number) =>
        Text.rich(span(number), style: style, maxLines: 1, softWrap: false, overflow: TextOverflow.visible);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: SellerBalanceCard._amountScale,
      child: Builder(
        builder: (context) {
          Widget child = text(a?.number ?? '—');
          if (a != null && a.value > 0 && !reduceMotionOf(context)) {
            final painter = TextPainter(
              text: TextSpan(style: style, children: [span(a.number)]),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              maxLines: 1,
            )..layout();
            final size = painter.size;
            painter.dispose();
            child = SizedBox(
              width: size.width,
              height: size.height,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: a.value.toDouble()),
                duration: countUp,
                curve: Curves.easeOutCubic,
                builder: (context, v, _) =>
                    text(v >= a.value ? a.number : formatAmount(v.round()).replaceAll(' ', '\u00A0')),
              ),
            );
          }
          return FittedBox(fit: BoxFit.scaleDown, child: child);
        },
      ),
    );
  }
}

/// "Bu oy: …" — oq-shaffof kapsula, tanga glifi bilan (namunadagi kapsula).
/// Bitta matn: joy yetmasa (tor ekran, katta matn) "Bu oy:" dan keyin
/// o'raladi — summa bo'linmaydi (guruhlari bo'linmas bo'shliq bilan).
class _MonthPill extends StatelessWidget {
  const _MonthPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final on = SellerBalanceCard._on(theme.colorScheme);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: SellerBalanceCard._chipScale,
      child: DecoratedBox(
        decoration: BoxDecoration(color: on.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(999)),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 5, 11, 5),
          child: Text.rich(
            TextSpan(
              children: [
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: TintedGlyph(icon: AppIcons.coins, size: 16, color: on),
                  ),
                ),
                TextSpan(text: text),
              ],
            ),
            style: SellerBalanceCard.chipStyle(theme),
            // O'ralganda kapsula eng uzun qatorga teng — o'ngda bo'sh "dum" qolmaydi.
            textWidthBasis: TextWidthBasis.longestLine,
          ),
        ),
      ),
    );
  }
}

/// Bir martalik yorug' nur: summa o'sib bo'lgach (0,9 s) kartaning chap tepasidan o'ng pastiga yumshoq oq
/// tasma o'tadi (1 s), so'ng to'xtaydi — tinch turganda kadr yo'q. "Harakatni kamaytirish"da yo'q.
class _Shine extends StatefulWidget {
  const _Shine();

  @override
  State<_Shine> createState() => _ShineState();
}

class _ShineState extends State<_Shine> with SingleTickerProviderStateMixin {
  // Avval kutish (summa o'sishi), keyin nur — bitta boshqaruvchi, taymersiz.
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.47, 1, curve: Curves.easeInOutCubic),
  );
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = reduceMotionOf(context);
    if (!_still && !_c.isAnimating && _c.value == 0) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_still) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) {
        final v = _t.value;
        if (v <= 0 || v >= 1) return const SizedBox.shrink();
        // Tasma −0,6 dan 1,6 gacha siljiydi (karta enidan tashqaridan kirib, tashqariga chiqadi).
        final x = -0.6 + 2.2 * v;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(x - 0.45, -1),
              end: Alignment(x + 0.45, 1),
              colors: [
                Colors.white.withValues(alpha: 0),
                Colors.white.withValues(alpha: 0.22),
                Colors.white.withValues(alpha: 0),
              ],
              stops: const [0, 0.5, 1],
            ),
          ),
        );
      },
    );
  }
}

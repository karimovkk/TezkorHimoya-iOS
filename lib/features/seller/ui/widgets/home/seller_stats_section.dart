import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart' show AsyncValue, AsyncValueExtensions;
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/sparkline.dart';

import 'package:tezkor_himoya_app/features/seller/logic/cabinet/seller_results.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/seller_stats.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/inline_error.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/seller_home_header.dart';

/// "Natijalarim" — advokat/yurist bosh sahifasining eng pastki bo'limi.
///
/// 2026-12-02 (egasi: "so'nggi 8 hafta degan textni olib tashla, natijalarim ko'proq card bo'lsin 5-6 ta",
/// "card ichki qismida animatsiyalar bo'lsin silliq"): sarlavha ostida davr yozuvi yo'q; oltita oq karta —
/// Mijozlar, Buyurtmalar, Daromad, Bajarilgan, Javob vaqti, Reyting. Kartada — fonsiz bir rangli glif, kichik
/// kulrang nom, katta son (Onest) va ostida kichik ko'rinish: Mijozlar, Buyurtmalar, Daromad, Bajarilgan —
/// haftalik trend chizig'i ([Sparkline]); Javob vaqti — 5 ustuncha "tezlik" (30 daqiqalik qoida bo'yicha,
/// [SellerStatsResponse.level]); Reyting — 5 yulduz. Ma'lumot manbalari — backend yig'masi
/// (`GET /marketplace/me/stats`, [sellerStatsFromReport]; Daromad — komissiyadan keyingi summa), eski backendda —
/// buyurtmalardan ([sellerStatsOf]), va backendning o'z reytingi (`GET /marketplace/me/rating`); ilova hech narsani
/// o'ylab topmaydi.
///
/// Karta bosilsa — "Natijalarim" sahifasining mos bo'limi ([onOpen]; butun karta, ≥ 48 pt, ekran o'quvchida —
/// tugma).
///
/// Joylashuv (2026-12-02, egasi: "natijalarim 1 ta qatorda tursin, pastga tushib ketmasin"): oltita karta doim BITTA
/// qatorda. Hammasi sig'sa (planshet) — ekran eniga teng; sig'masa — qator yonga suriladi ("Huquqiy yo'nalishlar"
/// qatoridek, sahifa chetidan chetiga — [inset]): taxminan uch karta va to'rtinchisining bir bo'lagi ko'rinadi
/// (surish mumkinligi bilinsin; bo'lak juda kichik yoki deyarli to'liq bo'lsa — karta eni moslanadi). Karta eni —
/// hammasida bir xil, eng uzun nom va son sig'adigan ([minLabelScale], [minValueScale] dan kichraymasdan); katta
/// matnda kartalar kengayadi, qator baribir bitta. "…" yo'q, so'z bo'linmaydi.
///
/// Harakat: bo'lim ekranga kirganda (sahifa surilib yetib kelganda — oldindan emas) kartalar navbat bilan
/// jonlanadi — glif yengil "otilib" chiqadi, son 0 dan o'sib boradi (birligi sakramaydi), chiziq chapdan
/// tortiladi, yulduzlar birin-ketin yonadi, ustunchalar ko'tariladi ([introDuration]); bir marta, keyin tinch —
/// kadr yo'q. "Harakatni kamaytirish"da — darhol yakuniy holat. Joy yakuniy son bo'yicha o'lchanadi — harakat
/// paytida karta o'lchami o'zgarmaydi.
///
/// Holatlar ([stats]): yuklanmoqda — glif va nomlar joyida, son va ko'rinish o'rnida skelet; xato (ma'lumot hali
/// yo'q) — karta ichida sabab va "Qayta urinish" ([onRetry]); bo'sh (yangi advokat) — "0", xira tekis chiziqlar,
/// "—" va "Yangi"; ma'lumot. Reyting yoki javob vaqti o'qilmagan bo'lsa — faqat o'z kartasida "—".
class SellerStatsSection extends StatefulWidget {
  const SellerStatsSection({super.key, required this.stats, required this.onRetry, this.onOpen, this.inset = 0});

  final AsyncValue<SellerStats> stats;

  /// Sahifa chetidan chekinish: bo'lim sahifa chetidan chetiga joylashadi (sarlavha va xato kartasi shuncha
  /// ichkarida, surilayotgan qator esa ekran chetigacha boradi). 0 — ota vidjet o'zi chekinadi.
  final double inset;

  /// Xato kartasidagi "Qayta urinish".
  final VoidCallback onRetry;

  /// Karta bosilganda — sahifaning o'sha bo'limi (null — kartalar bosilmaydi).
  final ValueChanged<SellerResultsTab>? onOpen;

  /// Kartalar orasi ("Bo'limlar" to'ri bilan bir xil).
  static const gap = 12.0;

  /// Karta eni: nom va son shu ulushdan kichraymasdan sig'sin (aks holda karta kengayadi).
  static const minLabelScale = 0.9;
  static const minValueScale = 0.85;

  /// Surilayotgan qatorda ko'rinadigan kartalar: uchtasi to'liq va to'rtinchisining bir bo'lagi.
  static const visibleCards = 3.35;

  /// Chetdagi kartadan kamida shuncha (pt) ko'rinsin va kamida [peekHidden] pt yashirin qolsin (deyarli to'liq
  /// ko'rinsa — kesilgandek emas, xatodek ko'rinadi). Aks holda karta eni shunday moslanadiki, chetdagi kartaning
  /// [peekTarget] ulushi ko'rinadi.
  static const peekMin = 16.0;
  static const peekHidden = 24.0;
  static const peekTarget = 0.4;

  /// Surilayotgan qatorda karta bundan kengaymaydi (matn talab qilmasa).
  static const maxCardWidth = 168.0;

  static const clientsImage = 'assets/images/glyphs/group.png';
  static const ordersImage = 'assets/images/services/orders.png';
  static const earnedImage = 'assets/images/glyphs/coins.png';
  static const doneImage = 'assets/images/glyphs/done_badge.png';
  static const responseImage = 'assets/images/glyphs/timer.png';
  static const ratingImage = 'assets/images/glyphs/star.png';

  /// Kartalar tartibi (kalit `seller-stats-<id>`).
  static const ids = ['clients', 'orders', 'earned', 'done', 'response', 'rating'];

  /// Kirish harakati — hamma karta birga (navbat bilan boshlanadi).
  static const introDuration = Duration(milliseconds: 1600);

  /// Son: guruhlar bo'linmas bo'shliq bilan ("1 250"), ro'yxat to'liq
  /// o'qilmagan bo'lsa — "500+".
  static String countText(int n, {bool capped = false}) =>
      '${formatAmount(n).replaceAll(' ', ' ')}${capped ? '+' : ''}';

  /// Reyting: bitta kasr xonasi, `en` dan boshqa tillarda vergul bilan.
  static String ratingText(num v, String lang) {
    final s = v.toStringAsFixed(1);
    return lang == 'en' ? s : s.replaceAll('.', ',');
  }

  /// Qisqa summa ("3,4 mln", "850 ming"), birligi [unitOf] dan: o'sib chiqayotgan son birligi sakramaydi
  /// (yakunda — balans kartasidagi qisqa summa bilan bir xil qoida).
  static String compactLike(AppLocalizations l, num som, num unitOf) {
    final thousands = (unitOf / 1000).round();
    if (unitOf >= 1000000 || thousands >= 1000) {
      final v = som / 1000000;
      final digits = unitOf / 1000000 >= 10 ? 0 : 1;
      final text = v.toStringAsFixed(digits).replaceAll(RegExp(r'\.0$'), '');
      return l.sellerMoneyCompactMln(l.localeName.startsWith('en') ? text : text.replaceAll('.', ','));
    }
    if (unitOf >= 1000) return l.sellerMoneyCompactK('${(som / 1000).round()}');
    return '${som.round()}';
  }

  /// Javob vaqti ([minutes] — daqiqa): "12 daq"; [unitOf] (yakuniy qiymat) 60 dan ko'p bo'lsa — soatda
  /// ("1,5 soat").
  static String responseText(AppLocalizations l, num minutes, {num? unitOf}) {
    if ((unitOf ?? minutes) < 60) return l.sellerStatsMinShort(minutes.round());
    final h = (minutes / 60).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
    return l.sellerStatsHourShort(l.localeName.startsWith('en') ? h : h.replaceAll('.', ','));
  }

  @override
  State<SellerStatsSection> createState() => _SellerStatsSectionState();
}

class _SellerStatsSectionState extends State<SellerStatsSection> with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(vsync: this, duration: SellerStatsSection.introDuration);
  ScrollPosition? _position;
  bool _started = false;
  bool _still = false;
  bool _pending = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = reduceMotionOf(context);
    final p = Scrollable.maybeOf(context)?.position;
    if (!identical(p, _position)) {
      _position?.removeListener(_schedule);
      _position = p;
      if (!_started) p?.addListener(_schedule);
    }
    _schedule();
  }

  @override
  void didUpdateWidget(SellerStatsSection old) {
    super.didUpdateWidget(old);
    _schedule();
  }

  @override
  void dispose() {
    _position?.removeListener(_schedule);
    _intro.dispose();
    super.dispose();
  }

  /// Tekshiruv keyingi kadrdan keyin — joylashuv yangilangach (surish paytida hali eski o'rin bo'ladi).
  void _schedule() {
    if (_started || _pending) return;
    _pending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pending = false;
      _check();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Ma'lumot bor va bo'lim ko'rinib turibdi — harakat boshlanadi (bir marta).
  void _check() {
    if (!mounted || _started || widget.stats.value == null) return;
    if (_still) {
      _begin(animate: false);
    } else if (_visible()) {
      _begin(animate: true);
    }
  }

  void _begin({required bool animate}) {
    _started = true;
    _position?.removeListener(_schedule);
    if (animate) {
      _intro.forward();
    } else {
      _intro.value = 1;
    }
  }

  /// Bo'limning tepasi ko'rinadigan joyga (pastki menyu ustiga) kirdi.
  bool _visible() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    final top = box.localToGlobal(Offset.zero).dy;
    final bottom = top + box.size.height;
    final media = MediaQuery.of(context);
    var viewTop = 0.0;
    var viewBottom = media.size.height;
    final view = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (view is RenderBox && view.attached && view.hasSize) {
      viewTop = view.localToGlobal(Offset.zero).dy;
      viewBottom = viewTop + view.size.height;
    }
    return top < viewBottom - media.padding.bottom - 56 && bottom > viewTop;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final stats = widget.stats;
    final data = stats.value;
    final side = EdgeInsets.symmetric(horizontal: widget.inset);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: side,
          child: SellerHomeHeader(title: l.sellerStatsTitle),
        ),
        const SizedBox(height: 4),
        if (data == null && stats.hasError)
          Padding(
            padding: side,
            child: AppCard(
              key: const ValueKey('seller-stats-error'),
              child: InlineError(error: stats.error, onRetry: widget.onRetry),
            ),
          )
        else
          AnimatedBuilder(
            animation: _intro,
            builder: (context, _) => _StatsBody(
              items: _items(context, data),
              inset: widget.inset,
              onOpen: widget.onOpen,
              // Yuklanayotganda va "Harakatni kamaytirish"da — yakuniy holat (skelet yoki son).
              progress: data == null || _still ? 1 : _intro.value,
            ),
          ),
      ],
    );
  }

  /// Kartalar mazmuni; [s] null — yuklanmoqda.
  static List<_Stat> _items(BuildContext context, SellerStats? s) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final capped = s?.capped ?? false;
    String count(num n) => SellerStatsSection.countText(n.round(), capped: capped);
    _Stat counter(String id, SellerResultsTab tab, String image, String label, SellerStatsCount? c, String? a11y) =>
        _Stat(
          id: id,
          tab: tab,
          image: image,
          label: label,
          sample: '000',
          value: c == null ? null : count(c.value),
          target: c?.value,
          format: count,
          a11y: a11y,
          series: c?.series,
        );
    final r = s?.rating ?? SellerStatsRating.loading;
    final resp = s?.response ?? SellerStatsResponse.loading;
    final earned = s?.earned.value ?? 0;
    final minutes = resp.minutes;
    final noResponse = resp.kind == SellerStatsResponseKind.none || resp.kind == SellerStatsResponseKind.unknown;
    return [
      counter(
        'clients',
        SellerResultsTab.clients,
        SellerStatsSection.clientsImage,
        l.sellerStatsClients,
        s?.clients,
        s == null ? null : l.sellerStatsClientsA11y(count(s.clients.value), s.clients.recent),
      ),
      counter(
        'orders',
        SellerResultsTab.orders,
        SellerStatsSection.ordersImage,
        l.sellerStatsOrders,
        s?.orders,
        s == null ? null : l.sellerStatsOrdersA11y(count(s.orders.value), s.orders.recent),
      ),
      _Stat(
        id: 'earned',
        tab: SellerResultsTab.overview,
        image: SellerStatsSection.earnedImage,
        label: l.sellerStatsEarned,
        sample: l.sellerMoneyCompactMln('0,0'),
        value: s == null ? null : SellerStatsSection.compactLike(l, earned, earned),
        target: s == null ? null : earned,
        format: (v) => SellerStatsSection.compactLike(l, v, earned),
        // Backend yig'masida — komissiyadan keyingi summa (`net_amount`); eski backendda — yakunlangan buyurtmalar narxi.
        a11y: s == null
            ? null
            : s.net
            ? l.sellerStatsEarnedNetA11y(formatSom(earned, lang))
            : l.sellerStatsEarnedA11y(formatSom(earned, lang)),
        series: s?.earned.series,
      ),
      counter(
        'done',
        SellerResultsTab.orders,
        SellerStatsSection.doneImage,
        l.sellerStatsDone,
        s?.done,
        s == null ? null : l.sellerStatsDoneA11y(count(s.done.value)),
      ),
      _Stat(
        id: 'response',
        tab: SellerResultsTab.rating,
        image: SellerStatsSection.responseImage,
        label: l.sellerStatsResponseShort,
        sample: l.sellerStatsMinShort(88),
        value: switch (resp.kind) {
          SellerStatsResponseKind.loading => null,
          SellerStatsResponseKind.value => SellerStatsSection.responseText(l, minutes),
          _ => '—',
        },
        target: resp.kind == SellerStatsResponseKind.value ? minutes : null,
        format: (v) => SellerStatsSection.responseText(l, v, unitOf: minutes),
        muted: noResponse,
        a11y: switch (resp.kind) {
          SellerStatsResponseKind.loading => null,
          SellerStatsResponseKind.value => l.sellerStatsResponseA11y(SellerStatsSection.responseText(l, minutes)),
          _ => l.sellerStatsResponseNoneA11y,
        },
        level: resp.kind == SellerStatsResponseKind.loading ? null : resp.level,
        trend: _Trend.bars,
      ),
      _Stat(
        id: 'rating',
        tab: SellerResultsTab.rating,
        image: SellerStatsSection.ratingImage,
        label: l.sellerStatsRating,
        sample: l.sellerStatsRatingNew,
        value: switch (r.kind) {
          SellerStatsRatingKind.loading => null,
          SellerStatsRatingKind.rated => SellerStatsSection.ratingText(r.value, lang),
          SellerStatsRatingKind.unrated => l.sellerStatsRatingNew,
          SellerStatsRatingKind.unknown => '—',
        },
        target: r.kind == SellerStatsRatingKind.rated ? r.value : null,
        format: (v) => SellerStatsSection.ratingText(v, lang),
        muted: r.kind == SellerStatsRatingKind.unknown,
        a11y: switch (r.kind) {
          SellerStatsRatingKind.loading => null,
          SellerStatsRatingKind.rated => l.sellerStatsRatingA11y(
            SellerStatsSection.ratingText(r.value, lang),
            r.reviews,
          ),
          SellerStatsRatingKind.unrated => l.sellerStatsRatingNewA11y,
          SellerStatsRatingKind.unknown => l.sellerStatsRatingUnknownA11y,
        },
        stars: r.kind == SellerStatsRatingKind.loading ? null : r.stars,
        trend: _Trend.stars,
      ),
    ];
  }
}

/// Kartaning pastki ko'rinishi.
enum _Trend { line, stars, bars }

/// Bitta karta mazmuni.
class _Stat {
  const _Stat({
    required this.id,
    required this.tab,
    required this.image,
    required this.label,
    required this.sample,
    this.value,
    this.target,
    this.format,
    this.muted = false,
    this.a11y,
    this.series,
    this.stars,
    this.level,
    this.trend = _Trend.line,
  });

  /// Kalit: `seller-stats-<id>`.
  final String id;

  /// Bosilganda ochiladigan bo'lim.
  final SellerResultsTab tab;
  final String image;
  final String label;

  /// Son hali yo'q bo'lganda joy o'lchovi uchun namuna.
  final String sample;

  /// Yakuniy matn; null — yuklanmoqda (skelet).
  final String? value;

  /// O'sib chiqadigan son (null — o'smaydi: "Yangi", "—"); [format] uni matnga aylantiradi.
  final num? target;
  final String Function(num v)? format;

  /// "—": ma'lumot yo'q yoki o'qib bo'lmadi.
  final bool muted;

  /// Ekran o'quvchi matni (null — nomning o'zi).
  final String? a11y;

  /// Trend chizig'i ([_Trend.line]).
  final List<int>? series;

  /// Yulduzlar ([_Trend.stars]; null — yuklanmoqda).
  final double? stars;

  /// Tezlik pog'onasi 0–5 ([_Trend.bars]; null — yuklanmoqda).
  final int? level;
  final _Trend trend;

  /// Pastki ko'rinish uchun ma'lumot hali yo'q (skelet).
  bool get loading => switch (trend) {
    _Trend.line => series == null,
    _Trend.stars => stars == null,
    _Trend.bars => level == null,
  };

  /// [t] (0–1) paytidagi matn: yakunda — aynan [value].
  String? textAt(double t) {
    final v = value;
    final goal = target;
    final f = format;
    if (v == null || goal == null || f == null || t >= 1) return v;
    return f(goal * Curves.easeOutCubic.transform(t.clamp(0.0, 1.0)));
  }
}

/// Harakat ulushlari.
abstract final class _Motion {
  /// Bo'lim ulushidan [i]-karta ulushi: kartalar navbat bilan boshlanadi.
  static double card(double progress, int i, int n) {
    if (progress >= 1) return 1;
    const span = 0.62;
    final start = (1 - span) * i / math.max(1, n - 1);
    return ((progress - start) / span).clamp(0.0, 1.0);
  }

  /// [t] ning [from]–[to] oralig'idagi ulushi.
  static double part(double t, double from, double to) => ((t - from) / (to - from)).clamp(0.0, 1.0);
}

/// O'lchov natijasi: karta eni (bitta qatorda), qator suriladimi, matn uslublari va balandliklari.
class _Metrics {
  const _Metrics({
    required this.card,
    required this.scrolls,
    required this.label,
    required this.labelHeight,
    required this.value,
    required this.valueHeight,
  });

  /// Karta eni (hammasida bir xil).
  final double card;

  /// Qator suriladi (hamma karta bir ekranga sig'maydi).
  final bool scrolls;
  final TextStyle label;

  /// Nom qatorining balandligi (hamma kartada bir xil — kartalar bir bo'yda).
  final double labelHeight;
  final TextStyle value;

  /// Son qatorining balandligi (skelet ham shu joyni egallaydi).
  final double valueHeight;

  /// Kartaning ichki eni.
  double get inner => card - _ColumnCard.padding.horizontal;

  /// [width] — bo'lim eni (chekinishlar bilan), [inset] — sahifa chetidan chekinish.
  static _Metrics of(BuildContext context, double width, double inset, List<_Stat> items) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final label = theme.textTheme.bodySmall!.copyWith(
      fontWeight: FontWeight.w500,
      height: 1.25,
      color: cs.onSurfaceVariant,
    );
    final value = TextStyle(
      fontFamily: AppText.display,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: -0.3,
      color: cs.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );

    double widthOf(String text, TextStyle style) {
      painter
        ..text = TextSpan(text: text, style: style)
        ..layout();
      return painter.width;
    }

    /// Bitta qatorda [room] ga sig'adigan ulush (eng ko'pi 1).
    double fit(String text, TextStyle style, double room) {
      var k = 1.0;
      for (var pass = 0; pass < 4; pass++) {
        painter
          ..text = TextSpan(text: text, style: FitText.scaled(style, k))
          ..layout();
        if (painter.width <= room) return k;
        k = k * room / painter.width * 0.99;
      }
      return k;
    }

    double heightOf(TextStyle style) {
      painter
        ..text = TextSpan(text: '0', style: style)
        ..layout();
      return painter.height;
    }

    try {
      // Karta eni nomlar va namunaviy sonlar bo'yicha (son o'qilgach kartalar sakramaydi; uzun son o'zi kichrayadi).
      var labels = 0.0;
      var values = 0.0;
      for (final s in items) {
        labels = math.max(labels, widthOf(s.label, label));
        values = math.max(values, widthOf(s.sample, value));
      }
      final stars = _Stars.widthFor(_Stars.minSize);
      final pad = _ColumnCard.padding.horizontal;
      final comfy = math.max(math.max(labels, values), stars) / 0.98 + pad;
      final least =
          math.max(
                math.max(labels * SellerStatsSection.minLabelScale, values * SellerStatsSection.minValueScale),
                stars,
              ) /
              0.98 +
          pad;
      const gap = SellerStatsSection.gap;
      final n = items.length;
      // Hammasi bir ekranga sig'sa (planshet) — surilmaydi, ekran eniga teng.
      final even = (width - 2 * inset - (n - 1) * gap) / n;
      var card = even;
      final scrolls = even < comfy;
      if (scrolls) {
        // Boshidagi chekinishdan keyin ko'rinadigan joy (oxirgi chekinish qator bilan suriladi).
        final room = width - inset;
        card = math.max(
          least,
          math.min((room - 3 * gap) / SellerStatsSection.visibleCards, SellerStatsSection.maxCardWidth),
        );
        // Chetdagi karta bo'lagi: juda kichik bo'lsa — bitta karta kamroq, deyarli to'liq bo'lsa — o'sha kartalar
        // soni; ikkalasida ham karta kengayadi va bo'lak ≈ 40 %.
        final full = ((room + gap) / (card + gap)).floor();
        final peek = room - full * (card + gap);
        final tiny = peek < SellerStatsSection.peekMin;
        if (full < n && (tiny || peek > card - SellerStatsSection.peekHidden)) {
          final k = tiny ? full - 1 : full;
          if (k >= 1) card = math.max(card, (room - k * gap) / (k + SellerStatsSection.peekTarget));
        }
      }
      final inner = card - pad;
      var kl = 1.0;
      var kv = 1.0;
      for (final s in items) {
        kl = math.min(kl, fit(s.label, label, inner * 0.98));
        kv = math.min(kv, fit(s.value ?? s.sample, value, inner * 0.98));
      }
      final l = FitText.scaled(label, kl);
      final v = FitText.scaled(value, kv);
      return _Metrics(
        card: card,
        scrolls: scrolls,
        label: l,
        labelHeight: heightOf(l),
        value: v,
        valueHeight: heightOf(v),
      );
    } finally {
      painter.dispose();
    }
  }
}

/// Kartalar — doim bitta qatorda: sig'sa ekran eniga teng, sig'masa yonga suriladi (sahifa chetidan chetiga).
class _StatsBody extends StatelessWidget {
  const _StatsBody({required this.items, required this.inset, required this.onOpen, required this.progress});

  final List<_Stat> items;

  /// Sahifa chetidan chekinish ([SellerStatsSection.inset]).
  final double inset;
  final ValueChanged<SellerResultsTab>? onOpen;

  /// Kirish harakati ulushi (1 — yakuniy holat).
  final double progress;

  VoidCallback? _tap(_Stat s) {
    final open = onOpen;
    return open == null ? null : () => open(s.tab);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final m = _Metrics.of(context, c.maxWidth, inset, items);
      final n = items.length;
      final cards = [
        for (final (i, s) in items.indexed)
          _ColumnCard(stat: s, metrics: m, t: _Motion.card(progress, i, n), onTap: _tap(s)),
      ];
      if (!m.scrolls) {
        return Padding(
          key: const ValueKey('seller-stats-row'),
          padding: EdgeInsets.symmetric(horizontal: inset),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, card) in cards.indexed) ...[
                if (i > 0) const SizedBox(width: SellerStatsSection.gap),
                Expanded(child: card),
              ],
            ],
          ),
        );
      }
      return SingleChildScrollView(
        key: const ValueKey('seller-stats-row'),
        scrollDirection: Axis.horizontal,
        // Pastdan-tepadan 2 pt: kartalar soyasi kesilmasin; sahifa chetidan chetiga bo'lsa — kesilmaydi ham.
        padding: EdgeInsets.symmetric(horizontal: inset, vertical: 2),
        clipBehavior: inset > 0 ? Clip.none : Clip.hardEdge,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, card) in cards.indexed) ...[
              if (i > 0) const SizedBox(width: SellerStatsSection.gap),
              SizedBox(width: m.card, child: card),
            ],
          ],
        ),
      );
    },
  );
}

/// Ekran o'quvchi uchun bitta tugun (karta bitta jumla bo'lib o'qiladi;
/// bosiladigan bo'lsa — tugma).
Widget _semantics(_Stat s, Widget card, VoidCallback? onTap) => Semantics(
  container: true,
  button: onTap != null,
  label: s.a11y ?? s.label,
  onTap: onTap,
  child: ExcludeSemantics(child: card),
);

/// Glif: "Bo'limlar" kartalaridagidek 5:4 joyda (keng belgi kichik ko'rinmasin), chapga tekislangan, fonsiz va
/// brend ko'kida. Kirishda yengil "otilib" chiqadi ([t]).
Widget _glyph(BuildContext context, _Stat s, double height, double t) {
  final g = _Motion.part(t, 0, 0.45);
  final image = Image.asset(
    s.image,
    width: height * 1.25,
    height: height,
    alignment: AlignmentDirectional.centerStart,
    color: Theme.of(context).colorScheme.primary,
    colorBlendMode: BlendMode.srcIn,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
  if (g >= 1) return image;
  return Opacity(
    opacity: _Motion.part(g, 0, 0.6),
    child: Transform.scale(
      scale: 0.55 + 0.45 * Curves.easeOutBack.transform(g),
      alignment: AlignmentDirectional.centerStart.resolve(Directionality.of(context)),
      child: image,
    ),
  );
}

/// Son (yoki yuklanayotganda — skelet); kirishda 0 dan o'sib chiqadi.
Widget _value(BuildContext context, _Stat s, _Metrics m, double t) {
  final v = s.textAt(_Motion.part(t, 0.05, 0.95));
  if (v == null) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Skeleton(width: 44, height: m.valueHeight * 0.7, radius: 6),
    );
  }
  final cs = Theme.of(context).colorScheme;
  final text = FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(
      v,
      maxLines: 1,
      softWrap: false,
      style: s.muted ? m.value.copyWith(color: cs.onSurfaceVariant) : m.value,
    ),
  );
  final o = _Motion.part(t, 0.05, 0.3);
  return o >= 1 ? text : Opacity(opacity: o, child: text);
}

/// Pastki ko'rinish: chiziq, yulduzlar, ustunchalar yoki (yuklanayotganda) skelet; [width] — joy eni.
Widget _trend(_Stat s, double width, double t) {
  final p = _Motion.part(t, 0.15, 1);
  if (s.loading) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Skeleton(
        width: switch (s.trend) {
          _Trend.line => null,
          _Trend.stars => _Stars.widthFor(_Stars.sizeFor(width)),
          _Trend.bars => _SpeedBars.widthFor(_Stars.sizeFor(width)),
        },
        height: 8,
        radius: 4,
      ),
    );
  }
  return switch (s.trend) {
    _Trend.line => Sparkline(values: s.series!, progress: Curves.easeInOutCubic.transform(p)),
    _Trend.stars => Align(
      alignment: AlignmentDirectional.centerStart,
      child: _Stars(stars: s.stars!, size: _Stars.sizeFor(width), t: p),
    ),
    _Trend.bars => Align(
      alignment: AlignmentDirectional.centerStart,
      child: _SpeedBars(level: s.level!, unit: _Stars.sizeFor(width), t: p),
    ),
  };
}

/// Ustunli karta: glif, nom, son, ko'rinish — ustma-ust.
class _ColumnCard extends StatelessWidget {
  const _ColumnCard({required this.stat, required this.metrics, required this.t, this.onTap});

  final _Stat stat;
  final _Metrics metrics;

  /// Kirish harakati ulushi (1 — yakuniy).
  final double t;
  final VoidCallback? onTap;

  static const padding = EdgeInsets.fromLTRB(12, 14, 12, 12);
  static const glyph = 24.0;
  static const trendHeight = 20.0;

  @override
  Widget build(BuildContext context) {
    final m = metrics;
    return _semantics(
      stat,
      AppCard(
        key: ValueKey('seller-stats-${stat.id}'),
        padding: padding,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: glyph, child: _glyph(context, stat, glyph, t)),
            const SizedBox(height: 10),
            SizedBox(
              height: m.labelHeight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(stat.label, maxLines: 1, softWrap: false, style: m.label),
              ),
            ),
            const SizedBox(height: 2),
            SizedBox(height: m.valueHeight, child: _value(context, stat, m, t)),
            const SizedBox(height: 10),
            SizedBox(height: trendHeight, width: double.infinity, child: _trend(stat, m.inner, t)),
          ],
        ),
      ),
      onTap,
    );
  }
}

/// 5 yulduz: to'ldirilgani va yarimtasi — oltin (ilovadagi yagona baho rangi), qolgani — kulrang chiziq.
/// Kirishda birin-ketin "otilib" chiqadi ([t]).
class _Stars extends StatelessWidget {
  const _Stars({required this.stars, required this.size, this.t = 1});

  /// 0..5, yarimtalik aniqlikda.
  final double stars;
  final double size;
  final double t;

  static const gap = 2.0;
  static const minSize = 8.0;
  static const maxSize = 12.0;

  static double widthFor(double size) => size * 5 + gap * 4;

  /// [width] ga sig'adigan yulduz o'lchami.
  static double sizeFor(double width) => ((width - gap * 4) / 5).clamp(minSize, maxSize);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final gold = AppColors.rating(cs);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++) ...[
          if (i > 1) const SizedBox(width: gap),
          Transform.scale(
            scale: t >= 1 ? 1 : Curves.easeOutBack.transform(_Motion.part(t, (i - 1) * 0.12, (i - 1) * 0.12 + 0.4)),
            child: Icon(
              stars >= i ? AppIcons.starFill : (stars >= i - 0.5 ? AppIcons.starHalf : AppIcons.star),
              size: size,
              color: stars >= i - 0.5 ? gold : cs.outline,
            ),
          ),
        ],
      ],
    );
  }
}

/// Javob tezligi: 5 ta ko'tariluvchi ustuncha (signal kabi) — [level] tasi brend ko'kida, qolgani xira. Kirishda
/// birin-ketin o'sib chiqadi ([t]).
class _SpeedBars extends StatelessWidget {
  const _SpeedBars({required this.level, required this.unit, this.t = 1});

  /// 0–5.
  final int level;

  /// Bitta ustuncha eni ([_Stars] o'lchamiga mos).
  final double unit;
  final double t;

  static double widthFor(double unit) => unit * 5 + _Stars.gap * 4;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      key: const ValueKey('seller-stats-speed'),
      width: widthFor(unit),
      height: _ColumnCard.trendHeight,
      child: CustomPaint(
        painter: SpeedBarsPainter(level: level, t: t, on: cs.primary, off: cs.outlineVariant),
      ),
    );
  }
}

/// [_SpeedBars] chizuvchisi (testlar pog'onani shu yerdan o'qiydi).
class SpeedBarsPainter extends CustomPainter {
  SpeedBarsPainter({required this.level, required this.t, required this.on, required this.off});

  /// 0–5: shuncha ustuncha [on] rangida.
  final int level;

  /// Kirish ulushi (1 — to'liq).
  final double t;
  final Color on;
  final Color off;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = _Stars.gap;
    final w = (size.width - gap * 4) / 5;
    for (var i = 0; i < 5; i++) {
      final grow = t >= 1 ? 1.0 : Curves.easeOutCubic.transform(_Motion.part(t, i * 0.1, i * 0.1 + 0.45));
      if (grow <= 0) continue;
      final full = size.height * (0.36 + 0.16 * i);
      final h = math.max(w * 0.6, full * grow);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(i * (w + gap), size.height - h, w, h),
        Radius.circular(math.min(w / 2, 2.5)),
      );
      canvas.drawRRect(rect, Paint()..color = i < level ? on : off);
    }
  }

  @override
  bool shouldRepaint(SpeedBarsPainter old) => old.level != level || old.t != t || old.on != on || old.off != off;
}

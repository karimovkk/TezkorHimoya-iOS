import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/phone_mockup.dart';
import 'package:tezkor_himoya_app/core/widgets/section_header.dart' show BalancedTitle;
import 'package:tezkor_himoya_app/features/payments/ui/plan_capability.dart';
import 'package:tezkor_himoya_app/features/payments/ui/plans_motion.dart';

/// Tariflar vitrinasi (2026-11-20, foydalanuvchi namunasi — telefonda ilova
/// ekrani, ostida imkoniyat nomi, izoh va nuqtalar): tanlangan oila
/// imkoniyatlari slaydlari.
///
/// - Kod bilan chizilgan 3D telefon ([PhoneMockup]) ichida ilovaning haqiqiy
///   ekrani (joriy til rasmi, yo'q bo'lsa — o'zbekcha); telefonning pastki
///   qismi fonga singib ketadi, matn uning ustida. Ortida ko'k nur.
/// - Surish bilan almashadi: matn barmoq ortidan suriladi, telefondagi ekran
///   ham xuddi shu ulushda yonga suriladi (ikki ekran ustma-ust chiqmaydi).
///   Har [interval] da o'zi keyingisiga o'tadi — bir aylana (har imkoniyat bir
///   marta, birinchisiga qaytguncha), so'ng tinch: hech kim tegmasa kadr yo'q
///   (2026-11-21, qizish qoidasi). Barmoq tekkanda, sahifa qayta ko'ringanda
///   yoki ekran o'quvchi bilan surilganda — yana bir aylana.
/// - Slayd almashganda (va paydo bo'lganda) telefon bir marta yengil "nafas
///   oladi" ([breath]), so'ng tinch turadi — slaydlar orasida kadr yo'q. Oila
///   almashganda telefon aylanib kirib keladi.
/// - Matn nuqtalar ustida, pastga tekislangan (qisqa slaydda ham nuqtalardan
///   uzilmaydi); qatorlari teng, oxirgi qatorda bitta so'z qolmaydi.
/// - To'xtaydi: barmoq tekkanda (qo'yib yuborilgach to'liq [interval] kutadi),
///   ro'yxatda ekrandan chiqqanda ([active]), ustida boshqa sahifa yoki ilova
///   fonda bo'lsa. "Harakatni kamaytirish"da (Android va iOS) — hammasi
///   harakatsiz, o'zi almashmaydi; ekran o'quvchida o'zi almashmaydi.
/// - Ekran o'quvchi: bitta element — imkoniyat nomi va izohi, "2/5" qiymati,
///   oldinga/orqaga surish amallari bilan. Telefon yashirin.
class PlanShowcase extends StatefulWidget {
  const PlanShowcase({super.key, required this.capabilities, this.active = true, this.interval = defaultInterval});

  final List<PlanCapability> capabilities;

  /// Vitrina ko'rinib turibdi (sahifa pastga surilsa — false).
  final bool active;
  final Duration interval;

  static const defaultInterval = Duration(milliseconds: 4500);

  /// Bitta almashish (o'zi o'tganda).
  static const slide = Duration(milliseconds: 650);

  /// Telefonning bir "nafasi" (slayd almashgandan keyin; so'ng tinch).
  static const breath = Duration(milliseconds: 1600);

  /// Oila almashganda telefonning aylanib kirishi.
  static const swing = Duration(milliseconds: 560);

  /// Matn telefonning so'nayotgan pastki qismi ustiga shuncha chiqadi.
  static const _overlap = 46.0;

  /// Telefonning ko'rinadigan (so'nmagan) qismi balandligi — ekran balandligiga qarab.
  static double stageOf(Size screen, EdgeInsets padding) =>
      ((screen.height - padding.vertical) * 0.30).clamp(130.0, 250.0).toDouble();

  /// Telefon korpusining eni.
  static double phoneWidthOf(double stage) => stage * 0.9;

  @override
  State<PlanShowcase> createState() => _PlanShowcaseState();
}

class _PlanShowcaseState extends State<PlanShowcase> with TickerProviderStateMixin {
  int get _count => widget.capabilities.length;
  late final int _start = _count * 1000;
  late final PageController _page = PageController(initialPage: _start);
  late final AnimationController _float = AnimationController(vsync: this, duration: PlanShowcase.breath);
  late final AnimationController _swing = AnimationController(vsync: this, duration: PlanShowcase.swing);
  late final AppLifecycleListener _life;
  ValueListenable<TickerModeData>? _ticker;
  Timer? _timer;

  late int _index = _start;
  final _pointers = <int>{};
  bool _shown = true;
  bool _foreground = true;
  bool _reduceMotion = false;
  bool _screenReader = false;
  bool _swung = false;

  /// Shu aylanada qolgan o'zi almashishlar (0 — tinch, taymer yo'q).
  late int _autoLeft = _count;

  /// Oxirgi tekshiruvda harakat mumkin edi (ko'rinmay turib qaytganda — bir "nafas").
  bool _moving = false;

  /// Ekranda yechilgan o'lchamdagi rasmlar (yozuv → rasm).
  String _lang = '';
  int _decodeWidth = 0;
  List<ImageProvider> _images = const [];
  List<ImageProvider> _fallbacks = const [];

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onStateChange: (s) {
        _foreground = s == AppLifecycleState.resumed;
        _sync();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.of(context);
    _reduceMotion = media.disableAnimations || media.reduceMotion;
    _screenReader = media.accessibleNavigation;
    if (!_swung) {
      _swung = true;
      // Paydo bo'lganda (sahifa ochilishi, oila almashishi) telefon aylanib kiradi.
      if (_reduceMotion) {
        _swing.value = 1;
      } else {
        _swing.forward();
      }
    }
    _prepareImages(media);
    _listenTicker();
    _sync();
  }

  @override
  void didUpdateWidget(PlanShowcase old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active || old.interval != widget.interval) {
      _stopTimer();
      _sync();
    }
  }

  @override
  void activate() {
    super.activate();
    _listenTicker();
    _sync();
  }

  @override
  void deactivate() {
    _stopTimer();
    super.deactivate();
  }

  @override
  void dispose() {
    _stopTimer();
    _ticker?.removeListener(_onTicker);
    _life.dispose();
    _float.dispose();
    _swing.dispose();
    _page.dispose();
    super.dispose();
  }

  /// Rasmlar telefon ekrani o'lchamida yechiladi va oldindan keshlanadi
  /// (almashishda birinchi kadr kechikmasin).
  void _prepareImages(MediaQueryData media) {
    final lang = PlanCapability.languageOf(Localizations.localeOf(context));
    final phone = PlanShowcase.phoneWidthOf(PlanShowcase.stageOf(media.size, media.padding));
    final screen = phone - 2 * PhoneMockup.bezelOf(phone);
    final decode = math.min(PlanCapability.shotWidth, (screen * media.devicePixelRatio).ceil());
    if (decode <= 0 || (lang == _lang && decode == _decodeWidth)) return;
    _lang = lang;
    _decodeWidth = decode;
    ImageProvider of(String path) => ResizeImage.resizeIfNeeded(decode, null, AssetImage(path));
    _images = [for (final c in widget.capabilities) of(c.asset(lang))];
    _fallbacks = [for (final c in widget.capabilities) of(c.asset('uz'))];
    for (final image in _images) {
      unawaited(precacheImage(image, context, onError: (_, _) {}));
    }
  }

  /// Sahifa ko'rinishini kuzatish: ustiga sahifa ochilganda `TickerMode` o'chadi.
  void _listenTicker() {
    final next = TickerMode.getValuesNotifier(context);
    if (identical(next, _ticker)) return;
    _ticker?.removeListener(_onTicker);
    _ticker = next..addListener(_onTicker);
    _shown = next.value.enabled;
  }

  void _onTicker() {
    _shown = _ticker?.value.enabled ?? true;
    _sync();
  }

  bool get _visible => mounted && _shown && _foreground && widget.active;

  /// "Nafas" va o'zi almashishni holatga moslaydi.
  void _sync() {
    if (!mounted) return;
    final move = _visible && !_reduceMotion;
    if (!move && _float.isAnimating) {
      // Ko'rinmayapti yoki harakat o'chirildi — tinch holat (ko'zga ko'rinmaydi).
      _float
        ..stop()
        ..value = 0;
    }
    // Paydo bo'lganda va ekranga qaytganda — bir "nafas" va yangi aylana.
    if (move && !_moving) {
      _autoLeft = _count;
      _breathe();
    }
    _moving = move;
    if (move && !_screenReader && _pointers.isEmpty && _count > 1 && _autoLeft > 0) {
      _timer ??= Timer.periodic(widget.interval, (_) => _advance());
    } else {
      _stopTimer();
    }
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// Telefon bir marta yengil ko'tarilib qaytadi; keyin [_float] to'xtaydi (kadr yo'q).
  void _breathe() {
    if (!mounted || !_visible || _reduceMotion) return;
    unawaited(_float.forward(from: 0));
  }

  /// Taymer boshidan: keyingi o'zi almashish to'liq [PlanShowcase.interval] dan keyin.
  void _restartTimer() {
    _stopTimer();
    _sync();
  }

  void _advance() {
    if (!_page.hasClients || _page.position.isScrollingNotifier.value) return;
    if (_autoLeft <= 0) {
      _stopTimer();
      return;
    }
    _autoLeft--;
    unawaited(_page.animateToPage(_index + 1, duration: PlanShowcase.slide, curve: Curves.easeInOutCubic));
    // Aylana tugadi — keyingi tegishgacha tinch.
    if (_autoLeft <= 0) _stopTimer();
  }

  void _go(int delta) {
    if (!_page.hasClients) return;
    final target = _index + delta;
    _autoLeft = _count;
    if (_reduceMotion) {
      _page.jumpToPage(target);
    } else {
      unawaited(_page.animateToPage(target, duration: PlanShowcase.slide, curve: Curves.easeInOutCubic));
    }
    _restartTimer();
  }

  void _onPointer(PointerEvent e, {required bool down}) {
    if (down) {
      _pointers.add(e.pointer);
    } else {
      _pointers.remove(e.pointer);
    }
    _autoLeft = _count;
    _restartTimer();
  }

  double get _pageValue {
    if (!_page.hasClients || !_page.position.hasContentDimensions) return _index.toDouble();
    return _page.page ?? _index.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    assert(_count > 0, 'PlanShowcase needs at least one capability');
    final l = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    final stage = PlanShowcase.stageOf(media.size, media.padding);
    final textTop = 14 + stage - PlanShowcase._overlap;
    final caps = widget.capabilities;
    final current = caps[_index % _count];
    final position = _index % _count + 1;

    Widget texts(PlanCapability c) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: _SlideText(title: c.title(l), text: c.text(l)),
    );

    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            _Glow(stage: stage),
            Positioned(top: 0, left: 0, right: 0, child: _stage(stage)),
            // O'lcham: eng baland slayd matni (hamma slayd bir xil joy egallaydi — sahifa sakramaydi). Matn pastga
            // tekislangan: qisqa slayd nuqtalardan uzilmaydi, bo'sh joy telefonning so'nayotgan qismiga tushadi.
            Padding(
              padding: EdgeInsets.only(top: textTop),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  for (final c in caps)
                    Visibility(
                      visible: false,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: texts(c),
                    ),
                ],
              ),
            ),
            Positioned.fill(
              child: Listener(
                onPointerDown: (e) => _onPointer(e, down: true),
                onPointerUp: (e) => _onPointer(e, down: false),
                onPointerCancel: (e) => _onPointer(e, down: false),
                child: PageView.builder(
                  controller: _page,
                  allowImplicitScrolling: !_screenReader,
                  onPageChanged: (i) {
                    setState(() => _index = i);
                    _breathe();
                  },
                  itemBuilder: (context, i) => Padding(
                    padding: EdgeInsets.only(top: textTop),
                    child: Align(alignment: Alignment.bottomCenter, child: texts(caps[i % _count])),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_count > 1) ...[const SizedBox(height: 14), _Dots(count: _count, index: _index % _count)],
      ],
    );

    return Semantics(
      container: true,
      label: '${l.paymentsShowcaseLabel}. ${current.title(l)}. ${current.text(l)}',
      value: _count > 1 ? l.paymentsShowcasePage(position, _count) : null,
      increasedValue: _count > 1 ? l.paymentsShowcasePage(position % _count + 1, _count) : null,
      decreasedValue: _count > 1 ? l.paymentsShowcasePage((position + _count - 2) % _count + 1, _count) : null,
      onIncrease: _count > 1 ? () => _go(1) : null,
      onDecrease: _count > 1 ? () => _go(-1) : null,
      child: ExcludeSemantics(child: body),
    );
  }

  /// Telefon: pastki qismi fonga singib ketadi; suzadi va burilishi nafas oladi.
  Widget _stage(double stage) {
    final phone = PlanShowcase.phoneWidthOf(stage);
    // Niqob: rangi emas, shaffofligi muhim (pastga qarab so'nadi).
    final mask = Theme.of(context).colorScheme.onPrimary;
    return IgnorePointer(
      child: RepaintBoundary(
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [mask, mask, mask.withValues(alpha: 0)],
            stops: const [0, 0.45, 0.94],
          ).createShader(r),
          child: ClipRect(
            child: SizedBox(
              height: stage + 14 - PlanShowcase._overlap * 0.35,
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minWidth: 0,
                minHeight: 0,
                maxWidth: double.infinity,
                maxHeight: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_float, _swing, _page]),
                    builder: (context, _) {
                      // "Nafas": 0 → 1 → 0 (yumshoq), tinch holatda 0.
                      final bob = math.sin(math.pi * Curves.easeInOut.transform(_float.value));
                      final swing = Curves.easeOutCubic.transform(_swing.value);
                      final page = _pageValue;
                      final base = page.floor();
                      final blend = page - base;
                      final a = widget.capabilities[base % _count];
                      final b = widget.capabilities[(base + 1) % _count];
                      return Opacity(
                        opacity: swing.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, -4 * bob + (1 - swing) * 24),
                          child: PhoneMockup(
                            width: phone,
                            // Tinch holatda (va "Harakatni kamaytirish"da) — aynan namunadagi burilish.
                            tilt: 1 - 0.04 * bob + (1 - swing) * 1.4,
                            lightStatus: (blend < 0.5 ? a : b).darkScreen,
                            // Ekranlar matn bilan bir ulushda yonga suriladi (ustma-ust chiqmaydi).
                            screen: Stack(
                              fit: StackFit.expand,
                              children: [
                                FractionalTranslation(translation: Offset(-blend, 0), child: _shot(base % _count)),
                                if (blend > 0.001)
                                  FractionalTranslation(
                                    translation: Offset(1 - blend, 0),
                                    child: _shot((base + 1) % _count),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Ekran rasmi: ekran enida, yuqoridan (pastki qismi fonga singib ketadi).
  Widget _shot(int i) {
    if (i >= _images.length) return const SizedBox.shrink();
    Widget image(ImageProvider provider, {ImageErrorWidgetBuilder? onError}) => Image(
      image: provider,
      fit: BoxFit.fitWidth,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      errorBuilder: onError,
    );
    return image(_images[i], onError: (_, _, _) => image(_fallbacks[i], onError: (_, _, _) => const SizedBox.shrink()));
  }
}

/// Telefon ortidagi ko'k nur.
class _Glow extends StatelessWidget {
  const _Glow({required this.stage});

  final double stage;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Positioned(
      top: -stage * 0.12,
      child: IgnorePointer(
        child: Container(
          width: stage * 1.9,
          height: stage * 1.45,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                cs.primary.withValues(alpha: 0.5),
                cs.primary.withValues(alpha: 0.14),
                cs.primary.withValues(alpha: 0),
              ],
              stops: const [0, 0.48, 1],
            ),
          ),
        ),
      ),
    );
  }
}

/// Slayd matni: sarlavha va izoh — ikkalasi markazda, qatorlari teng bo'lingan
/// (oxirgi qatorda bitta so'z qolmaydi, so'z bo'linmaydi).
class _SlideText extends StatelessWidget {
  const _SlideText({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CenteredBalancedText(
          title,
          title: true,
          style: TextStyle(
            fontFamily: AppText.display,
            fontSize: 22,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: cs.onPrimary,
          ),
        ),
        const SizedBox(height: 6),
        // Katta matnda eng uzun so'z ham sig'adi (shrift biroz kichrayadi, so'z bo'linmaydi).
        _CenteredBalancedText(
          text,
          style: TextStyle(
            fontFamily: AppText.body,
            fontSize: 14.5,
            height: 1.38,
            color: cs.onPrimary.withValues(alpha: 0.74),
          ),
        ),
      ],
    );
  }
}

/// Markazlashgan, qatorlari teng matn ([_balanced]): sarlavha ([title] —
/// ko'pi bilan ikki qator, kerak bo'lsa shrift [BalancedTitle] qoidasida
/// kichrayadi) yoki izoh (eng uzun so'z sig'guncha kichrayadi, eng kami 0,7).
class _CenteredBalancedText extends StatelessWidget {
  const _CenteredBalancedText(this.text, {required this.style, this.title = false});

  final String text;
  final TextStyle style;
  final bool title;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    // O'lchov va chizish bir xil uslubda (DefaultTextStyle bilan qo'shilgan).
    final style = DefaultTextStyle.of(context).style.merge(this.style);
    return LayoutBuilder(
      builder: (context, c) {
        final fit = _balanced(text, style, c.maxWidth, scaler, direction, title: title);
        return Center(
          child: SizedBox(
            width: fit.width,
            child: Text(fit.text, textAlign: TextAlign.center, style: fit.style),
          ),
        );
      },
    );
  }
}

typedef _Balanced = ({String text, double width, TextStyle style});

/// Slayd o'lchovlari keshi (har almashishda qayta hisoblanmasin; matn va en o'zgarmaydi).
final _balancedMemo = <Object, _Balanced>{};

/// [text] ning markazdagi teng qatorli joylashuvi [maxWidth] da: shrift
/// (sarlavha — ≤ 2 qator va bo'linmas bo'laklar sig'guncha; izoh — eng uzun so'z
/// sig'guncha), qator soni o'zgarmaydigan eng tor en va — oxirgi qatorda bitta
/// so'z qolsa — oxirgi ikki so'zi bo'linmas bo'shliq bilan bog'langan matn
/// (bog'langan bo'lak enga sig'sagina).
_Balanced _balanced(
  String text,
  TextStyle style,
  double maxWidth,
  TextScaler scaler,
  TextDirection direction, {
  required bool title,
}) {
  final key = (text, style, maxWidth, scaler, direction, title);
  final hit = _balancedMemo[key];
  if (hit != null) return hit;
  TextStyle fitted;
  if (title) {
    final size = style.fontSize ?? 16;
    final b = BalancedTitle.layout(text: text, style: style, width: maxWidth, scaler: scaler, direction: direction);
    // Bo'linmas bo'shliq (masalan, "yordam — …" dagi tire oldida) bilan bog'langan so'zlar — bitta bo'lak:
    // u ham sig'sin (kerak bo'lsa shrift yana kichrayadi).
    final scaled = style.copyWith(fontSize: size * b.scale);
    final chunk = FitText.fit(text, scaled, scaler: scaler, direction: direction, maxWidth: maxWidth);
    fitted = FitText.scaled(scaled, chunk.scale);
  } else {
    final k = FitText.fit(text, style, scaler: scaler, direction: direction, maxWidth: maxWidth, minScale: 0.7).scale;
    fitted = FitText.scaled(style, k);
  }

  final painter = TextPainter(textDirection: direction, textScaler: scaler, textAlign: TextAlign.center);
  void layout(String t, double w) => painter
    ..text = TextSpan(text: t, style: fitted)
    ..layout(maxWidth: w);
  int lines(String t, double w) {
    layout(t, w);
    return painter.computeLineMetrics().length;
  }

  double chunkWidth(String t) {
    layout(t, double.infinity);
    return painter.minIntrinsicWidth;
  }

  // Qator soni [maxWidth] dagidek qoladigan eng tor en (qatorlar teng bo'ladi).
  double narrowest(String t) {
    final n = lines(t, maxWidth);
    if (n < 2) return maxWidth;
    var lo = math.min(maxWidth, chunkWidth(t));
    var hi = maxWidth;
    for (var i = 0; i < 14; i++) {
      final mid = (lo + hi) / 2;
      if (lines(t, mid) > n) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return hi;
  }

  // Oxirgi qatorda bitta so'z (bo'shliqsiz bo'lak) qolganmi.
  bool lonelyLast(String t, double w) {
    layout(t, w);
    if (painter.computeLineMetrics().length < 2) return false;
    final last = painter.getLineBoundary(TextPosition(offset: t.length));
    return !t.substring(last.start, last.end).trim().contains(_wordGap);
  }

  // Chiziladigan en: eng tor en (yaxlitlash zaxirasi bilan), eng uzun bo'lakdan tor emas.
  double finalWidth(String t) => math.min(maxWidth, math.max(narrowest(t), chunkWidth(t)).ceilToDouble() + 1);

  var t = text;
  var width = finalWidth(t);
  // Tekshiruv chiziladigan enda (biroz kengroq enda qatorlar boshqacha bo'linishi mumkin).
  if (lonelyLast(t, width)) {
    final cut = t.lastIndexOf(' ');
    if (cut > 0) {
      final bound = '${t.substring(0, cut)}\u00A0${t.substring(cut + 1)}';
      final need = chunkWidth(bound);
      // Bog'langan juftlik sig'masa — shrift biroz kichrayadi (sarlavha 0,8 gacha, izoh 0,7 gacha); undan
      // ham sig'masa — bog'lanmaydi (so'zni bo'lmaslik muhimroq).
      final shrink = need <= maxWidth ? 1.0 : maxWidth / need * 0.99;
      final floor = (style.fontSize ?? 16) * (title ? 0.8 : 0.7);
      if ((fitted.fontSize ?? 16) * shrink >= floor) {
        fitted = FitText.scaled(fitted, shrink);
        t = bound;
        width = finalWidth(t);
      }
    }
  }
  painter.dispose();
  final result = (text: t, width: width, style: fitted);
  if (_balancedMemo.length > 96) _balancedMemo.clear();
  _balancedMemo[key] = result;
  return result;
}

/// So'zlar orasidagi bo'shliq (oddiy yoki bo'linmas).
final _wordGap = RegExp('[ \u00A0]');

/// Nuqtalar: joriysi — cho'zilgan oq kapsula. Faqat ko'rsatkich (bosilmaydi):
/// slaydlar surish bilan, o'zi va ekran o'quvchida — oldinga/orqaga amali
/// bilan almashadi.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final duration = plansDuration(context, const Duration(milliseconds: 240));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: cs.onPrimary.withValues(alpha: i == index ? 1 : 0.32),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}

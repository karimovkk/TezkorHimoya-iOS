import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:go_router/go_router.dart' show StatefulNavigationShell;
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';

/// Pastki menyuli qobiq (mijoz va advokat/yurist) — TH AI tabida menyu yashirinadi.
///
/// 2026-12-03 (egasi: "AI ga kirganda bottom bar qolib ketyapti: bottom bar pastga kirib ketib, o'rniga silliq AI
/// input chiqishi kerak"; telefonda sinab: "silliq animatsiya qo'yish kerak — bir daniga yo'q bo'lib paydo
/// bo'lyapti"). [immersiveIndex] tab tanlanganda bitta harakat (320 ms, [curve]):
/// - pastki menyu to'liq o'lchamida, joyi o'zgarmay ekran ostiga suriladi (iOS'dagi tizim menyusi — platform view:
///   daraxtdan olinmaydi va qayta yaratilmaydi, faqat suriladi); joyi tushib bo'lgach yig'iladi;
/// - AI sahifasi oldingi tab ustida so'nib, sal kattadan o'z o'lchamiga kelib chiqadi ([TabBranchStack]; oradagi
///   kadrlarda oldingi tab tagida ko'rinib turadi — oq kadr yo'q), savol maydoni menyu o'rniga pastdan ko'tariladi
///   ([TabShellRise]); holat paneli (soat, batareya) AI sahifasi yarmidan ko'p ko'ringanda oqaradi;
/// - boshqa tabga o'tilganda — o'sha harakat teskari.
///
/// Sekin kadr harakatni "yeb" qo'ymaydi: bir kadrda [maxStep] dan ko'p siljimaydi (AI sahifasi birinchi marta
/// qurilayotgan og'ir kadr ham harakatni sakratmaydi). "Harakatni kamaytirish"da — darhol; tinch turganda kadr yo'q.
///
/// Menyusiz tabdan chiqish — [TabShellScope.leaveOf] (AI sarlavhasidagi "orqaga") va Android'ning tizim "orqaga"si:
/// oxirgi tanlangan boshqa tab (bo'lmasa — birinchisi).
class TabShellScaffold extends StatefulWidget {
  const TabShellScaffold({
    super.key,
    required this.body,
    required this.bar,
    required this.currentIndex,
    required this.immersiveIndex,
    required this.onSelect,
    this.extendBody = false,
  });

  /// Qobiq tanasi (router shoxchalari; [tabBranchContainer] bilan).
  final Widget body;

  /// Pastki menyu (`AppTabBar`).
  final Widget bar;

  final int currentIndex;

  /// Menyusiz tab (TH AI).
  final int immersiveIndex;

  /// Tab tanlash (menyudagi bosish bilan bir xil yo'l — qulf va qayta o'qish qoidalari o'sha yerda).
  final ValueChanged<int> onSelect;

  /// Kontent menyu ostidan o'tadi (iOS 26+ shisha menyu).
  final bool extendBody;

  /// Menyusiz tabga kirish va chiqish.
  static const motion = Duration(milliseconds: 320);

  /// Sekin boshlanib, sekin to'xtaydi — harakat ko'zga ko'rinadi (boshida sakramaydi).
  static const curve = Curves.easeInOutCubic;

  /// Bitta kadrdagi eng katta qadam (≈ 60 Hz da ikki kadr).
  static const maxStep = Duration(milliseconds: 34);

  @override
  State<TabShellScaffold> createState() => _TabShellScaffoldState();
}

class _TabShellScaffoldState extends State<TabShellScaffold> with TickerProviderStateMixin {
  /// Menyusiz tabga kirganlik: 0 — menyu joyida, 1 — menyu ekran ostida, AI sahifasi to'liq. Qiymat [_tick] da
  /// beriladi (o'z ticker'i ishga tushmaydi).
  late final AnimationController _immersion = AnimationController(vsync: this, value: _hidden ? 1 : 0);

  late final Ticker _ticker = createTicker(_tick);
  double _from = 0;
  double _to = 0;
  double _progress = 1;
  Duration _span = TabShellScaffold.motion;
  Duration _prev = Duration.zero;

  /// 0 — menyu joyida, 1 — harakatda, 2 — menyusiz tabda tinch.
  late int _phase = _phaseOf(_immersion.value);

  /// Oxirgi tanlangan menyuli tab — menyusiz tabdan chiqilganda shunga qaytiladi.
  late int _last = _hidden ? 0 : widget.currentIndex;

  bool get _hidden => widget.currentIndex == widget.immersiveIndex;

  static int _phaseOf(double a) => a <= 0 ? 0 : (a >= 1 ? 2 : 1);

  @override
  void didUpdateWidget(covariant TabShellScaffold old) {
    super.didUpdateWidget(old);
    if (!_hidden) _last = widget.currentIndex;
    if (old.currentIndex != widget.currentIndex) _go(_hidden ? 1 : 0);
  }

  void _go(double target) {
    _ticker.stop();
    final from = _immersion.value;
    if (from == target || reduceMotionOf(context)) {
      // Darhol; keyingi qurilish shu kadrda (didUpdateWidget dan keyin).
      _set(target, rebuild: false);
      return;
    }
    _from = from;
    _to = target;
    _progress = 0;
    // Yarim yo'ldan qaytsa — qolgan yo'lga mos vaqt.
    _span = TabShellScaffold.motion * (target - from).abs();
    _prev = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final dt = elapsed - _prev;
    _prev = elapsed;
    final step = math.min(dt.inMicroseconds, TabShellScaffold.maxStep.inMicroseconds);
    _progress = math.min(1.0, _progress + step / math.max(1, _span.inMicroseconds));
    if (_progress >= 1) {
      _ticker.stop();
      _set(_to);
    } else {
      _set(_from + (_to - _from) * TabShellScaffold.curve.transform(_progress));
    }
  }

  void _set(double a, {bool rebuild = true}) {
    _immersion.value = a;
    final phase = _phaseOf(a);
    if (phase == _phase) return;
    if (rebuild) {
      setState(() => _phase = phase);
    } else {
      _phase = phase;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _immersion.dispose();
    super.dispose();
  }

  void _leave() => widget.onSelect(_last == widget.immersiveIndex ? 0 : _last);

  @override
  Widget build(BuildContext context) {
    final hidden = _hidden;
    // Tana menyu ostigacha cho'ziladi (iOS shisha menyuda doim; Android'da — menyusiz tab ishtirok etganda):
    // AI sahifasi harakat davomida ham, keyin ham bir xil o'lchamda — maydoni sakramaydi.
    final extended = widget.extendBody || hidden || _phase != 0;
    return PopScope(
      // Menyusiz tabda tizim "orqaga"si ilovadan chiqmaydi — oldingi tabga qaytadi.
      canPop: !hidden,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _hidden) _leave();
      },
      child: Scaffold(
        extendBody: extended,
        body: TabShellScope(
          // AI sahifasi ko'rinib turguncha (chiqishda so'nayotganda ham) — sarlavhasi o'zgarmaydi.
          leave: hidden || _phase != 0 ? _leave : null,
          immersion: _immersion,
          immersiveIndex: widget.immersiveIndex,
          other: _last,
          phase: _phase,
          // Qobiq ustidagi (asl) pastki chekinish — uy chizig'i; klaviatura ochiq bo'lsa 0.
          safe: MediaQuery.paddingOf(context).bottom,
          underBar: widget.extendBody,
          extended: extended,
          child: widget.body,
        ),
        bottomNavigationBar: AnimatedBuilder(
          animation: _immersion,
          // Menyu (va uning native ko'rinishi) har kadrda qayta qurilmaydi va o'lchami o'zgarmaydi — faqat suriladi.
          child: ExcludeSemantics(
            excluding: hidden,
            child: IgnorePointer(ignoring: hidden, child: widget.bar),
          ),
          builder: (context, bar) {
            final a = _immersion.value;
            return Align(
              alignment: Alignment.topCenter,
              // Joy faqat menyu to'liq tushib bo'lgach yig'iladi (harakat davomida qobiq qayta joylashmaydi).
              heightFactor: hidden && a >= 1 ? 0 : 1,
              child: FractionalTranslation(translation: Offset(0, a), child: bar),
            );
          },
        ),
      ),
    );
  }
}

/// go_router `StatefulShellRoute(navigatorContainerBuilder: tabBranchContainer, …)` — [TabBranchStack].
Widget tabBranchContainer(BuildContext context, StatefulNavigationShell shell, List<Widget> children) =>
    TabBranchStack(currentIndex: shell.currentIndex, children: children);

/// Qobiq shoxchalari (go_router'ning `IndexedStack` o'rnida): joriy tab ko'rinadi, qolganlari holati saqlangan
/// holda yashirin. Menyusiz tabga kirishda va chiqishda ([TabShellScaffold]) ikkalasi birga chiziladi: menyuli tab
/// tagida, AI sahifasi ustida so'nib, sal kattadan o'z o'lchamiga kelib (yoki teskari) — oraliq kadrlarda bo'sh
/// (oq) fon ko'rinmaydi. Faqat joriy tab bosiladi va ekran o'quvchiga ko'rinadi.
///
/// Pastki chekinish har tabga o'ziniki: menyuli tablarda — menyu joyi (Android'da kontent menyu ustida qoladi),
/// AI sahifasida — uy chizig'i. Harakat davomida hech bir tab qayta joylashmaydi.
class TabBranchStack extends StatefulWidget {
  const TabBranchStack({super.key, required this.currentIndex, required this.children});

  final int currentIndex;
  final List<Widget> children;

  /// AI sahifasi shuncha kattaroqdan o'z o'lchamiga keladi (ko'tarilib emas: ekranni doim to'liq yopadi — tepasida
  /// oldingi tabning tasmasi ochilib qolmaydi).
  static const zoom = 0.04;

  /// Menyusiz tab sahifasining so'nishi (testlar uchun).
  static const immersiveKey = ValueKey('tab-immersive-page');

  @override
  State<TabBranchStack> createState() => _TabBranchStackState();
}

class _TabBranchStackState extends State<TabBranchStack> {
  /// Menyuli tablarning pastki chekinishi (menyu joyi); menyu yig'ilgan paytda — oxirgisi (yashirin tablar qayta
  /// joylashmaydi).
  double _inset = 0;

  Animation<double>? _zoomOf;
  late Animation<double> _zoom;

  Animation<double> _zoomFor(Animation<double> a) {
    if (!identical(a, _zoomOf)) {
      _zoomOf = a;
      _zoom = a.drive(Tween(begin: 1 + TabBranchStack.zoom, end: 1));
    }
    return _zoom;
  }

  static Widget _frame({required bool visible, required bool active, required Widget child}) => Offstage(
    offstage: !visible,
    child: TickerMode(
      enabled: active,
      child: IgnorePointer(
        ignoring: !active,
        child: ExcludeSemantics(excluding: !active, child: child),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final current = widget.currentIndex;
    final scope = InheritedModel.inheritFrom<TabShellScope>(context, aspect: TabShellAspect.layout);
    if (scope == null) {
      // Qobiqsiz (testlar) — go_router'dagidek.
      return IndexedStack(
        index: current,
        children: [
          for (final (i, child) in widget.children.indexed)
            Offstage(
              offstage: i != current,
              child: TickerMode(enabled: i == current, child: child),
            ),
        ],
      );
    }
    final immersive = scope.immersiveIndex;
    final inImmersive = current == immersive;
    // Menyuli tab: joriysi yoki (menyusiz tabda) oxirgisi — harakat paytida AI sahifasi tagida.
    final base = inImmersive ? scope.other : current;
    final media = MediaQuery.of(context);
    if (!(inImmersive && scope.phase == 2)) _inset = media.padding.bottom;
    // Menyu shaffof bo'lmagan joyda (Android) tana menyu ostigacha cho'zilganda menyuli tab avvalgidek menyu ustida.
    final lift = scope.extended && !scope.underBar ? _inset : 0.0;
    final barred = media.copyWith(padding: media.padding.copyWith(bottom: scope.underBar ? _inset : 0));
    final immersed = media.copyWith(padding: media.padding.copyWith(bottom: scope.safe));
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final (i, child) in widget.children.indexed)
          if (i != immersive)
            _frame(
              visible: i == base && (!inImmersive || scope.phase != 2),
              active: i == current,
              child: Padding(
                padding: EdgeInsets.only(bottom: lift),
                child: MediaQuery(data: barred, child: child),
              ),
            ),
        if (immersive >= 0 && immersive < widget.children.length)
          _frame(
            visible: inImmersive || scope.phase != 0,
            active: inImmersive,
            child: MediaQuery(
              data: immersed,
              child: FadeTransition(
                key: TabBranchStack.immersiveKey,
                opacity: scope.immersion,
                child: _StatusStyleGate(
                  immersion: scope.immersion,
                  child: ScaleTransition(
                    scale: _zoomFor(scope.immersion),
                    child: _ImmersiveBranch(immersion: scope.immersion, child: widget.children[immersive]),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Holat paneli (soat, batareya) uslubi: AI sahifasiniki (oq) u yarmidan ko'p ko'ringandagina — harakat boshida va
/// chiqish oxirida tagidagi tabniki (yorug' sahifada oq belgilar ko'rinmay qolmasin).
class _StatusStyleGate extends SingleChildRenderObjectWidget {
  const _StatusStyleGate({required this.immersion, super.child});

  final Animation<double> immersion;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderStatusStyleGate(immersion);

  @override
  void updateRenderObject(BuildContext context, _RenderStatusStyleGate renderObject) =>
      renderObject.immersion = immersion;
}

class _RenderStatusStyleGate extends RenderProxyBox {
  _RenderStatusStyleGate(this._immersion);

  Animation<double> _immersion;
  bool _muted = false;

  bool get _mute => _immersion.value < 0.5;

  set immersion(Animation<double> value) {
    if (identical(value, _immersion)) return;
    if (attached) {
      _immersion.removeListener(_changed);
      value.addListener(_changed);
    }
    _immersion = value;
    _changed();
  }

  /// Faqat yarmidan o'tganda qayta chiziladi (har kadrda emas).
  void _changed() {
    if (_mute != _muted) markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _immersion.addListener(_changed);
  }

  @override
  void detach() {
    _immersion.removeListener(_changed);
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    _muted = _mute;
    context.pushLayer(_StatusStyleLayer(muted: _muted), super.paint, offset);
  }
}

class _StatusStyleLayer extends ContainerLayer {
  _StatusStyleLayer({required this.muted});

  final bool muted;

  @override
  bool findAnnotations<S extends Object>(AnnotationResult<S> result, Offset localPosition, {required bool onlyFirst}) =>
      !muted && super.findAnnotations(result, localPosition, onlyFirst: onlyFirst);
}

/// Menyusiz tab shoxchasi ichida: [TabShellRise] uchun harakat.
class _ImmersiveBranch extends InheritedWidget {
  const _ImmersiveBranch({required this.immersion, required super.child});

  final Animation<double> immersion;

  @override
  bool updateShouldNotify(_ImmersiveBranch old) => !identical(old.immersion, immersion);
}

/// Menyusiz tab sahifasining pastki savol maydoni: menyu ekran ostiga tushayotganda uning o'rniga pastdan
/// ko'tariladi, boshqa tabga o'tilganda — pastga tushadi (o'sha harakat bilan bir vaqtda). Menyusiz tabdan
/// tashqarida (ustidan ochilgan TH AI, mehmon AI) — o'zgarishsiz.
class TabShellRise extends StatelessWidget {
  const TabShellRise({super.key, required this.child});

  final Widget child;

  /// Boshlanishda maydon joyidan shuncha (pt) pastda — uy chizig'i ostidan chiqadi.
  static const distance = 64.0;

  @override
  Widget build(BuildContext context) {
    final branch = context.getInheritedWidgetOfExactType<_ImmersiveBranch>();
    if (branch == null) return child;
    final immersion = branch.immersion;
    return AnimatedBuilder(
      animation: immersion,
      child: child,
      builder: (context, child) =>
          Transform.translate(offset: Offset(0, (1 - immersion.value) * distance), child: child),
    );
  }
}

/// [TabShellScope] qismlari: [leave] — menyusiz tabdan chiqish, [layout] — shoxchalar joylashuvi.
enum TabShellAspect { leave, layout }

/// Qobiq holati shoxchalar uchun. Menyusiz tab sahifalari — faqat [leaveOf] (oldingi tabga qaytish, sarlavhadagi
/// "orqaga"); menyuli tablarda va qobiqdan tashqarida (ustidan ochilgan TH AI, mehmon AI) — null.
class TabShellScope extends InheritedModel<TabShellAspect> {
  const TabShellScope({
    super.key,
    required this.leave,
    required this.immersion,
    required this.immersiveIndex,
    required this.other,
    required this.phase,
    required this.safe,
    required this.underBar,
    required this.extended,
    required super.child,
  });

  final VoidCallback? leave;

  /// 0 — menyu joyida, 1 — menyusiz tab to'liq.
  final Animation<double> immersion;

  final int immersiveIndex;

  /// Oxirgi menyuli tab.
  final int other;

  /// 0 — menyu joyida, 1 — harakatda, 2 — menyusiz tabda tinch.
  final int phase;

  /// Uy chizig'i (qobiq ustidagi pastki chekinish).
  final double safe;

  /// Kontent menyu ostidan o'tadi (iOS shisha menyu).
  final bool underBar;

  /// Qobiq tanasi menyu ostigacha cho'zilgan.
  final bool extended;

  /// Menyusiz tabdami — bo'lsa, oldingi tabga qaytish.
  static VoidCallback? leaveOf(BuildContext context) =>
      InheritedModel.inheritFrom<TabShellScope>(context, aspect: TabShellAspect.leave)?.leave;

  @override
  bool updateShouldNotify(TabShellScope old) =>
      (old.leave == null) != (leave == null) ||
      !identical(old.immersion, immersion) ||
      old.immersiveIndex != immersiveIndex ||
      old.other != other ||
      old.phase != phase ||
      old.safe != safe ||
      old.underBar != underBar ||
      old.extended != extended;

  @override
  bool updateShouldNotifyDependent(TabShellScope old, Set<TabShellAspect> dependencies) =>
      (dependencies.contains(TabShellAspect.leave) && (old.leave == null) != (leave == null)) ||
      (dependencies.contains(TabShellAspect.layout) && updateShouldNotify(old));
}

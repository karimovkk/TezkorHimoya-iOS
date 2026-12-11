import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Ilova har telefonda bir xil ko'rinadi (2026-12-04, egasi iPhone 14 Pro Max rasmi bilan: "katta bo'ladimi, kichik
/// bo'ladimi — dizayn saqlangan holatda hamma telefon uchun bir xil ko'rinishda; siqilib, sig'may qolish degan
/// buglar bo'lmasin; 2 ta telefonda har xil bo'lmasin").
///
/// Butun ilova [baseWidth] (393 pt — iPhone 14/15/16) enli ekranga chiziladi va telefon eniga mutanosib
/// kattalashadi yoki kichrayadi: 375 pt telefonda ×0,95, 430 pt da ×1,09, 440 pt da ×1,12. Har telefonda joylashuv,
/// qatorlarning bo'linishi, belgilar va bo'shliqlar bir xil, faqat o'lchami boshqa (iPhone "Display Zoom" kabi).
/// Telefondagi shrift o'lchami va qalin matn sozlamasi ham ilovaga ta'sir qilmaydi ([DesignScaleScope]).
///
/// - Planshet (ekranning qisqa tomoni ≥ [tabletShortestSide] pt) — masshtab yo'q, sahifalar ekran eniga moslashadi.
/// - [minScale] dan kichraymaydi: 320 pt kabi juda tor eski telefonda yozuv mayda bo'lib ketmasin. U yerda ilova
///   ~356 pt enda chiziladi va tor ekran qoidalari ishlaydi.
/// - Native ko'rinish (iOS 26 shisha pastki menyu) haqiqiy o'lchamida qoladi ([UnscaledNative]): kattalashtirilgan
///   shisha va yozuv xira chiqadi.
///
/// Ishlash yo'li: [DesignScaleBinding] ekran konfiguratsiyasini (mantiqiy o'lcham va piksel nisbati),
/// barmoq hodisalarini va matn maydonining tizimga yuboriladigan joylashuvini shu masshtabda hisoblaydi.
/// [DesignScaleScope] esa [MediaQuery] ni (o'lcham, chetlar, klaviatura) asos pt ga o'tkazadi. Testlar oddiy
/// binding bilan ishlaydi — masshtab 1.
abstract final class DesignScale {
  /// Asos eni (pt): hamma telefonda ilova shu enda chiziladi.
  static const baseWidth = 393.0;

  /// Eng kichik masshtab (≈ 354 pt va undan tor telefonlar).
  static const minScale = 0.9;

  /// Ekranning qisqa tomoni shundan katta (pt) — planshet, masshtab yo'q.
  static const tabletShortestSide = 600.0;

  /// Masshtab ishlayaptimi: ilova [DesignScaleBinding] bilan ishga tushgan. Testlarda — yo'q.
  static bool get active => _active;
  static bool _active = false;

  /// [window] — tizim bergan oyna o'lchami (pt), [screen] — butun displey (pt; noma'lum bo'lsa [window]).
  /// Burilganda o'zgarmaydi (qisqa tomon bo'yicha).
  static double scaleFor(Size window, {Size? screen}) {
    final side = window.shortestSide;
    final device = (screen ?? window).shortestSide;
    if (side <= 0 || device >= tabletShortestSide) return 1;
    return math.max(minScale, side / baseWidth);
  }

  /// [view] uchun masshtab (binding ham, [DesignScaleScope] ham shu bilan hisoblaydi).
  static double ofView(ui.FlutterView view) {
    final dpr = view.devicePixelRatio;
    if (dpr <= 0) return 1;
    return scaleFor(view.physicalSize / dpr, screen: _screenOf(view));
  }

  static Size? _screenOf(ui.FlutterView view) {
    try {
      final display = view.display;
      return display.devicePixelRatio > 0 ? display.size / display.devicePixelRatio : null;
    } on Object {
      // Displey haqida ma'lumot kelmagan (eski dvigatel, test) — oyna o'lchami yetadi.
      return null;
    }
  }

  /// Joriy masshtab (ildizdagi [DesignScaleScope] dan; topilmasa — 1).
  static double of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_DesignScaleMark>()?.scale ?? 1;

  /// Tizim [MediaQueryData] si → ilova ko'radigani: matn o'lchami va qalinligi qotirilgan, [scale] bo'lsa o'lcham,
  /// chetlar, klaviatura, imo-ishora chetlari va piksel nisbati asos pt da.
  static MediaQueryData scaledData(MediaQueryData data, double scale) {
    final fixed = data.copyWith(textScaler: TextScaler.noScaling, boldText: false);
    if (scale == 1) return fixed;
    final slop = data.gestureSettings.touchSlop;
    return fixed.copyWith(
      size: data.size / scale,
      devicePixelRatio: data.devicePixelRatio * scale,
      padding: data.padding / scale,
      viewPadding: data.viewPadding / scale,
      viewInsets: data.viewInsets / scale,
      systemGestureInsets: data.systemGestureInsets / scale,
      gestureSettings: DeviceGestureSettings(touchSlop: slop == null ? null : slop / scale),
      displayFeatures: [
        for (final f in data.displayFeatures)
          ui.DisplayFeature(bounds: _divide(f.bounds, scale), type: f.type, state: f.state),
      ],
    );
  }

  /// [scaledData] ning teskarisi (geometriya): native ko'rinish ichidagilar haqiqiy pt ni ko'radi.
  static MediaQueryData unscaledData(MediaQueryData data, double scale) {
    if (scale == 1) return data;
    final slop = data.gestureSettings.touchSlop;
    return data.copyWith(
      size: data.size * scale,
      devicePixelRatio: data.devicePixelRatio / scale,
      padding: data.padding * scale,
      viewPadding: data.viewPadding * scale,
      viewInsets: data.viewInsets * scale,
      systemGestureInsets: data.systemGestureInsets * scale,
      gestureSettings: DeviceGestureSettings(touchSlop: slop == null ? null : slop * scale),
      displayFeatures: [
        for (final f in data.displayFeatures)
          ui.DisplayFeature(bounds: _divide(f.bounds, 1 / scale), type: f.type, state: f.state),
      ],
    );
  }

  static Rect _divide(Rect r, double s) => Rect.fromLTRB(r.left / s, r.top / s, r.right / s, r.bottom / s);
}

/// Ilova ildizi: [DesignScale] bo'yicha [MediaQuery] va qotirilgan matn o'lchami. Masshtab yo'q bo'lsa (testlar,
/// planshet) ham telefondagi shrift sozlamasi ilovaga ta'sir qilmaydi.
class DesignScaleScope extends StatelessWidget {
  const DesignScaleScope({super.key, required this.child, @visibleForTesting this.debugScale});

  final Widget child;

  /// Testlarda: binding o'rniga shu masshtab ([MediaQuery] shu bo'yicha o'giriladi).
  final double? debugScale;

  @override
  Widget build(BuildContext context) {
    final scale = debugScale ?? (DesignScale.active ? DesignScale.ofView(View.of(context)) : 1.0);
    return _DesignScaleMark(
      scale: scale,
      child: MediaQuery(data: DesignScale.scaledData(MediaQuery.of(context), scale), child: child),
    );
  }
}

class _DesignScaleMark extends InheritedWidget {
  const _DesignScaleMark({required this.scale, required super.child});

  final double scale;

  @override
  bool updateShouldNotify(_DesignScaleMark oldWidget) => oldWidget.scale != scale;
}

/// Native (UIKit) ko'rinish ilova masshtabisiz, haqiqiy pt o'lchamida chiziladi. Joyi va bosilishi ilova bilan
/// bir xil; ichidagi [MediaQuery] ham haqiqiy o'lchamda (pastki xavfsiz joy, en).
class UnscaledNative extends StatelessWidget {
  const UnscaledNative({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scale = DesignScale.of(context);
    if (scale == 1) return child;
    return _InverseScale(
      scale: scale,
      child: MediaQuery(data: DesignScale.unscaledData(MediaQuery.of(context), scale), child: child),
    );
  }
}

/// Bolasini [scale] baravar katta cheklov bilan joylaydi va 1/[scale] baravar kichraytirib chizadi.
class _InverseScale extends SingleChildRenderObjectWidget {
  const _InverseScale({required this.scale, super.child});

  final double scale;

  @override
  RenderInverseScale createRenderObject(BuildContext context) => RenderInverseScale(scale);

  @override
  void updateRenderObject(BuildContext context, RenderInverseScale renderObject) => renderObject.scale = scale;
}

/// [UnscaledNative] ning render obyekti.
@visibleForTesting
class RenderInverseScale extends RenderProxyBox {
  RenderInverseScale(this._scale);

  double get scale => _scale;
  double _scale;
  set scale(double value) {
    if (value == _scale) return;
    _scale = value;
    markNeedsLayout();
  }

  Matrix4 get _transform => Matrix4.diagonal3Values(1 / _scale, 1 / _scale, 1);

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(constraints * _scale, parentUsesSize: true);
    size = constraints.constrain(c.size / _scale);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final c = child;
    if (c == null) return constraints.smallest;
    return constraints.constrain(c.getDryLayout(constraints * _scale) / _scale);
  }

  @override
  double computeMinIntrinsicWidth(double height) => (child?.getMinIntrinsicWidth(height * _scale) ?? 0) / _scale;

  @override
  double computeMaxIntrinsicWidth(double height) => (child?.getMaxIntrinsicWidth(height * _scale) ?? 0) / _scale;

  @override
  double computeMinIntrinsicHeight(double width) => (child?.getMinIntrinsicHeight(width * _scale) ?? 0) / _scale;

  @override
  double computeMaxIntrinsicHeight(double width) => (child?.getMaxIntrinsicHeight(width * _scale) ?? 0) / _scale;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final d = child?.getDistanceToActualBaseline(baseline);
    return d == null ? null : d / _scale;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c == null) return;
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(c, offset),
      oldLayer: layer is TransformLayer ? layer! as TransformLayer : null,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final c = child;
    if (c == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => c.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.multiply(_transform);
}

/// Ilova bindingi ([DesignScale]): ekran asos pt da joylanadi, barmoq hodisalari va tizimga yuboriladigan matn
/// maydoni joylashuvi shu masshtabda o'giriladi. `main()` da birinchi chaqiriladi.
class DesignScaleBinding extends WidgetsFlutterBinding {
  DesignScaleBinding._();

  /// Ilova bindingini yaratadi (bir marta). Boshqa binding allaqachon bor bo'lsa (integratsiya testi) — tegmaydi,
  /// masshtab o'chiq qoladi.
  static void ensureInitialized() {
    if (DesignScale._active || _hasBinding) return;
    DesignScaleBinding._();
  }

  static bool get _hasBinding {
    try {
      WidgetsBinding.instance;
      return true;
    } on Object {
      return false;
    }
  }

  final Queue<PointerEvent> _pending = Queue<PointerEvent>();

  @override
  void initInstances() {
    super.initInstances();
    DesignScale._active = true;
    platformDispatcher
      ..onPointerDataPacket = _onPointerData
      ..onHitTest = _onHitTest;
  }

  @override
  ViewConfiguration createViewConfigurationFor(RenderView renderView) {
    final view = renderView.flutterView;
    final scale = DesignScale.ofView(view);
    if (scale == 1) return super.createViewConfigurationFor(renderView);
    final dpr = view.devicePixelRatio * scale;
    final physical = BoxConstraints.fromViewConstraints(view.physicalConstraints);
    return ViewConfiguration(physicalConstraints: physical, logicalConstraints: physical / dpr, devicePixelRatio: dpr);
  }

  @override
  BinaryMessenger createBinaryMessenger() => DesignScaleMessenger(super.createBinaryMessenger(), () {
    final view = platformDispatcher.implicitView;
    return view == null ? 1 : DesignScale.ofView(view);
  });

  /// Dvigatel piksellari → asos pt ([GestureBinding] dagidek, piksel nisbati masshtab bilan).
  void _onPointerData(ui.PointerDataPacket packet) {
    try {
      _pending.addAll(PointerEventConverter.expand(packet.data, _pixelRatioOf));
      if (!locked) _flush();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'gestures library',
          context: ErrorDescription('while handling a pointer data packet'),
        ),
      );
    }
  }

  double? _pixelRatioOf(int viewId) {
    final view = platformDispatcher.view(id: viewId);
    return view == null ? null : view.devicePixelRatio * DesignScale.ofView(view);
  }

  void _flush() {
    while (_pending.isNotEmpty) {
      handlePointerEvent(_pending.removeFirst());
    }
  }

  @override
  void unlocked() {
    super.unlocked();
    _flush();
  }

  /// iOS native ko'rinish (pastki menyu) ustidagi bosish: dvigatel haqiqiy pt beradi.
  ui.HitTestResponse _onHitTest(ui.HitTestRequest request) {
    final result = HitTestResult();
    hitTestInView(result, request.offset / DesignScale.ofView(request.view), request.view.viewId);
    return ui.HitTestResponse(hasPlatformView: result.path.any((e) => e.target is NativeHitTestTarget));
  }
}

/// Tizim kanallaridagi joylashuvlar: ilova asos pt da, tizim haqiqiy pt da. Matn maydonining joyi (iOS tahrir
/// menyusi, klaviatura, avtoto'ldirish shu bo'yicha joylashadi), uning shrifti va iOS tizim menyusi masshtab bilan
/// yuboriladi; suzuvchi kursor siljishi (bo'sh joy tugmasini bosib turish) asos pt ga qaytariladi.
@visibleForTesting
class DesignScaleMessenger implements BinaryMessenger {
  DesignScaleMessenger(this._inner, this._scale);

  final BinaryMessenger _inner;
  final double Function() _scale;

  static const _codec = JSONMethodCodec();
  static const _textInput = 'flutter/textinput';
  static const _platform = 'flutter/platform';

  @override
  // ignore: deprecated_member_use
  Future<void> handlePlatformMessage(String channel, ByteData? data, ui.PlatformMessageResponseCallback? callback) =>
      // ignore: deprecated_member_use
      _inner.handlePlatformMessage(channel, data, callback);

  @override
  Future<ByteData?>? send(String channel, ByteData? message) {
    final scale = _scale();
    if (scale != 1 && message != null && (channel == _textInput || channel == _platform)) {
      return _inner.send(channel, outgoing(message, scale));
    }
    return _inner.send(channel, message);
  }

  @override
  void setMessageHandler(String channel, MessageHandler? handler) {
    if (handler == null || channel != _textInput) return _inner.setMessageHandler(channel, handler);
    _inner.setMessageHandler(channel, (message) {
      final scale = _scale();
      return handler(scale == 1 || message == null ? message : incoming(message, scale));
    });
  }

  /// Ilovadan tizimga: asos pt → haqiqiy pt.
  static ByteData outgoing(ByteData message, double scale) => _rewrite(message, (call) {
    final args = call.arguments;
    switch (call.method) {
      case 'TextInput.setEditableSizeAndTransform' when args is Map && args['transform'] is List:
        // Maydon → ekran matritsasi (ustunlar bo'yicha 4×4): ekran x va y qatorlari masshtablanadi.
        final m = [for (final v in args['transform'] as List) (v as num).toDouble()];
        if (m.length != 16) return null;
        for (final i in const [0, 1, 4, 5, 8, 9, 12, 13]) {
          m[i] *= scale;
        }
        return MethodCall(call.method, {...args, 'transform': m});
      case 'TextInput.setStyle' when args is Map && args['fontSize'] is num:
        return MethodCall(call.method, {...args, 'fontSize': (args['fontSize'] as num) * scale});
      case 'ContextMenu.showSystemContextMenu' when args is Map && args['targetRect'] is Map:
        final r = args['targetRect'] as Map;
        return MethodCall(call.method, {
          ...args,
          'targetRect': {for (final e in r.entries) e.key: e.value is num ? (e.value as num) * scale : e.value},
        });
    }
    return null;
  });

  /// Tizimdan ilovaga: haqiqiy pt → asos pt.
  static ByteData incoming(ByteData message, double scale) => _rewrite(message, (call) {
    final args = call.arguments;
    if (call.method == 'TextInputClient.updateFloatingCursor' && args is List && args.length > 2 && args[2] is Map) {
      final point = args[2] as Map;
      return MethodCall(call.method, [
        ...args.take(2),
        {for (final e in point.entries) e.key: e.value is num ? (e.value as num) / scale : e.value},
        ...args.skip(3),
      ]);
    }
    return null;
  });

  static ByteData _rewrite(ByteData message, MethodCall? Function(MethodCall call) change) {
    try {
      final next = change(_codec.decodeMethodCall(message));
      return next == null ? message : _codec.encodeMethodCall(next);
    } on Object {
      // Kutilmagan shakl — xabar o'zgarmay ketadi.
      return message;
    }
  }
}

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/calls/active_call.dart';
import 'package:tezkor_himoya_app/core/platform/screen_privacy_controller.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/router/navigator_keys.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/security/app_lock_trip.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';

import 'shake_report_sheet.dart';

/// Silkitib xato yuborish (2026-11-30, egasi: "telefonni silkitsa — ekran rasmi, xato joyini belgilab,
/// «Xato va takliflar»ga"). Kanal `tezkor/shake` (iOS — `ShakeBridge`, AppDelegate; Android —
/// `ShakePlugin`, akselerometr faqat yoqilganda). Testlarda o'chiq.
class ShakeChannel {
  ShakeChannel({MethodChannel? channel, bool? enabled})
    : _channel = channel ?? const MethodChannel('tezkor/shake'),
      enabled = enabled ?? !Platform.environment.containsKey('FLUTTER_TEST') {
    if (this.enabled) {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'shake') _shakes.add(null);
      });
    }
  }

  final MethodChannel _channel;
  final bool enabled;
  final _shakes = StreamController<void>.broadcast();
  bool? _on;

  Stream<void> get shakes => _shakes.stream;

  /// Ilova ko'rinib turganda va sozlama yoqiq bo'lsa — true.
  Future<void> setEnabled(bool on) async {
    if (!enabled || _on == on) return;
    _on = on;
    try {
      await _channel.invokeMethod<void>('setEnabled', on);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}

final shakeChannelProvider = Provider<ShakeChannel>((ref) => ShakeChannel());

/// Sozlama: silkitilsa oyna chiqsinmi (standart — ha). Sozlamalar → Ilova.
final shakeReportEnabledProvider = NotifierProvider<ShakeReportSetting, bool>(ShakeReportSetting.new);

class ShakeReportSetting extends Notifier<bool> {
  @override
  bool build() => ref.read(prefsProvider).shakeReport;

  Future<void> set(bool on) async {
    state = on;
    await ref.read(prefsProvider).setShakeReport(on);
  }
}

/// Silkitilganda olingan ekran rasmi — «Xato va takliflar» sahifasi bir marta oladi ([ShakeShots.take]).
class ShakeShot {
  const ShakeShot({required this.bytes, required this.path});

  /// PNG yoki JPEG (belgilangan bo'lsa).
  final Uint8List bytes;

  /// Rasm olingan sahifa yo'li (bo'limni taxmin qilish uchun).
  final String path;
}

final shakeShotProvider = NotifierProvider<ShakeShots, ShakeShot?>(ShakeShots.new);

class ShakeShots extends Notifier<ShakeShot?> {
  @override
  ShakeShot? build() => null;

  void put(ShakeShot shot) => state = shot;

  ShakeShot? take() {
    final out = state;
    if (out != null) state = null;
    return out;
  }
}

/// `MaterialApp.router(builder:)` ichida: ilova mazmunini [RepaintBoundary] bilan o'raydi, silkitishni
/// tinglaydi va "Xato topdingizmi?" oynasini ochadi. Chiqmaydi: hisobga kirilmagan, ilova qulfi turibdi,
/// qo'ng'iroq ketmoqda, himoyalangan hujjat ekranda (ekran rasmi olinmaydi), «Xato va takliflar»ning o'zida
/// yoki oyna allaqachon ochiq. Ilova fonda yoki sozlama o'chiq — sensor ham o'chiq.
class ShakeReportHost extends ConsumerStatefulWidget {
  const ShakeReportHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ShakeReportHost> createState() => _ShakeReportHostState();
}

class _ShakeReportHostState extends ConsumerState<ShakeReportHost> {
  final _boundary = GlobalKey(debugLabel: 'shake-boundary');
  StreamSubscription<void>? _sub;
  AppLifecycleListener? _lifecycle;
  bool _visible = true;
  bool _showing = false;

  /// `dispose` da `ref` ishlatilmaydi — oldindan olinadi.
  late final ShakeChannel _channel = ref.read(shakeChannelProvider);

  @override
  void initState() {
    super.initState();
    _sub = _channel.shakes.listen((_) => unawaited(_onShake()));
    _lifecycle = AppLifecycleListener(
      onShow: () {
        _visible = true;
        _sync();
      },
      onHide: () {
        _visible = false;
        _sync();
      },
    );
    scheduleMicrotask(_sync);
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    _lifecycle?.dispose();
    unawaited(_channel.setEnabled(false));
    super.dispose();
  }

  void _sync() {
    if (!mounted) return;
    final on = _visible && ref.read(shakeReportEnabledProvider) && ref.read(sessionProvider).isSignedIn;
    unawaited(_channel.setEnabled(on));
  }

  String _location() {
    try {
      final ctx = rootNavigatorKey.currentContext;
      if (ctx == null) return '';
      return GoRouter.of(ctx).routerDelegate.currentConfiguration.uri.toString();
    } catch (_) {
      return '';
    }
  }

  Future<void> _onShake() async {
    if (_showing || !mounted) return;
    final session = ref.read(sessionProvider);
    if (!session.isSignedIn || !ref.read(shakeReportEnabledProvider)) return;
    if (AppLockTrip.blocking || ref.read(activeCallProvider) != null) return;
    if (ref.read(screenPrivacyProvider.notifier).protecting) return;
    final location = _location();
    if (location.startsWith(Routes.supportFeedback)) return;
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    _showing = true;
    try {
      final shot = await _capture();
      if (shot == null || !ctx.mounted) return;
      unawaited(HapticFeedback.mediumImpact());
      // Oyna "Xato haqida yozish"da yakuniy rasmni (belgilangan bo'lsa — JPEG) qaytaradi.
      final bytes = await showActionSheet<Uint8List>(ctx, builder: (_) => ShakeReportSheet(bytes: shot));
      if (bytes == null || !ctx.mounted) return;
      ref.read(shakeShotProvider.notifier).put(ShakeShot(bytes: bytes, path: Uri.parse(location).path));
      openRoute(ctx, Routes.supportFeedback);
    } finally {
      _showing = false;
    }
  }

  Future<Uint8List?> _capture() async {
    final box = _boundary.currentContext?.findRenderObject();
    if (box is! RenderRepaintBoundary || !box.hasSize) return null;
    final ratio = math.min(MediaQuery.devicePixelRatioOf(context), 2.0);
    final image = await box.toImage(pixelRatio: ratio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } finally {
      image.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(shakeReportEnabledProvider, (_, _) => _sync());
    ref.listen(sessionProvider.select((s) => s.isSignedIn), (_, _) => _sync());
    return RepaintBoundary(key: _boundary, child: widget.child);
  }
}

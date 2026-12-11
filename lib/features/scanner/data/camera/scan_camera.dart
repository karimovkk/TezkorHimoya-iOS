import 'dart:async';

import 'package:flutter/rendering.dart' show PlatformViewHitTestBehavior;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/doc_requests/doc_scanner.dart';
import 'package:tezkor_himoya_app/core/scanner/scan_camera_probe.dart';

/// Suratga olishdagi chiroq: o'chiq → avtomatik → yoqiq (tepadagi tugma shu tartibda almashtiradi).
enum ScanFlash {
  off,
  auto,
  on;

  ScanFlash get next => values[(index + 1) % values.length];
}

/// Jonli kadrdagi hujjat: [quad] — tik kadrda, 0…1, chap yuqori boshlang'ich (chap yuqori, o'ng yuqori, o'ng
/// past, chap past — 8 son) yoki null (hujjat topilmadi); [imageSize] — tik kadr o'lchami (piksel).
class ScanDetection {
  const ScanDetection({required this.quad, required this.imageSize});

  final List<double>? quad;
  final Size imageSize;

  /// Kanal hodisasi; shakli buzuq bo'lsa — null.
  static ScanDetection? fromEvent(Object? raw) {
    if (raw is! Map) return null;
    final w = raw['imageW'];
    final h = raw['imageH'];
    if (w is! num || h is! num || w <= 0 || h <= 0) return null;
    final q = raw['quad'];
    List<double>? quad;
    if (q is List && q.length == 8 && q.every((v) => v is num && v.isFinite)) {
      quad = [for (final v in q) (v as num).toDouble().clamp(0.0, 1.0)];
    }
    return ScanDetection(quad: quad, imageSize: Size(w.toDouble(), h.toDouble()));
  }
}

/// Skaner kamerasi (iPhone, `ScanCameraBridge.swift`): jonli ko'rinish, hujjat chetlari oqimi va suratga
/// olish. Ekran shu orqali ishlaydi — testlarda soxtasi ([scanCameraProvider]), kanal chaqirilmaydi.
abstract class ScanCamera {
  /// Shu telefonda bormi.
  Future<bool> isAvailable();

  /// Ruxsat va sessiya. Xato — [DocScanException] (`camera_denied`, `camera_restricted`, `unavailable`).
  Future<void> start();

  Future<void> stop();

  /// Jonli hujjat chetlari (≈ 10 marta soniyada).
  Stream<ScanDetection> get detections;

  /// Suratga oladi va varaq qiladi (hujjat chetlari topilsa — kesilgan, `original` va `corners` bilan).
  /// [crop] = false — surat o'zi. Xato — [DocScanException].
  Future<DocScanPage> capture({
    required int maxSide,
    required double quality,
    ScanFlash flash = ScanFlash.off,
    bool crop = true,
    bool hd = false,
  });

  /// Ko'rinishdagi nuqta (0…1) bo'yicha fokus.
  Future<void> focus(Offset point);

  Future<void> torch(bool on);

  /// Kameraning jonli ko'rinishi (o'lchamni to'ldirib, BoxFit.cover kabi).
  Widget buildView();
}

/// Haqiqiy kamera — kanallar `tezkor/scan_camera`, `tezkor/scan_camera/events`, ko'rinish
/// `tezkor/scan_camera_view`.
class NativeScanCamera implements ScanCamera {
  NativeScanCamera({required this._probe, MethodChannel? channel, EventChannel? events})
    : _channel = channel ?? const MethodChannel(ScanCameraProbe.channelName),
      _events = events ?? const EventChannel('tezkor/scan_camera/events');

  static const viewType = 'tezkor/scan_camera_view';

  final ScanCameraProbe _probe;
  final MethodChannel _channel;
  final EventChannel _events;
  Stream<ScanDetection>? _stream;

  @override
  Future<bool> isAvailable() => _probe.isAvailable();

  @override
  Future<void> start() => _invoke('start');

  @override
  Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } on PlatformException {
      // To'xtatib bo'lmadi — jim (sessiya fonda o'zi to'xtaydi).
    } on MissingPluginException {
      // Kanal yo'q.
    }
  }

  @override
  Stream<ScanDetection> get detections =>
      _stream ??= _events.receiveBroadcastStream().map(ScanDetection.fromEvent).where((d) => d != null).map((d) => d!);

  @override
  Future<DocScanPage> capture({
    required int maxSide,
    required double quality,
    ScanFlash flash = ScanFlash.off,
    bool crop = true,
    bool hd = false,
  }) async {
    final raw = await _invoke('capture', {
      'maxSide': maxSide,
      'quality': quality,
      'flash': flash.name,
      'crop': crop,
      'hd': hd,
    });
    return DocScanPage.fromMap(raw) ?? (throw const DocScanException('write'));
  }

  @override
  Future<void> focus(Offset point) => _quiet('focus', {'x': point.dx.clamp(0.0, 1.0), 'y': point.dy.clamp(0.0, 1.0)});

  @override
  Future<void> torch(bool on) => _quiet('torch', {'on': on});

  /// Natijasi muhim bo'lmagan chaqiruv (fokus, chiroq): xato — jim.
  Future<void> _quiet(String method, Map<String, Object?> args) async {
    try {
      await _invoke(method, args);
    } on DocScanException {
      // Jim.
    }
  }

  @override
  Widget buildView() => const UiKitView(
    viewType: viewType,
    hitTestBehavior: PlatformViewHitTestBehavior.transparent,
    creationParamsCodec: StandardMessageCodec(),
  );

  Future<Object?> _invoke(String method, [Map<String, Object?>? args]) async {
    try {
      return await _channel.invokeMethod<Object?>(method, args);
    } on PlatformException catch (e) {
      throw DocScanException(e.code);
    } on MissingPluginException {
      throw const DocScanException('unavailable');
    }
  }
}

/// Skaner kamerasi — testlarda soxtasi bilan almashtiriladi.
final scanCameraProvider = Provider<ScanCamera>((ref) => NativeScanCamera(probe: ref.read(scanCameraProbeProvider)));

/// Jonli natijalar soati (hujjat qancha vaqt qimirlamay turgani shu bilan o'lchanadi) — testlarda soxtasi.
final scanCameraClockProvider = Provider<Duration Function()>((ref) {
  final watch = Stopwatch()..start();
  return () => watch.elapsed;
});

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// O'zimizning skaner kamerasi (iPhone, jonli hujjat chetlari bilan — `features/scanner/ui/camera`) shu
/// telefonda bormi: kanal `tezkor/scan_camera` → `isAvailable` (bir marta so'raladi, keyin eslab qolinadi).
///
/// Android'da, simulyatorda (orqa kamera yo'q) va widget testlarida (`FLUTTER_TEST`) — yo'q, kanal
/// chaqirilmaydi: skaner avvalgidek VisionKit / ML Kit bilan ochiladi (`ScanLauncher`). Testlar
/// [debugAvailable] bilan almashtiradi.
class ScanCameraProbe {
  ScanCameraProbe({MethodChannel? channel, bool? testEnvironment, bool? ios})
    : _channel = channel ?? const MethodChannel(channelName),
      _test = testEnvironment ?? Platform.environment.containsKey('FLUTTER_TEST'),
      _ios = ios ?? Platform.isIOS;

  static ScanCameraProbe instance = ScanCameraProbe();

  static const channelName = 'tezkor/scan_camera';

  final MethodChannel _channel;
  final bool _test;
  final bool _ios;
  bool? _available;

  /// Testlar uchun: mavjudlik javobi (null — odatdagidek).
  @visibleForTesting
  static bool? debugAvailable;

  /// Javob allaqachon ma'lum bo'lsa — darhol (kanalni kutmasdan); hali so'ralmagan bo'lsa — null.
  bool? get known {
    final forced = debugAvailable;
    if (forced != null) return forced;
    if (!_ios || _test) return false;
    return _available;
  }

  Future<bool> isAvailable() async {
    final now = known;
    if (now != null) return now;
    try {
      return _available = await _channel.invokeMethod<bool>('isAvailable') ?? false;
    } on PlatformException {
      return _available = false;
    } on MissingPluginException {
      return _available = false;
    }
  }
}

/// Kamera tekshiruvchisi — testlarda soxtasi bilan almashtiriladi.
final scanCameraProbeProvider = Provider<ScanCameraProbe>((ref) => ScanCameraProbe.instance);

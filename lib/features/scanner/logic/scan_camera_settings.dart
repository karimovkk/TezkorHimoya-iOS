import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/providers.dart';

/// Skaner kamerasining sozlamalari (telefonda saqlanadi, `Prefs`): [auto] — hujjat qimirlamay tursa, o'zi
/// suratga oladi; [grid] — to'r chiziqlari; [hd] — yuqori sifat (uzun tomoni 3500 px, JPEG 0,9); [batch] — ko'p
/// sahifali rejim; [tipSeen] — "Namuna bilan sinab ko'ring" oynasi ko'rsatilgan.
class ScanCameraSettings {
  const ScanCameraSettings({
    this.auto = true,
    this.grid = false,
    this.hd = false,
    this.batch = false,
    this.tipSeen = false,
  });

  final bool auto;
  final bool grid;
  final bool hd;
  final bool batch;
  final bool tipSeen;

  ScanCameraSettings copyWith({bool? auto, bool? grid, bool? hd, bool? batch, bool? tipSeen}) => ScanCameraSettings(
    auto: auto ?? this.auto,
    grid: grid ?? this.grid,
    hd: hd ?? this.hd,
    batch: batch ?? this.batch,
    tipSeen: tipSeen ?? this.tipSeen,
  );
}

final scanCameraSettingsProvider = NotifierProvider<ScanCameraSettingsController, ScanCameraSettings>(
  ScanCameraSettingsController.new,
);

class ScanCameraSettingsController extends Notifier<ScanCameraSettings> {
  @override
  ScanCameraSettings build() {
    final p = ref.read(prefsProvider);
    return ScanCameraSettings(
      auto: p.scanCameraAuto,
      grid: p.scanCameraGrid,
      hd: p.scanCameraHd,
      batch: p.scanCameraBatch,
      tipSeen: p.scanCameraTipSeen,
    );
  }

  void setAuto(bool on) {
    state = state.copyWith(auto: on);
    unawaited(ref.read(prefsProvider).setScanCameraAuto(on));
  }

  void setGrid(bool on) {
    state = state.copyWith(grid: on);
    unawaited(ref.read(prefsProvider).setScanCameraGrid(on));
  }

  void setHd(bool on) {
    state = state.copyWith(hd: on);
    unawaited(ref.read(prefsProvider).setScanCameraHd(on));
  }

  void setBatch(bool on) {
    state = state.copyWith(batch: on);
    unawaited(ref.read(prefsProvider).setScanCameraBatch(on));
  }

  void markTipSeen() {
    if (state.tipSeen) return;
    state = state.copyWith(tipSeen: true);
    unawaited(ref.read(prefsProvider).setScanCameraTipSeen());
  }
}

/// "Namuna bilan sinab ko'ring" oynasi (birinchi ochilishda bir marta) — widget testlarida o'chiq
/// (o'z testlari yoqadi).
final scanCameraTipEnabledProvider = Provider<bool>((ref) => !Platform.environment.containsKey('FLUTTER_TEST'));

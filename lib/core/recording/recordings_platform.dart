import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Yozuvlar papkasining native qismi — kanal `tezkor/recordings`
/// (iOS: `ios/Runner/RecordingsBridge.swift`).
///
/// - `excludeFromBackup {path}` → bool: papka iCloud zaxirasiga kirmaydi
///   (`isExcludedFromBackup`). Faqat iOS; Android'da yozuvlar o'zi
///   `no_backup` papkasida (`recordingsRootDirectory`) — zaxiraga ham,
///   telefondan telefonga ko'chirishga ham kirmaydi, shu yerda hech narsa
///   qilinmaydi.
///
/// - `toM4a {src, dst}` → bool: WAV yozuvni AAC (m4a) ga siqadi — yuklashdan oldin (iOS va Android;
///   Android: `recordings/RecordingsPlugin.kt`).
///
/// Native qism yo'q bo'lsa (widget testlari, ko'prik hali ulanmagan build) —
/// jim false; ombor keyingi murojaatda yana urinadi.
class RecordingsPlatform {
  RecordingsPlatform({MethodChannel? channel, bool? enabled, bool? compress})
    : _channel = channel ?? const MethodChannel('tezkor/recordings'),
      enabled = enabled ?? _platformDefault,
      compressEnabled = compress ?? _nativeApp;

  static bool get _platformDefault => !kIsWeb && Platform.isIOS && !Platform.environment.containsKey('FLUTTER_TEST');

  static bool get _nativeApp =>
      !kIsWeb && (Platform.isIOS || Platform.isAndroid) && !Platform.environment.containsKey('FLUTTER_TEST');

  final MethodChannel _channel;

  /// Native chaqiruvlar ishlaydimi (iOS ilovasi).
  final bool enabled;

  /// m4a ga siqish ishlaydimi (iOS va Android ilovasi).
  final bool compressEnabled;

  /// WAV → m4a ([dst] ga). false — siqilmadi (native yo'q, xato) — WAV yuboriladi.
  Future<bool> toM4a(String src, String dst) async {
    if (!compressEnabled || src.isEmpty || dst.isEmpty) return false;
    try {
      return await _channel.invokeMethod<bool>('toM4a', {'src': src, 'dst': dst}) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Yuklash davomida iOS fon vazifasi (null — kerak emas yoki berilmadi). Tugagach [endBackground].
  Future<int?> beginBackground() async {
    if (!enabled || !Platform.isIOS) return null;
    try {
      final id = await _channel.invokeMethod<int>('bgBegin');
      return id == null || id < 0 ? null : id;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<void> endBackground(int? id) async {
    if (id == null) return;
    try {
      await _channel.invokeMethod<void>('bgEnd', {'id': id});
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  Future<bool> excludeFromBackup(String path) async {
    if (!enabled || path.isEmpty) return false;
    try {
      return await _channel.invokeMethod<bool>('excludeFromBackup', {'path': path}) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}

final recordingsPlatformProvider = Provider<RecordingsPlatform>((ref) => RecordingsPlatform());

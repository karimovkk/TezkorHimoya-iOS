import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/config/env.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/storage/secure_storage.dart';

/// Shu qurilma (2026-12-01, `TEZKOR_HIMOYA_ACCOUNT_SETTINGS_FRONTEND_MOBILE_2026_12_01.md` §2): kirish, 2FA va
/// ro'yxatdan o'tish so'rovlariga qo'shiladi — backend sessiyalarni qurilma bo'yicha bitta qatorga yig'adi.
///
/// - [id] — o'rnatishning tasodifiy identifikatori (UUID v4): `SecureStore` da, hisobdan chiqishda va IP / Wi-Fi /
///   mobil tarmoq almashganda o'zgarmaydi. Nom identifikator emas (ikki telefon bir xil nomli bo'lishi mumkin).
/// - [label] — ko'rinadigan nom: "iPhone 15 Pro Max", "Samsung SM-S918B" (bilinmasa — "iPhone" / "Android").
/// - [platform] — `ios` / `android`.
///
/// 2026-12-03 (`TEZKOR_HIMOYA_DEVICES_SECURITY_LOG_SERVICE_PROPOSALS_2026_12_03.md` §1.1): qurilmalar ro'yxati uchun
/// [model] (`device_model`), [osName] / [osVersion] ("iOS" / "18.1") va [appVersion] ham yuboriladi. Bilinmagani —
/// yuborilmaydi. `installation_id` yo'q: push ro'yxatdan o'tishi (`POST /devices`) ilovada hali yo'q.
class DeviceIdentity {
  const DeviceIdentity({
    required this.id,
    required this.label,
    required this.platform,
    this.model = '',
    this.osName = '',
    this.osVersion = '',
    this.appVersion = '',
  });

  final String id;
  final String label;
  final String platform;
  final String model;
  final String osName;
  final String osVersion;
  final String appVersion;

  Map<String, String> toJson() => {
    'device_id': id,
    'device_label': label,
    'platform': platform,
    if (model.isNotEmpty) 'device_model': model,
    if (osName.isNotEmpty) 'os_name': osName,
    if (osVersion.isNotEmpty) 'os_version': osVersion,
    if (appVersion.isNotEmpty) 'app_version': appVersion,
  };
}

/// Qurilma identifikatori manbai: bir marta o'qiladi (yoki yasaladi) va xotirada saqlanadi.
class DeviceIdentitySource {
  DeviceIdentitySource(
    this._store, {
    MethodChannel? channel,
    String? platform,
    bool? native,
    String Function()? newId,
    String? appVersion,
  }) : _appVersion = appVersion ?? Env.appVersion,
       _channel = channel ?? const MethodChannel('tezkor/device_info'),
       _platform = platform ?? (Platform.isIOS ? 'ios' : (Platform.isAndroid ? 'android' : Platform.operatingSystem)),
       _native = native ?? !Platform.environment.containsKey('FLUTTER_TEST'),
       _newId = newId ?? uuidV4;

  final SecureStore _store;
  final MethodChannel _channel;
  final String _platform;
  final bool _native;
  final String Function() _newId;
  final String _appVersion;
  Future<DeviceIdentity>? _cached;

  Future<DeviceIdentity> load() => _cached ??= _load();

  Future<DeviceIdentity> _load() async {
    var id = (await _store.readDeviceId())?.trim() ?? '';
    if (!_validId.hasMatch(id)) {
      id = _newId();
      await _store.saveDeviceId(id);
    }
    final label = await _label();
    return DeviceIdentity(
      id: id,
      label: label,
      platform: _platform,
      model: label == _fallback ? '' : label,
      osName: switch (_platform) {
        'ios' => 'iOS',
        'android' => 'Android',
        _ => '',
      },
      osVersion: await _osVersion(),
      appVersion: _appVersion,
    );
  }

  String get _fallback => _platform == 'ios' ? 'iPhone' : (_platform == 'android' ? 'Android' : _platform);

  Future<String> _osVersion() async {
    if (!_native) return '';
    try {
      final raw = await _channel.invokeMethod<Object?>('os');
      if (raw is String && _version.hasMatch(raw.trim())) return raw.trim();
    } on PlatformException {
      // Versiyasiz ham kirish ishlaydi.
    } on MissingPluginException {
      // Eski build.
    }
    return '';
  }

  static final _version = RegExp(r'^\d+(\.\d+){0,3}$');

  Future<String> _label() async {
    final fallback = _fallback;
    if (!_native) return fallback;
    try {
      final raw = await _channel.invokeMethod<Object?>('model');
      if (raw is String) return appleModelName(raw) ?? fallback;
      if (raw is Map) return androidModelName('${raw['manufacturer'] ?? ''}', '${raw['model'] ?? ''}') ?? fallback;
    } on PlatformException {
      // Nom bo'lmasa ham kirish ishlaydi.
    } on MissingPluginException {
      // Eski build.
    }
    return fallback;
  }

  static final _validId = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
}

final deviceIdentityProvider = Provider<DeviceIdentitySource>(
  (ref) => DeviceIdentitySource(ref.read(secureStoreProvider)),
);

/// Tasodifiy UUID v4 (`Random.secure`).
String uuidV4([Random? random]) {
  final r = random ?? Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}

/// Apple model kodi → nom ("iPhone16,2" → "iPhone 15 Pro Max"). Noma'lum iPhone — "iPhone", iPad — "iPad".
String? appleModelName(String identifier) {
  final id = identifier.trim();
  if (id.isEmpty) return null;
  final known = _appleModels[id];
  if (known != null) return known;
  if (id.startsWith('iPhone')) return 'iPhone';
  if (id.startsWith('iPad')) return 'iPad';
  return null;
}

const _appleModels = {
  'iPhone12,1': 'iPhone 11',
  'iPhone12,3': 'iPhone 11 Pro',
  'iPhone12,5': 'iPhone 11 Pro Max',
  'iPhone12,8': 'iPhone SE',
  'iPhone13,1': 'iPhone 12 mini',
  'iPhone13,2': 'iPhone 12',
  'iPhone13,3': 'iPhone 12 Pro',
  'iPhone13,4': 'iPhone 12 Pro Max',
  'iPhone14,4': 'iPhone 13 mini',
  'iPhone14,5': 'iPhone 13',
  'iPhone14,2': 'iPhone 13 Pro',
  'iPhone14,3': 'iPhone 13 Pro Max',
  'iPhone14,6': 'iPhone SE',
  'iPhone14,7': 'iPhone 14',
  'iPhone14,8': 'iPhone 14 Plus',
  'iPhone15,2': 'iPhone 14 Pro',
  'iPhone15,3': 'iPhone 14 Pro Max',
  'iPhone15,4': 'iPhone 15',
  'iPhone15,5': 'iPhone 15 Plus',
  'iPhone16,1': 'iPhone 15 Pro',
  'iPhone16,2': 'iPhone 15 Pro Max',
  'iPhone17,3': 'iPhone 16',
  'iPhone17,4': 'iPhone 16 Plus',
  'iPhone17,1': 'iPhone 16 Pro',
  'iPhone17,2': 'iPhone 16 Pro Max',
  'iPhone17,5': 'iPhone 16e',
  'iPhone18,3': 'iPhone 17',
  'iPhone18,1': 'iPhone 17 Pro',
  'iPhone18,2': 'iPhone 17 Pro Max',
  'iPhone18,4': 'iPhone Air',
};

/// Android: ishlab chiqaruvchi va model ("samsung", "SM-S918B" → "Samsung SM-S918B"; "Google", "Pixel 8" →
/// "Google Pixel 8"; model ishlab chiqaruvchi nomi bilan boshlansa — takrorlanmaydi).
String? androidModelName(String manufacturer, String model) {
  final m = manufacturer.trim();
  final d = model.trim();
  if (d.isEmpty) return m.isEmpty ? null : _cap(m);
  if (m.isEmpty || d.toLowerCase().startsWith(m.toLowerCase())) return _cap(d);
  return '${_cap(m)} $d';
}

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

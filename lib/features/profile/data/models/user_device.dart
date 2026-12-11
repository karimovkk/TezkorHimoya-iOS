import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'user_session.dart';

/// Hisobga kirilgan qurilma (2026-12-03, `TEZKOR_HIMOYA_DEVICES_SECURITY_LOG_SERVICE_PROPOSALS_2026_12_03.md` §1.2:
/// `GET /auth/devices`). Bitta telefon boshqa Wi-Fi yoki IP dan kirsa ham — bitta qator. IP foydalanuvchiga hech
/// qachon ko'rsatilmaydi (backend ham bermaydi).
///
/// [legacy] — eski backend: ro'yxat `GET /auth/sessions` dan yig'ilgan ([UserDevice.fromSession]); unda faqat
/// "chiqarish" bor (nomlash va «Bu men emasman» — yangi yo'llar).
class UserDevice {
  const UserDevice({
    required this.id,
    required this.name,
    this.autoName = '',
    this.customName = '',
    this.type = 'unknown',
    this.typeLabel = '',
    this.platform = '',
    this.os = '',
    this.appVersion = '',
    this.lastSeenAt,
    this.lastActivityLabel = '',
    this.current = false,
    this.status = 'active',
    this.activeSessions = 0,
    this.legacy = false,
  });

  final String id;

  /// Ko'rinadigan nom (`name` — foydalanuvchi bergani bo'lsa o'sha, bo'lmasa avtomatik).
  final String name;
  final String autoName;
  final String customName;

  /// `phone` | `tablet` | `desktop` | `unknown`.
  final String type;

  /// Backend matni ("Telefon") — o'zgartirmasdan ko'rsatiladi.
  final String typeLabel;
  final String platform;

  /// "iOS 18.1".
  final String os;
  final String appVersion;
  final DateTime? lastSeenAt;

  /// Backend matni ("Hozir faol", "2 soat oldin").
  final String lastActivityLabel;
  final bool current;

  /// `active` | `signed_out` | `revoked`.
  final String status;
  final int activeSessions;
  final bool legacy;

  bool get active => status == 'active';

  factory UserDevice.fromJson(Map<String, dynamic> j) {
    final custom = str(j['custom_name']).trim();
    final auto = str(j['auto_name']).trim();
    final os = str(j['os']).trim();
    return UserDevice(
      id: str(j['id']),
      name: str(pick(j, const ['name', 'custom_name', 'auto_name', 'device_model'])).trim(),
      autoName: auto,
      customName: custom,
      type: (strOrNull(j['device_type']) ?? 'unknown').toLowerCase(),
      typeLabel: str(j['device_type_label']).trim(),
      platform: str(j['platform']).trim().toLowerCase(),
      os: os.isNotEmpty
          ? os
          : [str(j['os_name']).trim(), str(j['os_version']).trim()].where((s) => s.isNotEmpty).join(' '),
      appVersion: str(j['app_version']).trim(),
      lastSeenAt: dateOf(j['last_seen_at']),
      lastActivityLabel: str(j['last_activity_label']).trim(),
      current: boolOf(j['is_current']),
      status: (strOrNull(j['status']) ?? 'active').toLowerCase(),
      activeSessions: intOf(j['active_session_count'], 0),
    );
  }

  /// Eski backend (`GET /auth/sessions`): IP tashlanadi, nom — qurilmaniki.
  factory UserDevice.fromSession(UserSession s) => UserDevice(
    id: s.id,
    name: s.deviceLabel,
    type: _typeOf(s.deviceLabel),
    lastSeenAt: s.lastUsedAt,
    current: s.current == true,
    status: s.status,
    activeSessions: s.sessionCount,
    legacy: true,
  );

  UserDevice renamed(String newName, {required String fallback}) => UserDevice(
    id: id,
    name: newName.isEmpty ? (autoName.isNotEmpty ? autoName : fallback) : newName,
    autoName: autoName,
    customName: newName,
    type: type,
    typeLabel: typeLabel,
    platform: platform,
    os: os,
    appVersion: appVersion,
    lastSeenAt: lastSeenAt,
    lastActivityLabel: lastActivityLabel,
    current: current,
    status: status,
    activeSessions: activeSessions,
    legacy: legacy,
  );

  /// Nomdan qurilma turi (eski javobda tur yo'q; web `DeviceIcon`).
  static String _typeOf(String label) {
    if (RegExp('ipad|tablet', caseSensitive: false).hasMatch(label)) return 'tablet';
    if (RegExp('iphone|android|ios|mobile|phone', caseSensitive: false).hasMatch(label)) return 'phone';
    return label.isEmpty ? 'unknown' : 'desktop';
  }
}

/// `GET /auth/devices` javobi: faol qurilmalar avval, shu qurilma eng tepada (backend tartibi saqlanadi).
class DeviceList {
  const DeviceList({required this.items, this.legacy = false});

  final List<UserDevice> items;

  /// true — eski backend (`/auth/sessions`): nomlash, «Bu men emasman» va parolni o'zgartirish yo'q.
  final bool legacy;

  static DeviceList? fromBody(Object? body) {
    if (body is! Map || body['items'] is! List) return null;
    final items = mapList(body['items'] as List, UserDevice.fromJson).where((d) => d.id.isNotEmpty).toList();
    return DeviceList(items: [...items.where((d) => d.current), ...items.where((d) => !d.current)]);
  }
}

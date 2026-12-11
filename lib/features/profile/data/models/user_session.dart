import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Faol qurilma: `GET /auth/sessions` elementi (2026-12-01 MD §2: qatorlar qurilma bo'yicha yig'ilgan —
/// bitta telefon IP yoki token almashganda ham bitta qator). [id] — guruhning vakil sessiyasi:
/// `DELETE /auth/sessions/{id}` shu qurilmadagi hamma sessiyani yopadi.
///
/// Web: `listSessions` (`law/lib/services/backend.ts`).
class UserSession {
  const UserSession({
    required this.id,
    required this.deviceLabel,
    required this.ip,
    required this.status,
    required this.lastUsedAt,
    required this.expiresAt,
    required this.current,
    this.sessionCount = 1,
    this.identitySource = '',
    this.createdAt,
  });

  final String id;

  /// Qurilma nomi (`device_name`, bo'lmasa `device_label` / `device`).
  final String deviceLabel;

  /// Ikkinchi darajali ma'lumot — qurilmaning identifikatori EMAS.
  final String ip;

  /// Standart `active`.
  final String status;
  final DateTime? lastUsedAt;
  final DateTime? expiresAt;

  /// "Shu qurilma" belgisi; null — backend bu belgini umuman bermagan.
  final bool? current;

  /// Shu qurilmadagi faol sessiyalar soni.
  final int sessionCount;

  /// `device` — ilova yuborgan `device_id` bo'yicha; `session_family` — identifikatorsiz eski kirish.
  final String identitySource;
  final DateTime? createdAt;

  factory UserSession.fromJson(Map<String, dynamic> j) {
    final cur = j['current'] ?? j['is_current'] ?? j['this_device'] ?? j['is_this_device'];
    final count = intOf(j['session_count'], 1);
    return UserSession(
      id: str(j['id']),
      deviceLabel: str(pick(j, const ['device_name', 'device_label', 'device'])).trim(),
      ip: str(pick(j, const ['ip', 'ip_address'])).trim(),
      status: (strOrNull(j['status']) ?? 'active').toLowerCase(),
      lastUsedAt: dateOf(pick(j, const ['last_used_at', 'last_active'])),
      expiresAt: dateOf(j['expires_at']),
      current: cur == null ? null : boolOf(cur),
      sessionCount: count < 1 ? 1 : count,
      identitySource: str(j['identity_source']).trim(),
      createdAt: dateOf(j['created_at']),
    );
  }
}

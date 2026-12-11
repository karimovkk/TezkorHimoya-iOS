import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Qo'ng'iroq yozuvi fayli (2026-12-03 §3.3): `/workspace/files` va
/// `/workspace/tree` dagi `call_recording` obyekti — qo'ng'iroq va xona,
/// mijoz, davomiylik va yuklab olish havolasi. Backend yozuvni «Fayllarim →
/// Mijozlarim → mijoz nomi» papkasiga o'zi qo'yadi.
///
/// Backend (`entry_summary`): `client_user_id` — mijozning platforma id'si;
/// zaxira — web'dagi `client_id` / `client.id`, `duration`, `recorded_at`.
@immutable
class WsCallRecording {
  const WsCallRecording({
    this.callId = '',
    this.roomId = '',
    this.clientId = '',
    this.clientName = '',
    this.durationSeconds,
    this.downloadUrl = '',
    this.startedAt,
  });

  final String callId;
  final String roomId;
  final String clientId;
  final String clientName;

  /// Davomiylik, soniya (null — aytilmagan).
  final double? durationSeconds;

  /// `/secure-chats/{room}/calls/{call}/recording/file` (Bearer bilan).
  final String downloadUrl;
  final DateTime? startedAt;

  /// `call_recording` obyekti; obyekt yo'q yoki bo'sh — null.
  static WsCallRecording? maybe(Object? raw) {
    final d = dict(raw);
    if (d.isEmpty) return null;
    final client = dict(d['client']);
    final duration = numOrNull(pick(d, const ['duration_seconds', 'duration']))?.toDouble();
    return WsCallRecording(
      callId: str(pick(d, const ['call_id', 'id'])).trim(),
      roomId: str(pick(d, const ['room_id'])).trim(),
      clientId: str(pick(d, const ['client_user_id', 'client_id']) ?? pick(client, const ['id'])).trim(),
      clientName: str(pick(d, const ['client_name']) ?? pick(client, const ['name', 'full_name'])).trim(),
      durationSeconds: duration == null || duration.isNaN || duration.isInfinite || duration < 0 ? null : duration,
      downloadUrl: str(pick(d, const ['download_url'])).trim(),
      startedAt: dateOf(pick(d, const ['started_at', 'recorded_at', 'created_at'])),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is WsCallRecording &&
      other.callId == callId &&
      other.roomId == roomId &&
      other.clientId == clientId &&
      other.clientName == clientName &&
      other.durationSeconds == durationSeconds &&
      other.downloadUrl == downloadUrl &&
      other.startedAt == startedAt;

  @override
  int get hashCode => Object.hash(callId, roomId, clientId, clientName, durationSeconds, downloadUrl, startedAt);
}

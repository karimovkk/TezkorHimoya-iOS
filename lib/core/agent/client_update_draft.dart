import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Mijozga holat xabari qoralamasi (`/agent/client-updates/drafts`, kdoc §7, MD §10.8). Matn tizim faktlaridan
/// yasaladi; advokat tahrirlab, aynan ko'rgan matnini (`content_hash`) tasdiqlab yuboradi.
@immutable
class ClientUpdateDraft {
  const ClientUpdateDraft({
    required this.id,
    required this.status,
    required this.body,
    required this.contentHash,
    this.language = 'uz',
    this.tone = 'neutral',
    this.edited = false,
    this.expiresAt,
    this.sentAt,
  });

  final String id;

  /// `draft`, `sending`, `sent`, `discarded`, `expired`.
  final String status;
  final String body;
  final String contentHash;
  final String language;
  final String tone;
  final bool edited;
  final DateTime? expiresAt;
  final DateTime? sentAt;

  bool get editable => status == 'draft';

  factory ClientUpdateDraft.fromJson(Object? body) {
    final root = dict(body);
    final j = root['draft'] is Map ? dict(root['draft']) : root;
    return ClientUpdateDraft(
      id: str(j['id']).trim(),
      status: str(j['status'], 'draft').trim(),
      body: str(pick(j, const ['body_text', 'text'])),
      contentHash: str(j['content_hash']).trim(),
      language: str(j['language'], 'uz').trim(),
      tone: str(j['tone'], 'neutral').trim(),
      edited: boolOf(j['edited']),
      expiresAt: dateOf(j['expires_at']),
      sentAt: dateOf(j['sent_at']),
    );
  }
}

/// `GET /agent/client-updates/options`.
@immutable
class ClientUpdateOptions {
  const ClientUpdateOptions({
    this.languages = const ['uz', 'ru'],
    this.tones = const ['neutral', 'warm', 'formal', 'brief'],
  });

  final List<String> languages;
  final List<String> tones;

  factory ClientUpdateOptions.fromJson(Object? body) {
    final j = dict(body);
    final langs = strList(j['languages']);
    final tones = strList(j['tones']);
    return ClientUpdateOptions(
      languages: langs.isEmpty ? const ['uz', 'ru'] : langs,
      tones: tones.isEmpty ? const ['neutral', 'warm', 'formal', 'brief'] : tones,
    );
  }
}

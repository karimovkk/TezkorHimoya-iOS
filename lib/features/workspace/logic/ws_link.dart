import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/ui/agent_link.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_screens.dart';
import 'package:tezkor_himoya_app/features/workspace/data/models/workspace_file.dart';

/// «Fayllarim» havolasi (agent, MD §F `files` / `client_folder` / `file`): `folder` (router beradi), `client` —
/// mijoz papkasi (papka berilmagan bo'lsa), `file` — yoritiladigan fayl, `q` — qidiruv, `type` — fayl turi,
/// `date`/`date_from`/`date_to` — yuklangan kun, `page`/`range` — fayl ichidagi joy (fayl ochiladi).
@immutable
class WsLink {
  const WsLink({
    this.client = '',
    this.file = '',
    this.query = '',
    this.type = '',
    this.days,
    this.page = 0,
    this.range = '',
  });

  final String client;
  final String file;
  final String query;

  /// [types] dan biri yoki ''.
  final String type;
  final LinkDays? days;

  /// 1 dan boshlanadi (0 — berilmagan).
  final int page;

  /// `start-end` (fayl matnidagi belgilar oralig'i, taxminiy) yoki ''.
  final String range;

  /// Backend `EXTENSIONS` turlari.
  static const types = {'pdf', 'doc', 'sheet', 'image', 'audio', 'video', 'archive', 'other'};

  /// Fayl ichidagi joy ko'rsatilgan — fayl ochiladi.
  bool get opensFile => file.isNotEmpty && (page > 0 || range.isNotEmpty);

  bool get isEmpty => client.isEmpty && file.isEmpty && query.isEmpty && type.isEmpty && days == null;

  static WsLink of(Map<String, String> q, {String file = '', DateTime? now}) {
    String v(String k) => (q[k] ?? '').trim();
    String id(String raw) => AgentPlace.validId(raw.trim()) ? raw.trim() : '';
    final type = v('type').toLowerCase();
    final page = int.tryParse(v('page')) ?? 0;
    final range = RegExp(r'^\d{1,9}-\d{1,9}$').hasMatch(v('range')) ? v('range') : '';
    return WsLink(
      client: id(v('client')),
      file: id(file.isNotEmpty ? file : v('file')),
      query: v('q').length > 120 ? v('q').substring(0, 120) : v('q'),
      type: types.contains(type) ? type : '',
      days: LinkDays.of(q, now: now),
      page: page > 0 && page < 100000 ? page : 0,
      range: range,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is WsLink &&
      other.client == client &&
      other.file == file &&
      other.query == query &&
      other.type == type &&
      other.days == days &&
      other.page == page &&
      other.range == range;

  @override
  int get hashCode => Object.hash(client, file, query, type, days, page, range);
}

/// Fayl turi (backend `type_of`: avval kengaytma, keyin MIME).
String wsFileTypeOf(WorkspaceFile f) {
  final ext = f.extension.toLowerCase();
  const groups = {
    'pdf': {'pdf'},
    'doc': {'doc', 'docx', 'odt', 'rtf', 'txt'},
    'sheet': {'xls', 'xlsx', 'csv', 'ods'},
    'image': {'png', 'jpg', 'jpeg', 'gif', 'webp', 'heic', 'bmp'},
    'audio': {'mp3', 'm4a', 'wav', 'ogg', 'aac', 'opus'},
    'video': {'mp4', 'mov', 'avi', 'mkv', 'webm'},
    'archive': {'zip', 'rar', '7z', 'tar', 'gz'},
  };
  for (final e in groups.entries) {
    if (e.value.contains(ext)) return e.key;
  }
  final mime = f.mimeType;
  if (mime.startsWith('image/')) return 'image';
  if (mime.startsWith('audio/')) return 'audio';
  if (mime.startsWith('video/')) return 'video';
  if (mime == 'application/pdf') return 'pdf';
  return 'other';
}

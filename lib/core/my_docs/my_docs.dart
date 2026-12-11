import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'package:tezkor_himoya_app/core/doc_requests/doc_request_paths.dart';
import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

/// «Hujjatlarim» (2026-11-28, egasi: "chatda 📎 pastki menyusiga «Hujjatlarim» qo'shilsin, ichida Tezkor Himoyadagi
/// hujjatlari bo'lsin"): foydalanuvchining ilovadagi hujjatlari — chatga yuborish uchun.
///
/// - advokat/yurist — «Fayllarim» (`GET /workspace/tree`, o'chirilganlarsiz);
/// - mijoz — tayyor yuridik hujjatlar (`GET /document-requests`, `contract_file` bori);
/// - hamma — telefondagi skanerlar (`core/scanner`, bu yerda emas — lokal fayl).
///
/// Server fayli yuborishdan oldin vaqtinchalik papkaga yuklanadi ([fetch]): Fayllarim — imzolangan havola, bo'lmasa
/// Bearer bilan; yuridik hujjat — `GET /document-requests/{id}/file` (Bearer). Havolalar log qilinmaydi.
enum MyDocKind { workspace, legal }

class MyDoc {
  const MyDoc({required this.kind, required this.id, required this.name, this.size = 0, this.at, this.fileUrl = ''});

  final MyDocKind kind;

  /// Fayllarimda — fayl id; yuridik hujjatda — so'rov id.
  final String id;
  final String name;
  final int size;
  final DateTime? at;

  /// Fayllarimdagi `file_url` / `download_url` (imzolangan havola bo'lmasa — Bearer bilan).
  final String fileUrl;
}

class MyDocsRepository {
  const MyDocsRepository(this._api);

  final ApiClient _api;

  /// «Fayllarim» fayllari, yangisi birinchi.
  Future<List<MyDoc>> workspace() async {
    final d = dict(await _api.get('/workspace/tree'));
    final data = d['folders'] == null && d['files'] == null && d['data'] is Map ? dict(d['data']) : d;
    final out = <MyDoc>[
      for (final f in listOf(data['files']))
        if (f is Map)
          for (final j in [dict(f)])
            if (str(j['id']).trim().isNotEmpty && str(j['status'], 'active').toLowerCase() != 'deleted')
              MyDoc(
                kind: MyDocKind.workspace,
                id: str(j['id']).trim(),
                name: str(pick(j, const ['file_name', 'filename', 'name'])).trim(),
                size: intOf(pick(j, const ['size', 'file_size'])),
                at: dateOf(pick(j, const ['created_at', 'uploaded_at', 'updated_at'])),
                fileUrl: str(pick(j, const ['download_url', 'file_url'])).trim(),
              ),
    ];
    out.sort((a, b) => (b.at ?? DateTime(0)).compareTo(a.at ?? DateTime(0)));
    return out;
  }

  /// Tayyor yuridik hujjatlar (fayli bor so'rovlar), yangisi birinchi.
  Future<List<MyDoc>> legal() async {
    final body = await _api.get('/document-requests');
    final out = <MyDoc>[
      for (final r in listFrom(body, const ['items', 'data', 'requests']))
        if (r is Map)
          for (final j in [dict(r)])
            if (j['contract_file'] is Map && str(j['id']).trim().isNotEmpty)
              MyDoc(
                kind: MyDocKind.legal,
                id: str(j['id']).trim(),
                name: _legalName(dict(j['contract_file']), str(j['title'])),
                at: dateOf(pick(j, const ['updated_at', 'created_at'])),
              ),
    ];
    out.sort((a, b) => (b.at ?? DateTime(0)).compareTo(a.at ?? DateTime(0)));
    return out;
  }

  static String _legalName(Map<String, dynamic> file, String title) {
    final name = str(file['file_name']).trim();
    if (name.isNotEmpty) return name;
    final t = title.trim().isEmpty ? 'Hujjat' : title.trim();
    return '$t.docx';
  }

  /// Faylni vaqtinchalik papkaga yuklaydi (yuborilgach chat uni o'chiradi).
  Future<File> fetch(MyDoc d) async {
    final DownloadedFile file = switch (d.kind) {
      MyDocKind.workspace => await _workspaceFile(d),
      MyDocKind.legal => await _api.download('/document-requests/${Uri.encodeComponent(d.id)}/file'),
    };
    final tmp = await getTemporaryDirectory();
    final dir = Directory('${tmp.path}/chat_docs/${DateTime.now().microsecondsSinceEpoch}${Random().nextInt(1 << 20)}');
    await dir.create(recursive: true);
    final name = _safeName(d.name.isNotEmpty ? d.name : file.fileName);
    final out = File('${dir.path}/$name');
    await out.writeAsBytes(file.bytes, flush: true);
    return out;
  }

  Future<DownloadedFile> _workspaceFile(MyDoc d) async {
    try {
      final s = dict(await _api.post('/workspace/files/${Uri.encodeComponent(d.id)}/signed-url'));
      for (final v in [s['relative_url'], s['url'], s['download_url']]) {
        final path = docRequestFilePath(str(v));
        if (path != null) return await _api.download(path, authorized: false);
      }
    } catch (_) {
      // Imzolangan havola bo'lmadi — Bearer bilan.
    }
    final path = docRequestFilePath(d.fileUrl);
    if (path == null) throw StateError('no file url');
    return _api.download(path);
  }

  static String _safeName(String name) {
    final cleaned = name.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '_').trim();
    return cleaned.isEmpty ? 'document' : cleaned;
  }
}

final myDocsRepositoryProvider = Provider<MyDocsRepository>((ref) => MyDocsRepository(ref.read(apiClientProvider)));

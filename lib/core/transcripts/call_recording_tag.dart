import 'package:flutter/foundation.dart';

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Qo'ng'iroq yozuvi haqida qisqa ma'lumot (`CallSessionOut`, backend
/// 2026-11-23 va 2026-12-03 §3.1): yozuv turi (`recording_mode`: `server` —
/// yozuvni Tezkor Himoya yozadi, `local_audio` — telefon yozadi va yozuv
/// to'xtagach `…/recording/upload` bilan yuboradi), holati
/// (`recording_status`: `off`, `requested`, `approved`, `denied`, `starting`
/// (backend 2026-12-02 — LiveKit tasdiqlaguncha, `recording` kabi),
/// `recording`, `consent_denied`, `processing` (yozuv paytida qo'ng'iroq
/// tugasa ham — `stopped_reason: "call_ended"`), `stopped`, `ready`), yuklab
/// olish havolasi bormi va telefondagi yozuv yuborilganmi
/// (`recording_uploaded_at`, `workspace_file_id` yoki `upload` — yuborish
/// javobi va `call.recording_uploaded` hodisasi).
///
/// Matnga o'girish Tezkor Himoya'dagi nusxadan ([serverCopy]: o'zi yozgan yoki
/// telefondan yuborilgan — bir marta o'giriladi) va yozuv to'xtagach
/// ([transcribable]).
@immutable
class CallRecordingTag {
  const CallRecordingTag({
    this.mode = '',
    this.status = '',
    this.hasDownload = false,
    this.uploaded = false,
    this.workspaceFileId = '',
  });

  static const none = CallRecordingTag();

  /// `server` | `local_audio` ('' — aytilmagan).
  final String mode;
  final String status;

  /// `recording_download_url` bor (nusxa Tezkor Himoya'da).
  final bool hasDownload;

  /// Telefondagi yozuv Tezkor Himoya'ga yuborilgan (`recording_uploaded_at`,
  /// `workspace_file_id` yoki `upload` keldi).
  final bool uploaded;

  /// Yozuvning «Fayllarim»dagi nusxasi ('' — noma'lum): matni pleer bilan
  /// `Routes.sellerFileTranscript` sahifasida ochiladi.
  final String workspaceFileId;

  static const _recorded = {'starting', 'recording', 'processing', 'stopped', 'ready'};
  static const _over = {'processing', 'stopped', 'ready'};

  /// Nusxa Tezkor Himoya'da: `server` yozuvi, yuklab olish havolasi bor yoki
  /// telefondagi yozuv yuborilgan.
  bool get serverCopy => mode == 'server' || hasDownload || uploaded;

  /// Yozib olingan (hozir yoki avval).
  bool get recorded => _recorded.contains(status) || hasDownload || uploaded;

  /// Yozuv to'xtagan.
  bool get stopped =>
      _over.contains(status) || ((hasDownload || uploaded) && status != 'recording' && status != 'starting');

  /// Matnga o'girish taklif qilinadi: Tezkor Himoya'dagi yozuv va u to'xtagan.
  /// [callOver] — qo'ng'iroq tugagan (yozuv holati yangilanmay qolgan bo'lsa ham).
  bool transcribable({bool callOver = false}) => serverCopy && (stopped || (callOver && recorded));

  /// `CallSessionOut` (yoki hodisadagi `call`, yuborish javobi) dan; tepadagi
  /// kalitlar ham qaraladi. Ma'lumot yo'q — [base] o'zgarmaydi. Yuborilgani
  /// va havolasi bir marta kelgach qoladi.
  static CallRecordingTag merge(CallRecordingTag base, Map<String, dynamic> d) {
    final mode = str(d['recording_mode']).trim().toLowerCase();
    final status = str(d['recording_status']).trim().toLowerCase();
    final url = str(d['recording_download_url']).trim();
    final upload = dict(d['upload']);
    final uploadedAt = str(pick(d, ['recording_uploaded_at'])).trim();
    final fileId = str(pick(d, ['workspace_file_id']) ?? pick(upload, ['workspace_file_id'])).trim();
    if (mode.isEmpty && status.isEmpty && url.isEmpty && uploadedAt.isEmpty && fileId.isEmpty && upload.isEmpty) {
      return base;
    }
    return CallRecordingTag(
      mode: mode.isNotEmpty ? mode : base.mode,
      status: status.isNotEmpty ? status : base.status,
      hasDownload: url.isNotEmpty || base.hasDownload,
      uploaded: uploadedAt.isNotEmpty || fileId.isNotEmpty || upload.isNotEmpty || base.uploaded,
      workspaceFileId: fileId.isNotEmpty ? fileId : base.workspaceFileId,
    );
  }

  factory CallRecordingTag.fromJson(Map<String, dynamic> d) => merge(none, d);

  /// Yuborilgan deb belgilangani (`call.recording_uploaded` hodisasi —
  /// maydonlari kelmasa ham).
  CallRecordingTag markUploaded() => uploaded
      ? this
      : CallRecordingTag(
          mode: mode,
          status: status,
          hasDownload: hasDownload,
          uploaded: true,
          workspaceFileId: workspaceFileId,
        );

  @override
  bool operator ==(Object other) =>
      other is CallRecordingTag &&
      other.mode == mode &&
      other.status == status &&
      other.hasDownload == hasDownload &&
      other.uploaded == uploaded &&
      other.workspaceFileId == workspaceFileId;

  @override
  int get hashCode => Object.hash(mode, status, hasDownload, uploaded, workspaceFileId);

  @override
  String toString() => 'CallRecordingTag($mode, $status, download: $hasDownload, uploaded: $uploaded)';
}

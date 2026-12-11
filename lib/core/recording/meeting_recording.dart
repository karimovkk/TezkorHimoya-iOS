import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/recording/recording_format.dart';

/// Yozuv holati (yon fayldagi `status`).
enum RecordingStatus {
  /// Hali yozilmoqda (ilova yopilib qolsa — keyingi ochilishda tiklanadi).
  recording,

  /// To'xtatildi va saqlandi.
  ready,

  /// Ilova yozuv paytida yopilib qolgan — fayl tiklangan (oxirgi ~2 s
  /// bo'lmasligi mumkin).
  recovered;

  static RecordingStatus parse(Object? v) => switch (str(v).trim().toLowerCase()) {
    'recording' => recording,
    'recovered' => recovered,
    _ => ready,
  };
}

/// Kim yozgan: advokat/yurist (mijoz roziligi bilan) yoki mijoz (advokat ruxsati bilan).
enum RecorderRole {
  seller,
  client;

  static RecorderRole parse(Object? v) => str(v).trim().toLowerCase() == 'client' ? client : seller;
}

/// Yozuvning Tezkor Himoyaga yuklanish holati (2026-12-03 MD §3.1: qo'ng'iroq yozuvi to'xtagach yuklanadi —
/// advokatning «Mijozlarim» papkasiga tushadi va bir marta matnga o'giriladi).
enum RecUpload {
  /// Hali urinilmagan.
  none,
  uploaded,

  /// Urinish o'tmadi (internet, server) — qayta urinish mumkin.
  failed,

  /// Tezkor Himoya qabul qiladigan hajmdan katta (bo'laklab yuklashda — 2048 MB yoki backend aytgani; eski yo'lda —
  /// 100 MB).
  tooLarge,

  /// 4 soatdan uzun (backend chegarasi, `413 recording_too_long`).
  tooLong,

  /// Tezkor Himoya qabul qilmadi va qayta urinish foydasiz (403 rozilik/ruxsat, 415 fayl turi, 422 bo'sh fayl) —
  /// sababi [MeetingRecording.uploadError] da.
  rejected,

  /// Yuklash kerak emas (server o'zi yozgan, boshqa qatnashchi yozuvi, yozish serverda boshlanmagan, bu qo'ng'iroqqa
  /// boshqa yozuv allaqachon yuklangan — `recording_already_uploaded`) — holat ko'rsatilmaydi.
  skipped;

  static RecUpload parse(Object? v) => switch (str(v).trim().toLowerCase()) {
    'uploaded' => uploaded,
    'failed' => failed,
    'too_large' || 'toolarge' => tooLarge,
    'too_long' || 'toolong' => tooLong,
    'rejected' => rejected,
    'skipped' => skipped,
    _ => none,
  };

  String get wire => switch (this) {
    tooLarge => 'too_large',
    tooLong => 'too_long',
    _ => name,
  };
}

/// Bo'laklab yuborilayotgan fayl: siqilgan nusxa yoki asl WAV.
enum UploadFileKind {
  m4a,
  wav;

  static UploadFileKind parse(Object? v) => str(v).trim().toLowerCase() == 'wav' ? wav : m4a;
}

/// Ochiq bo'laklab yuklash sessiyasi (2026-12-04 MD «Chunked, resumable upload»): yon faylda turadi — ilova yopilib
/// ochilsa ham `GET …/uploads/{id}` bilan qolgan bo'laklardan davom etadi.
class ChunkedUploadState {
  const ChunkedUploadState({
    required this.uploadId,
    required this.sha256,
    required this.sizeBytes,
    required this.chunkSize,
    required this.kind,
    this.modifiedMs = 0,
  });

  final String uploadId;

  /// Butun faylning SHA-256 (64 ta kichik hex).
  final String sha256;
  final int sizeBytes;

  /// Backend qaytargan bo'lak hajmi.
  final int chunkSize;
  final UploadFileKind kind;

  /// Yuborilayotgan faylning o'zgarish vaqti (ms): fayl o'sha ekanini bilish uchun (butun fayl qayta hisoblanmaydi).
  final int modifiedMs;

  static final _hex64 = RegExp(r'^[0-9a-f]{64}$');

  bool get valid => uploadId.isNotEmpty && _hex64.hasMatch(sha256) && sizeBytes > 0 && chunkSize > 0;

  /// Fayl o'sha (turi, hajmi va o'zgarish vaqti bir xil).
  bool sameFile({required UploadFileKind kind, required int sizeBytes, required int modifiedMs}) =>
      kind == this.kind && sizeBytes == this.sizeBytes && modifiedMs == this.modifiedMs;

  /// Buzilgan yoki to'liq bo'lmagan yozuv — null (sessiya yangidan ochiladi).
  static ChunkedUploadState? fromJson(Object? v) {
    final j = dict(v);
    if (j.isEmpty) return null;
    final s = ChunkedUploadState(
      uploadId: str(j['upload_id']).trim(),
      sha256: str(j['sha256']).trim().toLowerCase(),
      sizeBytes: intOf(j['size_bytes']),
      chunkSize: intOf(j['chunk_size']),
      kind: UploadFileKind.parse(j['kind']),
      modifiedMs: intOf(j['modified_ms']),
    );
    return s.valid ? s : null;
  }

  Map<String, dynamic> toJson() => {
    'upload_id': uploadId,
    'sha256': sha256,
    'size_bytes': sizeBytes,
    'chunk_size': chunkSize,
    'kind': kind.name,
    'modified_ms': modifiedMs,
  };
}

/// Telefonda saqlangan uchrashuv yozuvi (yon `.json` fayl — `<id>.json`). Qo'ng'iroq yozuvi (xona va qo'ng'iroq
/// id'si bor) to'xtagach Tezkor Himoyaga yuklanadi ([upload]).
class MeetingRecording {
  const MeetingRecording({
    required this.id,
    required this.fileName,
    required this.createdAt,
    this.durationMs = 0,
    this.sizeBytes = 0,
    this.title = '',
    this.status = RecordingStatus.ready,
    this.sampleRate = RecordingFormat.sampleRate,
    this.mime = RecordingFormat.mime,
    this.roomId,
    this.callId,
    this.consentBy = const [],
    this.notified = const [],
    this.consentIds = const [],
    this.notifiedIds = const [],
    this.role = RecorderRole.seller,
    this.upload = RecUpload.none,
    this.workspaceFileId = '',
    this.uploadError = '',
    this.chunk,
    this.m4aRefused = false,
  });

  final RecUpload upload;

  /// Ochiq bo'laklab yuklash sessiyasi (null — yo'q).
  final ChunkedUploadState? chunk;

  /// Siqilgan nusxani Tezkor Himoya qabul qilmagan (415) — keyingi urinishlar darhol asl WAV bilan.
  final bool m4aRefused;

  /// [RecUpload.rejected] / [RecUpload.failed] da backend xato kodi (`recording_consent_denied`,
  /// `file_type_not_allowed` …; '' — noma'lum).
  final String uploadError;

  /// Yuklangach «Fayllarim»dagi fayl (matni shu yerda).
  final String workspaceFileId;

  /// Yuklanadigan qo'ng'iroq yozuvimi.
  bool get uploadable => (roomId ?? '').isNotEmpty && (callId ?? '').isNotEmpty && status != RecordingStatus.recording;

  /// Rozilik matni "yozuv Tezkor Himoyaga yuboriladi" bo'lgan paytdan (2026-12-03 17:37:30 +05:00, `ad2d855`).
  /// Undan oldingi yozuvlarda qatnashchilarga "yuklanmaydi" deyilgan — ular avtomatik yuborilmaydi.
  static final uploadConsentFrom = DateTime.utc(2026, 12, 3, 12, 37, 30);

  /// Veb-saytdagi deb hisoblangan mijoz rozilikni kech rad eta oladigan vaqt (qo'ng'iroqdagi rozilik so'rovidan 35 s —
  /// `CallRecordingController.lateAnswerWindow`; yozuv so'rovdan keyin boshlanadi) va zaxira. Saqlangan yozuv shuncha
  /// kutib yuboriladi (`recordingUploadSettleProvider`).
  static const lateRefusalWindow = Duration(seconds: 40);

  /// Avtomatik yuboriladigan qo'ng'iroq yozuvi ([uploadable] va yangi rozilik matni bilan yozilgan). Ilova yopilib
  /// qolgan qisqa yozuv ([recovered], [lateRefusalWindow] dan qisqa) [notified] mijoz bilan — yo'q: uning kech rad
  /// etishi yopiq ilovaga yetmagan bo'lishi mumkin (qo'lda yuklash qoladi).
  bool get autoUploadable => uploadable && !createdAt.isBefore(uploadConsentFrom) && !_lateRefusalMayBeLost;

  bool get _lateRefusalMayBeLost =>
      recovered && (notified.isNotEmpty || notifiedIds.isNotEmpty) && durationMs < lateRefusalWindow.inMilliseconds;

  /// `yyyyMMdd-HHmmss-<4 hex>` (UTC).
  final String id;

  /// Ovoz fayli nomi (`<id>.wav`).
  final String fileName;

  /// UTC.
  final DateTime createdAt;
  final int durationMs;
  final int sizeBytes;

  /// Qo'ng'iroq nomi ('' — "Uchrashuv").
  final String title;
  final RecordingStatus status;
  final int sampleRate;
  final String mime;
  final String? roomId;
  final String? callId;

  /// Advokat yozuvida — rozilik bergan mijozlar; mijoz yozuvida — ruxsat
  /// bergan advokat (ismlar).
  final List<String> consentBy;

  /// Veb-saytdan qatnashgan va faqat "yozib olinmoqda" belgisini ko'rgan
  /// mijozlar (2026-11-21, egasi qarori: "Web kabi yozilsin").
  final List<String> notified;

  /// [consentBy] va [notified] dagilarning hisob id'lari (LiveKit identity =
  /// backend `user_id`) — ism bo'sh bo'lsa ham kim rozi bo'lgani ma'lum
  /// (rozilik serverda saqlanmaydi; eski yon fayllarda yo'q — bo'sh).
  final List<String> consentIds;
  final List<String> notifiedIds;
  final RecorderRole role;

  bool get recovered => status == RecordingStatus.recovered;

  factory MeetingRecording.fromJson(Map<String, dynamic> j) {
    final id = str(pick(j, const ['id', 'recording_id', 'recordingId'])).trim();
    return MeetingRecording(
      id: id,
      fileName: str(pick(j, const ['file_name', 'fileName']), id.isEmpty ? '' : '$id.${RecordingFormat.extension}'),
      createdAt:
          dateOf(pick(j, const ['created_at', 'createdAt'])) ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      durationMs: intOf(pick(j, const ['duration_ms', 'durationMs'])),
      sizeBytes: intOf(pick(j, const ['size_bytes', 'sizeBytes'])),
      title: str(j['title']).trim(),
      status: RecordingStatus.parse(j['status']),
      sampleRate: intOf(pick(j, const ['sample_rate', 'sampleRate']), RecordingFormat.sampleRate),
      mime: str(j['mime'], RecordingFormat.mime),
      roomId: strOrNull(pick(j, const ['room_id', 'roomId'])),
      callId: strOrNull(pick(j, const ['call_id', 'callId'])),
      consentBy: strList(pick(j, const ['consent_by', 'consentBy'])),
      notified: strList(pick(j, const ['notified', 'notified_only', 'notifiedOnly'])),
      consentIds: strList(pick(j, const ['consent_by_ids', 'consentByIds'])),
      notifiedIds: strList(pick(j, const ['notified_ids', 'notifiedIds'])),
      role: RecorderRole.parse(pick(j, const ['recorder_role', 'recorderRole', 'role'])),
      upload: RecUpload.parse(j['upload']),
      workspaceFileId: str(j['workspace_file_id']).trim(),
      uploadError: str(j['upload_error']).trim(),
      chunk: ChunkedUploadState.fromJson(j['chunked_upload']),
      m4aRefused: boolOf(j['m4a_refused']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'file_name': fileName,
    'created_at': createdAt.toUtc().toIso8601String(),
    'duration_ms': durationMs,
    'size_bytes': sizeBytes,
    'title': title,
    'status': status.name,
    'sample_rate': sampleRate,
    'mime': mime,
    'room_id': ?roomId,
    'call_id': ?callId,
    'consent_by': consentBy,
    'notified': notified,
    if (consentIds.isNotEmpty) 'consent_by_ids': consentIds,
    if (notifiedIds.isNotEmpty) 'notified_ids': notifiedIds,
    'recorder_role': role.name,
    if (upload != RecUpload.none) 'upload': upload.wire,
    if (workspaceFileId.isNotEmpty) 'workspace_file_id': workspaceFileId,
    if (uploadError.isNotEmpty) 'upload_error': uploadError,
    'chunked_upload': ?chunk?.toJson(),
    if (m4aRefused) 'm4a_refused': true,
  };

  MeetingRecording copyWith({
    int? durationMs,
    int? sizeBytes,
    RecordingStatus? status,
    String? title,
    List<String>? consentBy,
    List<String>? notified,
    List<String>? consentIds,
    List<String>? notifiedIds,
    RecUpload? upload,
    String? workspaceFileId,
    String? uploadError,
    ChunkedUploadState? chunk,
    bool dropChunk = false,
    bool? m4aRefused,
  }) => MeetingRecording(
    id: id,
    fileName: fileName,
    createdAt: createdAt,
    durationMs: durationMs ?? this.durationMs,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    title: title ?? this.title,
    status: status ?? this.status,
    sampleRate: sampleRate,
    mime: mime,
    roomId: roomId,
    callId: callId,
    consentBy: consentBy ?? this.consentBy,
    notified: notified ?? this.notified,
    consentIds: consentIds ?? this.consentIds,
    notifiedIds: notifiedIds ?? this.notifiedIds,
    role: role,
    upload: upload ?? this.upload,
    workspaceFileId: workspaceFileId ?? this.workspaceFileId,
    uploadError: uploadError ?? this.uploadError,
    chunk: dropChunk ? null : chunk ?? this.chunk,
    m4aRefused: m4aRefused ?? this.m4aRefused,
  );
}

import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/recording/meeting_recording.dart';
import 'package:tezkor_himoya_app/core/recording/recording_format.dart';

/// Backendda bo'laklab yuklash yo'li yo'q (`POST …/recording/uploads` → 404/405): eski bitta so'rovli yo'l ishlatiladi.
class ChunkedUploadUnsupported implements Exception {
  const ChunkedUploadUnsupported();
}

/// Bo'laklab yuklash sozlamalari (testlarda — qisqa kutishlar).
class RecordingUploadTuning {
  const RecordingUploadTuning({
    this.chunkBytes = 8 * 1024 * 1024,
    this.parallel = 2,
    this.attempts = 8,
    this.firstBackoff = const Duration(seconds: 1),
    this.maxBackoff = const Duration(seconds: 30),
    this.busyWait = const Duration(seconds: 3),
    this.busyRounds = 40,
    this.chunkTimeout = const Duration(minutes: 2),
    this.completeTimeout = ApiClient.longReceiveTimeout,
    this.sleep = _sleep,
  });

  /// Backendga taklif qilinadigan bo'lak hajmi (u o'zi chegaralaydi va haqiqiysini qaytaradi — shu ishlatiladi).
  final int chunkBytes;

  /// Bir vaqtda yuboriladigan bo'laklar (MD: 2–3 dan ko'p emas).
  final int parallel;

  /// Bitta so'rovga urinishlar (tarmoq, vaqt tugashi, 5xx, 429, bo'lak buzilgani). Keyin shu yuklash to'xtaydi —
  /// navbatdagi umumiy urinishda davom etadi.
  final int attempts;
  final Duration firstBackoff;
  final Duration maxBackoff;

  /// `409 upload_in_progress` (yakunlash boshqa so'rovda ketmoqda) — shuncha kutib, yana.
  final Duration busyWait;
  final int busyRounds;
  final Duration chunkTimeout;

  /// Yakunlash: backend butun faylni yig'ib tekshiradi — bir daqiqagacha.
  final Duration completeTimeout;

  /// Kutish (testlarda — soxta).
  final Future<void> Function(Duration) sleep;

  static Future<void> _sleep(Duration d) => Future<void>.delayed(d);
}

final recordingUploadTuningProvider = Provider<RecordingUploadTuning>((ref) => const RecordingUploadTuning());

/// Backenddagi yuklash sessiyasi (`POST …/uploads`, `GET …/uploads/{id}` javobi).
class ChunkedSession {
  const ChunkedSession({
    required this.uploadId,
    required this.status,
    required this.chunkSize,
    this.totalChunks = 0,
    this.sizeBytes = 0,
    this.received = const {},
  });

  factory ChunkedSession.fromJson(Map<String, dynamic> j, {String uploadId = ''}) => ChunkedSession(
    uploadId: str(pick(j, const ['upload_id', 'id']), uploadId).trim(),
    status: str(j['status']).trim().toLowerCase(),
    chunkSize: intOf(j['chunk_size']),
    totalChunks: intOf(j['total_chunks']),
    sizeBytes: intOf(j['size_bytes']),
    received: {for (final v in listOf(j['received_chunks'])) ?intOrNull(v)},
  );

  final String uploadId;

  /// `open`, `completing`, `completed`, `aborted`, `failed`, `expired` ('' — `open` deb olinadi).
  final String status;
  final int chunkSize;
  final int totalChunks;
  final int sizeBytes;
  final Set<int> received;

  /// Xotira himoyasi: bundan katta bo'lak (MD chegarasi) — sessiya yaroqsiz.
  static const maxChunkBytes = 16 * 1024 * 1024;

  /// Yakunlanmoqda yoki yakunlangan — bo'lak yuborilmaydi, darhol yakunlash (takrori — `duplicate`).
  bool get finishing => status == 'completed' || status == 'completing';

  /// Yopilgan (bekor, xato, muddati o'tgan) — yangi sessiya kerak.
  bool get dead => status == 'aborted' || status == 'failed' || status == 'expired';

  int chunksFor(int size) => chunkSize <= 0 ? 0 : (size + chunkSize - 1) ~/ chunkSize;

  /// Shu [size] li fayl uchun yaroqli (id bor, bo'lak hajmi oqilona, hajm va bo'laklar soni mos).
  bool fits(int size) =>
      uploadId.isNotEmpty &&
      chunkSize > 0 &&
      chunkSize <= maxChunkBytes &&
      (sizeBytes == 0 || sizeBytes == size) &&
      (totalChunks == 0 || totalChunks == chunksFor(size));

  /// Hali yuborilmagan bo'laklar (o'sish tartibida).
  List<int> missing(int size) => [
    for (var i = 0; i < chunksFor(size); i++)
      if (!received.contains(i)) i,
  ];
}

/// Yuborish osilib qolganini kuzatadi: bayt yuborilayotgan so'rov [after] davomida bir bayt ham jo'natmasa — [onStall]
/// (bir marta). Javob kutilayotgan so'rov (tanasi to'liq ketgan) hisoblanmaydi — uni `receiveTimeout` cheklaydi.
/// Ilova muzlatilgan vaqt (iOS fonda: tekshiruvlar orasi [tick] ning 3 baravaridan uzun) hisoblanmaydi — qaytgach
/// kuzatuv shu paytdan boshlanadi (o'lik ulanish xato bilan tushadi va qayta yuboriladi).
class TransferStall {
  TransferStall({
    required this.after,
    required this.onStall,
    this.tick = const Duration(seconds: 10),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _lastCheck = _now();
    _timer = Timer.periodic(tick, (_) => check());
  }

  final Duration after;
  final void Function() onStall;
  final Duration tick;
  final DateTime Function() _now;
  late final Timer _timer;
  late DateTime _lastCheck;
  final _open = <StallTicket>{};
  bool _fired = false;

  /// Yangi yuborish boshlanmoqda.
  StallTicket open() {
    final t = StallTicket._(this, _now());
    _open.add(t);
    return t;
  }

  /// Tekshiruv (taymer har [tick] da chaqiradi).
  void check() {
    if (_fired) return;
    final now = _now();
    final gap = now.difference(_lastCheck);
    _lastCheck = now;
    if (gap > tick * 3) {
      // Ilova muzlatilgan edi: o'sha vaqt "bayt ketmadi" emas.
      for (final t in _open) {
        t._moved = now;
      }
      return;
    }
    for (final t in _open) {
      if (t._sending && now.difference(t._moved) > after) {
        _fired = true;
        onStall();
        return;
      }
    }
  }

  void dispose() {
    _timer.cancel();
    _open.clear();
  }
}

/// Bitta yuborishning kuzatuvi ([TransferStall.open]).
class StallTicket {
  StallTicket._(this._owner, this._moved);

  final TransferStall _owner;
  DateTime _moved;
  bool _sending = true;

  /// Yuborish ulushi (0…1). 1 dan kichigi — tana hali ketmoqda: 401 dan keyingi qayta yuborish yoki yangi urinish
  /// boshlansa, kuzatuv yana yoqiladi (`sent = f >= 1`).
  void progress(double fraction) {
    _moved = _owner._now();
    _sending = fraction < 1;
  }

  void close() => _owner._open.remove(this);
}

/// Butun faylning SHA-256 i (64 ta kichik hex) — alohida isolate'da, oqim bilan (fayl xotiraga to'liq olinmaydi).
Future<String> sha256OfFile(String path) => Isolate.run(() => _hashFile(path));

Future<String> _hashFile(String path) async => (await sha256.bind(File(path).openRead()).first).toString();

/// Fayldagi `[start, start + length)` baytlar va ularning SHA-256 i (alohida isolate'da).
Future<(Uint8List, String)> readChunkWithSha(String path, int start, int length) =>
    Isolate.run(() => _readChunk(path, start, length));

Future<(Uint8List, String)> _readChunk(String path, int start, int length) async {
  final raf = await File(path).open();
  try {
    await raf.setPosition(start);
    final bytes = await raf.read(length);
    if (bytes.length != length) throw const FileSystemException('short read');
    return (bytes, sha256.convert(bytes).toString());
  } finally {
    await raf.close();
  }
}

/// Butun faylning SHA-256 i va fayl belgilari (turi, hajmi, o'zgarish vaqti): sessiya ochilmagan urinishdan keyin
/// ham katta fayl qayta o'qilmasin.
typedef FileHash = ({UploadFileKind kind, int size, int modifiedMs, String sha});

enum _Why { gone, conflict, notOpen, split, checksum }

/// Sessiyani yangidan boshlash kerak.
class _Restart implements Exception {
  const _Restart(this.why, this.error);
  final _Why why;
  final ApiError error;
}

/// Bitta faylni bo'laklab yuklash (2026-12-04 MD «Chunked, resumable upload of call recordings»): sessiya ochiladi
/// yoki davom ettiriladi, yetishmagan bo'laklar ikkitadan (diskdan oraliq bilan o'qib, har biri SHA-256 sarlavhasi
/// bilan) yuboriladi, keyin yakunlanadi. Muvaffaqiyatda yakunlash javobini (`workspace_file_id` …) qaytaradi.
///
/// - Sessiya [persist] bilan yon faylga yoziladi: ilova yopilib ochilsa `GET` bilan qolgan bo'laklardan davom etadi.
///   Fayl o'zgargan bo'lsa (turi, hajmi, o'zgarish vaqti) eski sessiya bekor qilinadi, fayl qayta hisoblanadi.
/// - Har so'rov: tarmoq, vaqt tugashi, 5xx, 429 va bo'lak buzilgani (`chunk_checksum_mismatch`) — 1, 2, 4 … 30 s
///   (tasodifiy siljish bilan), [RecordingUploadTuning.attempts] marta; keyin [ApiError] tashlanadi.
/// - 404/410 (sessiya yo'q yoki muddati o'tgan), `chunk_conflict`, butun fayl mos kelmasa — sessiya yangidan (har
///   sabab bir marta). `chunks_missing` — o'sha bo'laklar va yana yakunlash; `upload_in_progress` yoki
///   `upload_not_open` + `completing` (yakunlash boshqa so'rovda ketmoqda) — kutib, yana.
/// - Backendda yo'l yo'q (404/405 kodsiz) — [ChunkedUploadUnsupported].
/// - [token] bekor qilinsa (yozuv o'chirildi, yuborish osilib qoldi) yoki [halt] (hisob almashdi, qo'ng'iroq
///   boshlandi) — [ApiError.aborted]; [halt] da sessiya ochiq qoladi (keyingi urinish undan davom etadi).
/// - Matnga o'girishni backend o'zi boshlaydi: `POST …/recording/transcript` yuborilmaydi.
class ChunkedRecordingUpload {
  ChunkedRecordingUpload({
    required this.api,
    required String roomId,
    required String callId,
    required this.file,
    required this.kind,
    required this.filename,
    required this.token,
    required this.persist,
    this.recordedSeconds = 0,
    this.saved,
    this.tuning = const RecordingUploadTuning(),
    this.stall,
    this.onSession,
    this.halt,
    this.hashed,
    this.onHashed,
    this.onTooManyOpen,
    math.Random? random,
  }) : base = '/secure-chats/${Uri.encodeComponent(roomId)}/calls/${Uri.encodeComponent(callId)}/recording/uploads',
       _random = random ?? math.Random();

  final ApiClient api;

  /// `/secure-chats/{room}/calls/{call}/recording/uploads`.
  final String base;
  final File file;
  final UploadFileKind kind;
  final String filename;
  final CancelToken token;

  /// Sessiyani yon faylga yozish (null — tozalash). Xato bersa — e'tiborsiz (keyingi safar `POST` o'sha ochiq sessiyani
  /// qaytaradi).
  final Future<void> Function(ChunkedUploadState? state) persist;
  final int recordedSeconds;

  /// Oldingi urinishdan qolgan sessiya.
  final ChunkedUploadState? saved;
  final RecordingUploadTuning tuning;
  final TransferStall? stall;

  /// Sessiya ochildi yoki davom ettirildi (yozuv o'chirilsa uni bo'shatish uchun).
  final void Function(String uploadId)? onSession;

  /// true — shu urinish to'xtasin (hisob almashdi, qo'ng'iroq boshlandi): keyingi so'rov yuborilmaydi, sessiya
  /// bo'shatilmaydi.
  final bool Function()? halt;

  /// Shu faylning oldingi urinishda hisoblangan SHA-256 i (fayl o'sha bo'lsa ishlatiladi).
  final FileHash? hashed;

  /// SHA-256 hisoblandi.
  final void Function(FileHash hash)? onHashed;

  /// 429 `too_many_open_uploads` (hisobga 3 tadan ortiq ochiq sessiya berilmaydi; MD: eski sessiyalarni bo'shating):
  /// eskilarini bo'shatadi. true — biror sessiya bo'shadi (ochish bir marta yana).
  final Future<bool> Function()? onTooManyOpen;
  final math.Random _random;

  String get mime => kind == UploadFileKind.m4a ? 'audio/mp4' : RecordingFormat.mime;

  String _session(String id) => '$base/${Uri.encodeComponent(id)}';

  Future<Map<String, dynamic>> run() async {
    _alive();
    final stat = await file.stat();
    final size = stat.size;
    if (stat.type != FileSystemEntityType.file || size <= 0) throw const FileSystemException('missing');
    final modified = stat.modified.millisecondsSinceEpoch;
    var state = saved;
    var sha = '';
    if (state != null && state.sameFile(kind: kind, sizeBytes: size, modifiedMs: modified)) {
      sha = state.sha256;
    } else if (state != null) {
      // Boshqa fayl (qayta siqilgan yoki asl WAV ga o'tilgan): eski sessiya bo'shatiladi.
      await _abortQuietly(state.uploadId);
      _alive();
      state = null;
      await _persist(null);
    }
    final known = hashed;
    if (sha.isEmpty && known != null && known.kind == kind && known.size == size && known.modifiedMs == modified) {
      sha = known.sha;
    }
    final used = <_Why>{};
    while (true) {
      _alive();
      try {
        if (sha.isEmpty) {
          sha = await sha256OfFile(file.path);
          onHashed?.call((kind: kind, size: size, modifiedMs: modified, sha: sha));
        }
        _alive();
        ChunkedSession? s;
        if (state != null) {
          s = await _statusOf(state.uploadId, size);
          if (s == null) {
            state = null;
            await _persist(null);
          }
        }
        final created = s == null;
        s ??= await _create(sha, size);
        // Avval egasiga aytiladi: shu orada yozuv o'chirilgan bo'lsa, u sessiyani bo'shatadi (yon fayl yozilmaydi).
        onSession?.call(s.uploadId);
        if (created) {
          state = ChunkedUploadState(
            uploadId: s.uploadId,
            sha256: sha,
            sizeBytes: size,
            chunkSize: s.chunkSize,
            kind: kind,
            modifiedMs: modified,
          );
          // To'xtatilsa ham (hisob almashdi, qo'ng'iroq) keyingi urinish shu sessiyadan davom etsin.
          await _persist(state);
        }
        _alive();
        if (!s.finishing) await _sendChunks(s, s.missing(size), size);
        return await _complete(s, size);
      } on _Restart catch (r) {
        // To'xtatilgan urinish sessiyaga tegmaydi.
        _alive();
        // Har sabab bir marta, jami 3 marta — keyin bu urinish o'tmadi.
        if (!used.add(r.why) || used.length > 3) throw r.error;
        // Sessiya ochiq emas: holati so'raladi — yakunlangan bo'lsa takroriy yakunlash, aks holda yangisi.
        if (r.why == _Why.notOpen && state != null) continue;
        if (r.why == _Why.conflict || r.why == _Why.split) await _abortQuietly(state?.uploadId);
        state = null;
        await _persist(null);
        if (r.why == _Why.checksum) sha = '';
      }
    }
  }

  bool get _halted => token.isCancelled || (halt?.call() ?? false);

  void _alive() {
    if (_halted) throw ApiError.aborted();
  }

  Future<void> _persist(ChunkedUploadState? state) async {
    try {
      await persist(state);
    } catch (_) {
      // Yon fayl yozilmadi — keyingi urinishda `POST` o'sha ochiq sessiyani qaytaradi.
    }
  }

  /// Sessiya holati; null — yo'q, yopilgan yoki shu faylga mos emas (yangisi ochiladi).
  Future<ChunkedSession?> _statusOf(String id, int size) async {
    try {
      final res = await _retrying(() => api.send('GET', _session(id), cancelToken: token));
      final s = ChunkedSession.fromJson(dict(res), uploadId: id);
      if (s.dead) return null;
      if (!s.fits(size)) {
        await _abortQuietly(id);
        return null;
      }
      return s;
    } on ApiError catch (e) {
      if (e.status == 404 || e.status == 410) return null;
      rethrow;
    }
  }

  Future<ChunkedSession> _create(String sha, int size) async {
    var reopened = false;
    var freed = false;
    while (true) {
      _alive();
      try {
        // So'rov yarim yo'lda to'xtatilmaydi: backend sessiyani ochib, javobi yo'qolsa — u hech kimga ma'lum bo'lmay
        // ochiq qolardi (o'chirilgan yozuvniki ham). Javob kelgach egasi hal qiladi ([onSession]).
        final res = await _retrying(
          () => api.send(
            'POST',
            base,
            body: {
              'size_bytes': size,
              'sha256': sha,
              'mime_type': mime,
              'filename': filename,
              'chunk_size_bytes': tuning.chunkBytes,
              if (recordedSeconds > 0) 'recorded_seconds': recordedSeconds,
            },
          ),
        );
        final s = ChunkedSession.fromJson(dict(res));
        if (s.dead || !s.fits(size)) {
          // Yaroqsiz sessiya ochiq qolmasin (hisobga 3 tadan ortiq ochiq sessiya berilmaydi).
          if (!s.dead) await _abortQuietly(s.uploadId);
          throw ApiError(502, code: 'upload_session_invalid');
        }
        return s;
      } on ApiError catch (e) {
        final code = _code(e);
        if (e.isRouteMissing && code.isEmpty) throw const ChunkedUploadUnsupported();
        // Bu qo'ng'iroqda boshqa fayl bilan ochiq sessiya bor (o'zimizniki bo'lsa id keladi) — bo'shatib, yana bir marta.
        if (e.status == 409 && code == 'upload_already_open' && !reopened) {
          reopened = true;
          await _abortQuietly(str(dict(e.data['detail'])['upload_id']).trim());
          continue;
        }
        if (e.status == 429 && code == 'too_many_open_uploads' && !freed && onTooManyOpen != null) {
          freed = true;
          _alive();
          if (await onTooManyOpen!()) continue;
        }
        rethrow;
      }
    }
  }

  Future<void> _sendChunks(ChunkedSession s, List<int> missing, int size) async {
    if (missing.isEmpty) return;
    var next = 0;
    Object? failure;
    StackTrace? trace;
    Future<void> lane() async {
      while (failure == null && next < missing.length) {
        final i = missing[next++];
        try {
          await _putChunk(s, i, size);
        } catch (e, st) {
          if (failure == null) {
            failure = e;
            trace = st;
          }
        }
      }
    }

    final lanes = math.min(math.max(1, tuning.parallel), missing.length);
    await Future.wait([for (var w = 0; w < lanes; w++) lane()]);
    if (failure != null) Error.throwWithStackTrace(failure!, trace!);
  }

  Future<void> _putChunk(ChunkedSession s, int index, int size) async {
    final start = index * s.chunkSize;
    final length = math.min(s.chunkSize, size - start);
    try {
      await _retrying(() async {
        // Har urinishda diskdan qayta o'qiladi (yo'lda buzilgan bo'lak — `chunk_checksum_mismatch`).
        final (bytes, sha) = await readChunkWithSha(file.path, start, length);
        _alive();
        final ticket = stall?.open();
        try {
          await api.sendBytes(
            'PUT',
            '${_session(s.uploadId)}/chunks/$index',
            bytes,
            headers: {'X-Chunk-SHA256': sha},
            onProgress: ticket?.progress,
            receiveTimeout: tuning.chunkTimeout,
            cancelToken: token,
          );
        } finally {
          ticket?.close();
        }
      }, chunk: true);
    } on ApiError catch (e) {
      final why = _restartOf(e);
      if (why != null) throw _Restart(why, e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _complete(ChunkedSession s, int size) async {
    var missingRounds = 0;
    var busyRounds = 0;
    while (true) {
      _alive();
      try {
        // Javob yo'qolsa yana yuboriladi: takrori `200 duplicate`.
        final res = await _retrying(
          () => api.send(
            'POST',
            '${_session(s.uploadId)}/complete',
            receiveTimeout: tuning.completeTimeout,
            cancelToken: token,
          ),
        );
        return dict(res);
      } on ApiError catch (e) {
        final code = _code(e);
        if (e.status == 409 && code == 'chunks_missing' && missingRounds++ < 3) {
          var missing = _indexes(dict(e.data['detail'])['missing_chunks'], s.chunksFor(size));
          if (missing.isEmpty) {
            final now = await _statusOf(s.uploadId, size);
            if (now == null) throw _Restart(_Why.gone, e);
            missing = now.missing(size);
          }
          await _sendChunks(s, missing, size);
          continue;
        }
        if (_finishingElsewhere(e, code) && busyRounds++ < tuning.busyRounds) {
          await _pause(tuning.busyWait);
          continue;
        }
        final why = _restartOf(e);
        if (why != null) throw _Restart(why, e);
        rethrow;
      }
    }
  }

  static List<int> _indexes(Object? v, int total) => ({
    for (final x in listOf(v))
      if (intOrNull(x) case final i? when i >= 0 && i < total) i,
  }.toList()..sort());

  static String _code(ApiError e) => e.errorCode.trim().toLowerCase();

  /// Yakunlash boshqa so'rovda ketmoqda (javobi yo'qolgan yakunlash hali tugamagan): `upload_in_progress` yoki
  /// `upload_not_open` + `status: completing` (backend ochiq bo'lmagan har sessiyaga shuni beradi) — kutib, yana.
  static bool _finishingElsewhere(ApiError e, String code) =>
      e.status == 409 &&
      (code == 'upload_in_progress' ||
          (code == 'upload_not_open' && str(dict(e.data['detail'])['status']).trim().toLowerCase() == 'completing'));

  static _Why? _restartOf(ApiError e) {
    final code = _code(e);
    if (e.status == 404 || e.status == 410) return _Why.gone;
    if (e.status == 409 && code == 'chunk_conflict') return _Why.conflict;
    if (e.status == 409 && code == 'upload_not_open') return _Why.notOpen;
    if (e.status == 422 && (code == 'file_checksum_mismatch' || code == 'file_size_mismatch')) return _Why.checksum;
    if ((e.status == 422 &&
            (code == 'chunk_size_mismatch' || code == 'chunk_index_invalid' || code == 'chunk_checksum_required')) ||
        (e.status == 413 && code == 'chunk_too_large')) {
      return _Why.split;
    }
    return null;
  }

  /// Vaqtincha xato (qayta urinish foydali).
  static bool _transient(ApiError e, {required bool chunk}) {
    if (e.isAborted) return false;
    if (e.isNetwork || e.status == 408) return true;
    final code = _code(e);
    if (e.status == 429) return code != 'too_many_open_uploads';
    if (e.status >= 500) return e.status != 501 && e.status != 507;
    return chunk && e.status == 422 && code == 'chunk_checksum_mismatch';
  }

  Future<T> _retrying<T>(Future<T> Function() request, {bool chunk = false}) async {
    for (var attempt = 1; ; attempt++) {
      _alive();
      try {
        return await request();
      } on ApiError catch (e) {
        if (!_transient(e, chunk: chunk) || attempt >= tuning.attempts) rethrow;
        await _pause(_backoff(attempt, e));
      }
    }
  }

  Duration _backoff(int attempt, ApiError e) {
    final cap = tuning.maxBackoff.inMilliseconds;
    var ms = math.min(cap, tuning.firstBackoff.inMilliseconds * (1 << math.min(attempt - 1, 20)));
    final after = e.retryAfter;
    if (after != null && after > 0) ms = math.min(cap, math.max(ms, after * 1000));
    return Duration(milliseconds: (ms * (0.8 + 0.4 * _random.nextDouble())).round());
  }

  /// Kutish; [token] bekor qilinsa — darhol [ApiError.aborted].
  Future<void> _pause(Duration d) async {
    _alive();
    await Future.any<Object?>([tuning.sleep(d), token.whenCancel]);
    _alive();
  }

  /// Sessiyani bo'shatadi (javob kutilmaydi, xato e'tiborsiz — 24 soatda o'zi o'chadi).
  Future<void> _abortQuietly(String? id) async {
    if (id == null || id.isEmpty || _halted) return;
    try {
      await api.send('DELETE', _session(id), cancelToken: token);
    } catch (_) {
      // Bo'shatilmadi.
    }
  }
}

import 'dart:async';
import 'dart:io' show Directory, File, Platform;
import 'dart:math' as math;

import 'package:dio/dio.dart' show CancelToken, DioMediaType, FormData, MultipartFile;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/calls/active_call.dart';
import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/recording/meeting_recording.dart';
import 'package:tezkor_himoya_app/core/recording/recording_chunked_upload.dart';
import 'package:tezkor_himoya_app/core/recording/recording_format.dart';
import 'package:tezkor_himoya_app/core/recording/recordings_platform.dart';
import 'package:tezkor_himoya_app/core/recording/recordings_store.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

/// Qo'ng'iroq yozuvini Tezkor Himoyaga yuklash (2026-12-03 MD §3.1): m4a (siqilmasa yoki m4a rad etilgan bo'lsa —
/// asl WAV) bo'laklab yuboriladi (2026-12-04 MD — [ChunkedRecordingUpload], ≤ 2048 MB, uzilsa davom etadi). Backendda
/// bo'laklab yuklash yo'li bo'lmasa (404/405) — shu sessiyada eski bitta so'rov
/// `POST /secure-chats/{room}/calls/{call}/recording/upload` (multipart `file`, ≤ 100 MB).
///
/// - Avtomatik — faqat [MeetingRecording.autoUploadable] yozuvlar (yangi rozilik matni bilan yozilgan). Saqlangach
///   [recordingUploadSettleProvider] (40 s) kutiladi: mijoz rozilikni kech rad etsa (35 s gacha) yozuv o'chiriladi va
///   umuman yuborilmaydi.
/// - Qo'ng'iroq davomida avtomatik yuklash boshlanmaydi (tarmoq qo'ng'iroqqa kerak), ketayotgan bo'laklab yuklash
///   to'xtatiladi (sessiya ochiq qoladi): qolganlarini ilova kuzatuvchisi (`recordingUploadWatchProvider` — qo'ng'iroq
///   tugaganda, ilova ochilganda, fondan qaytganda) va «Uchrashuv yozuvlari» [syncPending] bilan beradi. O'tmagani —
///   [retryGap] dan keyin o'zi yana (har navbatdagi xatoda oraliq ikki baravar, [maxRetryGap] gacha), qatordan «Qayta
///   urinish» esa darhol. Hisob almashsa (chiqildi/kirildi) ketayotgan yuklash to'xtaydi — egasi qaytganda davom etadi.
/// - Natija yon faylda ([RecUpload], backend kodi — [MeetingRecording.uploadError]). Navbatda va yuklanayotganlar —
///   shu provayder holatida. Yozuvlar bittadan yuklanadi.
/// - Yozuv o'chirilsa ([cancel]) — navbatdagisi yuborilmaydi, ketayotgani to'xtaydi, ochiq sessiyasi bo'shatiladi.
/// - Matnga o'girishni backend o'zi boshlaydi: yuklangach `POST …/recording/transcript` yuborilmaydi.
class RecordingUploader extends Notifier<Set<String>> {
  /// Eski yo'l chegarasi (bitta so'rov; MD: "max 100 MB"). O'nlik megabayt — 100 MiB (104 857 600) deb o'qilsa ham
  /// undan oshmaydi.
  static const maxBytes = 100 * 1000 * 1000;

  /// Bo'laklab yuklash chegarasi (MD: 2048 MB, `call_recording_chunked_max_mb`). 413 `file_too_large` dagi
  /// `detail.max_bytes` undan ustun ([_serverMax]).
  static const chunkedMaxBytes = 2048 * 1000 * 1000;

  /// Backend chegarasi (`413 recording_too_long`). Yozuvchi 30 s oldin to'xtaydi ([RecordingFormat.maxLength]) —
  /// undan uzuni bu yerga yetmaydi; zaxira qo'shilmaydi.
  static const maxDuration = Duration(hours: 4);

  /// O'tmagan avtomatik urinishdan keyin yana urinishgacha.
  static const retryGap = Duration(minutes: 2);

  /// Bir yozuv ketma-ket o'tmasa oraliq ikki baravar o'sadi — shu gacha: doim o'tmaydigan xato (masalan, fayl yetib
  /// borgach 5xx) har ochilishda 57 MB gacha qayta yubormasin.
  static const maxRetryGap = Duration(hours: 1);

  /// Bir daqiqa davomida bir bayt ham ketmasa (tarmoq osilib qoldi) — yuklash to'xtatiladi, navbat davom etadi
  /// (o'tmagan deb belgilanadi; bo'laklab yuklash keyingi urinishda qolgan joyidan davom etadi).
  static const stallAfter = Duration(seconds: 60);

  /// Bo'laklab yuklash yo'li topilmagach (404/405) eski yo'l shuncha ishlatiladi, keyin yo'l yana so'raladi (u
  /// vaqtincha topilmagan bo'lishi mumkin — masalan, backend yangilanayotganda).
  static const chunkedProbeGap = Duration(minutes: 30);

  @override
  Set<String> build() {
    // Qo'ng'iroq boshlandi: ketayotgan avtomatik bo'laklab yuklash to'xtatiladi (tarmoq qo'ng'iroqqa kerak) — sessiya
    // ochiq qoladi, qo'ng'iroq tugagach kuzatuvchi beradi va qolgan joyidan davom etadi.
    ref.listen<bool>(activeCallProvider.select((c) => c != null), (_, active) {
      if (active) _pauseAuto();
    });
    ref.onDispose(() {
      for (final t in [..._timers.values, ..._retries.values]) {
        t.cancel();
      }
      _timers.clear();
      _retries.clear();
      for (final t in _tokens.values) {
        t.cancel('disposed');
      }
      _tokens.clear();
    });
    return const {};
  }

  /// Bo'laklab yuklash yo'li topilmagan payt (null — topilgan yoki hali so'ralmagan): [chunkedProbeGap] davomida eski
  /// yo'l.
  DateTime? _chunkedMissingAt;

  bool get _tryChunked {
    final at = _chunkedMissingAt;
    return at == null || _now.difference(at) >= chunkedProbeGap;
  }

  /// 413 `file_too_large` dagi `detail.max_bytes` (bo'laklab yuklashda).
  int? _serverMax;

  /// Ketayotgan yuklashlar (yozuv id → to'xtatish).
  final _tokens = <String, CancelToken>{};

  /// Shu sessiyada o'chirilgan yozuvlar: navbatdagisi yuborilmaydi, ketayotgani holat yozmaydi.
  final _cancelled = <String>{};

  /// Ochiq bo'laklab yuklash sessiyalari (yozuv id → yo'li) — yozuv o'chirilsa bo'shatiladi.
  final _open = <String, ({String room, String call, String upload})>{};

  /// Oxirgi urinish (yozuv id → vaqt): navbatga qo'yilgan va o'tmay tugagan payt.
  final _triedAt = <String, DateTime>{};

  /// Ketma-ket o'tmagan urinishlar soni (yozuv id → son) — [_gapOf].
  final _fails = <String, int>{};

  /// Saqlangach kutilayotgan yozuvlar (rozilik oynasi yopilguncha).
  final _timers = <String, Timer>{};

  /// O'tmagan urinishdan keyin yana navbatga qo'yish ([_retryLater]).
  final _retries = <String, Timer>{};

  /// Ketayotgan avtomatik yuklashlar (qo'ng'iroq boshlansa to'xtatiladi; qo'lda «Qayta urinish» — yo'q).
  final _autoRunning = <String>{};

  /// Bo'laklab yuborilayotganlar (to'xtatish — darhol, ketayotgan bo'lak ham).
  final _inChunks = <String>{};

  /// Qo'ng'iroq boshlangani uchun to'xtatilganlar: holat yozilmaydi, qo'ng'iroq tugagach darhol yana.
  final _paused = <String>{};

  /// Yozuv faylining SHA-256 i (sessiya ochilmagan urinishdan): katta fayl har urinishda qayta o'qilmasin.
  final _hashes = <String, FileHash>{};

  /// Bo'shatilmay qolgan sessiyalar (`DELETE` o'tmadi — tarmoq yo'q): upload id → egasi va yo'li. Keyingi
  /// [syncPending] da va 429 `too_many_open_uploads` da yana.
  final _orphans = <String, ({String userId, String room, String call})>{};
  bool _orphansBusy = false;

  bool _swept = false;

  bool busy(String id) => state.contains(id);

  /// O'chirilgan yoki provayder yopilgan.
  bool _dropped(String id) => _cancelled.contains(id) || !ref.mounted;

  /// Yozuv o'chirilmoqda (o'chirishdan OLDIN chaqiriladi): kutayotgani va navbatdagisi yuborilmaydi, ketayotgani
  /// to'xtaydi va holat yozmaydi, ochiq bo'laklab yuklash sessiyasi Tezkor Himoyadan o'chiriladi (joy bo'shasin; javob
  /// kutilmaydi). [rec] — ro'yxatdagi yozuv (ilova qayta ochilgandan keyin sessiya faqat yon faylda). O'chirish
  /// o'tmasa — [release].
  void cancel(String userId, String id, {MeetingRecording? rec}) {
    _timers.remove(id)?.cancel();
    _retries.remove(id)?.cancel();
    _hashes.remove(id);
    _cancelled.add(id);
    _tokens[id]?.cancel('deleted');
    final open = _open.remove(id);
    _releaseSession(
      userId,
      room: open?.room ?? rec?.roomId ?? '',
      call: open?.call ?? rec?.callId ?? '',
      upload: open?.upload ?? rec?.chunk?.uploadId ?? '',
    );
  }

  /// Ochiq bo'laklab yuklash sessiyasini Tezkor Himoyadan o'chiradi (javob kutilmaydi). O'tmasa (tarmoq yo'q) — eslab
  /// qolinadi va keyingi [syncPending] da yana (aks holda hisobga yangi sessiya berilmay qolishi mumkin edi).
  void _releaseSession(String userId, {required String room, required String call, required String upload}) {
    if (room.isEmpty || call.isEmpty || upload.isEmpty || !ref.mounted) return;
    unawaited(
      _abort(room: room, call: call, upload: upload).then((done) {
        if (done == null && ref.mounted && userId.isNotEmpty) {
          _orphans[upload] = (userId: userId, room: room, call: call);
        }
      }),
    );
  }

  /// Sessiyani o'chiradi: true — ochiq edi, endi yopildi; false — allaqachon yopilgan (yoki ruxsat yo'q — qayta
  /// urinish foydasiz); null — o'tmadi (tarmoq, vaqt tugashi, 401, 429, 5xx), keyin yana.
  Future<bool?> _abort({required String room, required String call, required String upload}) async {
    if (room.isEmpty || call.isEmpty || upload.isEmpty || !ref.mounted) return false;
    final api = ref.read(apiClientProvider);
    final path =
        '/secure-chats/${Uri.encodeComponent(room)}/calls/${Uri.encodeComponent(call)}/recording/uploads/'
        '${Uri.encodeComponent(upload)}';
    try {
      // Fondagi so'rov: 403 sessiyani qayta o'qitmaydi.
      await ApiClient.withSilentForbidden(() => api.send('DELETE', path));
      return true;
    } on ApiError catch (e) {
      if (e.status == 0 || e.status == 401 || e.status == 408 || e.status == 429 || e.status >= 500) return null;
      return false;
    } catch (_) {
      return null;
    }
  }

  /// Bo'shatilmay qolgan sessiyalar (shu hisobniki) — yana. true — biror ochiq sessiya yopildi.
  Future<bool> _retryOrphans(String userId) async {
    if (_orphansBusy) return false;
    _orphansBusy = true;
    var freed = false;
    try {
      for (final e in [..._orphans.entries]) {
        if (!ref.mounted || ref.read(sessionProvider).user?.id != userId) break;
        if (e.value.userId != userId) continue;
        final done = await _abort(room: e.value.room, call: e.value.call, upload: e.key);
        if (done == null) continue;
        _orphans.remove(e.key);
        if (done) freed = true;
      }
    } finally {
      _orphansBusy = false;
    }
    return freed;
  }

  /// 429 `too_many_open_uploads` (MD: eski sessiyalarni bo'shating): bo'shatilmay qolganlari, ular bo'lmasa —
  /// boshqa yozuvlarning ochiq sessiyalari, eng eskisidan, bittasi yopilguncha ([exceptId] dan tashqari; o'sha yozuv
  /// keyin boshidan yuboriladi). true — joy bo'shadi.
  Future<bool> _freeSlot(String userId, String exceptId) async {
    if (!ref.mounted || ref.read(sessionProvider).user?.id != userId) return false;
    if (await _retryOrphans(userId)) return true;
    if (!ref.mounted) return false;
    final store = ref.read(recordingsStoreProvider);
    for (final r in await store.withOpenUpload(userId)) {
      if (r.id == exceptId || !ref.mounted) continue;
      final done = await _abort(room: r.roomId ?? '', call: r.callId ?? '', upload: r.chunk!.uploadId);
      if (done == null) return false;
      // Sessiyasi endi yopiq (yoki allaqachon yopilgan edi): yon fayldan ham olinadi.
      _open.remove(r.id);
      try {
        await store.markChunk(userId, r.id, null);
      } catch (_) {
        // Yon fayl yozilmadi — keyingi urinishda sessiya yopilgani ko'rinadi va yangisi ochiladi.
      }
      if (done) return true;
    }
    return false;
  }

  /// Qo'ng'iroq boshlandi: avtomatik yuklashlar to'xtatiladi (bo'laklab yuborilayotgani — darhol).
  void _pauseAuto() {
    for (final id in _autoRunning) {
      _paused.add(id);
      if (_inChunks.contains(id)) _tokens[id]?.cancel('paused');
    }
  }

  /// O'chirish o'tmadi — yozuv yana yuborilishi mumkin.
  void release(String id) => _cancelled.remove(id);

  DateTime get _now => ref.read(recordingUploadClockProvider)();

  /// Qo'ng'iroq davom etmoqda (kichraytirilgan bo'lsa ham).
  bool get _callActive => ref.read(activeCallProvider) != null;

  Duration _gapOf(String id) {
    final base = ref.read(recordingUploadRetryGapProvider);
    final n = _fails[id] ?? 0;
    if (n <= 1) return base;
    final gap = base * (1 << math.min(n - 1, 6));
    return gap > maxRetryGap ? maxRetryGap : gap;
  }

  /// Yuklanmagan va o'tmagan qo'ng'iroq yozuvlari ([items] — `RecordingsStore.list(userId, activeId: …)`): ilova
  /// kuzatuvchisi va «Uchrashuv yozuvlari» beradi. Qo'ng'iroq davomida — hech narsa (tugagach kuzatuvchi yana beradi).
  void syncPending(String userId, Iterable<MeetingRecording> items) {
    if (!ref.read(recordingAutoUploadProvider) || userId.isEmpty || _callActive) return;
    _sweepTemp();
    if (_orphans.isNotEmpty) unawaited(_retryOrphans(userId));
    final now = _now;
    final settle = ref.read(recordingUploadSettleProvider);
    // Ochiq sessiyasi borlari avval: ular tugab joy bo'shatadi (hisobga 3 tadan ortiq ochiq sessiya berilmaydi).
    final ordered = [...items.where((r) => r.chunk != null), ...items.where((r) => r.chunk == null)];
    for (final r in ordered) {
      if (!r.autoUploadable || _timers.containsKey(r.id) || state.contains(r.id) || _cancelled.contains(r.id)) continue;
      if (r.upload != RecUpload.none && r.upload != RecUpload.failed) continue;
      final last = _triedAt[r.id];
      if (last != null && now.difference(last) < _gapOf(r.id)) continue;
      // Hozirgina tugagan yozuv — rozilik oynasi hali ochiq: qolgan vaqt kutiladi (ilova qayta ochilgan bo'lsa ham).
      final due = r.createdAt.add(Duration(milliseconds: r.durationMs) + settle);
      if (settle > Duration.zero && now.isBefore(due)) {
        // Telefon soati orqaga surilgan bo'lsa ham [settle] dan ko'p kutilmaydi.
        final wait = due.difference(now);
        _schedule(userId, r, wait > settle ? settle : wait);
        continue;
      }
      unawaited(_enqueue(userId, r, auto: true));
    }
  }

  /// Yozuv saqlanganda (yozuvchidan): rozilik oynasi yopilgach navbatga; qo'ng'iroq hali davom etsa — u tugagach
  /// (kuzatuvchi).
  void onSaved(String userId, MeetingRecording rec) {
    if (!ref.read(recordingAutoUploadProvider) || !rec.autoUploadable || userId.isEmpty) return;
    final settle = ref.read(recordingUploadSettleProvider);
    if (settle > Duration.zero) {
      _schedule(userId, rec, settle);
    } else if (!_callActive) {
      unawaited(_enqueue(userId, rec, auto: true));
    }
  }

  void _schedule(String userId, MeetingRecording rec, Duration after) {
    _timers.remove(rec.id)?.cancel();
    _timers[rec.id] = Timer(after, () {
      _timers.remove(rec.id);
      // Qo'ng'iroq davom etmoqda — u tugagach kuzatuvchi yuboradi.
      if (ref.mounted && !_callActive && !_cancelled.contains(rec.id)) unawaited(_enqueue(userId, rec, auto: true));
    });
  }

  /// Navbat: yozuvlar bittadan yuklanadi (ro'yxatda 30 ta yuklanmagani bo'lsa ham tarmoq va xotira to'lmaydi).
  Future<void> _chain = Future.value();

  /// Qo'lda («Qayta urinish»): darhol navbatga, qo'ng'iroq davomida ham. Natija — yangi holat (null — yozuv yo'q,
  /// boshqa hisobniki yoki allaqachon navbatda).
  Future<RecUpload?> upload(String userId, MeetingRecording rec) => _enqueue(userId, rec, auto: false);

  Future<RecUpload?> _enqueue(String userId, MeetingRecording rec, {required bool auto}) {
    if (!rec.uploadable || userId.isEmpty || state.contains(rec.id) || _cancelled.contains(rec.id)) {
      return Future.value();
    }
    _timers.remove(rec.id)?.cancel();
    _retries.remove(rec.id)?.cancel();
    _triedAt[rec.id] = _now;
    // Navbatda turgani ham "yuborilmoqda" — qatorda ikkinchi marta bosib bo'lmaydi.
    state = {...state, rec.id};
    final done = Completer<RecUpload?>();
    // Bitta urinish xato bilan tugasa ham navbat to'xtamaydi.
    _chain = _chain
        .then((_) => _turn(userId, rec, auto: auto))
        .then<void>((r) => done.complete(r), onError: (Object _) => done.complete(RecUpload.failed));
    return done.future;
  }

  /// Navbat kelganda — bitta urinish (iOS fon vazifasi bilan).
  Future<RecUpload?> _turn(String userId, MeetingRecording rec, {required bool auto}) async {
    try {
      if (_dropped(rec.id)) return null;
      // Navbat kelguncha qo'ng'iroq boshlangan — avtomatik yuklash qo'ng'iroqdan keyinga qoladi (kuzatuvchi beradi).
      if (auto && _callActive) {
        _triedAt.remove(rec.id);
        return null;
      }
      final platform = ref.read(recordingsPlatformProvider);
      final api = ref.read(apiClientProvider);
      final epoch = api.epoch;
      final bg = await platform.beginBackground();
      if (auto) {
        _autoRunning.add(rec.id);
        // Qo'ng'iroq shu orada boshlangan bo'lsa — kuzatuvchi bu yozuvni hali ko'rmagan edi.
        if (_callActive) _paused.add(rec.id);
      }
      try {
        final result = await _run(userId, rec, epoch: epoch);
        if (!ref.mounted) return result;
        if (result == null && (api.epoch != epoch || _paused.contains(rec.id))) {
          // To'xtatildi (hisob almashdi, qo'ng'iroq boshlandi): egasi qaytganda / qo'ng'iroq tugaganda darhol yana.
          _triedAt.remove(rec.id);
        } else if (result == RecUpload.failed) {
          _fails[rec.id] = (_fails[rec.id] ?? 0) + 1;
          _triedAt[rec.id] = _now;
          _retryLater(userId, rec);
        } else if (result != null) {
          _fails.remove(rec.id);
          _hashes.remove(rec.id);
        }
        return result;
      } finally {
        _autoRunning.remove(rec.id);
        _paused.remove(rec.id);
        unawaited(platform.endBackground(bg));
      }
    } finally {
      if (ref.mounted) state = {...state}..remove(rec.id);
    }
  }

  /// O'tmagan urinish (tarmoq, 5xx, 507 …): ilova ochiq tursa ham [_gapOf] dan keyin o'zi yana navbatga. Qo'ng'iroq
  /// davom etsa yoki boshqa hisob kirgan bo'lsa — yo'q (kuzatuvchi keyin beradi).
  void _retryLater(String userId, MeetingRecording rec) {
    if (!rec.autoUploadable || !ref.read(recordingAutoUploadProvider) || _cancelled.contains(rec.id)) return;
    _retries.remove(rec.id)?.cancel();
    _retries[rec.id] = Timer(_gapOf(rec.id), () {
      _retries.remove(rec.id);
      if (!ref.mounted || _callActive || _cancelled.contains(rec.id)) return;
      if (ref.read(sessionProvider).user?.id != userId) return;
      unawaited(_enqueue(userId, rec, auto: true));
    });
  }

  Future<RecUpload?> _run(String userId, MeetingRecording rec, {required int epoch}) async {
    // Boshqa hisob kirgan bo'lsa — uning tokeni bilan yuborilmaydi (403 bo'lib, yozuv "qabul qilinmadi" bo'lib
    // qolardi); egasi qayta kirganda yuklanadi.
    if (ref.read(sessionProvider).user?.id != userId) return null;
    final api = ref.read(apiClientProvider);
    // Yuklash paytida hisob almashdi (chiqildi yoki boshqasi kirdi) yoki qo'ng'iroq boshlandi: keyingi so'rov
    // yuborilmaydi, holat yozilmaydi, sessiya bo'shatilmaydi — keyingi urinish qolgan joyidan davom etadi.
    bool halted() => api.epoch != epoch || _paused.contains(rec.id);
    final store = ref.read(recordingsStoreProvider);
    // Navbat kelguncha boshqa yo'l bilan yuklangan yoki o'chirilgan bo'lishi mumkin — faqat shu yozuvning yon fayli
    // qayta o'qiladi (butun ro'yxat emas: u hozir yozilayotgan yozuvni "tiklab" buzishi yoki o'chirishi mumkin edi).
    final now = await store.read(userId, rec.id);
    if (now == null || !now.uploadable || _dropped(rec.id)) return null;
    // Yuborilgani, rad etilgani, juda katta yoki uzuni — qayta yuborilmaydi.
    if (now.upload != RecUpload.none && now.upload != RecUpload.failed) return now.upload;
    // Shu yozuv yuborgan fayllar (SHA-256): `recording_already_uploaded` dagi fayl shulardan biri bo'lsa — o'zimizniki
    // (yakunlash javobi yo'qolgan), aks holda bu qo'ng'iroqqa boshqa yozuv yuklangan.
    final sent = <String>{?now.chunk?.sha256};
    Future<RecUpload?> mark(RecUpload u, {String file = '', String error = '', bool release = false}) async {
      // O'chirilgan yozuvga holat yozilmaydi (yon fayl qayta paydo bo'lmasin).
      if (_dropped(now.id)) return null;
      try {
        await store.markUpload(userId, now.id, u, workspaceFileId: file, error: error);
      } catch (_) {
        // Yon fayl yozilmadi — keyingi safar yana uriniladi.
      }
      if (u != RecUpload.failed) {
        // Tugadi: siqilgan nusxa kerak emas (o'tmagani esa keyingi urinishda davom etadi). Yuborilmay tugagan bo'lsa
        // ochiq sessiya ham bo'shatiladi — hisobga 3 tadan ko'p ochiq sessiya berilmaydi; yuborilganiniki yopilgan.
        final open = _open.remove(now.id);
        if (u != RecUpload.uploaded || release) {
          _releaseSession(
            userId,
            room: now.roomId ?? '',
            call: now.callId ?? '',
            upload: open?.upload ?? now.chunk?.uploadId ?? '',
          );
        }
        unawaited(store.dropPacked(userId, now.id).then((_) {}, onError: (Object _) {}));
      }
      return u;
    }

    if (now.durationMs > maxDuration.inMilliseconds) return mark(RecUpload.tooLong);
    final audio = await store.audioOf(userId, now.id);
    if (audio == null) return null;
    final size = await audio.length();
    // Ovozsiz yozuv (faqat WAV sarlavhasi) — yuboriladigan narsa yo'q: backend `file_empty` bilan rad etardi.
    if (size <= RecordingFormat.headerBytes) return mark(RecUpload.skipped);
    final platform = ref.read(recordingsPlatformProvider);
    final cancel = CancelToken();
    _tokens[now.id] = cancel;
    // Bir daqiqa davomida bir bayt ham ketmasa (tarmoq osilib qoldi) — to'xtatiladi, navbat davom etadi.
    final stall = TransferStall(after: stallAfter, onStall: () => cancel.cancel('stalled'));
    try {
      // To'xtatilgan (qo'ng'iroq boshlandi, hisob almashdi) — siqish ham boshlanmaydi.
      if (halted()) return null;
      // MD §3.1: «Opus yoki AAC afzal» — m4a (≈ 14 MB/soat). m4a rad etilgan yoki WAV sessiyasi ochiq bo'lsa — asl WAV.
      final wavOnly = now.m4aRefused || now.chunk?.kind == UploadFileKind.wav;
      final packed = wavOnly ? null : await _pack(userId, audio.path, now.id);
      // Siqish vaqt oladi: shu orada o'chirilgan yoki boshqa yo'l bilan yuborilgan bo'lishi mumkin.
      final fresh = _dropped(now.id) ? null : await store.read(userId, now.id);
      if (fresh == null || !fresh.uploadable || _dropped(now.id)) return null;
      if (fresh.upload != RecUpload.none && fresh.upload != RecUpload.failed) return fresh.upload;
      try {
        String file;
        if (packed != null) {
          try {
            file = await _deliver(
              userId,
              fresh,
              packed,
              m4a: true,
              cancel: cancel,
              stall: stall,
              halt: halted,
              sent: sent,
            );
          } on ApiError catch (e) {
            // m4a qabul qilinmadi (415 — imzo/format): eslab qolinadi va asl WAV yuboriladi (keyingi urinishlarda ham).
            if (e.status != 415 || _dropped(now.id) || halted()) rethrow;
            try {
              await store.markM4aRefused(userId, now.id);
            } catch (_) {
              // Yozilmadi — keyingi urinishda yana m4a, yana 415.
            }
            _open.remove(now.id);
            unawaited(store.dropPacked(userId, now.id).then((_) {}, onError: (Object _) {}));
            file = await _deliver(
              userId,
              fresh.copyWith(dropChunk: true, m4aRefused: true),
              audio,
              m4a: false,
              cancel: cancel,
              stall: stall,
              halt: halted,
              sent: sent,
            );
          }
        } else {
          // Siqish vaqtincha o'tmagan bo'lsa (eski yo'lda WAV sig'masa) — keyin yana; umuman yo'q bo'lsa — haqiqatan katta.
          final retryPack = !wavOnly && platform.compressEnabled;
          file = await _deliver(
            userId,
            fresh,
            audio,
            m4a: false,
            cancel: cancel,
            stall: stall,
            halt: halted,
            sent: sent,
            retryPack: retryPack,
          );
        }
        return await mark(RecUpload.uploaded, file: file);
      } on _TooLarge catch (t) {
        return await mark(t.retry ? RecUpload.failed : RecUpload.tooLarge);
      } on ApiError catch (e) {
        if (_dropped(now.id) || halted()) return null;
        final result = outcomeOf(e, sent: sent);
        // `recording_already_uploaded`: o'zimiz yuborganimiz bo'lsa sessiya yopilgan (takror o'chirish zararsiz).
        if (result == RecUpload.uploaded) return await mark(result, file: _fileIdOf(e), release: true);
        return await mark(result, error: e.errorCode.trim().toLowerCase());
      }
    } catch (_) {
      return _dropped(now.id) || halted() ? null : await mark(RecUpload.failed);
    } finally {
      stall.dispose();
      if (identical(_tokens[now.id], cancel)) _tokens.remove(now.id);
    }
  }

  /// [file] ni yuboradi: bo'laklab, backendda bu yo'l bo'lmasa — bitta so'rov bilan (≤ [maxBytes]). Javobdagi
  /// `workspace_file_id` ni qaytaradi. [halt] — urinish to'xtatilsin; [sent] ga yuborilgan faylning SHA-256 i qo'shiladi.
  Future<String> _deliver(
    String userId,
    MeetingRecording rec,
    File file, {
    required bool m4a,
    required CancelToken cancel,
    required TransferStall stall,
    required bool Function() halt,
    required Set<String> sent,
    bool retryPack = false,
  }) async {
    final length = await file.length();
    if (_tryChunked) {
      if (length > (_serverMax ?? chunkedMaxBytes)) throw const _TooLarge();
      final store = ref.read(recordingsStoreProvider);
      _inChunks.add(rec.id);
      try {
        // Fondagi so'rovlar: 403 sessiyani qayta o'qitmaydi (`/auth/me`), "bo'lim yopilgan" chiqmaydi.
        final res = await ApiClient.withSilentForbidden(
          () => ChunkedRecordingUpload(
            api: ref.read(apiClientProvider),
            roomId: rec.roomId!,
            callId: rec.callId!,
            file: file,
            kind: m4a ? UploadFileKind.m4a : UploadFileKind.wav,
            filename: m4a ? '${_baseName(rec)}.m4a' : rec.fileName,
            recordedSeconds: (rec.durationMs / 1000).round(),
            saved: rec.chunk,
            token: cancel,
            stall: stall,
            halt: halt,
            tuning: ref.read(recordingUploadTuningProvider),
            hashed: _hashes[rec.id],
            onHashed: (hash) => _hashes[rec.id] = hash,
            persist: (state) async {
              if (state != null) sent.add(state.sha256);
              if (!_dropped(rec.id)) await store.markChunk(userId, rec.id, state);
            },
            onSession: (upload) {
              // Sessiya ochilayotganda yozuv o'chirildi — u ham bo'shatiladi.
              if (_cancelled.contains(rec.id)) {
                _releaseSession(userId, room: rec.roomId!, call: rec.callId!, upload: upload);
              } else {
                _open[rec.id] = (room: rec.roomId!, call: rec.callId!, upload: upload);
              }
            },
            onTooManyOpen: () => _freeSlot(userId, rec.id),
          ).run(),
        );
        _chunkedMissingAt = null;
        return str(res['workspace_file_id']).trim();
      } on ChunkedUploadUnsupported {
        // Eski backend: [chunkedProbeGap] davomida bitta so'rovli yo'l, keyin yo'l yana so'raladi.
        _chunkedMissingAt = _now;
      } on ApiError catch (e) {
        if (e.status == 413 && e.errorCode.trim().toLowerCase() == 'file_too_large') {
          final max = intOf(dict(e.data['detail'])['max_bytes']);
          if (max > 0) _serverMax = max;
        }
        rethrow;
      } finally {
        _inChunks.remove(rec.id);
      }
    }
    // Eski yo'l chegarasi. Bo'laklab yuklashga sig'adigani — keyin yana (yo'l vaqtincha topilmagan bo'lishi mumkin);
    // siqish vaqtincha o'tmagan bo'lsa ham.
    if (length > maxBytes) throw _TooLarge(retry: retryPack || length <= (_serverMax ?? chunkedMaxBytes));
    if (halt()) throw ApiError.aborted();
    return _sendSingle(rec, file, m4a: m4a, cancel: cancel, stall: stall);
  }

  static String _baseName(MeetingRecording rec) => rec.fileName.replaceAll(RegExp(r'\.[A-Za-z0-9]+$'), '');

  /// Backend xatosi → yozuv holati (MD jadvallari). 415 — m4a dan keyin WAV ham qabul qilinmagani.
  /// `recording_already_uploaded` (backend aynan shu faylga `200 duplicate` beradi, demak bu boshqa fayl): backenddagi
  /// fayl ([sent] — shu yozuv yuborgan fayllarning SHA-256 i) o'zimizniki bo'lsa (qayta siqilgan nusxa, avvalgisining
  /// javobi yo'qolgan) — "yuborildi"; aks holda bu qo'ng'iroqqa boshqa yozuv yuklangan — yuborilmaydi (qo'lda Fayllarimga
  /// yuklash).
  static RecUpload outcomeOf(ApiError e, {Set<String> sent = const {}}) {
    final code = e.errorCode.trim().toLowerCase();
    if (code == 'recording_already_uploaded') {
      final stored = str(dict(e.data['detail'])['sha256']).trim().toLowerCase();
      return stored.isNotEmpty && sent.contains(stored) ? RecUpload.uploaded : RecUpload.skipped;
    }
    // Yuklash kerak emas: yozuvni server o'zi olgan yoki serverda yozish boshlanmagan.
    if (code == 'recording_upload_not_supported' || code == 'recording_not_started') return RecUpload.skipped;
    if (e.status == 413) {
      if (code == 'recording_too_long') return RecUpload.tooLong;
      // Bo'lak katta — bo'lishda xato (fayl emas): keyin yana.
      return code == 'chunk_too_large' ? RecUpload.failed : RecUpload.tooLarge;
    }
    // Fayl yo'lda o'zgargan (butun fayl mos kelmadi) — qayta urinish mumkin.
    if (code == 'file_checksum_mismatch' || code == 'file_size_mismatch') return RecUpload.failed;
    // Qayta urinish foydasiz: ruxsat yoki rozilik yo'q (403, `recording_replace_forbidden` ham), fayl turi qabul
    // qilinmadi (415, `executable_file_blocked` ham), fayl yo'q yoki bo'sh.
    if (e.status == 403 || e.status == 415 || (e.status == 422 && code.startsWith('file_'))) return RecUpload.rejected;
    return RecUpload.failed;
  }

  /// `recording_already_uploaded` javobida fayl kelsa (hujjatda yo'q — bo'lsa olinadi).
  static String _fileIdOf(ApiError e) =>
      str(pick(dict(e.data['detail']), const ['workspace_file_id']) ?? e.data['workspace_file_id']).trim();

  /// Eski yo'l: faylni bitta multipart so'rov bilan yuboradi; javobdagi `workspace_file_id`.
  Future<String> _sendSingle(
    MeetingRecording rec,
    File send, {
    required bool m4a,
    required CancelToken cancel,
    required TransferStall stall,
  }) async {
    final room = Uri.encodeComponent(rec.roomId!);
    final call = Uri.encodeComponent(rec.callId!);
    final ticket = stall.open();
    try {
      // Fondagi so'rov: 403 sessiyani qayta o'qitmaydi (`/auth/me`), "bo'lim yopilgan" chiqmaydi.
      final res = await ApiClient.withSilentForbidden(
        () => ref
            .read(apiClientProvider)
            .upload(
              '/secure-chats/$room/calls/$call/recording/upload',
              () => FormData.fromMap({
                'file': MultipartFile.fromFileSync(
                  send.path,
                  filename: m4a ? '${_baseName(rec)}.m4a' : rec.fileName,
                  contentType: DioMediaType.parse(m4a ? 'audio/mp4' : RecordingFormat.mime),
                ),
              }),
              cancelToken: cancel,
              // 401 dan keyin forma qayta yuboriladi — kuzatuv yana yoqiladi.
              onProgress: ticket.progress,
            ),
      );
      return res is Map ? '${res['workspace_file_id'] ?? ''}'.trim() : '';
    } finally {
      ticket.close();
    }
  }

  /// Siqilgan nusxa (`uploads/<id>.m4a`): bor bo'lsa — o'sha (bo'laklar va SHA-256 yuklash tugaguncha o'zgarmasin), yo'q
  /// bo'lsa siqiladi. null — siqilmadi (WAV yuboriladi). Yuklash tugagach o'chiriladi.
  Future<File?> _pack(String userId, String wav, String id) async {
    final platform = ref.read(recordingsPlatformProvider);
    if (!platform.compressEnabled) return null;
    File? temp;
    try {
      final files = await ref.read(recordingsStoreProvider).packedFiles(userId, id);
      if (files == null) return null;
      if (await files.done.exists() && await files.done.length() > 0) return files.done;
      temp = files.temp;
      final ok = await platform.toM4a(wav, temp.path);
      if (ok && await temp.exists() && await temp.length() > 0) return await temp.rename(files.done.path);
    } catch (_) {
      // Siqilmadi — WAV yuboriladi.
    }
    if (temp != null) unawaited(temp.delete().then((_) {}, onError: (Object _) {}));
    return null;
  }

  /// Eski versiyalarning vaqtinchalik m4a papkalari.
  static const _tempPrefix = 'rec_up_';

  /// Eski versiyada ilova yuklash o'rtasida yopilgan bo'lsa qolgan m4a nusxalari (har biri ~57 MB gacha) — sessiyada
  /// bir marta, 1 soatdan eskilari.
  void _sweepTemp() {
    if (_swept) return;
    _swept = true;
    unawaited(() async {
      try {
        final old = DateTime.now().subtract(const Duration(hours: 1));
        await for (final e in Directory.systemTemp.list(followLinks: false)) {
          if (e is! Directory || !e.uri.pathSegments.where((x) => x.isNotEmpty).last.startsWith(_tempPrefix)) {
            continue;
          }
          if ((await e.stat()).modified.isBefore(old)) await e.delete(recursive: true);
        }
      } catch (_) {
        // Tozalanmadi — keyingi safar.
      }
    }());
  }
}

/// Saqlangandan keyin yuklashgacha kutish: mijozning kech rad etishi (35 s) yozuvni o'chira olsin.
final recordingUploadSettleProvider = Provider<Duration>((ref) => MeetingRecording.lateRefusalWindow);

/// Avtomatik yuklash yoqiqmi: testlarda — yo'q (production'ga hech narsa ketmasin); testlar o'zi yoqadi.
final recordingAutoUploadProvider = Provider<bool>((ref) => !Platform.environment.containsKey('FLUTTER_TEST'));

/// Qayta urinish oraliqlari uchun soat (testlarda — soxta).
final recordingUploadClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// O'tmagan urinishdan keyin yana urinishgacha birinchi oraliq ([RecordingUploader.retryGap]; testlarda — qisqa).
final recordingUploadRetryGapProvider = Provider<Duration>((ref) => RecordingUploader.retryGap);

final recordingUploaderProvider = NotifierProvider<RecordingUploader, Set<String>>(RecordingUploader.new);

/// Yuborish hajmi chegaradan katta ([retry] — siqish vaqtincha o'tmagan, keyin yana).
class _TooLarge implements Exception {
  const _TooLarge({this.retry = false});
  final bool retry;
}

import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/payments/payment_info.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';

import 'package:tezkor_himoya_app/features/documents/data/doc_text.dart';
import 'package:tezkor_himoya_app/features/documents/data/documents_repository.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_preview.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_realtime_event.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_request.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_answers.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_errors.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_gate_cache.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_pay_provider.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_request_state.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_stage.dart';

/// Ochiladigan to'lov: yozuv va https havola.
typedef DocPayOpen = ({PaymentInfo payment, String url});

/// Hujjat so'rovi: javoblar → (to'lov) → generatsiya → fayl; advokat
/// oqimida kutish, chat va to'lov darvozasi.
///
/// Chaqiruvlar tartibi (report docs_orders-5): yaratish → `PUT answers` →
/// (`awaiting_payment` va to'lov o'tkazib yuborilmagan bo'lsa) to'lov →
/// `GET unlock-policy` → `can_generate` bo'lsa `POST generate` (bir vaqtda
/// bittadan) → `GET file`.
///
/// Holat tekshiruvi: generatsiya/to'lov kutilganda har 4 s (150 marta),
/// advokat kutilganda har 15 s (240 marta); darvoza faqat hodisalarni
/// kutadi. `/ws/users/me` dagi `document_request.*` hodisalari tezroq
/// yangilaydi.
///
/// Tekshiruvda `generate` tarif cheklovini qaytarsa — holatga yoziladi
/// ([DocRequestState.planGate]: sahifada joyida karta), oyna ochilmaydi
/// (2026-11-20, audit M2: avval foydalanuvchi hech narsa bosmasa ham oyna
/// o'zi chiqardi). Keyingi muvaffaqiyatli yaratishda cheklov olib tashlanadi.
///
/// Web: `law/components/portal/DocumentRequestPanel.tsx`.
final docRequestProvider = AsyncNotifierProvider.autoDispose.family<DocRequestController, DocRequestState, String>(
  DocRequestController.new,
);

class DocRequestController extends AsyncNotifier<DocRequestState> {
  DocRequestController(this.requestId);

  final String requestId;

  static const _fastEvery = Duration(seconds: 4);
  static const _slowEvery = Duration(seconds: 15);
  static const _fastTicks = 150;
  static const _slowTicks = 240;
  static const _settle = Duration(milliseconds: 700);
  static const _previewDelay = Duration(milliseconds: 500);
  static final _watched = RegExp(r'^document_request\.(ready|claimed|completed|meeting_created|editor_saved)$');

  Timer? _poll;
  Timer? _soon;
  Timer? _previewTimer;
  StreamSubscription<Map<String, dynamic>>? _events;
  StreamSubscription<void>? _reconnects;
  String _pollKey = '';
  int _left = 0;
  bool _ticking = false;
  bool _generating = false;
  bool _started = false;
  int _previewSeq = 0;
  String _reviewRequestId = '';

  /// Oxirgi ko'rinish qaysi (normallashtirilgan) javoblar bilan olingan.
  Map<String, String>? _previewAnswers;

  /// Darvoza natijasi hodisadan kelgan: server hali eski holatni qaytarsa,
  /// ekran orqaga qaytmaydi.
  DocRealtimeKind? _settled;

  DocumentsRepository get _repo => ref.read(documentsRepositoryProvider);

  @override
  Future<DocRequestState> build() async {
    ref.onDispose(_dispose);
    final repo = ref.watch(documentsRepositoryProvider);
    final req = await repo.request(requestId);
    var fields = req.questionnaire;
    if (fields.isEmpty && req.templateId.isNotEmpty) {
      // So'rov anketani qaytarmasa, shablonning maydonlari ishlatiladi.
      try {
        fields = (await repo.template(req.templateId)).questionnaire;
      } on ApiError {
        fields = const [];
      }
    }
    listenSelf((_, next) {
      final s = next.value;
      if (s == null) return;
      if (!_started) {
        _started = true;
        if (s.stage == DocStage.answers) _schedulePreview(immediate: true);
      }
      _syncPoll(s);
    });
    _listenSocket();
    return DocRequestState(
      req: req,
      fields: fields,
      stage: stageFor(req),
      answers: req.initialAnswers,
      gate: ref.read(docGateCacheProvider)[requestId],
    );
  }

  void _dispose() {
    _started = false;
    _poll?.cancel();
    _soon?.cancel();
    _previewTimer?.cancel();
    _events?.cancel();
    _reconnects?.cancel();
    _poll = null;
    _pollKey = '';
  }

  // ── Holat ───────────────────────────────────────────────────────

  String _pollKeyOf(DocRequestState s) {
    if (s.fatal != DocFatal.none || !isPolledStage(s.stage)) return '';
    return '${isHumanWait(s.stage)}|${s.stage == DocStage.payGate}';
  }

  void _emit(DocRequestState next) {
    if (!ref.mounted) return;
    var s = next;
    if (s.pollStopped && _pollKeyOf(s) != _pollKey) s = s.copyWith(pollStopped: false);
    state = AsyncData(s);
  }

  void _syncPoll(DocRequestState s) {
    final key = _pollKeyOf(s);
    if (key == _pollKey) return;
    _pollKey = key;
    _poll?.cancel();
    _poll = null;
    if (key.isEmpty) return;
    unawaited(_tick());
    if (s.stage == DocStage.payGate) return;
    final human = isHumanWait(s.stage);
    _left = human ? _slowTicks : _fastTicks;
    _poll = Timer.periodic(human ? _slowEvery : _fastEvery, (_) {
      if (_left-- > 0) {
        unawaited(_tick());
        return;
      }
      _poll?.cancel();
      _poll = null;
      final cur = state.value;
      if (cur != null && ref.mounted) state = AsyncData(cur.copyWith(pollStopped: true));
    });
  }

  void _listenSocket() {
    final socket = ref.read(userSocketProvider);
    _events?.cancel();
    _reconnects?.cancel();
    _events = socket.events.listen(_onEvent);
    _reconnects = socket.reconnected.listen((_) {
      if (_pollKey.isNotEmpty) _soonTick();
    });
  }

  void _soonTick() {
    _soon?.cancel();
    _soon = Timer(_settle, () => unawaited(_tick()));
  }

  void _onEvent(Map<String, dynamic> ev) {
    final rt = DocRealtimeEvent.tryParse(ev);
    final s = state.value;
    if (rt == null || s == null || !ref.mounted) return;
    final pooledOrRejected = rt.kind == DocRealtimeKind.pooled || rt.kind == DocRealtimeKind.rejected;

    // Tayyor hujjat yuborilgach ochilgan darvoza natijasi.
    final reviewIds = {requestId, if (_reviewRequestId.isNotEmpty) _reviewRequestId};
    if (s.reviewSent && s.gate != null && s.gateOutcome == null && rt.ids.any(reviewIds.contains)) {
      if (pooledOrRejected) {
        _emit(s.copyWith(gateOutcome: rt.kind));
      } else if (rt.kind == DocRealtimeKind.required && rt.gate != null) {
        _emit(s.copyWith(gate: s.gate?.updatedBy(rt.gate!) ?? rt.gate));
      }
    }

    if (_pollKey.isEmpty) return;
    final ignored =
        rt.kind == DocRealtimeKind.created || (rt.kind == DocRealtimeKind.changed && !_watched.hasMatch(rt.name));
    if (ignored) return;
    final mine = rt.ids.contains(requestId);
    if (rt.ids.isNotEmpty && !mine) return;
    final cur = state.value!;
    if (rt.name == 'document_request.meeting_created') _emit(cur.withNotice(DocNotice.meetingStarted));
    if (cur.stage == DocStage.payGate && mine && pooledOrRejected) {
      _settled = rt.kind;
      final now = state.value!;
      final moved = now.copyWith(
        stage: rt.kind == DocRealtimeKind.pooled ? DocStage.lawyerReview : DocStage.payCancelled,
      );
      _emit(rt.kind == DocRealtimeKind.pooled ? moved.withNotice(DocNotice.gatePooled) : moved);
      return;
    }
    if (mine && rt.kind == DocRealtimeKind.required && rt.gate != null) {
      final now = state.value!;
      _emit(now.copyWith(gate: now.gate?.updatedBy(rt.gate!) ?? rt.gate));
    }
    _soonTick();
  }

  // ── Tekshiruv va generatsiya ────────────────────────────────────

  /// To'lov tasdiqlangan bo'lsa (`unlock-policy`) faylni yaratadi.
  /// Bir vaqtda faqat bitta chaqiruv: `generate` idempotent emas.
  ///
  /// [background] — fondagi tekshiruv: tarif cheklovi turganda `generate`
  /// qayta yuborilmaydi (har 4 s da bir xil 402); foydalanuvchi amali
  /// ("Holatni tekshirish", tariflardan qaytish) yana urinadi.
  Future<DocRequest?> _unlock(DocRequest r, {bool background = false}) async {
    if (r.status == 'file_ready') return r;
    if (_generating) return null;
    if (background && state.value?.planGate != null) return null;
    _generating = true;
    try {
      final policy = await _repo.unlockPolicy(r.id);
      if (!policy.canGenerate) return null;
      final made = await _repo.generate(r.id);
      final cur = state.value;
      if (cur != null && cur.planGate != null && ref.mounted) _emit(cur.copyWith(clearPlanGate: true));
      return made;
    } on ApiError catch (e) {
      if (isDocPlanGate(e)) {
        // Sahifada joyida karta — oyna emas; har tekshiruvda qayta chizilmaydi.
        final cur = state.value;
        if (cur != null && cur.planGate == null && ref.mounted) _emit(cur.copyWith(planGate: e));
        return null;
      }
      if (e.status == 402) return null;
      rethrow;
    } finally {
      _generating = false;
    }
  }

  Future<void> _tick() async {
    if (_ticking || !ref.mounted || state.value == null) return;
    _ticking = true;
    try {
      final cur = await _repo.request(requestId);
      final r = await _unlock(cur, background: true) ?? cur;
      if (!ref.mounted) return;
      final s = state.value;
      if (s == null) return;
      final next = stageFor(r);
      if (_settled != null) {
        if (next == DocStage.payGate) return;
        _settled = null;
      }
      if (next == DocStage.done) {
        if (s.stage != DocStage.done) {
          _emit(s.copyWith(req: r, stage: DocStage.done, clearPlanGate: true).withNotice(DocNotice.ready));
        } else {
          _emit(s.copyWith(req: r, clearPlanGate: true));
        }
        return;
      }
      const moving = {
        DocStage.lawyerReview,
        DocStage.claimed,
        DocStage.payGate,
        DocStage.payCancelled,
        DocStage.closed,
      };
      _emit(s.copyWith(req: r, stage: moving.contains(next) ? next : null));
    } on ApiError catch (e) {
      final s = state.value;
      if (!ref.mounted || s == null) return;
      if (e.status == 403 || e.status == 404) {
        _emit(s.copyWith(fatal: e.status == 403 ? DocFatal.noAccess : DocFatal.notFound));
      }
    } catch (_) {
      // Tarmoq xatolari: keyingi tekshiruvda qayta urinadi.
    } finally {
      _ticking = false;
    }
  }

  // ── Amallar ─────────────────────────────────────────────────────

  bool _start(DocBusy busy) {
    final s = state.value;
    if (s == null || s.busy != DocBusy.none) return false;
    _emit(s.copyWith(busy: busy));
    return true;
  }

  void _idle() {
    final s = state.value;
    if (s != null && ref.mounted) _emit(s.copyWith(busy: DocBusy.none));
  }

  /// Formadagi qiymat o'zgardi: server ko'rinishi 500 ms dan keyin yangilanadi.
  void setAnswer(String name, String value) {
    final s = state.value;
    if (s == null) return;
    _emit(s.copyWith(answers: {...s.answers, name: value}));
    _schedulePreview();
  }

  /// Hujjat ko'rinishi hozir (ko'ruvchi ochilganda, ko'rinish hali kelmagan
  /// yoki eskirgan bo'lsa): `POST …/preview` joriy javoblar bilan; natija
  /// holatga ham yoziladi. Xato — tashlanadi (ko'ruvchi "Qayta urinish"
  /// ko'rsatadi).
  Future<DocPreview> loadPreview() async {
    final s = state.value;
    if (s == null) throw StateError('request is not loaded');
    _previewTimer?.cancel();
    final seq = ++_previewSeq;
    final answers = normalizeAnswers(s.fields, s.answers);
    final p = await _repo.preview(requestId, answers);
    final cur = state.value;
    if (ref.mounted && seq == _previewSeq && cur != null) {
      _previewAnswers = answers;
      _emit(cur.copyWith(preview: p));
    }
    return p;
  }

  /// Joriy javoblarga mos ko'rinish: oxirgi `POST …/preview` aynan shu
  /// javoblar bilan olingan bo'lsa. Javob o'zgargan (yangisi hali 500 ms
  /// kutmoqda) yoki ko'rinish kelmagan bo'lsa — null ([loadPreview] kerak).
  DocPreview? get freshPreview {
    final s = state.value;
    final p = s?.preview;
    final was = _previewAnswers;
    if (s == null || p == null || was == null) return null;
    final now = normalizeAnswers(s.fields, s.answers);
    if (now.length != was.length) return null;
    for (final e in now.entries) {
      if (was[e.key] != e.value) return null;
    }
    return p;
  }

  void _schedulePreview({bool immediate = false}) {
    _previewTimer?.cancel();
    _previewTimer = Timer(immediate ? Duration.zero : _previewDelay, () async {
      final s = state.value;
      if (!ref.mounted || s == null || s.stage != DocStage.answers) return;
      final seq = ++_previewSeq;
      final answers = normalizeAnswers(s.fields, s.answers);
      try {
        final p = await _repo.preview(requestId, answers);
        if (!ref.mounted || seq != _previewSeq) return;
        final cur = state.value;
        if (cur != null) {
          _previewAnswers = answers;
          _emit(cur.copyWith(preview: p));
        }
      } catch (_) {
        // Ko'rinish faqat yordamchi: xato formani to'xtatmaydi.
      }
    });
  }

  /// Javoblarni saqlaydi. 422 — maydon xatolari, 402 (tarif) — tashlanadi.
  Future<void> saveAnswers() async {
    final s = state.value;
    if (s == null || !_start(DocBusy.saving)) return;
    try {
      final r = await _repo.saveAnswers(requestId, normalizeAnswers(s.fields, s.answers));
      if (!ref.mounted) return;
      final st = stageFor(r);
      final next = st == DocStage.answers ? (isDocPaymentSkipped(r) ? DocStage.generating : DocStage.pay) : st;
      _emit(state.value!.copyWith(req: r, stage: next, busy: DocBusy.none));
    } catch (_) {
      _idle();
      rethrow;
    }
  }

  /// To'lov (HAQIQIY PUL — faqat foydalanuvchi bosganda): `provider` —
  /// `click` yoki `atmos` ([docPayProvider]; summa 0 — backend narxni o'zi
  /// oladi). Natija: to'lov havolasi kelgan bo'lsa — o'sha (sahifani kutish
  /// bosqichidagi Click/ATMOS kartasi o'zi ochadi), aks holda null: so'rov
  /// avtomatik tasdiqlangan bo'lsa (`file_ready`) — hujjat tayyor, bo'lmasa
  /// kutish (karta havolani yangilab ochadi). Provayder rad etilsa (422/410,
  /// 503) — provayderlar ro'yxati qayta o'qiladi va xato tashlanadi.
  Future<DocPayOpen?> pay(String provider) async {
    final s = state.value;
    if (s == null || !_start(DocBusy.paying)) return null;
    try {
      final res = await _repo.pay(requestId, provider: provider, amount: s.req.price);
      if (!ref.mounted) return null;
      // Javobda provayder bo'lmasa — yuborilgani (karta shu provayder bilan ishlaydi).
      final payment = res.payment.provider.isEmpty ? res.payment.withProvider(provider) : res.payment;
      final url = payment.paymentUrl ?? res.request.paymentUrl;
      if (url != null) {
        _emit(state.value!.copyWith(req: res.request, payment: payment, stage: DocStage.pending, busy: DocBusy.none));
        return (payment: payment, url: url);
      }
      var r = res.request;
      try {
        r = await _unlock(r) ?? r;
      } catch (_) {
        // Holat keyingi tekshiruvda yangilanadi.
      }
      if (!ref.mounted) return null;
      final done = r.status == 'file_ready';
      final next = state.value!.copyWith(
        req: r,
        payment: payment,
        stage: done ? DocStage.done : DocStage.pending,
        busy: DocBusy.none,
      );
      _emit(done ? next.withNotice(DocNotice.ready) : next);
      return null;
    } catch (e) {
      _idle();
      if (ref.mounted && isDocProviderStale(e)) ref.invalidate(paymentProvidersProvider);
      rethrow;
    }
  }

  /// "Holatni tekshirish".
  Future<void> refresh() async {
    if (!_start(DocBusy.refreshing)) return;
    try {
      var r = await _repo.request(requestId);
      r = await _unlock(r) ?? r;
      if (!ref.mounted) return;
      final cur = state.value!;
      final next = stageFor(r);
      if (_settled != null) {
        if (next == DocStage.payGate) {
          _emit(cur.copyWith(busy: DocBusy.none));
          return;
        }
        _settled = null;
      }
      if (next == DocStage.done) {
        final moved = cur.copyWith(req: r, stage: DocStage.done, busy: DocBusy.none, clearPlanGate: true);
        _emit(moved.withNotice(DocNotice.ready));
      } else if (next != cur.stage) {
        _emit(cur.copyWith(req: r, stage: next, busy: DocBusy.none));
      } else if ((cur.stage == DocStage.pending || cur.stage == DocStage.generating) && cur.planGate == null) {
        // Tarif cheklovi turganda "hali tayyorlanmoqda" deyilmaydi — sahifada cheklov qatori bor.
        _emit(cur.copyWith(req: r, busy: DocBusy.none).withNotice(DocNotice.stillPending));
      } else {
        _emit(cur.copyWith(req: r, busy: DocBusy.none));
      }
    } on ApiError catch (e) {
      final cur = state.value;
      if (!ref.mounted || cur == null) return;
      if (e.status == 403 || e.status == 404) {
        _emit(cur.copyWith(busy: DocBusy.none, fatal: e.status == 403 ? DocFatal.noAccess : DocFatal.notFound));
        return;
      }
      _emit(cur.copyWith(busy: DocBusy.none));
      rethrow;
    } catch (_) {
      _idle();
      rethrow;
    }
  }

  /// To'lov bosqichidan javoblarga qaytish.
  void backToAnswers() {
    final s = state.value;
    if (s == null || s.fields.isEmpty || s.busy != DocBusy.none) return;
    _emit(s.copyWith(stage: DocStage.answers));
    _schedulePreview(immediate: true);
  }

  /// Advokat ushlab turgan hujjatni baribir o'zi to'ldirish (server ruxsat bersa).
  void openConstructor() {
    final s = state.value;
    if (s == null || !(s.req.constructorAction?.available ?? false)) return;
    _emit(s.copyWith(stage: DocStage.answers, answers: constructorAnswers(s.req.answers, s.fields)));
    _schedulePreview(immediate: true);
  }

  /// Tayyor fayl (PDF yoki DOCX). 409 — bir marta yaratib, qayta so'raladi;
  /// 402 — to'lovga qaytadi ([DocPayFirstException]); tarif cheklovi
  /// tashlanadi. Eski so'rovlarda `contract_file.file_base64` ishlatiladi.
  Future<DownloadedFile?> fetchFile() async {
    if (!_start(DocBusy.file)) return null;
    try {
      DownloadedFile f;
      try {
        f = await _repo.file(requestId);
      } on ApiError catch (e) {
        if (e.status != 409) rethrow;
        if (!_generating) {
          _generating = true;
          try {
            final r = await _repo.generate(requestId);
            final cur = state.value;
            if (ref.mounted && cur != null) _emit(cur.copyWith(req: r));
          } finally {
            _generating = false;
          }
        }
        f = await _repo.file(requestId);
      }
      return _named(f);
    } on ApiError catch (e) {
      final inline = _inlineFile();
      if (inline != null && e.status != 402) return inline;
      if (e.status == 402 && !isDocPlanGate(e)) {
        final cur = state.value;
        if (ref.mounted && cur != null) _emit(cur.copyWith(stage: DocStage.pay));
        throw const DocPayFirstException();
      }
      rethrow;
    } finally {
      _idle();
    }
  }

  DownloadedFile _named(DownloadedFile f) {
    if (f.fileName.isNotEmpty) return f;
    final cf = state.value?.req.contractFile;
    final ext = extFromMime(f.contentType);
    final name = (cf?.fileName.isNotEmpty ?? false) ? cf!.fileName : _fallbackName(ext);
    return DownloadedFile(bytes: f.bytes, fileName: name, contentType: f.contentType);
  }

  String _fallbackName(String ext) {
    final short = requestId.length > 8 ? requestId.substring(0, 8) : requestId;
    return 'hujjat-$short${ext.isNotEmpty ? '.$ext' : ''}';
  }

  DownloadedFile? _inlineFile() {
    final cf = state.value?.req.contractFile;
    if (cf == null || cf.fileBase64.isEmpty) return null;
    try {
      final raw = cf.fileBase64.contains(',') && cf.fileBase64.startsWith('data:')
          ? cf.fileBase64.substring(cf.fileBase64.indexOf(',') + 1)
          : cf.fileBase64;
      final bytes = base64Decode(raw.replaceAll(RegExp(r'\s'), ''));
      final name = cf.fileName.isNotEmpty ? cf.fileName : _fallbackName(extFromMime(cf.mimeType));
      return DownloadedFile(bytes: bytes, fileName: name, contentType: cf.mimeType);
    } on FormatException {
      return null;
    }
  }

  /// Tayyor hujjatni advokat tekshiruviga yuborish (`need` bo'sh bo'lsa,
  /// chaqiruvchi standart matnni beradi). HAQIQIY PUL: 10 betdan oshsa
  /// to'lov darvozasi ochiladi — `payment_provider` yoqilgan Click/ATMOS
  /// (ro'yxat yo'q bo'lsa yuborilmaydi), javobdagi to'lov darvozaga qo'shiladi
  /// va sahifadagi to'lov kartasi uni o'zi ochadi.
  Future<void> sendReview({required String need, String? documentType}) async {
    if (!_start(DocBusy.review)) return;
    try {
      final provider = docReviewProvider(await readPaymentProviders(ref));
      if (!ref.mounted) return;
      final r = await _repo.lawyerReview(
        requestId,
        need: need.trim(),
        requestedDocumentType: documentType,
        paymentProvider: provider,
      );
      if (!ref.mounted) return;
      final cur = state.value!;
      if (r.refused) {
        _emit(cur.copyWith(busy: DocBusy.none, reviewRefused: r.message));
        return;
      }
      _reviewRequestId = r.request.id;
      _settled = null;
      // Darvoza boshqa so'rov id si bilan ochilgan bo'lsa — o'sha sahifa uchun ham.
      if (r.request.id.isNotEmpty && r.request.id != requestId) {
        ref.read(docGateCacheProvider.notifier).put(r.request.id, r.gate);
      }
      _emit(
        DocRequestState(
          req: cur.req,
          fields: cur.fields,
          stage: cur.stage,
          answers: cur.answers,
          preview: cur.preview,
          gate: r.gate,
          payment: cur.payment,
          fatal: cur.fatal,
          pollStopped: cur.pollStopped,
          reviewSent: true,
          planGate: cur.planGate,
          notice: cur.notice,
          noticeError: cur.noticeError,
          noticeSeq: cur.noticeSeq,
        ),
      );
    } catch (e) {
      _idle();
      if (ref.mounted && isDocProviderStale(e)) ref.invalidate(paymentProvidersProvider);
      rethrow;
    }
  }

  /// Advokat bilan chat xonasi (advokat ishni olmaguncha — null).
  Future<String?> chatRoom() async {
    if (!_start(DocBusy.chat)) return null;
    try {
      final c = await _repo.chat(requestId);
      return c.canOpen ? c.roomId : null;
    } finally {
      _idle();
    }
  }

  /// Shu shablon bo'yicha boshqa ma'lumotlar bilan yangi so'rov. Natija —
  /// yangi so'rov id'si.
  Future<String?> startNew() async {
    final s = state.value;
    if (s == null || s.req.templateId.isEmpty || !_start(DocBusy.startNew)) return null;
    try {
      final r = await _repo.createRequest(templateId: s.req.templateId, title: s.req.title);
      return r.id.isNotEmpty ? r.id : null;
    } finally {
      _idle();
    }
  }
}

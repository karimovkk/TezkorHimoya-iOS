import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/agent/agent_gate.dart';
import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';
import 'package:tezkor_himoya_app/core/security/app_lock_trip.dart';

import 'lawyer_assist_api.dart';
import 'lawyer_assist_models.dart';

final lawyerAssistApiProvider = Provider<LawyerAssistApi>(
  (ref) => LawyerAssistApi(ref.watch(apiClientProvider), gate: ref.watch(agentPilotGateProvider)),
);

/// Imkoniyat tekshiruvi: faqat tasdiqlangan advokat/yurist; avval yordamchining mavjudlik tekshiruvi
/// (`GET /agent/voice/info`) kutiladi — pilotdan tashqarida darvoza yopiladi va bu so'rov tarmoqqa chiqmaydi.
/// O'chiq bayroq, pilotda yo'q, rol mos emas — null (hech narsa chizilmaydi); boshqa xato — o'zi.
Future<T?> assistProbe<T>(Ref ref, Future<T> Function(LawyerAssistApi api) load) async {
  if (ref.watch(agentSellerKeyProvider) == null) return null;
  final api = ref.watch(lawyerAssistApiProvider);
  try {
    await ref.watch(agentVoiceInfoProvider.future);
  } catch (_) {
    // Tekshirib bo'lmadi — o'z so'rovi o'z javobini beradi.
  }
  if (!ref.mounted) return null;
  try {
    return await load(api);
  } catch (e) {
    if (agentUnavailable(e)) return null;
    rethrow;
  }
}

/// Javob variantlari va shablonlar ochiq (`AGENT_LAWYER_AI_ENABLED`).
final replyOptionsProvider = FutureProvider<ReplyOptions?>((ref) => assistProbe(ref, (api) => api.options()));

/// Mijozdan nima so'rash ochiq (`AGENT_LAWYER_AI_INTAKE_ENABLED`).
final intakeOptionsProvider = FutureProvider<IntakeOptions?>((ref) {
  final lang = ref.watch(langCodeProvider);
  return assistProbe(ref, (api) => api.intakeOptions(lang));
});

/// Yozuvlar ochiq (`AGENT_LAWYER_RECORDINGS_ENABLED`): bitta yozuvli ro'yxat so'raladi.
final recordingsOpenProvider = FutureProvider<bool>(
  (ref) async => await assistProbe(ref, (api) => api.recordings(limit: 1)) != null,
);

bool replyAssistOpen(WidgetRef ref) => ref.watch(replyOptionsProvider).value != null;
bool intakeOpen(WidgetRef ref) => ref.watch(intakeOptionsProvider).value != null;
bool recordingsOpen(WidgetRef ref) => ref.watch(recordingsOpenProvider).value == true;

/// AI tili: backend faqat uz/ru/en biladi (kirill va yangi lotin — `uz`).
String assistLanguageOf(String code) => const {'ru', 'en'}.contains(code) ? code : 'uz';

/// Bir tildagi shablonlar (kutubxona + o'zimniki).
final replyTemplatesProvider = FutureProvider.autoDispose.family<List<ReplyTemplate>, String>(
  (ref, lang) => ref.watch(lawyerAssistApiProvider).templates(language: lang),
);

/// `lawyer_recording.*` hodisasi (`/ws/users/me`): qaysi yozuv o'zgardi ('' — noma'lum, hammasi qayta o'qiladi).
final recordingEventsProvider = Provider<Stream<String>>((ref) {
  if (!ref.watch(socketWatchEnabledProvider)) return const Stream.empty();
  return ref.watch(userSocketProvider).events.map(recordingEventOf).where((id) => id != null).cast<String>();
});

/// Socket kadri yozuv hodisasimi: `lawyer_recording.updated` yoki `notification.created` ichidagi
/// `lawyer_recording.ready|failed|offered`. Yozuv id si (bo'lmasa '') yoki null — boshqa hodisa.
String? recordingEventOf(Map<String, dynamic> frame) {
  final event = '${frame['event'] ?? ''}';
  if (event == 'lawyer_recording.updated') return '${frame['recording_id'] ?? ''}';
  if (event.startsWith('lawyer_recording.')) return '${frame['recording_id'] ?? ''}';
  final n = frame['notification'] ?? frame['data'];
  if (n is Map) {
    final type = '${n['type'] ?? n['event'] ?? ''}';
    if (type.startsWith('lawyer_recording.')) {
      final p = n['payload'] ?? n['data'];
      return p is Map ? '${p['recording_id'] ?? ''}' : '';
    }
  }
  return null;
}

/// Yozuvlar ro'yxati (bir mijozniki — [clientId], '' — hammasi): 50 tadan, «Yana ko'rsatish».
/// Hodisa kelsa (matn tayyor, xato, yangi taklif) — jim qayta o'qiladi.
final lawyerRecordingsProvider = AsyncNotifierProvider.autoDispose
    .family<LawyerRecordingsController, RecordingList, String>(LawyerRecordingsController.new);

class LawyerRecordingsController extends AsyncNotifier<RecordingList> {
  LawyerRecordingsController(this.clientId);

  final String clientId;
  static const pageSize = 50;
  bool _more = false;
  Timer? _debounce;

  bool get loadingMore => _more;

  @override
  Future<RecordingList> build() async {
    final sub = ref.watch(recordingEventsProvider).listen((_) {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 600), () => unawaited(refresh()));
    });
    ref.onDispose(() {
      _debounce?.cancel();
      unawaited(sub.cancel());
    });
    return ref.read(lawyerAssistApiProvider).recordings(clientId: clientId, limit: pageSize);
  }

  /// Joriy ro'yxat joyida qoladi; xato bo'lsa — qayta tashlanadi (tortib yangilash xabari).
  Future<void> refresh() async {
    final have = state.value?.items.length ?? 0;
    final limit = have > pageSize ? (have > 100 ? 100 : have) : pageSize;
    final page = await ref.read(lawyerAssistApiProvider).recordings(clientId: clientId, limit: limit);
    if (!ref.mounted) return;
    state = AsyncData(page);
  }

  Future<void> more() async {
    final cur = state.value;
    if (_more || cur == null || cur.items.length >= cur.total) return;
    _more = true;
    try {
      final next = await ref
          .read(lawyerAssistApiProvider)
          .recordings(clientId: clientId, limit: pageSize, offset: cur.items.length);
      if (!ref.mounted) return;
      final seen = {for (final r in cur.items) r.id};
      state = AsyncData(
        RecordingList(items: [...cur.items, ...next.items.where((r) => !seen.contains(r.id))], total: next.total),
      );
    } finally {
      _more = false;
    }
  }

  /// Bitta yozuv yangilandi (sahifadagi amal) yoki o'chirildi ([removed]).
  void put(LawyerRecording r, {bool removed = false}) {
    final cur = state.value;
    if (cur == null) return;
    final items = [
      for (final x in cur.items)
        if (x.id != r.id) x else if (!removed) r,
    ];
    state = AsyncData(RecordingList(items: items, total: removed ? cur.total - 1 : cur.total));
  }
}

/// Bitta yozuv: hodisa kelsa qayta o'qiladi; matnga o'girilayotgan bo'lsa (socket yo'q joyda ham) har 8 s.
final lawyerRecordingProvider = AsyncNotifierProvider.autoDispose
    .family<LawyerRecordingController, LawyerRecording, String>(LawyerRecordingController.new);

class LawyerRecordingController extends AsyncNotifier<LawyerRecording> {
  LawyerRecordingController(this.id);

  final String id;
  Timer? _poll;

  /// Matnga o'girilayotganda so'rov oralig'i.
  static const pollEvery = Duration(seconds: 8);

  @override
  Future<LawyerRecording> build() async {
    final sub = ref.watch(recordingEventsProvider).listen((rid) {
      if (rid.isEmpty || rid == id) unawaited(reload());
    });
    ref.onDispose(() {
      _poll?.cancel();
      unawaited(sub.cancel());
    });
    final r = await ref.read(lawyerAssistApiProvider).recording(id);
    _schedule(r);
    return r;
  }

  void _schedule(LawyerRecording r) {
    _poll?.cancel();
    if (!r.status.working || !ref.read(recordingPollProvider)) return;
    _poll = Timer(pollEvery, () => unawaited(reload()));
  }

  Future<void> reload() async {
    try {
      final r = await ref.read(lawyerAssistApiProvider).recording(id);
      if (!ref.mounted) return;
      set(r);
    } catch (_) {
      // Jim yangilash: xato bo'lsa eski holat qoladi, keyingi hodisa yana urinadi.
      if (ref.mounted && state.value != null) _schedule(state.value!);
    }
  }

  void set(LawyerRecording r) {
    state = AsyncData(r);
    _schedule(r);
  }
}

/// Testlarda vaqtli so'rov o'chiq (soxta vaqtsiz sinovlar `pumpAndSettle` bilan tugasin).
final recordingPollProvider = Provider<bool>((ref) => ref.watch(socketWatchEnabledProvider));

/// Yozuv matni va versiyalari.
final recordingTranscriptProvider = FutureProvider.autoDispose.family<RecordingTranscript, String>(
  (ref, id) => ref.watch(lawyerAssistApiProvider).transcript(id),
);

/// Yozuvni bog'lash uchun mijozlar (yuklash formasi).
final assistClientsProvider = FutureProvider.autoDispose<List<({String id, String name})>>(
  (ref) => ref.watch(lawyerAssistApiProvider).clients(),
);

/// Tanlangan audio fayl.
typedef PickedAudio = ({String path, String name, int size});

/// Audio tanlash (testlarda almashtiriladi).
final recordingFilePickerProvider = Provider<Future<PickedAudio?> Function()>((ref) => pickRecordingAudio);

/// Backend qabul qiladigan audio/video kengaytmalari.
const recordingExtensions = [
  'mp3',
  'm4a',
  'ogg',
  'oga',
  'opus',
  'wav',
  'webm',
  'mp4',
  'aac',
  'amr',
  '3gp',
  'flac',
  'mov',
];

Future<PickedAudio?> pickRecordingAudio() async {
  // Ilova qulfi turganda tizim oynasi ochilmaydi (qulf ustida chiqardi).
  if (AppLockTrip.blocking) return null;
  AppLockTrip.expectReturn();
  final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: recordingExtensions);
  final path = f?.path;
  if (f == null || path == null) return null;
  return (path: path, name: f.name, size: f.lengthSync() ?? await f.length() ?? 0);
}

/// Eski versiya matni.
final recordingVersionProvider = FutureProvider.autoDispose.family<String, (String, int)>(
  (ref, k) => ref.watch(lawyerAssistApiProvider).versionText(k.$1, k.$2),
);

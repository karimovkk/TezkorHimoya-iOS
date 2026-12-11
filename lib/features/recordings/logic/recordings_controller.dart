import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/recording/recording_upload.dart';
import 'package:tezkor_himoya_app/core/recording/meeting_recorder_service.dart';
import 'package:tezkor_himoya_app/core/recording/meeting_recording.dart';
import 'package:tezkor_himoya_app/core/recording/recording_files.dart';
import 'package:tezkor_himoya_app/core/recording/recordings_store.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

/// "Uchrashuv yozuvlari" ro'yxati.
class RecordingsView {
  const RecordingsView({required this.items, required this.totalBytes});

  /// Eng yangisi birinchi.
  final List<MeetingRecording> items;
  final int totalBytes;

  bool get isEmpty => items.isEmpty;
}

/// Shu hisobning telefondagi yozuvlari ([RecordingsStore]). Yangi yozuv
/// saqlanganda yoki yozuvchi bo'shaganda o'zi yangilanadi; hozir
/// yozilayotgani ko'rsatilmaydi. Yuklanmagan qo'ng'iroq yozuvlari Tezkor Himoyaga yuboriladi.
final recordingsProvider = AsyncNotifierProvider.autoDispose<RecordingsController, RecordingsView>(
  RecordingsController.new,
);

class RecordingsController extends AsyncNotifier<RecordingsView> {
  String _userId = '';

  @override
  Future<RecordingsView> build() async {
    _userId = ref.watch(sessionProvider.select((s) => s.user?.id ?? ''));
    final recorder = ref.read(meetingRecorderProvider.notifier);
    // Yuklash tugadi — yon fayldagi holat ro'yxatga.
    ref.listen(recordingUploaderProvider, (prev, next) {
      if (prev != null && prev.any((id) => !next.contains(id))) unawaited(refresh());
    });
    final sub = recorder.events.listen((e) {
      // Discarded — saqlangan yozuv o'chirildi (masalan, mijoz kech rad etdi).
      if (e is RecorderSaved ||
          e is RecorderLimit ||
          e is RecorderDiskFull ||
          e is RecorderFailed ||
          e is RecorderDiscarded) {
        unawaited(refresh());
      }
    });
    ref.onDispose(sub.cancel);
    // Sahifa yopildi — tinglash nusxalari (katta WAV) telefonda qolmasin.
    final files = ref.read(recordingFilesProvider);
    ref.onDispose(() => unawaited(files.dropCopies()));
    return _load();
  }

  Future<RecordingsView> _load() async {
    if (_userId.isEmpty) return const RecordingsView(items: [], totalBytes: 0);
    final active = ref.read(meetingRecorderProvider.notifier).activeId;
    final items = await ref.read(recordingsStoreProvider).list(_userId, activeId: active);
    final total = items.fold<int>(0, (sum, r) => sum + r.sizeBytes);
    // 2026-12-03 MD §3.1: yuklanmagan qo'ng'iroq yozuvlari — yana bir urinish (sessiyada bir marta).
    ref.read(recordingUploaderProvider.notifier).syncPending(_userId, items);
    return RecordingsView(items: items, totalBytes: total);
  }

  /// Qo'lda yuklash («Qayta urinish»), keyin ro'yxat yangilanadi.
  Future<void> upload(MeetingRecording rec) async {
    await ref.read(recordingUploaderProvider.notifier).upload(_userId, rec);
    if (ref.mounted) await refresh();
  }

  /// Qayta o'qish (xatoda ham ro'yxat yo'qolmaydi — `AsyncValue` oldingi qiymatni saqlaydi).
  Future<void> refresh() async {
    final next = await AsyncValue.guard(_load);
    if (ref.mounted) state = next;
  }

  /// Ovoz fayli (yo'q bo'lsa — null).
  Future<File?> audioOf(String id) => ref.read(recordingsStoreProvider).audioOf(_userId, id);

  /// O'chiradi. Xato tashlaydi (ekran qisqa xabar ko'rsatadi). Yuklash navbatda yoki ketayotgan bo'lsa — avval
  /// to'xtatiladi (o'chirilgan yozuv yuborilmaydi, ochiq yuklash sessiyasi bo'shatiladi).
  Future<void> delete(String id) async {
    final uploader = ref.read(recordingUploaderProvider.notifier);
    final rec = state.value?.items.where((r) => r.id == id).firstOrNull;
    uploader.cancel(_userId, id, rec: rec);
    try {
      await ref.read(recordingsStoreProvider).delete(_userId, id);
    } catch (_) {
      uploader.release(id);
      rethrow;
    }
    final current = state.value;
    if (!ref.mounted || current == null) return;
    final items = current.items.where((r) => r.id != id).toList();
    state = AsyncData(RecordingsView(items: items, totalBytes: items.fold<int>(0, (sum, r) => sum + r.sizeBytes)));
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/calls/active_call.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';
import 'package:tezkor_himoya_app/core/recording/meeting_recorder_service.dart';
import 'package:tezkor_himoya_app/core/recording/recording_upload.dart';
import 'package:tezkor_himoya_app/core/recording/recordings_store.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

/// Ilova bo'yi tirik turadi (`app.dart`): yuklanmagan qo'ng'iroq yozuvlarini Tezkor Himoyaga yuboradi
/// ([RecordingUploader.syncPending]) — ilova ochilganda, hisobga kirilganda, fondan qaytganda va qo'ng'iroq
/// tugaganda (qo'ng'iroq davomida qoldirilganlari ham). Qo'ng'iroq davomida hech narsa qilinmaydi; hozir
/// yozilayotgan yozuv ro'yxatga kirmaydi (unga tegilmaydi). Avtomatik yuklash o'chiq bo'lsa (testlar) — ishlamaydi.
final recordingUploadWatchProvider = Provider<void>((ref) {
  if (!ref.watch(recordingAutoUploadProvider)) return;
  final userId = ref.watch(sessionProvider.select((s) => s.isSignedIn ? s.user?.id ?? '' : ''));
  if (userId.isEmpty) return;
  var disposed = false;
  var running = false;
  var again = false;

  bool callActive() => ref.read(activeCallProvider) != null;

  Future<void> sync() async {
    if (disposed || callActive()) return;
    if (running) {
      // Ro'yxat o'qilayotganda yana so'raldi — tugagach bir marta qayta.
      again = true;
      return;
    }
    running = true;
    try {
      do {
        again = false;
        final active = ref.read(meetingRecorderProvider.notifier).activeId;
        final items = await ref.read(recordingsStoreProvider).list(userId, activeId: active);
        if (disposed || callActive()) return;
        ref.read(recordingUploaderProvider.notifier).syncPending(userId, items);
      } while (again && !disposed);
    } catch (_) {
      // Papka o'qilmadi — keyingi safar.
    } finally {
      running = false;
    }
  }

  // Qo'ng'iroq tugadi: uning davomida qoldirilgan yozuvlar.
  ref.listen(activeCallProvider.select((c) => c != null), (was, now) {
    if (was == true && !now) unawaited(sync());
  });
  final resumes = ref.watch(appResumesProvider).listen((_) => unawaited(sync()), onError: (Object _) {});
  ref.onDispose(() {
    disposed = true;
    unawaited(resumes.cancel());
  });
  // Ilova ochildi yoki hisobga kirildi.
  scheduleMicrotask(() => unawaited(sync()));
});

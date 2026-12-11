import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/session/device_sign_out_watch.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/user_device.dart';
import 'package:tezkor_himoya_app/features/profile/data/profile_repository.dart';

enum RevokeOutcome {
  /// Boshqa qurilma chiqarildi, ro'yxat yangilandi.
  removed,

  /// Shu qurilma chiqarildi — hisobdan chiqildi.
  signedOut,
}

/// Faol qurilmalar (2026-12-03 MD §1: `GET /auth/devices`; eski backendda — `GET /auth/sessions`).
final devicesProvider = AsyncNotifierProvider.autoDispose<DevicesController, DeviceList>(DevicesController.new);

class DevicesController extends AsyncNotifier<DeviceList> {
  @override
  Future<DeviceList> build() {
    // Boshqa qurilmada chiqarildi yoki «Bu men emasman» — ro'yxat qayta o'qiladi.
    ref.watch(deviceSignOutTickProvider);
    return ref.read(profileRepositoryProvider).devices();
  }

  /// Qurilmani hisobdan chiqarish: `DELETE /auth/devices/{id}` (eski backendda `DELETE /auth/sessions/{id}`).
  /// Shu qurilma bo'lsa — lokal chiqish (backend sessiyani allaqachon yopgan). Hech bir qatorda "shu qurilma"
  /// belgisi bo'lmasa, `/auth/me` tekshiriladi va 401 bo'lsa ham chiqiladi (web `revoke`).
  /// Xato bo'lsa [ApiError] tashlanadi.
  Future<RevokeOutcome> signOut(UserDevice device) async {
    final list = state.value;
    final repo = ref.read(profileRepositoryProvider);
    final session = ref.read(sessionProvider.notifier);
    var current = device.current;
    if (list?.legacy ?? device.legacy) {
      await repo.revokeSession(device.id);
    } else {
      current = await repo.signOutDevice(device.id) || current;
    }
    if (current) {
      await session.signOut(revoke: false);
      return RevokeOutcome.signedOut;
    }
    if (list != null && !list.items.any((d) => d.current)) {
      try {
        await session.refreshUser();
      } on ApiError catch (e) {
        if (e.isUnauthorized) {
          await session.signOut(revoke: false);
          return RevokeOutcome.signedOut;
        }
      }
    }
    _drop(device.id);
    return RevokeOutcome.removed;
  }

  /// «Bu men emasman»: qurilma darhol chiqariladi; keyin parolni yangilash kerak (shu qurilmada — 409
  /// `current_device_not_me`).
  Future<void> notMe(UserDevice device) async {
    await ref.read(profileRepositoryProvider).deviceNotMe(device.id);
    _drop(device.id);
  }

  /// Nomlash; bo'sh nom — avtomatik nomga qaytadi.
  Future<void> rename(UserDevice device, String name, {required String fallback}) async {
    final clean = name.trim();
    await ref.read(profileRepositoryProvider).renameDevice(device.id, clean);
    final list = state.value;
    if (!ref.mounted || list == null) return;
    state = AsyncData(
      DeviceList(
        items: [for (final d in list.items) d.id == device.id ? d.renamed(clean, fallback: fallback) : d],
        legacy: list.legacy,
      ),
    );
  }

  void _drop(String id) {
    final list = state.value;
    if (!ref.mounted) return;
    if (list != null) {
      state = AsyncData(DeviceList(items: [...list.items.where((d) => d.id != id)], legacy: list.legacy));
    }
    // Backend tartibi va "Oxirgi faollik" yangilansin (xato ekranni buzmaydi — eski ro'yxat qoladi).
    ref.invalidateSelf();
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/family_member.dart';
import 'package:tezkor_himoya_app/features/profile/data/profile_repository.dart';

/// Oila a'zolari (`/clients/me/family-members`).
final familyProvider = AsyncNotifierProvider.autoDispose<FamilyController, List<FamilyMember>>(FamilyController.new);

class FamilyController extends AsyncNotifier<List<FamilyMember>> {
  ProfileRepository get _repo => ref.read(profileRepositoryProvider);

  @override
  Future<List<FamilyMember>> build() => _repo.family();

  /// Qo'shadi va ro'yxatni qayta o'qiydi. [phone] — `+998XXXXXXXXX`.
  Future<void> add({required String name, required String phone, String? relation}) async {
    await _repo.addFamily(name: name, phone: phone, relation: relation);
    if (ref.mounted) ref.invalidateSelf();
  }

  /// Tarifdan foydalanish ruxsati. 402 — egasida faol tarif yo'q ([ApiError] tashlanadi).
  Future<void> setShared(String id, bool shared) async {
    await _repo.setFamilyAccess(id, shared);
    if (!ref.mounted) return;
    final list = state.value;
    if (list == null) return ref.invalidateSelf();
    state = AsyncData([
      for (final m in list)
        m.id == id
            ? FamilyMember(id: m.id, name: m.name, phone: m.phone, relation: m.relation, sharedAccess: shared)
            : m,
    ]);
  }

  Future<void> remove(String id) async {
    await _repo.deleteFamily(id);
    if (!ref.mounted) return;
    final list = state.value;
    if (list == null) return ref.invalidateSelf();
    state = AsyncData([for (final m in list) if (m.id != id) m]);
  }
}

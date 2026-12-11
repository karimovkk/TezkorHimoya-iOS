import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/features/seller/data/org/models/org_member.dart';
import 'package:tezkor_himoya_app/features/seller/logic/org/org_providers.dart';

/// Menga kelgan tashkilot takliflari (2026-12-06, backend `dc210de`: a'zo endi o'zi qabul qiladi; push yo'q —
/// bosh sahifa ochilganda va tortib yangilashda o'qiladi). O'qilmasa — bo'sh (karta chizilmaydi, xato ko'rsatilmaydi:
/// bu ixtiyoriy eslatma).
final orgInvitationsProvider = AsyncNotifierProvider.autoDispose<OrgInvitationsController, List<OrgMember>>(
  OrgInvitationsController.new,
);

class OrgInvitationsController extends AsyncNotifier<List<OrgMember>> {
  @override
  Future<List<OrgMember>> build() async {
    try {
      return await ref.read(orgRepositoryProvider).invitations();
    } on ApiError {
      return const [];
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Javob: o'tsa taklif ro'yxatdan chiqadi. 404/409 (taklif yo'q yoki holati o'zgargan) — ro'yxat qayta o'qiladi va
  /// xato chaqiruvchiga (qisqa xabar); boshqa xato — ro'yxat o'zgarmaydi.
  Future<void> answer(OrgMember m, {required bool accept}) async {
    try {
      await ref.read(orgRepositoryProvider).answerInvitation(m, accept: accept);
    } on ApiError catch (e) {
      if (e.status == 404 || e.status == 409) await _reload();
      rethrow;
    }
    if (!ref.mounted) return;
    final now = state.value ?? const <OrgMember>[];
    state = AsyncData([
      for (final x in now)
        if (x.organizationId != m.organizationId) x,
    ]);
  }

  Future<void> _reload() async {
    if (!ref.mounted) return;
    try {
      state = AsyncData(await ref.read(orgRepositoryProvider).invitations());
    } on ApiError {
      // Eski ro'yxat qoladi.
    }
  }
}

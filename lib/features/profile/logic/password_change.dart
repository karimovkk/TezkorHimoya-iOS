import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/step_up_challenge.dart';
import 'package:tezkor_himoya_app/features/profile/data/profile_repository.dart';

/// Parolni o'zgartirish va qo'shimcha tasdiq (2026-12-03 MD §1.6). Backend bergan yangi access tokenlar shu
/// yerda saqlanadi ([ApiClient.adoptAccessToken]) — eski token ishlamay qoladi.
final passwordChangeProvider = Provider.autoDispose<PasswordChange>(
  (ref) => PasswordChange(ref.watch(profileRepositoryProvider), ref.watch(apiClientProvider)),
);

class PasswordChange {
  const PasswordChange(this._repo, this._api);

  final ProfileRepository _repo;
  final ApiClient _api;

  /// `POST /auth/password/change`. 428 `step_up_required` — avval [startStepUp] / [verifyStepUp].
  /// Natija — chiqarilgan boshqa qurilmalar soni.
  Future<int> change({required String current, required String next, required bool signOutOthers}) async {
    final r = await _repo.changePassword(current: current, next: next, signOutOthers: signOutOthers);
    final token = r.token;
    if (token != null && token.isNotEmpty) await _api.adoptAccessToken(token);
    return r.signedOut;
  }

  Future<StepUpChallenge> startStepUp() => _repo.stepUpStart();

  /// Kod to'g'ri bo'lsa — yangi token saqlanadi (tasdiq 15 daqiqa shu tokenda).
  Future<void> verifyStepUp(String verificationId, String code) async {
    final token = await _repo.stepUpVerify(verificationId, code);
    if (token != null && token.isNotEmpty) await _api.adoptAccessToken(token);
  }
}

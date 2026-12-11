import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/step_up_challenge.dart';
import 'package:tezkor_himoya_app/features/profile/data/profile_repository.dart';

/// Qo'shimcha tasdiq (2026-12-05 xavfsizlik relizi; parolda — 2026-12-03 §1.6): `POST /auth/step-up/start` kod
/// yuboradi (Authenticator ulangan bo'lsa — yubormaydi, ilovadagi kod so'raladi), `…/verify` to'g'ri kodga yangi
/// access token beradi — muhim amallar 15 daqiqa shu token bilan o'tadi ([ApiClient.adoptAccessToken]).
final stepUpProvider = Provider.autoDispose<StepUp>(
  (ref) => StepUp(ref.watch(profileRepositoryProvider), ref.watch(apiClientProvider)),
);

class StepUp {
  const StepUp(this._repo, this._api);

  final ProfileRepository _repo;
  final ApiClient _api;

  Future<StepUpChallenge> start() => _repo.stepUpStart();

  /// Kod to'g'ri bo'lsa — yangi token saqlanadi. Noto'g'ri yoki eskirgan kod — [ApiError]
  /// (`step_up_code_invalid`, `step_up_expired`, `step_up_not_found`).
  Future<void> verify(String verificationId, String code) async {
    final token = await _repo.stepUpVerify(verificationId, code);
    if (token != null && token.isNotEmpty) await _api.adoptAccessToken(token);
  }
}

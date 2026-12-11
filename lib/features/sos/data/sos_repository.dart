import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/network/paged.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

import 'models/sos_category.dart';
import 'models/sos_plan_access.dart';
import 'models/sos_request.dart';
import 'sos_api.dart';

final sosRepositoryProvider = Provider<SosRepository>((ref) => SosRepository(SosApi(ref.watch(apiClientProvider))));

/// Shoshilinch yordam: so'rov → model.
class SosRepository {
  SosRepository(this._api);

  final SosApi _api;

  /// Navbatchi advokatga so'rov. Tur tanlanmagan (yoki noma'lum) bo'lsa —
  /// `other`; matn trim qilinadi (bo'sh bo'lishi mumkin). Telefon
  /// yuborilmaydi (web sahifasi ham yubormaydi).
  Future<SosRequest> create({required String category, required String description}) async {
    final raw = await _api.create({'category': SosCategory.orOther(category), 'description': description.trim()});
    return SosRequest.fromJson(dict(raw));
  }

  /// Murojaatlarim (`GET /sos/me`, yangisi birinchi). Eski backendda yo'l
  /// yo'q (404/405) — bo'sh ro'yxat.
  Future<Page<SosRequest>> mine({int limit = 20, int offset = 0}) async {
    try {
      return Page.from(
        await _api.mine(limit: limit, offset: offset),
        SosRequest.fromJson,
        offset: offset,
        limit: limit,
      );
    } on ApiError catch (e) {
      if (e.isRouteMissing) return const Page.empty();
      rethrow;
    }
  }

  /// Bitta murojaat (`GET /sos/{id}`).
  Future<SosRequest> detail(String id) async => SosRequest.fromJson(dict(await _api.detail(id)));

  /// Murojaatni bekor qiladi va yangilangan yozuvni qaytaradi (javobda yozuv
  /// bo'lmasa — qayta o'qiladi).
  Future<SosRequest> cancel(String id) async {
    final body = dict(await _api.cancel(id));
    final nested = dict(pick(body, const ['sos', 'item', 'data']));
    final r = SosRequest.fromJson(nested.isNotEmpty ? nested : body);
    if (r.id == id && strOrNull(nested.isNotEmpty ? nested['status'] : body['status']) != null) return r;
    return detail(id);
  }

  /// 409 `sos_not_cancellable` — murojaat yakunlangan.
  static bool isNotCancellable(Object? e) => e is ApiError && e.status == 409;

  /// 403 `sos_status_forbidden` — bu holatga o'tkazib bo'lmaydi.
  static bool isForbidden(Object? e) => e is ApiError && e.status == 403;

  /// "Shaxsiy advokat" tarifi bormi ([SosPlanAccess.resolve]). Avval profil
  /// (joriy obuna); obuna bo'lmasa — shu bilan tugaydi, obunada tarif slug'i
  /// bo'lmasa — ochiq tariflar katalogi ham o'qiladi.
  ///
  /// Tarmoq va server xatosi — "Qayta urinish" bilan ko'rsatiladi. Profilni
  /// boshqa sabab bilan o'qib bo'lmasa — obuna yo'q (web kabi); katalog
  /// o'qilmasa — tarif nomi bo'yicha.
  Future<SosPlanAccess> planAccess({DateTime? now}) async {
    Object? profile;
    try {
      profile = await _api.clientMe();
    } on ApiError catch (e) {
      if (e.isNetwork || e.isServerError) rethrow;
    }
    final at = now ?? DateTime.now();
    if (!SosPlanAccess.needsCatalog(profile)) return SosPlanAccess.resolve(profile: profile, now: at);
    Object? plans;
    try {
      plans = await _api.plans();
    } on ApiError catch (e) {
      if (e.isNetwork || e.isServerError) rethrow;
    }
    return SosPlanAccess.resolve(profile: profile, plans: plans, now: at);
  }
}

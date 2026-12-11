import 'package:tezkor_himoya_app/core/network/api_client.dart';

/// «Natijalarim» yig'masi (backend `4f880c1`, 2026-12-02).
class SellerStatsApi {
  const SellerStatsApi(this._api);

  final ApiClient _api;

  /// `GET /marketplace/me/stats?weeks=N` — [weeks] 1–26 (boshqasi — 422).
  Future<dynamic> myStats({required int weeks}) => _api.get('/marketplace/me/stats', query: {'weeks': weeks});
}

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/seller_stats_report.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/seller_stats_api.dart';

/// «Natijalarim» yig'masi.
class SellerStatsRepository {
  const SellerStatsRepository(this._api);

  final SellerStatsApi _api;

  /// Yig'ma; null — yo'l yo'q (eski backend: 404/405) yoki backend hisobni hali sotuvchi deb bilmaydi (403
  /// `seller_role_required` / `seller_limited_access`): ilova buyurtmalardan o'zi yig'adi (backend MD: "your
  /// fallback to the old path on 404/405 is fine").
  Future<SellerStatsReport?> myStats({required int weeks}) async {
    try {
      return SellerStatsReport.fromJson(await _api.myStats(weeks: weeks));
    } on ApiError catch (e) {
      if (e.status == 404 || e.status == 405 || e.status == 403) return null;
      rethrow;
    }
  }
}

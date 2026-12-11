import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Mijozning marketplace buyurtmasidan "allaqachon sotib olingan" belgisi
/// uchun kerakli qism (`GET /marketplace/me/orders?role_view=client`).
///
/// Ochiq buyurtma (yakunlanmagan va bekor qilinmagan) shu xizmatni qayta
/// sotib olishni to'xtatadi; backend ham 409 `marketplace_order_already_active`
/// qaytaradi.
///
/// Web: `law/lib/useBoughtServices.ts`, `marketplace.ts` → `normMarketOrder`, `marketPhaseOf`.
class ClientOrderRef {
  const ClientOrderRef({
    required this.id,
    required this.workId,
    required this.status,
    required this.serviceId,
    required this.packageId,
  });

  final String id;
  final String workId;
  final String status;
  final String serviceId;
  final String packageId;

  static const _done = {'completed', 'rated', 'done', 'closed'};
  static const _stopped = {'cancelled', 'canceled', 'declined', 'rejected', 'lost', 'refunded', 'refund_pending'};

  /// To'lov kutilmoqda, to'langan, ishda yoki ko'rib chiqilmoqda.
  bool get isOpen => !_done.contains(status) && !_stopped.contains(status);

  /// Xizmat (yoki paket) kaliti.
  String get key => serviceId.isNotEmpty ? serviceId : packageId;

  factory ClientOrderRef.fromJson(Map<String, dynamic> j) {
    final details = dict(j['details']);
    final pkg = dict(j['package'] ?? j['package_snapshot'] ?? details['package_snapshot'] ?? details['package']);
    return ClientOrderRef(
      id: str(j['id'] ?? j['order_id']),
      workId: str(j['work_id']),
      status: str(j['status']).toLowerCase(),
      serviceId: str(j['service_id'] ?? details['service_id']),
      packageId: str(j['package_id'] ?? details['package_id'] ?? pkg['id']),
    );
  }

  /// Ro'yxat (massiv yoki `{items}`) → xizmat kaliti → birinchi ochiq buyurtma.
  static Map<String, ClientOrderRef> openByService(Object? body) {
    final rows = body is List ? body : listOf(dict(body)['items']);
    final out = <String, ClientOrderRef>{};
    for (final o in mapList(rows, ClientOrderRef.fromJson)) {
      if (o.id.isEmpty || !o.isOpen || o.key.isEmpty) continue;
      out.putIfAbsent(o.key, () => o);
    }
    return out;
  }
}

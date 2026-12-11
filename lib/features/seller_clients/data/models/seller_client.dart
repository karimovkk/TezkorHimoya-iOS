import 'package:flutter/foundation.dart' show immutable, listEquals;

import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/utils/person_name.dart';

import 'package:tezkor_himoya_app/features/seller_clients/data/models/client_phone_gate.dart';

/// Advokat/yuristning mijozi — `GET /lawyers/me/clients` qatori (Tezkor
/// Himoya buyurtmalaridan yig'ilgan va o'zi qo'shgan mijozlar bitta bazada).
///
/// Web: `getLawyerClients` (`law/lib/services/backend.ts`).
@immutable
class SellerClient {
  const SellerClient({
    required this.id,
    required this.name,
    this.phone = '',
    this.casesCount = 0,
    this.ordersCount = 0,
    this.activeCaseIds = const [],
    this.lastActiveAt,
    this.createdAt,
    this.gate = const ClientPhoneGate(visible: null, reason: ''),
    this.manualFlag,
    this.publicId = '',
    this.userId = '',
  });

  final String id;

  /// Ism (oxiridagi ID bo'lagisiz); bo'sh bo'lishi mumkin.
  final String name;

  /// Backend ruxsat bergan raqam (yashirin bo'lsa — ''). Ekranda to'liq
  /// (`displayPhone`, 2026-12-03 egasi qarori).
  final String phone;
  final int casesCount;
  final int ordersCount;
  final List<String> activeCaseIds;

  final DateTime? lastActiveAt;

  /// Bazaga qo'shilgan vaqt (`created_at`) — faolligi yo'q yangi mijoz ham tartibda tepada turadi.
  final DateTime? createdAt;
  final ClientPhoneGate gate;

  /// Server aytgan bo'lsa: `true` — qo'lda qo'shilgan (o'z bazasi), `false` —
  /// platforma mijozi; null — aytmagan.
  final bool? manualFlag;

  /// Tezkor Himoya ID'si (`lexgo_id` / `public_id`); '' — server bermagan.
  final String publicId;

  /// Mijozning barqaror foydalanuvchi id'si (bir odam bir necha marta buyurtma bersa ham bitta); '' — yo'q.
  final String userId;

  /// Qo'lda qo'shilgan mijoz. Server aytmasa — web kabi: buyurtmasi yo'q.
  bool get manual => manualFlag ?? ordersCount == 0;

  /// Faol ishi bor.
  bool get active => activeCaseIds.isNotEmpty;

  factory SellerClient.fromJson(Map<String, dynamic> j) {
    final inner = dict(j['client']);
    final gate = ClientPhoneGate.of([j, inner], [j]);
    final type = str(pick(j, const ['type', 'client_type', 'source']) ?? inner['type']).trim().toLowerCase();
    final bool? manual = switch (type) {
      'manual' => true,
      'user' || 'platform' || 'marketplace' => false,
      _ => j.containsKey('is_manual') ? boolOf(j['is_manual']) : null,
    };
    return SellerClient(
      id: str(pick(j, const ['id', 'client_id', 'user_id', 'client_user_id']) ?? inner['id']).trim(),
      name: personName(
        str(pick(j, const ['name', 'full_name', 'client_name']) ?? pick(inner, const ['name', 'full_name'])),
      ),
      phone: gate.phoneOf([j['phone'], inner['phone']]),
      casesCount: intOf(pick(j, const ['cases_count', 'case_count'])),
      ordersCount: intOf(pick(j, const ['orders_count', 'order_count'])),
      activeCaseIds: strList(j['active_case_ids']),
      lastActiveAt: dateOf(pick(j, const ['last_active_at', 'last_activity_at'])),
      createdAt: dateOf(pick(j, const ['created_at', 'createdAt']) ?? inner['created_at']),
      gate: gate,
      manualFlag: manual,
      publicId: str(
        pick(j, const ['lexgo_id', 'public_id', 'client_lexgo_id']) ?? pick(inner, const ['lexgo_id', 'public_id']),
      ).trim(),
      userId: str(
        pick(j, const ['client_user_id', 'user_id', 'counterpart_user_id']) ?? pick(inner, const ['user_id', 'id']),
      ).trim(),
    );
  }

  String get mergeKey {
    if (userId.isNotEmpty) return 'u:$userId';
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 9) return 'p:$manual:${digits.substring(digits.length - 9)}';
    return 'i:$id';
  }

  SellerClient mergedWith(SellerClient o) {
    DateTime? later(DateTime? a, DateTime? b) => a == null ? b : (b == null ? a : (b.isAfter(a) ? b : a));
    DateTime? earlier(DateTime? a, DateTime? b) => a == null ? b : (b == null ? a : (b.isBefore(a) ? b : a));
    return SellerClient(
      id: id,
      name: name.length >= o.name.length ? name : o.name,
      phone: phone.isNotEmpty ? phone : o.phone,
      casesCount: casesCount + o.casesCount,
      ordersCount: ordersCount + o.ordersCount,
      activeCaseIds: {...activeCaseIds, ...o.activeCaseIds}.toList(),
      lastActiveAt: later(lastActiveAt, o.lastActiveAt),
      createdAt: earlier(createdAt, o.createdAt),
      gate: phone.isNotEmpty || o.phone.isEmpty ? gate : o.gate,
      manualFlag: manualFlag == false || o.manualFlag == false ? false : (manualFlag ?? o.manualFlag),
      publicId: publicId.isNotEmpty ? publicId : o.publicId,
      userId: userId.isNotEmpty ? userId : o.userId,
    );
  }

  /// Ro'yxat (`items`, `data`, `clients` yoki to'g'ridan-to'g'ri massiv);
  /// id siz qatorlar tashlanadi, takrorlanganlari bir marta.
  static List<SellerClient> listFromBody(Object? body) {
    final ids = <String>{};
    final merged = <String, SellerClient>{};
    for (final c in mapList(listFrom(body, const ['items', 'data', 'clients']), SellerClient.fromJson)) {
      if (c.id.isEmpty || !ids.add(c.id)) continue;
      final key = c.mergeKey;
      final prev = merged[key];
      merged[key] = prev == null ? c : prev.mergedWith(c);
    }
    return merged.values.toList();
  }

  @override
  bool operator ==(Object other) =>
      other is SellerClient &&
      other.id == id &&
      other.name == name &&
      other.phone == phone &&
      other.casesCount == casesCount &&
      other.ordersCount == ordersCount &&
      listEquals(other.activeCaseIds, activeCaseIds) &&
      other.lastActiveAt == lastActiveAt &&
      other.createdAt == createdAt &&
      other.gate == gate &&
      other.manualFlag == manualFlag &&
      other.publicId == publicId &&
      other.userId == userId;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    phone,
    casesCount,
    ordersCount,
    Object.hashAll(activeCaseIds),
    lastActiveAt,
    gate,
    manualFlag,
    publicId,
    userId,
  );
}

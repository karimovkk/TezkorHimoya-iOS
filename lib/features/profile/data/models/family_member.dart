import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Oila a'zosi: `GET /clients/me/family-members` elementi.
///
/// Web: `normFamily` (`law/lib/services/backend.ts`).
class FamilyMember {
  const FamilyMember({
    required this.id,
    required this.name,
    required this.phone,
    required this.relation,
    required this.sharedAccess,
  });

  final String id;
  final String name;

  /// Boshqa odamning raqami — ekranda yashirilgan ko'rinishda ko'rsatiladi.
  final String phone;
  final String relation;

  /// true — egasining faol tarifidan foydalana oladi.
  final bool sharedAccess;

  factory FamilyMember.fromJson(Map<String, dynamic> j) => FamilyMember(
        id: str(j['id']),
        name: str(j['name']).trim(),
        phone: str(j['phone']).trim(),
        relation: str(j['relation']).trim(),
        sharedAccess: boolOf(j['shared_access'] ?? j['can_use_plan']),
      );
}

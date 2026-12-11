import 'package:tezkor_himoya_app/core/network/json_read.dart';

import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_group.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_service.dart';

/// Tezkor advokat katalogi: `GET /urgent-advokat/catalog`.
///
/// Web: `getUrgentCatalog` (`lib/services/backend.ts`). Standartlar:
/// uchrashuv 30 daqiqa, bir martalik bepul uzaytirish 3 daqiqa.
class UrgentCatalog {
  const UrgentCatalog({
    required this.title,
    required this.meetingDefaultMinutes,
    required this.freeExtensionOnceMinutes,
    required this.paidExtensionPricePerMinute,
    required this.services,
    required this.groups,
    this.directionRequired = false,
    this.directionUnknownKey = 'bilmayman',
  });

  /// So'rovda `direction_path` majburiy (`direction_required`; backend `ea4f3b9` dan). Eski katalogda yo'q — forma
  /// daraxt o'qilsa baribir yo'nalish so'raydi.
  final bool directionRequired;

  /// "Bilmayman" kaliti (`direction_unknown_key`).
  final String directionUnknownKey;

  final String title;
  final int meetingDefaultMinutes;
  final int freeExtensionOnceMinutes;

  /// Pullik uzaytirish narxi, so'm / daqiqa.
  final int paidExtensionPricePerMinute;
  final List<UrgentService> services;
  final List<UrgentGroup> groups;

  UrgentService? service(String key) {
    for (final s in services) {
      if (s.key == key) return s;
    }
    return null;
  }

  factory UrgentCatalog.fromJson(Object? body) {
    final j = dict(body);
    return UrgentCatalog(
      title: str(j['title']).trim(),
      meetingDefaultMinutes: intOf(j['meeting_default_minutes'], 30),
      freeExtensionOnceMinutes: intOf(j['free_extension_once_minutes'], 3),
      paidExtensionPricePerMinute: intOf(j['paid_extension_price_per_minute']),
      services: mapList(
        listFrom(body, const ['services', 'items', 'data']),
        UrgentService.fromJson,
      ).where((s) => s.key.isNotEmpty).toList(),
      groups: mapList(j['groups'], UrgentGroup.fromJson).where((g) => g.isValid).toList(),
      directionRequired: boolOf(j['direction_required']),
      directionUnknownKey: str(j['direction_unknown_key']).trim().isEmpty
          ? 'bilmayman'
          : str(j['direction_unknown_key']).trim(),
    );
  }
}

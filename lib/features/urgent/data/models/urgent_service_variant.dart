import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Xizmatning kanal varianti (`variants[]`): `video` yoki `chat`.
///
/// Web: `normUrgentService` → `variants` (`lib/services/backend.ts`).
class UrgentServiceVariant {
  const UrgentServiceVariant({
    this.key = '',
    required this.channel,
    required this.price,
    required this.pricePerLawyer,
    required this.meetingMinutes,
  });

  /// O'z `service_kind` i bo'lgan variant (YTH: `ytx_variants[].key` — audio, video, chat alohida xizmat va narx);
  /// oddiy `variants[]` da bo'sh.
  final String key;

  /// `video` | `chat` | `audio`.
  final String channel;

  /// Narx, butun so'm.
  final int price;

  /// Advokatlar guruhi uchun: bitta advokat narxi (0 — yo'q).
  final int pricePerLawyer;

  /// Uchrashuv davomiyligi, daqiqa (chat uchun 0).
  final int meetingMinutes;

  factory UrgentServiceVariant.fromJson(Map<String, dynamic> j) => UrgentServiceVariant(
    key: str(j['key']).trim(),
    channel: str(j['channel']).trim(),
    price: intOf(j['price']),
    pricePerLawyer: intOf(j['price_per_lawyer']),
    meetingMinutes: intOf(j['meeting_minutes']),
  );
}

import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_kinds.dart';

/// `need` kamida shuncha belgi (trim qilingan).
const urgentNeedMinLength = 10;

/// Yangi so'rov: `POST /urgent-advokat/requests` tanasi.
///
/// Qoidalar (report urgent-5, urgent-10, urgent-11):
/// - `files` va `voice_messages` har doim bo'sh massiv (mijoz uchun yuklash yo'li yo'q).
/// - `direction_path` — yo'nalishlar daraxtidagi kalitlar, ildizdan bargacha (MD 2026-12-06 §17.2; backend
///   tanlangan nomlarni `directions` ga o'zi qo'shadi — eski `directions` yuborilmaydi). Bo'sh — yuborilmaydi.
/// - `lawyer_count` faqat `second_opinion_group` uchun.
/// - `region` yuborilmaydi (web ham yubormaydi).
class UrgentDraft {
  const UrgentDraft({
    required this.serviceKind,
    required this.channel,
    required this.need,
    this.directionPath = const [],
    this.lawyerCount,
  });

  final String serviceKind;
  final String channel;
  final String need;
  final List<String> directionPath;
  final int? lawyerCount;

  Map<String, dynamic> toBody() {
    final body = <String, dynamic>{
      'service_kind': serviceKind,
      'channel': channel,
      'need': need.trim(),
      'files': <Map<String, dynamic>>[],
      'voice_messages': <Map<String, dynamic>>[],
    };
    if (directionPath.isNotEmpty) body['direction_path'] = directionPath;
    final count = lawyerCount;
    if (serviceKind == UrgentKinds.secondGroup && count != null && count > 0) body['lawyer_count'] = count;
    return body;
  }
}

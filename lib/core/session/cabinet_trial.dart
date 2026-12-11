import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Tasdiqlangan advokat/yuristning 30 kunlik bepul davri (MD 2026-11-26 §6): kabinetdagi
/// `trial {active, starts_at, ends_at, plan_id, kind, duration_days}`. Server hal qiladi — telefon
/// soati davrni uzaytirmaydi; ilova faqat qolgan vaqtni `ends_at` dan ko'rsatadi.
class CabinetTrial {
  const CabinetTrial({required this.active, this.endsAt, this.kind = '', this.durationDays = 0});

  final bool active;
  final DateTime? endsAt;
  final String kind;
  final int durationDays;

  /// `trial` kelmadi yoki obyekt emas — null (eski backend: hech narsa ko'rsatilmaydi).
  static CabinetTrial? tryParse(Object? v) {
    if (v is! Map) return null;
    final j = dict(v);
    return CabinetTrial(
      active: j['active'] == true,
      endsAt: dateOf(j['ends_at']),
      kind: str(j['kind']).trim(),
      durationDays: intOf(j['duration_days']),
    );
  }

  /// Hozir davom etyaptimi: server "faol" desa va tugash vaqti o'tmagan bo'lsa.
  bool runningAt(DateTime now) {
    final end = endsAt;
    return active && (end == null || end.isAfter(now));
  }

  /// Qolgan to'liq kunlar (yuqoriga yaxlitlab; 0 — bugun tugaydi). [endsAt] yo'q — null.
  int? daysLeftAt(DateTime now) {
    final end = endsAt;
    if (end == null) return null;
    final left = end.difference(now);
    if (left <= Duration.zero) return 0;
    if (left < const Duration(days: 1)) return 0;
    return (left.inMinutes / Duration.minutesPerDay).ceil();
  }
}

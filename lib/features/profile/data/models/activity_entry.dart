import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Hisob jurnali yozuvi: `GET /users/me/activity` (harakatlar) yoki `GET /auth/login-history` /
/// `GET /auth/security-events` (kirish tarixi) elementi (web `normActivity`; 2026-12-01 MD §3–4). IP —
/// foydalanuvchining o'z yozuvi (faqat egasiga ko'rinadi, endpoint `me`), ikkinchi darajali ma'lumot.
class ActivityEntry {
  const ActivityEntry({
    required this.id,
    required this.action,
    this.detail = '',
    this.title = '',
    this.titleUz = '',
    this.descriptionUz = '',
    this.ip = '',
    this.device = '',
    this.status = '',
    this.authMethod = '',
    this.section = '',
    this.outcome = '',
    this.changes = const [],
    this.createdAt,
  });

  final String id;

  /// Hodisa nomi (`action` | `type` | `event`), masalan `login`, `login_failed`, `personal_update`.
  final String action;

  /// Izoh (`detail` | `description` | `message` | matnli `details`).
  final String detail;

  /// Backendning o'qiladigan sarlavhasi (`title`, o'zbekcha) — masalan "Kirish amalga oshmadi".
  final String title;

  /// Backendning o'zbekcha sarlavhasi va izohi (bo'lsa).
  final String titleUz;
  final String descriptionUz;
  final String ip;

  /// Qurilma (`device_name` | `device` | `device_label` | `user_agent`) — bo'lsa.
  final String device;

  /// Kirish holati (`success` / `failed`).
  final String status;

  /// Kirish usuli (`authentication_method`: `password`, `otp`, `two_factor`, `telegram` …).
  final String authMethod;

  /// Harakat qayerda bo'lgan ("Kasbiy profil") — foydalanuvchiga ko'rinadigan joy.
  final String section;

  /// Harakat natijasi (`success` / `failure`).
  final String outcome;

  /// O'zgargan maydonlar (avval → keyin).
  final List<ActivityChange> changes;
  final DateTime? createdAt;

  /// Muvaffaqiyatsiz kirish yoki harakat (qizil).
  bool get failed {
    final s = status.toLowerCase();
    final o = outcome.toLowerCase();
    return s == 'failed' ||
        s == 'failure' ||
        s == 'muvaffaqiyatsiz' ||
        o == 'failed' ||
        o == 'failure' ||
        action == 'login_failed';
  }

  /// Ogohlantirish (2026-12-03 MD §2: `ogohlantirish` / eski `warning`) — masalan, shubhali urinish.
  bool get warning {
    final s = status.toLowerCase();
    return s == 'ogohlantirish' || s == 'warning';
  }

  factory ActivityEntry.fromJson(Map<String, dynamic> d) {
    final details = d['details'];
    final meta = dict(d['meta']);
    // 2026-12-03 (`/auth/security-log`): `device` — obyekt `{name, type_label}`; eskisida — matn.
    final dev = d['device'];
    final devName = dev is Map
        ? [str(dev['name']).trim(), str(dev['type_label']).trim()].where((s) => s.isNotEmpty).join(' · ')
        : null;
    return ActivityEntry(
      id: str(d['id']),
      action: str(d['action'] ?? d['type'] ?? d['event']).trim(),
      detail: str(d['detail'] ?? d['description'] ?? d['message'] ?? (details is String ? details : null)).trim(),
      title: str(d['title']).trim(),
      titleUz: str(d['title_uz']).trim(),
      descriptionUz: str(d['description_uz']).trim(),
      ip: str(d['ip'] ?? d['ip_address'] ?? meta['ip']).trim(),
      device: str(
        d['device_name'] ??
            devName ??
            d['device'] ??
            d['device_label'] ??
            d['user_agent'] ??
            meta['device'] ??
            meta['user_agent'],
      ).trim(),
      status: str(d['status']).trim(),
      authMethod: str(d['authentication_method'] ?? d['auth_method']).trim(),
      // 2026-12-03 MD §4.4: `section` endi kalit (`buyurtmalar`), nomi — `section_label`.
      section: str(d['section_label'] ?? d['section']).trim(),
      outcome: str(d['outcome']).trim(),
      changes: [
        for (final c in listOf(d['changes']))
          if (c is Map) ActivityChange.fromJson(dict(c)),
      ],
      createdAt: dateOf(d['created_at'] ?? d['createdAt'] ?? d['timestamp']),
    );
  }

  /// Ro'yxat `items` | `data` | `logs` | `events` ichida yoki o'zi massiv.
  static List<ActivityEntry> listFromBody(Object? body) =>
      mapList(listFrom(body, const ['items', 'data', 'logs', 'events']), ActivityEntry.fromJson);
}

/// Bitta o'zgargan maydon: `{field, label, before, after}`. Qiymatlar — satr, son, mantiqiy, ro'yxat yoki null;
/// ekranda faqat oddiy matn sifatida (HTML yoki xom JSON emas — [plain]).
class ActivityChange {
  const ActivityChange({required this.field, required this.label, required this.before, required this.after});

  final String field;
  final String label;
  final Object? before;
  final Object? after;

  factory ActivityChange.fromJson(Map<String, dynamic> j) => ActivityChange(
    field: str(j['field']).trim(),
    label: str(j['label']).trim(),
    before: j['before'],
    after: j['after'],
  );

  /// Qiymat → oddiy matn: null/bo'sh — [empty], mantiqiy — [yes]/[no], ro'yxat — vergul bilan, lug'at —
  /// "kalit: qiymat" bo'laklari; teglar (`<…>`) olib tashlanadi.
  static String plain(Object? v, {required String empty, required String yes, required String no}) {
    String one(Object? x) {
      if (x == null) return '';
      if (x is bool) return x ? yes : no;
      if (x is num) return x == x.roundToDouble() ? x.toInt().toString() : x.toString();
      if (x is List) return x.map(one).where((s) => s.isNotEmpty).join(', ');
      if (x is Map) {
        return x.entries.map((e) => '${e.key}: ${one(e.value)}').join(', ');
      }
      return x.toString().replaceAll(RegExp(r'<[^>]*>'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
    }

    final s = one(v);
    return s.isEmpty ? empty : s;
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/activity_entry.dart';
import 'package:tezkor_himoya_app/features/profile/data/profile_repository.dart';

/// Kirish tarixi (`GET /auth/login-history`, eski backendda `GET /auth/security-events`; 2026-12-01 MD §3):
/// muvaffaqiyatli va muvaffaqiyatsiz kirishlar, qurilma va usul. Faqat egasiga; IP almashgani "shubhali" emas.
final securityEventsProvider = FutureProvider.autoDispose<List<ActivityEntry>>(
  (ref) => ref.read(profileRepositoryProvider).securityEvents(),
);

/// Hisob faolligi (`GET /users/me/activity?limit=200`; 2026-12-01 MD §4): o'z harakatlarim jurnali — bo'lim,
/// harakat va o'zgargan maydonlar.
final accountActivityProvider = FutureProvider.autoDispose<List<ActivityEntry>>(
  (ref) => ref.read(profileRepositoryProvider).myActivity(),
);

/// Jurnal guruhlari (web `GROUPS`): filtr kapsulalari tartibida.
enum ActivityGroup { all, auth, orders, documents, profile, other }

// "file" so'zi "profile" ichida mos kelmasin (web izohi: profile_updated hujjatlarga tushib qolardi).
final _groupRules = <ActivityGroup, RegExp>{
  ActivityGroup.auth: RegExp('login|logout|session|2fa|two_factor|password|otp|telegram', caseSensitive: false),
  ActivityGroup.orders: RegExp('order|milestone|payment|refund|contract|case', caseSensitive: false),
  ActivityGroup.documents: RegExp('document|(^|[^o])file|template|download|upload', caseSensitive: false),
  ActivityGroup.profile: RegExp(
    'profile|personal|lawyer|consent|verification|settings|notification',
    caseSensitive: false,
  ),
};

/// Hodisa nomi qaysi guruhga tegishli (birinchi mos qoida; hech biri — "boshqa").
ActivityGroup activityGroupOf(String action) {
  for (final e in _groupRules.entries) {
    if (e.value.hasMatch(action)) return e.key;
  }
  return ActivityGroup.other;
}

/// Jurnal filtri: guruh va qidiruv so'rovi (sahifa ochiq ekan).
class ActivityFilter {
  const ActivityFilter({this.group = ActivityGroup.all, this.query = ''});

  final ActivityGroup group;
  final String query;

  bool get searching => query.trim().isNotEmpty;
}

final activityFilterProvider = NotifierProvider.autoDispose<ActivityFilterController, ActivityFilter>(
  ActivityFilterController.new,
);

class ActivityFilterController extends Notifier<ActivityFilter> {
  @override
  ActivityFilter build() => const ActivityFilter();

  void setGroup(ActivityGroup group) => state = ActivityFilter(group: group, query: state.query);

  void setQuery(String query) {
    if (query != state.query) state = ActivityFilter(group: state.group, query: query);
  }

  void clear() => state = const ActivityFilter();
}

/// Qidiruvga mos yozuvlar (web `found`): hodisa nomi, ekrandagi nom
/// ([labelOf]), izoh, backendning o'zbekcha matnlari va IP bo'yicha; so'rov
/// bo'laklari hammasi bo'lishi kerak (katta-kichik harf farqsiz).
List<ActivityEntry> searchActivity(List<ActivityEntry> all, String query, String Function(ActivityEntry) labelOf) {
  final words = _norm(query).split(' ').where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return all;
  return [
    for (final a in all)
      if (_matches(
        _norm([a.action, labelOf(a), a.detail, a.titleUz, a.descriptionUz, a.ip, a.device].join(' ')),
        words,
      ))
        a,
  ];
}

bool _matches(String text, List<String> words) => words.every(text.contains);

String _norm(String s) =>
    s.toLowerCase().replaceAll(RegExp('[\u2018\u2019\u02BB\u02BC`\u00B4]'), "'").replaceAll(RegExp(r'\s+'), ' ').trim();

/// Guruh bo'yicha (all — hammasi).
List<ActivityEntry> groupActivity(List<ActivityEntry> found, ActivityGroup group) => group == ActivityGroup.all
    ? found
    : [
        for (final a in found)
          if (activityGroupOf(a.action) == group) a,
      ];

/// Har guruhdagi yozuvlar soni (qidiruvdan keyingi ro'yxat bo'yicha; web `opts`).
Map<ActivityGroup, int> activityGroupCounts(List<ActivityEntry> found) {
  final counts = {for (final g in ActivityGroup.values) g: 0};
  counts[ActivityGroup.all] = found.length;
  for (final a in found) {
    final g = activityGroupOf(a.action);
    counts[g] = (counts[g] ?? 0) + 1;
  }
  return counts;
}

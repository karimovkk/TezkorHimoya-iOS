import 'package:flutter/foundation.dart' show immutable, listEquals, mapEquals;

import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/rating/rating_criteria.dart';

/// `GET /marketplace/me/rating` — sotuvchining o'z reytingi va u qanday
/// yig'ilgani (web `sellerRatingOf`, `RatingBreakdown`): umumiy baho (yoki
/// "hali baholanmagan"), ro'yxatdagi o'rin bali, har omil bali (0–100) va
/// ulushi, jarimalar va ular tayangan sonlar. Formula va vaznlar —
/// backendniki: ilova hech narsa hisoblamaydi. Tajriba xulosasi tasdiqlangan
/// yillarni ham shu yerdan oladi.
@immutable
class OwnRating {
  const OwnRating({
    required this.rated,
    required this.publicRating,
    required this.rankingScore,
    required this.reviews,
    required this.unratedText,
    required this.completedOrders,
    required this.terminalOrders,
    required this.responseSeconds,
    required this.experienceYears,
    required this.calculatedAt,
    this.components = const [],
    this.weights = const {},
    this.coldStart = false,
    this.penalties,
    this.policyVersion,
    this.policyRevision,
    this.ratingStatus = '',
    this.rulesText = '',
    this.criteria = const [],
    this.cap,
  });

  /// `rating_status != unrated` (holat bo'lmasa — `reviews_count > 0`).
  final bool rated;
  final num? publicRating;

  /// Ro'yxatdagi o'rin bali (`ranking_score`).
  final num? rankingScore;
  final int reviews;

  /// Server bergan "baholanmagan" matni.
  final String unratedText;

  /// Yakunlangan buyurtmalar (`metrics.completed_orders`).
  final int completedOrders;

  /// Yopilgan buyurtmalar — yakunlangan va bekor qilingan
  /// (`metrics.terminal_orders`).
  final int terminalOrders;

  /// O'rtacha javob vaqti, soniyada (`metrics.average_response_seconds`).
  final num? responseSeconds;

  /// `metrics.verified_experience_years` — backend hisoblagan tasdiqlangan yillar.
  final num? experienceYears;
  final DateTime? calculatedAt;

  /// Omillar (`components`): avval ma'lum tartibdagilari ([factorOrder]),
  /// keyin backend qo'shgan boshqalari — kelgan tartibda.
  final List<RatingFactor> components;

  /// Har omilning ulushi, foizda (`weights`; faqat son qiymatlar —
  /// `cold_start_replaces_client_reviews` kabi bayroqlar kirmaydi).
  final Map<String, num> weights;

  /// Yangi sotuvchi: baholar yetarli bo'lmaguncha "Mijoz baholari" ulushi
  /// boshqa omillar bo'yicha hisoblanadi (`weights.cold_start_replaces_client_reviews`).
  final bool coldStart;

  /// Jarimalar (`penalties`); null — backend bermagan (blok ko'rsatilmaydi).
  final RatingPenalties? penalties;

  /// Reyting qoidalari versiyasi (`policy_version`).
  final num? policyVersion;

  /// `policy_revision` va `rating_status` — backend qanday kelsa shunday (MD 2026-11-26 §7).
  final String? policyRevision;
  final String ratingStatus;

  /// Reyting qoidalari tushuntirishi (`rules_text_i18n[lang]`, bo'lmasa `rules_text`; '' — yo'q).
  final String rulesText;

  /// Reyting v4 mezonlari (`criteria`, MD 2026-12-05): tafsilotlar — ish sifati bo'laklari, hujjatlar to'liqligi
  /// va maslahatlar. Eski backendda — bo'sh.
  final List<RatingCriterion> criteria;

  /// Majburiy hujjatlar chegarasi (`cap`); null — backend bermagan.
  final RatingCap? cap;

  /// [key] mezoni (null — yo'q).
  RatingCriterion? criterion(String key) {
    for (final c in criteria) {
      if (c.key == key) return c;
    }
    return null;
  }

  /// Hujjatlar bo'yicha maslahatlar (`criteria.documents.tips`): avval majburiylari.
  List<RatingTip> get tips {
    final all = criterion('documents')?.tips ?? const <RatingTip>[];
    return [...all.where((t) => t.required), ...all.where((t) => !t.required)];
  }

  /// Omillar tartibi (web `COMPONENT_ORDER`).
  static const factorOrder = [
    'client_reviews',
    'completion_rate',
    'acceptance_rate',
    'response_score',
    'verified_experience',
    'verified_achievements',
  ];

  /// [lang] — `breakdown[].label_i18n` va `rules_text_i18n` dan qaysi til olinadi ('' — `uz`).
  factory OwnRating.fromJson(Map<String, dynamic> j, {String lang = ''}) {
    final m = dict(j['metrics']);
    final c = dict(j['components']);
    final w = dict(j['weights']);
    final status = str(j['rating_status']).trim().toLowerCase();
    final keys = [...factorOrder.where(c.containsKey), ...c.keys.where((k) => !factorOrder.contains(k))];
    final p = j['penalties'];
    final code = lang.isEmpty ? 'uz' : lang;
    String inLang(Object? i18n, Object? plain) {
      final v = str(dict(i18n)[code]).trim();
      return v.isNotEmpty ? v : str(plain).trim();
    }

    // MD 2026-11-26 §7: `breakdown[]` — serverning to'liq ro'yxati, tartibi, nomi va ulushi (ilova hisoblamaydi);
    // baholanmagan advokatda qiymat bo'lmasligi mumkin. Bo'lmasa — eski `components` + `weights`.
    final breakdown = [
      for (final b in listOf(j['breakdown']))
        if (str(dict(b)['key']).trim().isNotEmpty) dict(b),
    ];
    return OwnRating(
      rated: status.isNotEmpty ? status != 'unrated' : numOf(j['reviews_count']) > 0,
      publicRating: numOrNull(j['public_rating']),
      rankingScore: numOrNull(j['ranking_score']),
      reviews: intOf(j['reviews_count']),
      unratedText: str(j['unrated_display']).trim(),
      completedOrders: intOf(m['completed_orders']),
      terminalOrders: intOf(m['terminal_orders']),
      responseSeconds: numOrNull(m['average_response_seconds']),
      experienceYears: numOrNull(m['verified_experience_years']),
      calculatedAt: dateOf(j['calculated_at']),
      components: breakdown.isNotEmpty
          ? [
              for (final b in breakdown)
                RatingFactor(
                  key: str(b['key']).trim(),
                  score: (numOrNull(b['value']) ?? 0).clamp(0, 100),
                  hasValue: numOrNull(b['value']) != null,
                  label: inLang(b['label_i18n'], b['label']),
                  score5: numOrNull(b['score']),
                  status: str(b['status']).trim().toLowerCase(),
                ),
            ]
          : [for (final k in keys) RatingFactor(key: k, score: numOf(c[k]).clamp(0, 100))],
      weights: breakdown.isNotEmpty
          ? {
              for (final b in breakdown)
                if (numOrNull(b['weight']) case final num wt when wt.isFinite) str(b['key']).trim(): wt,
            }
          : {
              for (final e in w.entries)
                if (e.value is num && (e.value as num).isFinite) e.key: e.value as num,
            },
      coldStart: w['cold_start_replaces_client_reviews'] == true,
      // v4 da jarimalar eskirgan (`deprecated: true`, ballar 0) — blok chizilmaydi.
      penalties: p is Map && p['deprecated'] != true ? RatingPenalties.fromJson(dict(p)) : null,
      policyVersion: numOrNull(j['policy_version']),
      policyRevision: j['policy_revision'] == null ? null : str(j['policy_revision']).trim(),
      ratingStatus: status,
      rulesText: inLang(j['rules_text_i18n'], j['rules_text']),
      criteria: RatingCriterion.all(j['criteria']),
      cap: RatingCap.of(j['cap']),
    );
  }

  /// Omil ulushi (null — backend bermagan).
  num? weightOf(String key) => weights[key];

  @override
  bool operator ==(Object other) =>
      other is OwnRating &&
      other.rated == rated &&
      other.publicRating == publicRating &&
      other.rankingScore == rankingScore &&
      other.reviews == reviews &&
      other.unratedText == unratedText &&
      other.completedOrders == completedOrders &&
      other.terminalOrders == terminalOrders &&
      other.responseSeconds == responseSeconds &&
      other.experienceYears == experienceYears &&
      other.calculatedAt == calculatedAt &&
      listEquals(other.components, components) &&
      mapEquals(other.weights, weights) &&
      other.coldStart == coldStart &&
      other.penalties == penalties &&
      other.policyVersion == policyVersion &&
      other.policyRevision == policyRevision &&
      other.ratingStatus == ratingStatus &&
      other.rulesText == rulesText &&
      listEquals(other.criteria, criteria) &&
      other.cap == cap;

  @override
  int get hashCode => Object.hash(
    rated,
    publicRating,
    rankingScore,
    reviews,
    unratedText,
    completedOrders,
    terminalOrders,
    responseSeconds,
    experienceYears,
    calculatedAt,
    Object.hashAll(components),
    Object.hashAllUnordered(weights.entries.map((e) => Object.hash(e.key, e.value))),
    coldStart,
    penalties,
    policyVersion,
    Object.hash(policyRevision, ratingStatus, rulesText, Object.hashAll(criteria), cap),
  );
}

/// Reyting omili: kalit (`client_reviews`, …) va bali 0–100. [label] — server nomi (tanlangan tilda;
/// '' — ilova o'z nomini qo'yadi), [hasValue] false — baholanmagan advokatda qiymat yo'q ("—").
@immutable
class RatingFactor {
  const RatingFactor({
    required this.key,
    required this.score,
    this.hasValue = true,
    this.label = '',
    this.score5,
    this.status = '',
  });

  final String key;
  final num score;
  final bool hasValue;
  final String label;

  /// Shu ball 0..5 shkalada (`breakdown[].score`, v4; null — eski backend).
  final num? score5;

  /// Mezon holati (`breakdown[].status`): `unrated`, `no_history` — boshlang'ich ball.
  final String status;

  /// Baho yoki tarix hali yo'q — ball boshlang'ich.
  bool get initial => status == 'unrated' || status == 'no_history' || status == 'no_data';

  @override
  bool operator ==(Object other) =>
      other is RatingFactor &&
      other.key == key &&
      other.score == score &&
      other.hasValue == hasValue &&
      other.label == label &&
      other.score5 == score5 &&
      other.status == status;

  @override
  int get hashCode => Object.hash(key, score, hasValue, label, score5, status);
}

/// Jarimalar: asosli shikoyatlar va pul qaytarishlar soni hamda olib
/// tashlangan ballar (web `penaltiesOf`).
@immutable
class RatingPenalties {
  const RatingPenalties({
    required this.complaints,
    required this.complaintPoints,
    required this.refunds,
    required this.refundPoints,
  });

  final int complaints;
  final num complaintPoints;
  final int refunds;
  final num refundPoints;

  /// Jarima yo'q (web: shikoyat ham, qaytarish ham 0).
  bool get clean => complaints == 0 && refunds == 0;

  factory RatingPenalties.fromJson(Map<String, dynamic> j) => RatingPenalties(
    complaints: intOf(j['substantiated_complaints']),
    complaintPoints: numOf(j['complaint_points']),
    refunds: intOf(j['refunds'] ?? j['refunds_without_complaint']),
    refundPoints: numOf(j['refund_points']),
  );

  @override
  bool operator ==(Object other) =>
      other is RatingPenalties &&
      other.complaints == complaints &&
      other.complaintPoints == complaintPoints &&
      other.refunds == refunds &&
      other.refundPoints == refundPoints;

  @override
  int get hashCode => Object.hash(complaints, complaintPoints, refunds, refundPoints);
}

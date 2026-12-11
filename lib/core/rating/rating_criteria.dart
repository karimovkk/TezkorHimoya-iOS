import 'package:flutter/foundation.dart' show immutable, listEquals, mapEquals;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Sotuvchi reytingi v4 (MD 2026-12-05, backend `7e72ea7`): uchta mezon — mijoz baholari, ish sifati va hujjatlar.
/// Hammasi backenddan: nom (`label_i18n`), ulush (admin o'zgartira oladi), ball 0..5 va 0..100, holat,
/// tafsilotlar. Ilova hech narsa hisoblamaydi va keshlamaydi.
@immutable
class RatingCriterion {
  const RatingCriterion({
    required this.key,
    this.labels = const {},
    this.weight,
    this.score,
    this.score100,
    this.status = '',
    this.distribution = const {},
    this.reviews,
    this.subScores = const [],
    this.completeness,
    this.tips = const [],
  });

  /// `client_reviews`, `work_quality`, `documents` (backend yangisini qo'shsa — u ham).
  final String key;

  /// Nomlar: `label_i18n` ({uz, ru, en}) va oddiy `label` (`''` kaliti ostida).
  final Map<String, String> labels;

  /// Ulush, foizda (`weight`, masalan 40).
  final num? weight;

  /// Ball 0..5 (`score`) va 0..100 (`score_100`).
  final num? score;
  final num? score100;

  /// `rated`/`unrated`, `measured`/`no_history`, `complete`/`incomplete`.
  final String status;

  /// Mijoz baholari: 1..5 yulduzli baholar soni (`details.distribution`).
  final Map<int, int> distribution;

  /// Mijoz baholari soni (`details.reviews_count`).
  final int? reviews;

  /// Ish sifati: ishonchlilik va tezlik (`details.sub_scores`).
  final List<RatingSubScore> subScores;

  /// Hujjatlar to'liqligi, foizda (`details.completeness_percent`).
  final num? completeness;

  /// Hujjatlar bo'yicha maslahatlar (`tips[]`, faqat sotuvchining o'z ko'rinishida).
  final List<RatingTip> tips;

  /// Ma'lum mezonlar tartibi; qolganlari — kelgan tartibda.
  static const order = ['client_reviews', 'work_quality', 'documents'];

  /// Mezon ball emas, boshlang'ich (taxminiy) ball bilan hisoblanyapti: baho yoki tarix hali yo'q.
  bool get initial => status == 'unrated' || status == 'no_history' || status == 'no_data';

  /// [lang] dagi nom ('' — yo'q).
  String labelIn(String lang) => _pickLabel(labels, lang);

  /// `criteria` obyektini ([order] tartibida) o'qiydi; bo'lmasa — bo'sh ro'yxat (eski backend).
  static List<RatingCriterion> all(Object? criteria) {
    final c = dict(criteria);
    final keys = [...order.where(c.containsKey), ...c.keys.where((k) => !order.contains(k))];
    return [
      for (final k in keys)
        if (c[k] is Map) RatingCriterion.fromJson(k, dict(c[k])),
    ];
  }

  factory RatingCriterion.fromJson(String key, Map<String, dynamic> j) {
    final d = dict(j['details']);
    final dist = dict(d['distribution']);
    final subs = dict(d['sub_scores']);
    const subOrder = ['reliability', 'speed'];
    final subKeys = [...subOrder.where(subs.containsKey), ...subs.keys.where((k) => !subOrder.contains(k))];
    return RatingCriterion(
      key: str(j['key']).trim().isNotEmpty ? str(j['key']).trim() : key,
      labels: _labelsOf(j),
      weight: _finite(j['weight']),
      score: _finite(j['score']),
      score100: _finite(j['score_100']),
      status: str(j['status']).trim().toLowerCase(),
      distribution: {
        for (var s = 1; s <= 5; s++)
          if (dist.containsKey('$s')) s: intOf(dist['$s']),
      },
      reviews: d.containsKey('reviews_count') ? intOf(d['reviews_count']) : null,
      subScores: [
        for (final k in subKeys)
          if (subs[k] is Map) RatingSubScore.fromJson(k, dict(subs[k])),
      ],
      completeness: _finite(d['completeness_percent']),
      tips: [
        for (final t in listOf(j['tips']))
          if (RatingTip.fromJson(dict(t)) case final tip when tip.key.isNotEmpty || tip.tip.isNotEmpty) tip,
      ],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RatingCriterion &&
      other.key == key &&
      mapEquals(other.labels, labels) &&
      other.weight == weight &&
      other.score == score &&
      other.score100 == score100 &&
      other.status == status &&
      mapEquals(other.distribution, distribution) &&
      other.reviews == reviews &&
      listEquals(other.subScores, subScores) &&
      other.completeness == completeness &&
      listEquals(other.tips, tips);

  @override
  int get hashCode => Object.hash(
    key,
    Object.hashAllUnordered(labels.entries.map((e) => Object.hash(e.key, e.value))),
    weight,
    score,
    score100,
    status,
    Object.hashAllUnordered(distribution.entries.map((e) => Object.hash(e.key, e.value))),
    reviews,
    Object.hashAll(subScores),
    completeness,
    Object.hashAll(tips),
  );
}

/// Ish sifatining bo'lagi: ishonchlilik yoki tezlik.
@immutable
class RatingSubScore {
  const RatingSubScore({required this.key, this.labels = const {}, this.weight, this.score, this.status = ''});

  final String key;
  final Map<String, String> labels;
  final num? weight;

  /// 0..5.
  final num? score;
  final String status;

  bool get initial => status == 'no_data' || status == 'no_history' || status == 'unrated';

  String labelIn(String lang) => _pickLabel(labels, lang);

  factory RatingSubScore.fromJson(String key, Map<String, dynamic> j) => RatingSubScore(
    key: key,
    labels: _labelsOf(j),
    weight: _finite(j['weight']),
    score: _finite(j['score']),
    status: str(j['status']).trim().toLowerCase(),
  );

  @override
  bool operator ==(Object other) =>
      other is RatingSubScore &&
      other.key == key &&
      mapEquals(other.labels, labels) &&
      other.weight == weight &&
      other.score == score &&
      other.status == status;

  @override
  int get hashCode => Object.hash(
    key,
    Object.hashAllUnordered(labels.entries.map((e) => Object.hash(e.key, e.value))),
    weight,
    score,
    status,
  );
}

/// Hujjatlar bo'yicha maslahat (`criteria.documents.tips[]`): yetishmagan band. [label] va [tip] — backend
/// matni (hozircha o'zbekcha); ilova ma'lum kalitlar uchun o'z matnini qo'yadi.
@immutable
class RatingTip {
  const RatingTip({required this.key, this.label = '', this.tip = '', this.required = false});

  /// `identity`, `license`, `qualification`, `experience`, `profile`, `services`.
  final String key;
  final String label;
  final String tip;

  /// Majburiy hujjat: yo'q ekan, reyting chegaralanadi (`cap`).
  final bool required;

  factory RatingTip.fromJson(Map<String, dynamic> j) => RatingTip(
    key: str(j['key']).trim(),
    label: str(j['label']).trim(),
    tip: str(j['tip']).trim(),
    required: j['required'] == true,
  );

  @override
  bool operator ==(Object other) =>
      other is RatingTip && other.key == key && other.label == label && other.tip == tip && other.required == required;

  @override
  int get hashCode => Object.hash(key, label, tip, required);
}

/// Reyting chegarasi (`cap`): majburiy hujjat yetishmaguncha umumiy ball [value] dan oshmaydi.
@immutable
class RatingCap {
  const RatingCap({required this.applied, this.value});

  final bool applied;
  final num? value;

  static RatingCap? of(Object? json) {
    if (json is! Map) return null;
    final j = dict(json);
    return RatingCap(applied: j['applied'] == true, value: _finite(j['value']));
  }

  @override
  bool operator ==(Object other) => other is RatingCap && other.applied == applied && other.value == value;

  @override
  int get hashCode => Object.hash(applied, value);
}

/// `label_i18n` va `label` → {til: nom, '': oddiy nom}.
Map<String, String> _labelsOf(Map<String, dynamic> j) => {
  for (final e in dict(j['label_i18n']).entries)
    if (str(e.value).trim().isNotEmpty) e.key.toLowerCase(): str(e.value).trim(),
  if (str(j['label']).trim().isNotEmpty) '': str(j['label']).trim(),
};

/// [lang] dagi nom, bo'lmasa o'zbekcha, bo'lmasa oddiy `label`.
String _pickLabel(Map<String, String> labels, String lang) =>
    labels[lang.isEmpty ? 'uz' : lang] ?? labels['uz'] ?? labels[''] ?? '';

/// Chekli son yoki null.
num? _finite(Object? v) {
  final n = numOrNull(v);
  return n != null && n.isFinite ? n : null;
}

import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// `GET /agent/analytics` dan ilova ko'rsatadiganlar (kdoc §8): mijoz to'lovini kutayotgan buyurtmalar, reyting
/// bloki va agent hisoblagichlari. Qolgan raqamlar («Natijalarim» backend yig'masida bor) ko'rsatilmaydi.
@immutable
class AgentAnalytics {
  const AgentAnalytics({
    this.awaitingOrders = 0,
    this.awaitingAmount = 0,
    this.pendingApprovals = 0,
    this.scheduledReminders = 0,
    this.rating,
  });

  final int awaitingOrders;
  final int awaitingAmount;
  final int pendingApprovals;
  final int scheduledReminders;
  final AgentRatingBlock? rating;

  factory AgentAnalytics.fromJson(Object? body) {
    final j = dict(body);
    final money = dict(j['money']);
    final awaiting = dict(money['awaiting_client_payment']);
    final agent = dict(j['agent']);
    final rating = dict(j['rating']);
    return AgentAnalytics(
      awaitingOrders: intOf(awaiting['orders']),
      awaitingAmount: intOf(awaiting['amount']),
      pendingApprovals: intOf(agent['pending_approvals']),
      scheduledReminders: intOf(agent['scheduled_reminders']),
      rating: rating.isEmpty ? null : AgentRatingBlock.fromJson(rating),
    );
  }
}

@immutable
class AgentRatingBlock {
  const AgentRatingBlock({
    this.ok = false,
    this.overallScore,
    this.publicRating,
    this.reviewsCount = 0,
    this.reviewsAverage,
  });

  /// `status == ok` (`profile_missing` — profil yo'q).
  final bool ok;
  final double? overallScore;
  final double? publicRating;
  final int reviewsCount;
  final double? reviewsAverage;

  factory AgentRatingBlock.fromJson(Map<String, dynamic> j) => AgentRatingBlock(
    ok: str(j['status']).trim() == 'ok',
    overallScore: numOrNull(j['overall_score'])?.toDouble(),
    publicRating: numOrNull(j['public_rating'])?.toDouble(),
    reviewsCount: intOf(j['reviews_count']),
    reviewsAverage: numOrNull(j['reviews_average'])?.toDouble(),
  );
}

/// `GET /agent/rating-advice` (kdoc §8): reytingni oshirish va xavflar. Matnlar faqat o'zbekcha (`*_uz`).
@immutable
class RatingAdvice {
  const RatingAdvice({this.ok = false, this.currentScore, this.improvements = const [], this.risks = const []});

  final bool ok;
  final double? currentScore;
  final List<RatingAdviceItem> improvements;
  final List<RatingAdviceItem> risks;

  bool get isEmpty => improvements.isEmpty && risks.isEmpty;

  factory RatingAdvice.fromJson(Object? body) {
    final j = dict(body);
    final current = dict(j['current']);
    return RatingAdvice(
      ok: str(j['status']).trim() == 'ok',
      currentScore: numOrNull(current['overall_score'])?.toDouble(),
      improvements: mapList(j['improvements'], RatingAdviceItem.fromJson).where((i) => i.title.isNotEmpty).toList(),
      risks: mapList(j['risks'], RatingAdviceItem.fromJson).where((i) => i.title.isNotEmpty).toList(),
    );
  }
}

@immutable
class RatingAdviceItem {
  const RatingAdviceItem({
    required this.key,
    required this.title,
    this.action = '',
    this.reason = '',
    this.effect = '',
    this.criterion = '',
    this.currentScore,
    this.projectedScore,
    this.delta = 0,
  });

  final String key;
  final String title;
  final String action;
  final String reason;
  final String effect;

  /// `documents`, `client_reviews`, `work_quality`.
  final String criterion;
  final double? currentScore;
  final double? projectedScore;
  final double delta;

  factory RatingAdviceItem.fromJson(Map<String, dynamic> j) {
    final impact = dict(j['impact']);
    return RatingAdviceItem(
      key: str(j['key']).trim(),
      title: str(pick(j, const ['title_uz', 'title'])).trim(),
      action: str(pick(j, const ['action_uz', 'action'])).trim(),
      reason: str(pick(j, const ['reason_uz', 'reason'])).trim(),
      effect: str(pick(j, const ['effect_uz', 'effect'])).trim(),
      criterion: str(j['criterion']).trim(),
      currentScore: numOrNull(impact['current_overall_score'])?.toDouble(),
      projectedScore: numOrNull(impact['projected_overall_score'])?.toDouble(),
      delta: numOf(impact['overall_score_delta']).toDouble(),
    );
  }
}

/// `GET/PUT /agent/training/consent` (kdoc §9; MD §13). Ixtiyoriy, standart — o'chiq.
@immutable
class TrainingConsent {
  const TrainingConsent({this.granted = false, this.version = '1', this.grantedAt, this.withdrawnAt});

  final bool granted;
  final String version;
  final DateTime? grantedAt;
  final DateTime? withdrawnAt;

  factory TrainingConsent.fromJson(Object? body) {
    final j = dict(body);
    return TrainingConsent(
      granted: boolOf(j['granted']),
      version: str(j['version'], '1'),
      grantedAt: dateOf(j['granted_at']),
      withdrawnAt: dateOf(j['withdrawn_at']),
    );
  }
}

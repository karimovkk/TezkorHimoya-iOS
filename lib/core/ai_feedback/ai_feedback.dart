import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

/// AI natijasini baholash (2026-12-03 MD §2, hamma AI imkoniyatlari uchun bitta yo'l).
///
/// Baholanadigan javobda `ai_result_id` va `feedback: {feature_key, result_id, ask}` keladi; `ask` false yoki
/// `feedback` yo'q bo'lsa — baho tugmalari chizilmaydi.
class AiFeedbackHint {
  const AiFeedbackHint({required this.featureKey, required this.resultId});

  final String featureKey;
  final String resultId;

  String get key => '$featureKey/$resultId';

  /// Xabar (yoki javob) dan; [fallback] — tashqi javob (xabarda bo'lmasa).
  static AiFeedbackHint? of(Object? message, {Object? fallback}) {
    AiFeedbackHint? one(Object? v) {
      final d = dict(v);
      final f = dict(d['feedback']);
      if (f.isEmpty || f['ask'] != true) return null;
      final feature = str(f['feature_key']).trim();
      final id = str(f['result_id'] ?? d['ai_result_id']).trim();
      if (feature.isEmpty || id.isEmpty) return null;
      return AiFeedbackHint(featureKey: feature, resultId: id);
    }

    return one(message) ?? (fallback == null ? null : one(fallback));
  }

  @override
  bool operator ==(Object other) => other is AiFeedbackHint && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

enum AiVerdict {
  up,
  down;

  String get wire => name;

  /// Ruxsat etilgan sabablar (MD §2; `GET /api/ai/feedback/meta` bilan bir xil).
  List<String> get reasons => switch (this) {
    up => const ['helpful', 'accurate', 'saved_time', 'other'],
    down => const ['wrong_info', 'incomplete', 'unclear', 'irrelevant', 'too_slow', 'unsafe', 'other'],
  };
}

/// Foydalanuvchining bahosi.
class AiFeedbackRating {
  const AiFeedbackRating({required this.verdict, required this.reason, this.comment = ''});

  final AiVerdict verdict;
  final String reason;
  final String comment;

  static AiFeedbackRating? fromJson(Object? v) {
    final d = dict(v);
    final r = dict(d['rating'] ?? d['feedback'] ?? d);
    final verdict = switch (str(r['verdict']).trim()) {
      'up' => AiVerdict.up,
      'down' => AiVerdict.down,
      _ => null,
    };
    if (verdict == null) return null;
    return AiFeedbackRating(verdict: verdict, reason: str(r['reason_code']).trim(), comment: str(r['comment']).trim());
  }
}

/// Mehmon: `client_id` tanada va `X-Guest-Token` sarlavhada.
typedef AiFeedbackGuest = ({String clientId, String? token});

class AiFeedbackRepository {
  const AiFeedbackRepository(this._api);

  final ApiClient _api;

  static const maxComment = 1000;

  /// `POST /api/ai/feedback/results` — shu natija uchun qayta yuborilsa avvalgisi yangilanadi.
  Future<void> submit(AiFeedbackHint hint, AiFeedbackRating rating, {AiFeedbackGuest? guest}) async {
    final comment = rating.comment.trim();
    final token = guest?.token?.trim();
    await _api.send(
      'POST',
      '/api/ai/feedback/results',
      body: {
        'feature_key': hint.featureKey,
        'result_id': hint.resultId,
        'verdict': rating.verdict.wire,
        'reason_code': rating.reason,
        // Belgi (kod nuqtasi) bo'yicha: emoji juftligi o'rtasidan bo'linmaydi.
        if (comment.isNotEmpty)
          'comment': comment.runes.length > maxComment ? String.fromCharCodes(comment.runes.take(maxComment)) : comment,
        if (guest != null) 'client_id': guest.clientId,
      },
      authorized: guest == null,
      headers: guest != null && token != null && token.isNotEmpty ? {'X-Guest-Token': token} : null,
    );
  }

  /// `GET /api/ai/feedback/results/{feature_key}/{result_id}` — avvalgi baho (null — yo'q).
  Future<AiFeedbackRating?> existing(AiFeedbackHint hint, {AiFeedbackGuest? guest}) async {
    final token = guest?.token?.trim();
    final res = await _api.send(
      'GET',
      '/api/ai/feedback/results/${Uri.encodeComponent(hint.featureKey)}/${Uri.encodeComponent(hint.resultId)}',
      query: guest == null ? null : {'client_id': guest.clientId},
      authorized: guest == null,
      headers: guest != null && token != null && token.isNotEmpty ? {'X-Guest-Token': token} : null,
    );
    return AiFeedbackRating.fromJson(res);
  }
}

final aiFeedbackRepositoryProvider = Provider<AiFeedbackRepository>(
  (ref) => AiFeedbackRepository(ref.watch(apiClientProvider)),
);

/// Shu sessiyada berilgan baholar (kalit — [AiFeedbackHint.key]): xabar qayta chizilsa ham "Rahmat!" qoladi.
final aiFeedbackGivenProvider = NotifierProvider<AiFeedbackGiven, Map<String, AiFeedbackRating>>(AiFeedbackGiven.new);

class AiFeedbackGiven extends Notifier<Map<String, AiFeedbackRating>> {
  @override
  Map<String, AiFeedbackRating> build() => const {};

  void put(AiFeedbackHint hint, AiFeedbackRating r) => state = {...state, hint.key: r};
}

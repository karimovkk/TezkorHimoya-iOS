import 'package:tezkor_himoya_app/core/ai_feedback/ai_feedback.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/features/ai/data/models/ai_contract.dart';
import 'package:tezkor_himoya_app/features/ai/data/models/ai_source.dart';

/// Xabar muallifi: `user` — foydalanuvchi, qolgan hammasi — AI.
enum AiRole { user, assistant }

/// AI chatidagi bitta xabar.
///
/// Web manbasi: `law/lib/api.ts` (`normMessage`).
class AiMessage {
  const AiMessage({
    required this.role,
    required this.content,
    this.id,
    this.sources = const [],
    this.contracts = const [],
    this.createdAt,
    this.feedback,
  });

  /// Baho so'raladimi (2026-12-03 MD §2; null — yo'q).
  final AiFeedbackHint? feedback;

  final String? id;
  final AiRole role;

  /// Markdown ko'rinishidagi matn (`content ?? text`, JS `??` kabi).
  final String content;
  final List<AiSource> sources;
  final List<AiContract> contracts;
  final DateTime? createdAt;

  bool get isUser => role == AiRole.user;

  factory AiMessage.fromJson(Object? v) {
    final d = dict(v);
    return AiMessage(
      id: d['id'] != null ? str(d['id']) : null,
      role: d['role'] == 'user' ? AiRole.user : AiRole.assistant,
      content: str(pickDefined(d, const ['content', 'text'])),
      sources: AiSource.listFrom(d['sources']),
      contracts: AiContract.listFrom(d['contracts']),
      createdAt: d['created_at'] is String ? dateOf(d['created_at']) : null,
      feedback: d['role'] == 'user' ? null : AiFeedbackHint.of(d),
    );
  }

  AiMessage copyWith({List<AiSource>? sources, List<AiContract>? contracts, AiFeedbackHint? feedback}) => AiMessage(
    id: id,
    role: role,
    content: content,
    sources: sources ?? this.sources,
    contracts: contracts ?? this.contracts,
    createdAt: createdAt,
    feedback: feedback ?? this.feedback,
  );
}

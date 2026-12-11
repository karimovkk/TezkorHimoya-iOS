import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Advokat ushlab turgan hujjatni mijoz baribir o'zi to'ldira oladimi
/// (`constructor_action`).
///
/// Web: `normConstructorAction` (`law/lib/services/backend.ts`).
class DocConstructorAction {
  const DocConstructorAction({
    required this.available,
    required this.promptRequired,
    required this.event,
    required this.title,
    required this.message,
    required this.yesAction,
    required this.noAction,
    required this.continueUrl,
    required this.answersUrl,
    required this.previewUrl,
    required this.generateUrl,
  });

  final bool available;
  final bool promptRequired;
  final String event;
  final String title;
  final String message;
  final String yesAction;
  final String noAction;
  final String continueUrl;
  final String answersUrl;
  final String previewUrl;
  final String generateUrl;

  /// Obyekt bo'lmasa yoki `available` ham, `continue_url` ham bo'lmasa — null.
  static DocConstructorAction? tryParse(Object? v) {
    if (v is! Map) return null;
    final d = dict(v);
    if (!d.containsKey('available') && strOrNull(d['continue_url']) == null) return null;
    return DocConstructorAction(
      available: d['available'] != false,
      promptRequired: boolOf(d['prompt_required']),
      event: str(d['event']),
      title: str(d['title']),
      message: str(d['message']),
      yesAction: str(d['yes_action'] ?? 'open_constructor'),
      noAction: str(d['no_action'] ?? 'wait_for_lawyer'),
      continueUrl: str(d['continue_url']),
      answersUrl: str(d['answers_url']),
      previewUrl: str(d['preview_url']),
      generateUrl: str(d['generate_url']),
    );
  }
}

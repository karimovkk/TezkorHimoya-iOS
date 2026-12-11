import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/session_controller.dart';

/// Chat yozish maydoniga qo'yiladigan qoralama (MD 2026-11-26 §5 — TH AI tayyorlagan "Mijozga savollar").
/// [chatQuickReplyProvider] dan farqi: bu matn YUBORILMAYDI — xona ochilganda yozish maydoniga tushadi,
/// advokat tahrirlab o'zi yuboradi. Xona → matn; hisob almashsa — bo'shaydi.
final chatComposerDraftProvider = NotifierProvider<ChatComposerDraftController, Map<String, String>>(
  ChatComposerDraftController.new,
);

class ChatComposerDraftController extends Notifier<Map<String, String>> {
  /// AI yordamchi (agent) tayyorlagan qoralamalar — xonada "Agent xabar tayyorladi, tekshirib yuboring" deyiladi.
  final _agent = <String>{};

  @override
  Map<String, String> build() {
    ref.watch(sessionProvider.select((s) => s.isSignedIn ? s.user?.id : null));
    _agent.clear();
    return const {};
  }

  void put(String roomId, String text, {bool agent = false}) {
    final room = roomId.trim();
    final t = text.trim();
    if (room.isEmpty || t.isEmpty) return;
    if (agent) {
      _agent.add(room);
    } else {
      _agent.remove(room);
    }
    state = Map.unmodifiable({...state, room: t});
  }

  /// Xonaning qoralamasini oladi va o'chiradi (null — yo'q).
  String? take(String roomId) => takeDraft(roomId)?.text;

  /// [take] — kim tayyorlagani bilan ([agent] — AI yordamchi).
  ({String text, bool agent})? takeDraft(String roomId) {
    final text = state[roomId];
    final agent = _agent.remove(roomId);
    if (text == null) return null;
    state = Map.unmodifiable({...state}..remove(roomId));
    return (text: text, agent: agent);
  }
}

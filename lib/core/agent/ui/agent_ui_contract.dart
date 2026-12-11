import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// `GET /agent/ui/contract` (backend `registry.contract()` + `limits`): ilova ishga tushganda bir marta o'qiladi. Bor
/// bo'lsa — agentga ekran boshqaruvi yuboriladi; 404 `agent_ui_disabled` — yo'q (faqat matnli suhbat).
@immutable
class AgentUiContract {
  const AgentUiContract({
    this.version = 1,
    this.features = const [],
    this.mobileRoutes = const {},
    this.maxActions = 8,
    this.maxCards = 10,
  });

  factory AgentUiContract.fromJson(Map<String, dynamic> j) {
    final limits = dict(j['limits']);
    return AgentUiContract(
      version: intOf(j['version'], 1),
      features: strList(j['features']),
      mobileRoutes: {
        for (final s in listOf(j['screens']).whereType<Map>())
          if (str(s['key']).trim().isNotEmpty && str(s['mobile_route']).trim().isNotEmpty)
            str(s['key']).trim(): str(s['mobile_route']).trim(),
      },
      maxActions: intOf(limits['max_actions'], 8),
      maxCards: intOf(limits['max_cards'], 10),
    );
  }

  /// Shartnoma versiyasi (ilova 1-versiyani biladi).
  final int version;
  final List<String> features;

  /// Ekran kaliti → telefondagi yo'l (server biladigan ekranlar).
  final Map<String, String> mobileRoutes;
  final int maxActions;
  final int maxCards;

  /// Server shu ekranni biladimi (ro'yxat kelmagan bo'lsa — ha).
  bool knows(String screen) => mobileRoutes.isEmpty || mobileRoutes.containsKey(screen);
}

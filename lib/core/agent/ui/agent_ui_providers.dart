import 'dart:async';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import '../agent_providers.dart';
import 'agent_ui_contract.dart';
import 'agent_ui_runtime.dart';

/// Ekranni boshqarish shartnomasi (`GET /agent/ui/contract`): hisob bo'yicha bir marta (ilova ishga tushganda). Bayroq
/// o'chiq (404 `agent_ui_disabled`) yoki pilotda emas — null: agentga ekran imkoniyatlari yuborilmaydi, suhbat faqat
/// matn va kartalar bilan qoladi.
final agentUiContractProvider = FutureProvider<AgentUiContract?>(
  (ref) => agentProbe(ref, (api) => api.uiContract(), afterProbe: true),
);

/// Advokat hozir qaysi sahifada: yo'l va orqaga qaytish mumkinmi. Oyna xosti router o'zgarganda yangilaydi.
@immutable
class AgentUiLocation {
  const AgentUiLocation({required this.uri, this.canGoBack = false});

  final Uri uri;
  final bool canGoBack;

  @override
  bool operator ==(Object other) => other is AgentUiLocation && other.uri == uri && other.canGoBack == canGoBack;

  @override
  int get hashCode => Object.hash(uri, canGoBack);
}

final agentUiLocationProvider = NotifierProvider<AgentUiLocations, AgentUiLocation>(AgentUiLocations.new);

class AgentUiLocations extends Notifier<AgentUiLocation> {
  @override
  AgentUiLocation build() => AgentUiLocation(uri: Uri(path: '/'));

  void set(AgentUiLocation next) {
    if (next != state) state = next;
  }
}

/// Agentga yuboriladigan `ui` va `ui_context`. Ekran boshqaruvi yopiq (shartnoma yo'q) — null.
@immutable
class AgentUiPayload {
  const AgentUiPayload({required this.ui, required this.context});

  final Map<String, Object> ui;
  final Map<String, Object> context;
}

/// Hozirgi holatdan `ui` va `ui_context` (savol yuborilayotgan paytdagi sahifa). Shartnoma hali o'qilmagan bo'lsa —
/// ozgina kutiladi; o'qib bo'lmadi (internet) — keyingi savolda yana so'raladi.
Future<AgentUiPayload?> agentUiPayloadOf(Ref ref) async {
  if (ref.read(agentSellerKeyProvider) == null) return null;
  if (ref.read(agentUiContractProvider).hasError) ref.invalidate(agentUiContractProvider);
  AgentUiContract? contract;
  try {
    contract = await ref.read(agentUiContractProvider.future).timeout(const Duration(seconds: 4));
  } catch (_) {
    contract = null;
  }
  if (contract == null || !ref.mounted) return null;
  return agentUiPayloadNow(ref);
}

/// Shartnoma tekshirilgan deb, hozirgi `ui` va `ui_context`.
AgentUiPayload agentUiPayloadNow(Ref ref) => AgentUiPayload(
  ui: agentUiCaps(session: ref.read(sessionProvider), locale: ref.read(localeProvider).toString()),
  context: agentUiContextNow(ref),
);

/// Hozirgi `ui_context` (ovozli seansda sahifa almashganda ham yuboriladi).
Map<String, Object> agentUiContextNow(Ref ref) {
  final where = ref.read(agentUiLocationProvider);
  return agentUiContext(location: where.uri, canGoBack: where.canGoBack, report: ref.read(agentScreenReportProvider));
}

/// Ekran boshqaruvi shu hisobga ochiqmi (shartnoma o'qilgan).
final agentUiDrivingProvider = Provider<bool>((ref) => ref.watch(agentUiContractProvider).value != null);

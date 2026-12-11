import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/agent/ui/agent_ui.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

import 'package:tezkor_himoya_app/features/seller_clients/data/models/seller_client.dart';

import 'agent_local_intent.dart';
import 'agent_ui_executor.dart';

Future<String> agentClientFor(Ref ref, AgentLocalIntent intent) async {
  try {
    final body = await ref.read(apiClientProvider).get('/lawyers/me/clients').timeout(const Duration(seconds: 6));
    final hits = <String>{
      for (final c in SellerClient.listFromBody(body))
        if (intent.matchesName(c.name)) c.id,
    };
    return hits.length == 1 ? hits.single : '';
  } catch (_) {
    return '';
  }
}

Future<String> agentOpenLocally(
  Ref ref,
  String text, {
  required String key,
  required bool voice,
  bool Function()? stale,
}) async {
  final intent = AgentLocalIntent.of(text);
  if (intent == null || !intent.explicit) return '';
  final client = intent.wantsClient ? await agentClientFor(ref, intent) : '';
  if (!ref.mounted || (stale?.call() ?? false)) return '';
  final route = intent.routeFor(clientId: client);
  ref
      .read(agentDriveProvider.notifier)
      .submit(runId: 'local-$key', ui: const AgentUi(), route: route, voice: voice, report: (_, _) {});
  return route;
}

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';

@immutable
class AgentConversationState {
  const AgentConversationState({this.id = '', this.touched, this.epoch = 0});

  final String id;
  final DateTime? touched;
  final int epoch;
}

class AgentConversation extends Notifier<AgentConversationState> {
  static const idleLimit = Duration(hours: 2);

  @override
  AgentConversationState build() {
    ref.watch(agentSellerKeyProvider);
    return const AgentConversationState();
  }

  String current() {
    final id = state.id;
    final at = state.touched;
    if (id.isEmpty || at == null) return '';
    if (DateTime.now().difference(at) > idleLimit) {
      state = AgentConversationState(epoch: state.epoch);
      return '';
    }
    state = AgentConversationState(id: id, touched: DateTime.now(), epoch: state.epoch);
    return id;
  }

  void adopt(String id) {
    final v = id.trim();
    if (v.isEmpty) return;
    state = AgentConversationState(id: v, touched: DateTime.now(), epoch: state.epoch);
  }

  void reset() {
    state = AgentConversationState(epoch: state.epoch + 1);
  }
}

final agentConversationProvider = NotifierProvider<AgentConversation, AgentConversationState>(AgentConversation.new);

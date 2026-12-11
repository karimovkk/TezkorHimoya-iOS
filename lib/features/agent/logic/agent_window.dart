import 'dart:async';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ModalRoute;

import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/live_stt/live_stt_providers.dart';

/// Oynani ochish so'rovi (hubdagi maydon, «Ovoz bilan gaplashish», suzuvchi tugma).
@immutable
class AgentWindowOpen {
  const AgentWindowOpen({required this.seq, this.ask = '', this.voice = false});

  final int seq;

  /// Ochilishi bilan yuboriladigan savol (bo'sh — yo'q).
  final String ask;

  /// Ovozli suhbat bilan ochilsin.
  final bool voice;
}

@immutable
class AgentWindowState {
  const AgentWindowState({
    this.sheetOpen = false,
    this.voice = false,
    this.talk = false,
    this.peek = '',
    this.peekSeq = 0,
    this.open,
  });

  /// Suhbat varag'i ochiq.
  final bool sheetOpen;

  /// Ovozli suhbat ishlayapti (varaq yopiq bo'lsa ham — tugma shuni ko'rsatadi).
  final bool voice;

  /// Bosib gapirish ovozli seans bilan ishlayapti (javob ovozi varaq yopilsa ham davom etadi).
  final bool talk;

  /// Varaq yopiq turganda kelgan javobning qisqa matni (tugma ustida).
  final String peek;
  final int peekSeq;

  /// Kutilayotgan ochish so'rovi (xost bajaradi).
  final AgentWindowOpen? open;

  AgentWindowState copyWith({
    bool? sheetOpen,
    bool? voice,
    bool? talk,
    String? peek,
    int? peekSeq,
    AgentWindowOpen? open,
    bool clearOpen = false,
  }) => AgentWindowState(
    sheetOpen: sheetOpen ?? this.sheetOpen,
    voice: voice ?? this.voice,
    talk: talk ?? this.talk,
    peek: peek ?? this.peek,
    peekSeq: peekSeq ?? this.peekSeq,
    open: clearOpen ? null : (open ?? this.open),
  );
}

/// Yagona agent oynasi (MD: "ONE global agent window … on EVERY screen"): suzuvchi tugma va pastdan chiqadigan suhbat
/// varag'i. Suhbat o'zi [agentChatProvider] da — varaq yopilsa ham yo'qolmaydi. Hisob almashsa — toza.
final agentWindowProvider = NotifierProvider<AgentWindow, AgentWindowState>(AgentWindow.new);

class AgentWindow extends Notifier<AgentWindowState> {
  ModalRoute<Object?>? _sheet;
  int _seq = 0;

  @override
  AgentWindowState build() {
    ref.watch(agentSellerKeyProvider);
    _sheet = null;
    return const AgentWindowState();
  }

  /// Varaqni ochish (xost ko'rsatadi). [ask] — darhol yuboriladigan savol, [voice] — ovozli suhbat.
  void open({String ask = '', bool voice = false}) =>
      state = state.copyWith(open: AgentWindowOpen(seq: ++_seq, ask: ask.trim(), voice: voice), peek: '');

  /// Xost so'rovni oldi.
  void opened(int seq) {
    if (state.open?.seq == seq) state = state.copyWith(clearOpen: true);
  }

  /// Varaq chizildi: uning yo'li (yopish uchun).
  void attach(ModalRoute<Object?> route) {
    _sheet = route;
    state = state.copyWith(sheetOpen: true, peek: '');
  }

  void detach(ModalRoute<Object?> route) {
    if (!identical(_sheet, route)) return;
    _sheet = null;
    state = state.copyWith(sheetOpen: false);
  }

  /// Varaq yopiladi (agent sahifani ochadi — ostidagi ekran ko'rinsin); yopilishi tugaguncha kutiladi.
  Future<void> minimize() async {
    final r = _sheet;
    if (r == null || !r.isActive) return;
    final nav = r.navigator;
    if (nav == null) return;
    if (r.isCurrent) {
      nav.pop();
    } else {
      nav.removeRoute(r);
    }
    _sheet = null;
    if (ref.mounted) state = state.copyWith(sheetOpen: false);
    await Future<void>.delayed(r.reverseTransitionDuration + const Duration(milliseconds: 40));
  }

  void setVoice(bool on) {
    if (state.voice != on) state = state.copyWith(voice: on);
  }

  void setTalk(bool on) {
    if (state.talk != on) state = state.copyWith(talk: on);
  }

  /// Varaq yopiq turganda javob keldi — tugma ustida qisqa matn.
  void showPeek(String text) {
    final t = text.trim();
    if (t.isEmpty || state.sheetOpen) return;
    state = state.copyWith(peek: t, peekSeq: state.peekSeq + 1);
  }

  void clearPeek() {
    if (state.peek.isNotEmpty) state = state.copyWith(peek: '');
  }
}

final agentTalkOverVoiceProvider = Provider<bool>(
  (ref) => ref.watch(liveSttEnabledProvider) && ref.watch(agentVoiceInfoProvider).value != null,
);

final agentTalkProvider = Provider<bool>(
  (ref) => ref.watch(agentTalkOverVoiceProvider) || ref.watch(liveSttAvailableProvider) != null,
);

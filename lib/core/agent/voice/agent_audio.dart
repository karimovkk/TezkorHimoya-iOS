import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mikrofonni ochish natijasi: [busy] — audio boshqa egada (ilovadagi yoki telefon qo'ng'irog'i, boshqa seans;
/// Android'da audio fokus berilmadi) — hech narsa o'zgartirilmagan.
enum AgentAudioStart { ok, denied, failed, busy }

/// Ovozli yordamchining audio qismi (native `tezkor/agent_voice`): mikrofon — 16 kHz mono PCM16 bo'laklari
/// ([mic]), javob ovozi — PCM16 ([play]), barge-in — [flush]. Tizim aks-sado bostirishi native tomonda yoqiladi.
///
/// [mic] xatosi (`PlatformException.code`): `interrupted` — tizim audioni oldi (telefon qo'ng'irog'i, Siri, audio
/// fokus), `audio_lost` — audio o'ldi va tiklanmadi. Ikkalasida native o'zi yopilgan; seans tugaydi. [stop] — faqat
/// [start] `ok` qaytargan chaqiruvchi chaqiradi (boshqaning audiosini yopmasin).
abstract class AgentAudio {
  Stream<Uint8List> get mic;
  Future<AgentAudioStart> start();
  Future<void> stop();
  Future<void> setMuted(bool muted);
  Future<void> play(Uint8List pcm, int sampleRate);
  Future<void> flush();
}

class MethodChannelAgentAudio implements AgentAudio {
  static const _channel = MethodChannel('tezkor/agent_voice');
  static const _events = EventChannel('tezkor/agent_voice/mic');

  Stream<Uint8List>? _mic;

  @override
  Stream<Uint8List> get mic =>
      _mic ??= _events.receiveBroadcastStream().where((e) => e is Uint8List).cast<Uint8List>().asBroadcastStream();

  @override
  Future<AgentAudioStart> start() async {
    try {
      final r = await _channel.invokeMethod<String>('start');
      return switch (r) {
        'ok' => AgentAudioStart.ok,
        'denied' => AgentAudioStart.denied,
        'busy' => AgentAudioStart.busy,
        _ => AgentAudioStart.failed,
      };
    } on PlatformException {
      return AgentAudioStart.failed;
    } on MissingPluginException {
      return AgentAudioStart.failed;
    }
  }

  Future<void> _call(String method, [Object? args]) async {
    try {
      await _channel.invokeMethod<void>(method, args);
    } on PlatformException {
      // Audio to'xtagan bo'lsa — jim.
    } on MissingPluginException {
      // Platformada yo'q.
    }
  }

  @override
  Future<void> stop() => _call('stop');

  @override
  Future<void> setMuted(bool muted) => _call('mute', muted);

  @override
  Future<void> play(Uint8List pcm, int sampleRate) => _call('play', {'bytes': pcm, 'rate': sampleRate});

  @override
  Future<void> flush() => _call('flush');
}

final agentAudioProvider = Provider<AgentAudio>((ref) => MethodChannelAgentAudio());

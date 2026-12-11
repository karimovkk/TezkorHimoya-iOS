import 'package:flutter/foundation.dart' show immutable;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// `GET /agent/voice/info` (kdoc §1, MD §8.2): ovozli yordamchi yoqilgan bo'lsa — javob, o'chiq — 404
/// `agent_voice_disabled` (ilova uni chizmaydi).
@immutable
class AgentVoiceInfo {
  const AgentVoiceInfo({
    this.wsPath = '/ws/agent/voice',
    this.sampleRate = 16000,
    this.ttsAvailable = false,
    this.ttsSampleRate = 24000,
    this.maxFrameBytes = 65536,
    this.maxSessionSeconds = 1800,
    this.bargeIn = true,
    this.callout = false,
    this.briefing = false,
    this.languages = const ['uz', 'ru'],
  });

  final String wsPath;
  final int sampleRate;
  final bool ttsAvailable;
  final int ttsSampleRate;
  final int maxFrameBytes;
  final int maxSessionSeconds;
  final bool bargeIn;
  final bool callout;
  final bool briefing;

  /// Variantlar (`uz_latn_new`, `uz_latn_old`, `uz_cyrl`, `ru`) yoki tillar.
  final List<String> languages;

  bool get russian => languages.any((l) => l.startsWith('ru'));

  factory AgentVoiceInfo.fromJson(Object? body) {
    final j = dict(body);
    final audio = dict(j['audio']);
    final tts = dict(j['tts']);
    final limits = dict(j['limits']);
    final path = str(j['ws_path']).trim();
    return AgentVoiceInfo(
      // Faqat nisbiy yo'l: socket hosti doim API hostidan (begona hostga token ketmasin).
      wsPath: path.startsWith('/') && !path.startsWith('//') ? path : '/ws/agent/voice',
      sampleRate: intOf(audio['sample_rate'], 16000),
      ttsAvailable: boolOf(tts['available']),
      ttsSampleRate: intOf(tts['sample_rate'], 24000),
      maxFrameBytes: intOf(audio['max_frame_bytes'], 65536),
      maxSessionSeconds: intOf(limits['max_session_seconds'], 1800),
      bargeIn: boolOf(j['barge_in'], true),
      callout: boolOf(j['callout']),
      briefing: boolOf(j['briefing']),
      languages: strList(j['languages']).isEmpty ? const ['uz', 'ru'] : strList(j['languages']),
    );
  }
}

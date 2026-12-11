import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'package:tezkor_himoya_app/core/calls/active_call.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import 'live_stt_api.dart';
import 'stt_preferences.dart';

/// Gapirib yozish (kd3.md) — faqat telefonda (audio native ko'prik orqali: `tezkor/agent_voice`). Testlarda o'chiq —
/// so'rov ham yuborilmaydi (o'z testlari almashtiradi).
final liveSttEnabledProvider = Provider<bool>(
  (ref) => !kIsWeb && (Platform.isIOS || Platform.isAndroid) && !Platform.environment.containsKey('FLUTTER_TEST'),
);

final liveSttApiProvider = Provider<LiveSttApi>((ref) => LiveSttApi(ref.watch(apiClientProvider)));

/// Kirgan hisob (sozlama, pilot va yopilish shu hisobniki — hisob almashsa qaytadan).
final liveSttAccountProvider = Provider<String?>(
  (ref) => ref.watch(sessionProvider.select((s) => s.isSignedIn ? s.user?.id : null)),
);

/// Socket hisobni rad etdi (qo'l berishda 403 — pilotda yo'q; `live_stt_disabled`): tugma shu hisob uchun yashirinadi.
/// Hisob almashsa yoki ilova qayta ochilsa — yana tekshiriladi.
class LiveSttClosed extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(liveSttAccountProvider);
    return false;
  }

  void close() => state = true;
}

final liveSttClosedProvider = NotifierProvider<LiveSttClosed, bool>(LiveSttClosed.new);

/// Sozlama va mavjudlik: null — gapirib yozish bu hisobda yo'q (bayroq o'chiq, pilotda emas, kirilmagan). Xato
/// (internet yo'q) — ham yo'q; keyingi chat ochilishida qayta so'raladi ([LiveSttPrefs.retry]).
class LiveSttPrefs extends AsyncNotifier<SttPreferences?> {
  @override
  Future<SttPreferences?> build() async {
    final account = ref.watch(liveSttAccountProvider);
    if (account == null || !ref.watch(liveSttEnabledProvider)) return null;
    final api = ref.read(liveSttApiProvider);
    final SttPreferences prefs;
    try {
      prefs = await api.preferences();
    } on ApiError catch (e) {
      // 404 — bayroq o'chiq (yoki eski backend), 403 — hisobga yopiq.
      if (e.status == 404 || e.status == 403) return null;
      rethrow;
    }
    if (!await api.inPilot()) return null;
    return prefs;
  }

  /// Oldingi o'qish xato bilan tugagan bo'lsa — qaytadan.
  void retry() {
    if (state.hasError && !state.isLoading) ref.invalidateSelf();
  }

  /// Tanlov darhol ko'rinadi, rad etilsa — avvalgisi qaytadi va xato chaqiruvchiga.
  Future<void> save(SttVariant v) async {
    final before = state.value;
    if (before == null) return;
    state = AsyncData(before.copyWith(variant: v, isDefault: false));
    try {
      final saved = await ref.read(liveSttApiProvider).save(v);
      if (ref.mounted) state = AsyncData(saved);
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }
}

final liveSttPrefsProvider = AsyncNotifierProvider<LiveSttPrefs, SttPreferences?>(LiveSttPrefs.new);

/// Gapirib yozish shu hisobda ochiq (tugma chiziladi): null — yo'q.
final liveSttAvailableProvider = Provider<SttPreferences?>((ref) {
  if (ref.watch(liveSttClosedProvider)) return null;
  return ref.watch(liveSttPrefsProvider).value;
});

/// Socket ochuvchi: token sarlavhada (`Authorization: Bearer`) — URL'ga va jurnallarga tushmaydi. Testlarda soxta.
typedef LiveSttConnector = WebSocketChannel Function(Uri uri, Map<String, String> headers);

final liveSttConnectorProvider = Provider<LiveSttConnector>(
  (ref) =>
      (uri, headers) => IOWebSocketChannel.connect(
        uri,
        headers: headers,
        connectTimeout: const Duration(seconds: 10),
        // Protokol ping'i: o'lik ulanish (tarmoq almashdi) tez seziladi.
        pingInterval: const Duration(seconds: 10),
      ),
);

/// Vaqt (testlarda soxta).
final liveSttClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Ilovadagi qo'ng'iroq audioni band qilgan (testlarda almashtiriladi).
final liveSttInCallProvider = Provider<bool>((ref) => ref.watch(activeCallProvider.select((c) => c != null)));

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show AppLifecycleListener;

import 'package:tezkor_himoya_app/core/calls/active_call.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/voice_note/voice_note_platform.dart';
import 'package:tezkor_himoya_app/core/voice_note/voice_player.dart';

class RecordingPlayerState {
  const RecordingPlayerState({
    this.id = '',
    this.loading = false,
    this.playing = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.rate = 1,
    this.failed = false,
  });

  /// Pleerdagi yozuv ('' — yo'q).
  final String id;
  final bool loading;
  final bool playing;
  final Duration position;
  final Duration duration;

  /// 1 / 1,5 / 2.
  final double rate;

  /// Yozuvni ochib bo'lmadi.
  final bool failed;

  double get progress {
    if (duration <= Duration.zero) return 0;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0, 1).toDouble();
  }

  RecordingPlayerState copyWith({bool? playing, Duration? position, Duration? duration, double? rate}) =>
      RecordingPlayerState(
        id: id,
        playing: playing ?? this.playing,
        position: position ?? this.position,
        duration: duration ?? this.duration,
        rate: rate ?? this.rate,
      );

  @override
  bool operator ==(Object other) =>
      other is RecordingPlayerState &&
      other.id == id &&
      other.loading == loading &&
      other.playing == playing &&
      other.position == position &&
      other.duration == duration &&
      other.rate == rate &&
      other.failed == failed;

  @override
  int get hashCode => Object.hash(id, loading, playing, position, duration, rate, failed);
}

/// Uchrashuv yozuvi pleeri (2026-11-30, egasi: "qulf ekranida podkastdek tinglash"): fayl diskdan
/// o'ynatiladi ([VoiceNotePlatform.loadFile] — katta WAV xotiraga o'qilmaydi), qulf ekrani, boshqaruv
/// markazi va AirPods tugmalari ham shu pleerni boshqaradi ([VoiceNotePlatform.setNowPlaying], iPhone).
///
/// Ilova fonga o'tsa — o'ynashda davom etadi (chat ovozli xabaridan farqi); oyna yopilsa (provayder
/// bo'shasa) — to'xtaydi. Native pleer bitta: yozuv ochilganda chat ovozi to'xtaydi, chatda ovoz
/// yoqilsa — yozuv pleeri bo'shaydi (native pleerni chat oldi). Qo'ng'iroq boshlansa — pauza.
///
/// Holat o'ynayotganda har [tick] da, pauzada har [idleTick] da o'qiladi (qulf ekranidan/AirPods'dan
/// bosilgani ham ko'rinsin); ilova ko'rinmasa — o'qilmaydi. O'zgarmasa holat yangilanmaydi.
final recordingPlayerProvider = NotifierProvider.autoDispose<RecordingPlayerController, RecordingPlayerState>(
  RecordingPlayerController.new,
);

class RecordingPlayerController extends Notifier<RecordingPlayerState> {
  static const tick = Duration(milliseconds: 250);
  static const idleTick = Duration(seconds: 1);
  static const skipStep = Duration(seconds: 15);
  static const rates = [1.0, 1.5, 2.0];

  late VoiceNotePlatform _platform;
  Timer? _timer;
  bool _polling = false;
  bool _visible = true;
  int _gen = 0;

  /// Native pleer bizniki (chat ovozi uni olmagan).
  bool _owns = false;
  AppLifecycleListener? _lifecycle;

  @override
  RecordingPlayerState build() {
    _platform = ref.read(voiceNotePlatformProvider);
    ref.listen(sessionProvider.select((s) => s.user?.id ?? ''), (_, _) => unawaited(_drop(release: true)));
    ref.listen<bool>(activeCallProvider.select((c) => c != null), (_, inCall) {
      if (inCall) unawaited(pause());
    });
    // Chatda ovozli xabar yoqildi — native pleerni u oldi.
    ref.listen<bool>(voicePlayerProvider.select((s) => s.id.isNotEmpty || s.loading), (_, busy) {
      if (busy && state.id.isNotEmpty) unawaited(_drop(release: false));
    });
    ref.onDispose(() {
      _gen++;
      _timer?.cancel();
      _timer = null;
      _lifecycle?.dispose();
      _lifecycle = null;
      if (_owns) unawaited(_platform.release().catchError((Object _) {}));
      _owns = false;
    });
    return const RecordingPlayerState();
  }

  /// Yozuvni ochib, boshidan o'ynatadi. [title] va [artist] — qulf ekranidagi yozuvlar.
  Future<void> open({required String id, required String path, required String title, required String artist}) async {
    _lifecycle ??= AppLifecycleListener(onHide: _onHide, onShow: _onShow);
    final gen = ++_gen;
    _stopTimer();
    final rate = state.rate;
    state = RecordingPlayerState(id: id, loading: true, rate: rate);
    try {
      // Native pleer bitta — chat ovozi to'xtaydi.
      await ref.read(voicePlayerProvider.notifier).stop();
      if (gen != _gen) return;
      final duration = await _platform.loadFile(path);
      if (gen != _gen) return;
      _owns = true;
      await _platform.setNowPlaying(title: title, artist: artist);
      await _platform.play(rate: rate, keepSession: ref.read(activeCallProvider) != null);
      if (gen != _gen) return;
      state = RecordingPlayerState(id: id, playing: true, duration: duration, rate: rate);
      _schedule();
    } catch (_) {
      if (gen != _gen) return;
      state = RecordingPlayerState(id: id, rate: rate, failed: true);
    }
  }

  Future<void> toggle() async => state.playing ? pause() : resume();

  Future<void> pause() async {
    if (!state.playing || !_owns) return;
    state = state.copyWith(playing: false);
    try {
      await _platform.pause();
    } on VoiceNoteException {
      // Pleer allaqachon to'xtagan.
    }
    _schedule();
  }

  Future<void> resume() async {
    if (state.id.isEmpty || state.loading || state.failed || !_owns) return;
    // Oxiriga yetgan yozuv — boshidan.
    if (state.duration > Duration.zero && state.position >= state.duration) await _seek(Duration.zero);
    try {
      await _platform.play(rate: state.rate, keepSession: ref.read(activeCallProvider) != null);
    } on VoiceNoteException {
      return;
    }
    state = state.copyWith(playing: true);
    _schedule();
  }

  /// [delta] ga suradi (15 s oldinga/orqaga).
  Future<void> skip(Duration delta) async {
    if (state.duration <= Duration.zero) return;
    final to = state.position + delta;
    await _seek(to < Duration.zero ? Duration.zero : (to > state.duration ? state.duration : to));
  }

  /// [fraction] (0..1) joyga.
  Future<void> seekFraction(double fraction) async {
    if (state.duration <= Duration.zero) return;
    await _seek(state.duration * fraction.clamp(0, 1).toDouble());
  }

  /// Tezlik: 1× → 1,5× → 2× → 1×.
  Future<void> cycleRate() async {
    final i = rates.indexOf(state.rate);
    final next = rates[(i + 1) % rates.length];
    state = state.copyWith(rate: next);
    if (!_owns) return;
    try {
      await _platform.setRate(next);
    } on VoiceNoteException {
      // Keyingi o'ynatishda qo'llanadi.
    }
  }

  Future<void> _seek(Duration to) async {
    if (!_owns) return;
    state = state.copyWith(position: to);
    try {
      await _platform.seek(to);
    } on VoiceNoteException {
      // Keyingi o'lchov haqiqiy joyni ko'rsatadi.
    }
  }

  Future<void> _drop({required bool release}) async {
    _gen++;
    _stopTimer();
    final owned = _owns;
    _owns = false;
    if (ref.mounted) state = RecordingPlayerState(rate: state.rate);
    if (release && owned) {
      try {
        await _platform.release();
      } on VoiceNoteException {
        // Ko'prik yo'q.
      }
    }
  }

  void _onHide() {
    _visible = false;
    _stopTimer();
  }

  void _onShow() {
    _visible = true;
    // Qulf ekranidan nima bosilgan bo'lsa — darhol.
    unawaited(_poll());
    _schedule();
  }

  void _schedule() {
    _stopTimer();
    if (!_visible || !_owns || state.id.isEmpty) return;
    _timer = Timer.periodic(state.playing ? tick : idleTick, (_) => unawaited(_poll()));
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _poll() async {
    if (_polling || !_owns || !ref.mounted) return;
    _polling = true;
    final gen = _gen;
    try {
      final s = await _platform.playStatus();
      if (gen != _gen || !ref.mounted) return;
      if (s == null) {
        await _drop(release: false);
        return;
      }
      final wasPlaying = state.playing;
      final next = state.copyWith(
        playing: s.playing,
        position: s.completed ? state.duration : s.position,
        duration: s.duration > Duration.zero ? s.duration : state.duration,
      );
      if (next != state) state = next;
      // O'ynash/pauza boshqa joydan almashdi (qulf ekrani, AirPods) — o'qish tezligi ham.
      if (wasPlaying != s.playing) _schedule();
    } on VoiceNoteException {
      // Bir o'lchov o'tkazib yuboriladi.
    } finally {
      _polling = false;
    }
  }
}

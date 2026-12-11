import AVFoundation
import Flutter
import MediaPlayer
import UIKit

/// Ovozli xabar — kanal `tezkor/voice_note` (Dart: `lib/core/voice_note/voice_note_platform.dart`).
///
/// Yozish: `AVAudioRecorder`, AAC `.m4a`, 44,1 kHz mono, ~64 kbit/s, ovoz balandligi
/// (metering) to'lqin uchun. Qo'ng'iroq ovozi ishlayotganda (LiveKit/WebRTC sessiyasi faol)
/// yozilmaydi — `in_call`; sessiya qo'ng'iroqdan tortib olinmaydi.
/// Tinglash: bitta `AVAudioPlayer`, ovoz baytlari xotiradan (diskka yozilmaydi), tezlik
/// 1–2×. Qo'ng'iroq paytida (`keepSession`) sessiyaga tegilmaydi — ovoz qo'ng'iroq yo'lidan.
/// Ish tugagach sessiya bo'shatiladi (boshqa ilova musiqasi qaytadi).
///
/// Metodlar: `micPermission`, `requestMicPermission` → "granted" | "denied" | "undetermined";
/// `startRecording {path}`, `pauseRecording`, `resumeRecording`,
/// `recordingStatus` → `{elapsedMs, level 0..1, recording}`, `stopRecording` → `{path, durationMs}`
/// yoki nil, `cancelRecording`; `probe {bytes, hint}` → ms yoki nil; `load {bytes, hint}` → ms;
/// `play {rate, keepSession}`, `pause`, `seek {ms}`, `setRate {rate}`,
/// `playStatus` → `{positionMs, durationMs, playing, completed}` yoki nil, `release`;
/// `openSettings` → Bool. Xatolar: `permission_denied`, `in_call`, `busy`, `failed`.
/// Hech narsa log qilinmaydi.
///
/// Uchrashuv yozuvlari (2026-11-30, "podkastdek"): `loadFile {path}` → ms (katta WAV xotiraga
/// o'qilmaydi), `nowPlaying {title, artist}` — qulf ekrani, boshqaruv markazi va AirPods
/// tugmalari (o'ynatish/pauza, 15 s oldinga/orqaga, chiziq bo'ylab surish) shu pleerni
/// boshqaradi; `clearNowPlaying` (va `release`) — o'chadi. Bu rejimda quloqqa tutish yo'q va
/// pauzada sessiya bo'shatilmaydi (qulf ekranidan davom ettirish mumkin).
final class VoiceNoteBridge: NSObject, FlutterPlugin, AVAudioPlayerDelegate {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "tezkor/voice_note", binaryMessenger: registrar.messenger())
    let instance = VoiceNoteBridge()
    registrar.addMethodCallDelegate(instance, channel: channel)
    NotificationCenter.default.addObserver(
      instance, selector: #selector(interruption(_:)),
      name: AVAudioSession.interruptionNotification, object: nil)
  }

  private var recorder: AVAudioRecorder?
  private var recordPath: String?

  /// Yozilgan vaqt: tugagan bo'laklar va joriy bo'lak boshi (pauzalar hisoblanmaydi).
  private var recorded: TimeInterval = 0
  private var segmentStart: Date?

  private var player: AVAudioPlayer?
  private var completed = false

  /// Oxirgi o'ynatish tezligi (qulf ekranidan davom ettirilganda).
  private var lastRate: Float = 1

  /// Qulf ekranidagi pleer ma'lumoti (nom, kim) — bor bo'lsa "podkast" rejimi.
  private var nowPlaying: [String: Any]?
  private var remoteTargets: [(MPRemoteCommand, Any)] = []
  private var podcast: Bool { nowPlaying != nil }

  /// Sessiyani biz o'zgartirdik (yozish yoki tinglash) — ish tugagach bo'shatiladi.
  private var sessionOwned = false
  private var releaseWork: DispatchWorkItem?

  /// "Quloqqa tutib eshitish" (2026-11-26, Telegram'dagidek): ovozli xabar o'ynayotganda yaqinlik
  /// sensori yoqiladi; telefon quloqqa tutilsa (ekran o'chadi) ovoz quloq karnayiga, uzoqlashsa —
  /// yana karnayga o'tadi. Qo'ng'iroq va yozuv paytida sessiyaga tegilmaydi.
  private var proximityOn = false
  private var nearEar = false

  private func setProximity(_ on: Bool) {
    guard on != proximityOn else { return }
    proximityOn = on
    let device = UIDevice.current
    if on {
      device.isProximityMonitoringEnabled = true
      guard device.isProximityMonitoringEnabled else {
        proximityOn = false
        return
      }
      NotificationCenter.default.addObserver(
        self, selector: #selector(proximityChanged),
        name: UIDevice.proximityStateDidChangeNotification, object: device)
    } else {
      NotificationCenter.default.removeObserver(self, name: UIDevice.proximityStateDidChangeNotification, object: device)
      device.isProximityMonitoringEnabled = false
      if nearEar { route(toEar: false) }
    }
  }

  @objc private func proximityChanged() {
    let near = UIDevice.current.proximityState
    guard near != nearEar else { return }
    route(toEar: near)
  }

  private func route(toEar: Bool) {
    nearEar = toEar
    guard sessionOwned, recorder == nil, !Self.callAudioActive() else { return }
    let session = AVAudioSession.sharedInstance()
    do {
      if toEar {
        // `.playAndRecord` + `.voiceChat` — ovoz quloq karnayidan (yoki ulangan quloqchindan).
        try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.allowBluetoothHFP])
        try session.overrideOutputAudioPort(.none)
      } else {
        try session.setCategory(.playback, mode: .spokenAudio, options: [])
      }
      try session.setActive(true)
    } catch {
      // Yo'nalish o'zgarmadi — joriy karnayda davom etadi.
    }
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    switch call.method {
    case "micPermission":
      result(Self.permission())
    case "requestMicPermission":
      requestPermission(result)
    case "startRecording":
      start(path: args?["path"] as? String, result: result)
    case "pauseRecording":
      if let rec = recorder, rec.isRecording {
        closeSegment()
        rec.pause()
      }
      result(nil)
    case "resumeRecording":
      resume(result)
    case "recordingStatus":
      result(recordingStatus())
    case "stopRecording":
      result(stop())
    case "cancelRecording":
      cancel()
      result(nil)
    case "probe":
      result(probe(args))
    case "load":
      load(args, result: result)
    case "loadFile":
      loadFile(args, result: result)
    case "nowPlaying":
      setNowPlaying(title: (args?["title"] as? String) ?? "", artist: (args?["artist"] as? String) ?? "")
      result(nil)
    case "clearNowPlaying":
      clearNowPlaying()
      result(nil)
    case "play":
      play(rate: (args?["rate"] as? NSNumber)?.floatValue ?? 1, keepSession: (args?["keepSession"] as? Bool) ?? false, result: result)
    case "pause":
      pausePlayback()
      result(nil)
    case "seek":
      if let p = player, let ms = (args?["ms"] as? NSNumber)?.doubleValue {
        p.currentTime = max(0, min(p.duration, ms / 1000))
        completed = false
        refreshNowPlaying()
      }
      result(nil)
    case "setRate":
      if let p = player, let rate = (args?["rate"] as? NSNumber)?.floatValue {
        p.rate = max(0.5, min(2, rate))
        lastRate = p.rate
        refreshNowPlaying()
      }
      result(nil)
    case "playStatus":
      result(playStatus())
    case "release":
      releasePlayer()
      result(nil)
    case "openSettings":
      if let url = URL(string: UIApplication.openSettingsURLString) {
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
        result(true)
      } else {
        result(false)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Ruxsat

  private static func permission() -> String {
    if #available(iOS 17.0, *) {
      switch AVAudioApplication.shared.recordPermission {
      case .granted: return "granted"
      case .undetermined: return "undetermined"
      default: return "denied"
      }
    }
    switch AVAudioSession.sharedInstance().recordPermission {
    case .granted: return "granted"
    case .undetermined: return "undetermined"
    default: return "denied"
    }
  }

  private func requestPermission(_ result: @escaping FlutterResult) {
    let done: (Bool) -> Void = { ok in
      DispatchQueue.main.async { result(ok ? "granted" : "denied") }
    }
    if #available(iOS 17.0, *) {
      AVAudioApplication.requestRecordPermission(completionHandler: done)
    } else {
      AVAudioSession.sharedInstance().requestRecordPermission(done)
    }
  }

  // MARK: - Yozish

  private func start(path: String?, result: @escaping FlutterResult) {
    guard let path, !path.isEmpty else { return result(FlutterError(code: "failed", message: nil, details: nil)) }
    if recorder != nil { return result(FlutterError(code: "busy", message: nil, details: nil)) }
    if Self.callAudioActive() { return result(FlutterError(code: "in_call", message: nil, details: nil)) }
    if Self.permission() != "granted" {
      return result(FlutterError(code: "permission_denied", message: nil, details: nil))
    }
    releasePlayer()
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetoothHFP])
      try session.setActive(true)
      sessionOwned = true
      releaseWork?.cancel()
      releaseWork = nil
    } catch {
      return result(FlutterError(code: "failed", message: nil, details: nil))
    }
    let url = URL(fileURLWithPath: path)
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    let settings: [String: Any] = [
      AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
      AVSampleRateKey: 44_100.0,
      AVNumberOfChannelsKey: 1,
      AVEncoderBitRateKey: 64_000,
      AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
    ]
    guard let rec = try? AVAudioRecorder(url: url, settings: settings) else {
      releaseSessionSoon()
      return result(FlutterError(code: "failed", message: nil, details: nil))
    }
    rec.isMeteringEnabled = true
    guard rec.prepareToRecord(), rec.record() else {
      rec.deleteRecording()
      releaseSessionSoon()
      return result(FlutterError(code: "failed", message: nil, details: nil))
    }
    recorder = rec
    recordPath = path
    recorded = 0
    segmentStart = Date()
    result(nil)
  }

  private func resume(_ result: @escaping FlutterResult) {
    guard let rec = recorder else { return result(FlutterError(code: "failed", message: nil, details: nil)) }
    if rec.isRecording { return result(nil) }
    if Self.callAudioActive() { return result(FlutterError(code: "in_call", message: nil, details: nil)) }
    try? AVAudioSession.sharedInstance().setActive(true)
    guard rec.record() else { return result(FlutterError(code: "failed", message: nil, details: nil)) }
    segmentStart = Date()
    result(nil)
  }

  /// Joriy bo'lak yopiladi (pauza, to'xtash yoki tizim to'xtatgani).
  private func closeSegment() {
    if let started = segmentStart {
      recorded += Date().timeIntervalSince(started)
      segmentStart = nil
    }
  }

  private func elapsed() -> TimeInterval {
    recorded + (segmentStart.map { Date().timeIntervalSince($0) } ?? 0)
  }

  private func recordingStatus() -> [String: Any] {
    guard let rec = recorder else { return ["elapsedMs": 0, "level": 0.0, "recording": false] }
    // Tizim to'xtatgan (GSM qo'ng'iroq va h.k.) — bo'lak yopiladi.
    if !rec.isRecording { closeSegment() }
    var level = 0.0
    if rec.isRecording {
      rec.updateMeters()
      let db = Double(rec.averagePower(forChannel: 0))
      // −50 dB (jimlik) … 0 dB → 0 … 1; nutq odatda 0,35–0,8.
      level = max(0, min(1, (db + 50) / 50))
    }
    return ["elapsedMs": Int(elapsed() * 1000), "level": level, "recording": rec.isRecording]
  }

  private func stop() -> [String: Any]? {
    guard let rec = recorder, let path = recordPath else { return nil }
    closeSegment()
    let measured = recorded
    rec.stop()
    recorder = nil
    recordPath = nil
    releaseSessionSoon()
    let url = URL(fileURLWithPath: path)
    let size = (try? FileManager.default.attributesOfItem(atPath: path)[.size] as? NSNumber)?.intValue ?? 0
    if size <= 0 {
      try? FileManager.default.removeItem(at: url)
      return nil
    }
    let duration = (try? AVAudioPlayer(contentsOf: url))?.duration ?? measured
    return ["path": path, "durationMs": Int((duration > 0 ? duration : measured) * 1000)]
  }

  private func cancel() {
    guard let rec = recorder else { return }
    rec.stop()
    rec.deleteRecording()
    recorder = nil
    recordPath = nil
    segmentStart = nil
    recorded = 0
    releaseSessionSoon()
  }

  // MARK: - Tinglash

  private static func fileType(_ hint: String) -> String? {
    switch hint.lowercased() {
    case "m4a", "mp4", "aac": return AVFileType.m4a.rawValue
    case "caf": return AVFileType.caf.rawValue
    case "mp3": return AVFileType.mp3.rawValue
    case "wav": return AVFileType.wav.rawValue
    default: return nil
    }
  }

  private func probe(_ args: [String: Any]?) -> Any? {
    guard let data = (args?["bytes"] as? FlutterStandardTypedData)?.data else { return nil }
    let hint = Self.fileType((args?["hint"] as? String) ?? "")
    guard let p = try? AVAudioPlayer(data: data, fileTypeHint: hint), p.duration > 0 else { return nil }
    return Int(p.duration * 1000)
  }

  private func load(_ args: [String: Any]?, result: @escaping FlutterResult) {
    releasePlayer()
    guard let data = (args?["bytes"] as? FlutterStandardTypedData)?.data else {
      return result(FlutterError(code: "failed", message: nil, details: nil))
    }
    let hint = Self.fileType((args?["hint"] as? String) ?? "")
    guard let p = try? AVAudioPlayer(data: data, fileTypeHint: hint) else {
      return result(FlutterError(code: "failed", message: nil, details: nil))
    }
    p.enableRate = true
    p.delegate = self
    p.prepareToPlay()
    player = p
    completed = false
    result(Int(p.duration * 1000))
  }

  private func play(rate: Float, keepSession: Bool, result: @escaping FlutterResult) {
    guard startPlayback(rate: rate, keepSession: keepSession) else {
      return result(FlutterError(code: "failed", message: nil, details: nil))
    }
    result(nil)
  }

  /// O'ynatadi (Dart'dan yoki qulf ekranidan). false — pleer yo'q yoki boshlanmadi.
  @discardableResult
  private func startPlayback(rate: Float, keepSession: Bool) -> Bool {
    guard let p = player else { return false }
    // Qo'ng'iroq va yozuv paytida sessiyaga tegilmaydi.
    if !keepSession && recorder == nil && !Self.callAudioActive() {
      let session = AVAudioSession.sharedInstance()
      do {
        try session.setCategory(.playback, mode: .spokenAudio, options: [])
        try session.setActive(true)
        sessionOwned = true
        releaseWork?.cancel()
        releaseWork = nil
      } catch {
        // Sessiya o'zgarmadi — joriy sessiyada o'ynaydi.
      }
    }
    p.rate = max(0.5, min(2, rate))
    lastRate = p.rate
    completed = false
    guard p.play() else { return false }
    // Sessiya biznikida (qo'ng'iroq va yozuv yo'q) — quloqqa tutib eshitish mumkin (yozuvlarda — yo'q).
    if sessionOwned && recorder == nil && !keepSession && !podcast { setProximity(true) }
    refreshNowPlaying()
    return true
  }

  private func pausePlayback() {
    player?.pause()
    setProximity(false)
    // Yozuv tinglanayotgan bo'lsa sessiya qoladi — qulf ekranidan davom ettirish mumkin.
    if !podcast { releaseSessionSoon() }
    refreshNowPlaying()
  }

  private func loadFile(_ args: [String: Any]?, result: @escaping FlutterResult) {
    releasePlayer()
    guard let path = args?["path"] as? String, !path.isEmpty,
          let p = try? AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
    else {
      return result(FlutterError(code: "failed", message: nil, details: nil))
    }
    p.enableRate = true
    p.delegate = self
    p.prepareToPlay()
    player = p
    completed = false
    result(Int(p.duration * 1000))
  }

  // MARK: - Qulf ekrani (Now Playing)

  private func setNowPlaying(title: String, artist: String) {
    var info: [String: Any] = [
      MPMediaItemPropertyTitle: title,
      MPMediaItemPropertyArtist: artist,
      MPNowPlayingInfoPropertyMediaType: MPNowPlayingInfoMediaType.audio.rawValue,
    ]
    if let art = Self.artwork() { info[MPMediaItemPropertyArtwork] = art }
    nowPlaying = info
    setProximity(false)
    enableRemote()
    refreshNowPlaying()
  }

  private func clearNowPlaying() {
    guard nowPlaying != nil else { return }
    nowPlaying = nil
    disableRemote()
    MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    if player?.isPlaying != true { releaseSessionSoon() }
  }

  private func refreshNowPlaying() {
    guard var info = nowPlaying else { return }
    if let p = player {
      info[MPMediaItemPropertyPlaybackDuration] = p.duration
      info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = p.currentTime
      info[MPNowPlayingInfoPropertyPlaybackRate] = p.isPlaying ? Double(p.rate) : 0.0
      info[MPNowPlayingInfoPropertyDefaultPlaybackRate] = 1.0
    }
    MPNowPlayingInfoCenter.default().nowPlayingInfo = info
  }

  private func enableRemote() {
    guard remoteTargets.isEmpty else { return }
    let c = MPRemoteCommandCenter.shared()
    func add(_ command: MPRemoteCommand, _ handler: @escaping (MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus) {
      command.isEnabled = true
      remoteTargets.append((command, command.addTarget(handler: handler)))
    }
    add(c.playCommand) { [weak self] _ in
      guard let self else { return .commandFailed }
      return self.startPlayback(rate: self.lastRate, keepSession: false) ? .success : .commandFailed
    }
    add(c.pauseCommand) { [weak self] _ in
      self?.pausePlayback()
      return .success
    }
    add(c.togglePlayPauseCommand) { [weak self] _ in
      guard let self, let p = self.player else { return .commandFailed }
      if p.isPlaying {
        self.pausePlayback()
        return .success
      }
      return self.startPlayback(rate: self.lastRate, keepSession: false) ? .success : .commandFailed
    }
    c.skipForwardCommand.preferredIntervals = [15]
    c.skipBackwardCommand.preferredIntervals = [15]
    add(c.skipForwardCommand) { [weak self] _ in self?.skip(by: 15) ?? .commandFailed }
    add(c.skipBackwardCommand) { [weak self] _ in self?.skip(by: -15) ?? .commandFailed }
    add(c.changePlaybackPositionCommand) { [weak self] event in
      guard let self, let p = self.player, let e = event as? MPChangePlaybackPositionCommandEvent else {
        return .commandFailed
      }
      p.currentTime = max(0, min(p.duration, e.positionTime))
      self.completed = false
      self.refreshNowPlaying()
      return .success
    }
    // Navbatdagi/oldingi yozuv yo'q — tugmalar o'rnida 15 s.
    c.nextTrackCommand.isEnabled = false
    c.previousTrackCommand.isEnabled = false
  }

  private func disableRemote() {
    for (command, token) in remoteTargets {
      command.removeTarget(token)
      command.isEnabled = false
    }
    remoteTargets = []
  }

  private func skip(by seconds: TimeInterval) -> MPRemoteCommandHandlerStatus {
    guard let p = player else { return .commandFailed }
    p.currentTime = max(0, min(p.duration, p.currentTime + seconds))
    completed = false
    refreshNowPlaying()
    return .success
  }

  /// Qulf ekranidagi rasm: brend ko'ki fonida oq qalqon (`assets/images/logo/mark_dark.png`).
  private static func artwork() -> MPMediaItemArtwork? {
    let key = FlutterDartProject.lookupKey(forAsset: "assets/images/logo/mark_dark.png")
    guard let path = Bundle.main.path(forResource: key, ofType: nil), let mark = UIImage(contentsOfFile: path) else {
      return nil
    }
    let side: CGFloat = 600
    let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side)).image { ctx in
      UIColor(red: 0, green: 0x55 / 255.0, blue: 0xF0 / 255.0, alpha: 1).setFill()
      ctx.fill(CGRect(x: 0, y: 0, width: side, height: side))
      let box = side * 0.56
      let k = min(box / mark.size.width, box / mark.size.height)
      let w = mark.size.width * k
      let h = mark.size.height * k
      mark.draw(in: CGRect(x: (side - w) / 2, y: (side - h) / 2, width: w, height: h))
    }
    return MPMediaItemArtwork(boundsSize: image.size) { _ in image }
  }

  private func playStatus() -> [String: Any]? {
    guard let p = player else { return nil }
    return [
      "positionMs": Int(p.currentTime * 1000),
      "durationMs": Int(p.duration * 1000),
      "playing": p.isPlaying,
      "completed": completed,
    ]
  }

  private func releasePlayer() {
    setProximity(false)
    clearNowPlaying()
    guard let p = player else { return }
    p.stop()
    p.delegate = nil
    player = nil
    completed = false
    releaseSessionSoon()
  }

  func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
    // Navbatdagi ovoz (agar bo'lsa) Dart'dan yana `play` bilan yoqadi.
    setProximity(false)
    completed = true
    player.currentTime = 0
    if !podcast { releaseSessionSoon() }
    refreshNowPlaying()
  }

  // MARK: - Sessiya

  /// Yozish va tinglash tugagach (0,6 s dan keyin) sessiya bo'shatiladi; bu orada
  /// qo'ng'iroq boshlangan yoki yana o'ynatilgan bo'lsa — tegilmaydi.
  private func releaseSessionSoon() {
    guard sessionOwned else { return }
    releaseWork?.cancel()
    let work = DispatchWorkItem { [weak self] in
      guard let self, self.sessionOwned else { return }
      self.releaseWork = nil
      if self.recorder != nil || self.player?.isPlaying == true || Self.callAudioActive() { return }
      self.sessionOwned = false
      try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
    releaseWork = work
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6, execute: work)
  }

  @objc private func interruption(_ note: Notification) {
    guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
          AVAudioSession.InterruptionType(rawValue: raw) == .began
    else { return }
    DispatchQueue.main.async { [weak self] in
      guard let self else { return }
      // Tizim to'xtatdi (GSM qo'ng'iroq, Siri): yozuv pauzada qoladi, pleer to'xtaydi.
      if self.recorder != nil { self.closeSegment() }
      self.sessionOwned = false
      self.refreshNowPlaying()
    }
  }

  /// Qo'ng'iroq ovozi ishlayapti: WebRTC (LiveKit) sessiyasi faol yoki ovozli AI yordamchi (`AgentVoiceBridge`)
  /// gaplashmoqda — sessiyaga tegilmaydi.
  private static func callAudioActive() -> Bool {
    AgentVoiceBridge.isRunning || CallTonesBridge.webrtcAudioActive()
  }
}

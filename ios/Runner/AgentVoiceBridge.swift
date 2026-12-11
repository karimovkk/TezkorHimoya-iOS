import AVFoundation
import Flutter
import UIKit

/// Ovozli AI yordamchi (backend `517cf9b`, MD `kdoc.md` §1, §11): mikrofon → 16 kHz mono PCM16 bo'laklari (100 ms,
/// 3200 bayt; EventChannel `tezkor/agent_voice/mic`) va javob ovozi — PCM16 ijrosi (tezligi har javobda keladi).
/// Tizim aks-sado bostirishi yoqilgan (`voiceChat` + `setVoiceProcessingEnabled`): agentning o'z ovozi mikrofonga
/// qaytib, uni to'xtatib qo'ymaydi. Ovoz hech qayerga yozilmaydi va log qilinmaydi.
///
/// Kanal `tezkor/agent_voice`: `start` → "ok" | "denied" | "busy" | "failed"; `stop`; `mute(Bool)` (ovozsizda
/// bo'lak yuborilmaydi); `play({bytes, rate})`; `flush` (barge-in: navbatdagi ovoz darhol tashlanadi).
/// "busy" — ovoz boshqa egada (LiveKit/WebRTC yoki telefon qo'ng'irog'i, yordamchining o'zi ishlab turibdi):
/// hech narsa o'zgarmaydi. Oqim xatolari: "interrupted" (tizim ovozni oldi), "audio_lost" (ovoz o'ldi va
/// tiklanmadi) — ikkalasidan keyin `stop`dagidek yopiladi, o'zi qayta boshlanmaydi (seansni Dart tugatadi).
/// Sessiya faqat o'zimiz yoqqan bo'lsak va LiveKit uni olmagan bo'lsa o'chiriladi. Ishlayotganda ([isRunning])
/// jiringlash va ovozli xabar buni qo'ng'iroq deb biladi va sessiyaga tegmaydi; to'xtaganda
/// [didStopNotification] — jiringlash o'z yo'liga qaytadi.
final class AgentVoiceBridge: NSObject, FlutterStreamHandler {
  static func register(with registrar: FlutterPluginRegistrar) {
    let bridge = AgentVoiceBridge()
    let channel = FlutterMethodChannel(name: "tezkor/agent_voice", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in bridge.handle(call, result) }
    let events = FlutterEventChannel(name: "tezkor/agent_voice/mic", binaryMessenger: registrar.messenger())
    events.setStreamHandler(bridge)
    shared = bridge
  }

  private static var shared: AgentVoiceBridge?

  /// Yordamchi ishlayapti: muvaffaqiyatli `start`dan yopilguncha. `CallTonesBridge` va `VoiceNoteBridge` shu
  /// payt sessiyaga tegmaydi. Faqat asosiy oqimda.
  private(set) static var isRunning = false

  /// Yordamchi to'xtadi (ishlab turgan seans yopildi). Sessiya o'chganda uning ovoz yo'lida chalinayotgan
  /// jiringlash ham to'xtaydi — `CallTonesBridge` uni odatdagi yo'lda davom ettiradi.
  static let didStopNotification = Notification.Name("AgentVoiceBridge.didStop")

  private static let micRate: Double = 16000
  private static let chunkBytes = 3200
  /// Javob `rate` siz kelsa (backend standarti).
  private static let defaultPlayRate = 16000
  /// Xato tezlik katta bufer ajratib yubormasin.
  private static let playRates = 8000...96000
  /// Qurilma almashuvidan tiklash: 10 s ichida ko'pi bilan shuncha marta, keyin "audio_lost".
  private static let maxRecoveries = 5
  private static let micFormat = AVAudioFormat(
    commonFormat: .pcmFormatInt16, sampleRate: AgentVoiceBridge.micRate, channels: 1, interleaved: true)!

  private struct SetupFailed: Error {}

  private var engine: AVAudioEngine?
  private var player: AVAudioPlayerNode?
  private var playFormat: AVAudioFormat?
  private var playConverters: [Int: AVAudioConverter] = [:]
  /// Mikrofon tapi o'rnatilgan va uning formati.
  private var tapFormat: AVAudioFormat?
  private var sink: FlutterEventSink?
  private var pending = Data()
  private var muted = false
  /// Ruxsat so'ralmoqda (`start` javobi hali qaytmagan).
  private var starting = false
  /// Sessiyani shu ko'prik yoqqan (`setActive(true)` o'tgan) — yopishda faqat shunda o'chiriladi.
  private var sessionOwned = false
  private var observers: [NSObjectProtocol] = []
  /// Har dvigatel yangi avlod: eski tap bo'laklari va bildirishnomalar yangisiga tegmaydi.
  private var generation = 0
  private var recoveries: [Date] = []

  // MARK: - FlutterStreamHandler

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    return nil
  }

  // MARK: - Kanal

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "start":
      start(result)
    case "stop":
      teardown()
      result(nil)
    case "mute":
      let value = (call.arguments as? Bool) ?? false
      // Ovozsizgacha yig'ilgan qoldiq keyingi gapga qo'shilmasin.
      if value != muted { pending.removeAll() }
      muted = value
      result(nil)
    case "play":
      let args = call.arguments as? [String: Any] ?? [:]
      if let data = (args["bytes"] as? FlutterStandardTypedData)?.data {
        play(data, rate: (args["rate"] as? Int) ?? Self.defaultPlayRate)
      }
      result(nil)
    case "flush":
      flush()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func permission(_ done: @escaping (Bool) -> Void) {
    if #available(iOS 17.0, *) {
      switch AVAudioApplication.shared.recordPermission {
      case .granted: return done(true)
      case .denied: return done(false)
      default: AVAudioApplication.requestRecordPermission { ok in DispatchQueue.main.async { done(ok) } }
      }
    } else {
      switch AVAudioSession.sharedInstance().recordPermission {
      case .granted: return done(true)
      case .denied: return done(false)
      default: AVAudioSession.sharedInstance().requestRecordPermission { ok in DispatchQueue.main.async { done(ok) } }
      }
    }
  }

  private func start(_ result: @escaping FlutterResult) {
    // Ovoz boshqa egada: LiveKit qo'ng'irog'i yoki yordamchi allaqachon ishlayapti — sessiyaga tegilmaydi.
    if engine != nil || starting || CallTonesBridge.webrtcAudioActive() { return result("busy") }
    starting = true
    permission { [weak self] granted in
      guard let self else { return result("failed") }
      self.starting = false
      guard granted else { return result("denied") }
      result(self.open())
    }
  }

  /// Sessiya va dvigatel → "ok" | "busy" | "failed". Bo'lmasa hammasi avvalgi holatiga qaytadi.
  private func open() -> String {
    // Ruxsat so'ralayotganda qo'ng'iroq boshlangan bo'lishi mumkin.
    if engine != nil || CallTonesBridge.webrtcAudioActive() { return "busy" }
    let session = AVAudioSession.sharedInstance()
    let category = session.category
    let mode = session.mode
    let options = session.categoryOptions
    func undo(_ outcome: String) -> String {
      if sessionOwned || engine != nil { teardown() }
      try? session.setCategory(category, mode: mode, options: options)
      return outcome
    }
    do {
      try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker, .allowBluetoothHFP])
      try session.setActive(true)
    } catch {
      // Telefon (boshqa ilova) qo'ng'irog'i yoki Siri mikrofonni ushlab turibdi.
      let code = AVAudioSession.ErrorCode(rawValue: (error as NSError).code)
      return undo(code == .insufficientPriority || code == .siriIsRecording ? "busy" : "failed")
    }
    sessionOwned = true
    do {
      try startEngine()
    } catch {
      return undo("failed")
    }
    Self.isRunning = true
    return "ok"
  }

  private func startEngine() throws {
    generation &+= 1
    let engine = AVAudioEngine()
    self.engine = engine
    let input = engine.inputNode
    // Tizim AEC va shovqinni bostirish (agentning ovozi mikrofonga qaytmasin).
    try input.setVoiceProcessingEnabled(true)
    let player = AVAudioPlayerNode()
    engine.attach(player)
    self.player = player
    let out = engine.mainMixerNode.outputFormat(forBus: 0)
    guard
      let format = AVAudioFormat(
        commonFormat: .pcmFormatFloat32, sampleRate: out.sampleRate > 0 ? out.sampleRate : 48000, channels: 1,
        interleaved: false)
    else { throw SetupFailed() }
    engine.connect(player, to: engine.mainMixerNode, format: format)
    playFormat = format
    try installMicTap(on: input)
    observe(engine)
    engine.prepare()
    try engine.start()
    pending.removeAll()
    resumePlayer()
  }

  /// Mikrofon tapi apparat formatida — kirish tugunining `inputFormat`i. Kirish tuguni formatni o'zgartirmaydi,
  /// `outputFormat`da esa qurilma almashgandan keyin ham tap avval qo'ygan eski format qoladi: tezligi apparatnikidan
  /// farq qilsa yoki format noto'g'ri bo'lsa (0 Hz, 0 kanal) `installTap` ushlab bo'lmaydigan ObjC istisno bilan
  /// yiqiladi.
  private func installMicTap(on input: AVAudioInputNode) throws {
    let hw = input.inputFormat(forBus: 0)
    guard hw.sampleRate > 0, hw.channelCount > 0,
      let converter = AVAudioConverter(from: hw, to: Self.micFormat)
    else { throw SetupFailed() }
    let gen = generation
    // O'zgartirgich tapning o'zida: asosiy oqim uni almashtirganda tap oqimi bilan to'qnashmaydi.
    input.installTap(onBus: 0, bufferSize: 1024, format: hw) { [weak self] buffer, _ in
      self?.capture(buffer, converter, gen)
    }
    tapFormat = hw
  }

  /// Uzilish, qurilma almashuvi (AirPods, mashina) va media xizmatlari. Hammasi asosiy oqimga asinxron o'tadi:
  /// dvigatel bildirishnomasi ichki navbatda keladi, u yerda dvigatel to'xtatilmaydi va bo'shatilmaydi (deadlock).
  private func observe(_ engine: AVAudioEngine) {
    let gen = generation
    let center = NotificationCenter.default
    func on(
      _ name: Notification.Name, _ object: AnyObject?, _ handler: @escaping (AgentVoiceBridge, Notification) -> Void
    ) {
      let token = center.addObserver(forName: name, object: object, queue: nil) { [weak self] note in
        DispatchQueue.main.async {
          // `note` (va undagi dvigatel) shu yergacha ushlanadi — ichki navbatda bo'shatilmaydi.
          guard let self, self.generation == gen, self.engine != nil else { return }
          handler(self, note)
        }
      }
      observers.append(token)
    }
    on(AVAudioSession.interruptionNotification, nil) { bridge, note in bridge.interrupted(note) }
    on(.AVAudioEngineConfigurationChange, engine) { bridge, _ in bridge.reconfigure() }
    on(AVAudioSession.mediaServicesWereLostNotification, nil) { bridge, _ in bridge.lose("audio_lost", dead: true) }
    on(AVAudioSession.mediaServicesWereResetNotification, nil) { bridge, _ in bridge.lose("audio_lost", dead: true) }
  }

  /// Tizim ovozni oldi (telefon qo'ng'irog'i, Siri): seans tugaydi, `.ended`da o'zi qayta boshlanmaydi.
  private func interrupted(_ note: Notification) {
    guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
      AVAudioSession.InterruptionType(rawValue: raw) == .began
    else { return }
    lose("interrupted")
  }

  /// AirPods yoki mashina ulandi/uzildi: apparat formati o'zgardi va dvigatel o'zi to'xtadi. Tap yangi apparat
  /// formatida qayta o'rnatiladi va dvigatel qayta yoqiladi; bo'lmasa — yangi dvigatel, u ham bo'lmasa — "audio_lost".
  private func reconfigure() {
    guard let engine, let player else { return }
    let input = engine.inputNode
    // Dvigatel to'xtamagan, apparat formati o'sha — tiklash shart emas.
    if engine.isRunning, let tapFormat, input.inputFormat(forBus: 0).isEqual(tapFormat) { return resumePlayer() }
    let now = Date()
    recoveries = recoveries.filter { now.timeIntervalSince($0) < 10 } + [now]
    // Fonda mikrofon qayta yoqilmaydi; tinimsiz almashuvdan tiklanmaymiz.
    guard UIApplication.shared.applicationState != .background, recoveries.count <= Self.maxRecoveries else {
      return lose("audio_lost")
    }
    if engine.isRunning { engine.stop() }
    if tapFormat != nil {
      input.removeTap(onBus: 0)
      tapFormat = nil
    }
    // Qayta yoqilgan dvigatelda o'yinchi vaqt chizig'iga ishonib bo'lmaydi: navbatdagi ovoz tashlanadi (barge-in
    // kabi), keyingi javoblar odatdagidek o'ynaydi.
    player.stop()
    for c in playConverters.values { c.reset() }
    do {
      try installMicTap(on: input)
      engine.prepare()
      try engine.start()
      resumePlayer()
    } catch {
      rebuildEngine()
    }
  }

  /// Eski dvigatel qayta yoqilmadi: sessiya o'sha qoladi, dvigatel yangidan quriladi (eski tugun formatlari va
  /// ovozga ishlov berish qolmaydi); bo'lmasa — "audio_lost".
  private func rebuildEngine() {
    closeEngine()
    do {
      try startEngine()
    } catch {
      lose("audio_lost")
    }
  }

  /// Mikrofon (tap oqimi) → 16 kHz mono Int16; bo'laklash asosiy oqimda.
  private func capture(_ buffer: AVAudioPCMBuffer, _ converter: AVAudioConverter, _ gen: Int) {
    guard buffer.frameLength > 0, buffer.format.sampleRate > 0 else { return }
    let ratio = AgentVoiceBridge.micRate / buffer.format.sampleRate
    let capacity = AVAudioFrameCount(Double(buffer.frameLength) * ratio) + 32
    guard let out = AVAudioPCMBuffer(pcmFormat: Self.micFormat, frameCapacity: capacity) else { return }
    var given = false
    var error: NSError?
    converter.convert(to: out, error: &error) { _, status in
      if given {
        status.pointee = .noDataNow
        return nil
      }
      given = true
      status.pointee = .haveData
      return buffer
    }
    guard error == nil, out.frameLength > 0, let samples = out.int16ChannelData else { return }
    let data = Data(bytes: samples[0], count: Int(out.frameLength) * 2)
    DispatchQueue.main.async { [weak self] in self?.emit(data, gen) }
  }

  /// 100 ms (3200 bayt) bo'laklar — faqat shu seans ishlayotganda va ovozsiz emasligida.
  private func emit(_ data: Data, _ gen: Int) {
    guard gen == generation, engine != nil, !muted else { return }
    pending.append(data)
    while pending.count >= AgentVoiceBridge.chunkBytes {
      let chunk = pending.prefix(AgentVoiceBridge.chunkBytes)
      pending.removeFirst(AgentVoiceBridge.chunkBytes)
      sink?(FlutterStandardTypedData(bytes: Data(chunk)))
    }
  }

  /// PCM16 mono [rate] Hz → o'yinchi formati, navbatga.
  private func play(_ data: Data, rate: Int) {
    guard let player, let playFormat, data.count >= 2, Self.playRates.contains(rate) else { return }
    guard
      let source = AVAudioFormat(
        commonFormat: .pcmFormatInt16, sampleRate: Double(rate), channels: 1, interleaved: true)
    else { return }
    let frames = AVAudioFrameCount(data.count / 2)
    guard let input = AVAudioPCMBuffer(pcmFormat: source, frameCapacity: frames) else { return }
    input.frameLength = frames
    data.withUnsafeBytes { raw in
      if let base = raw.baseAddress, let dst = input.int16ChannelData?[0] {
        memcpy(dst, base, Int(frames) * 2)
      }
    }
    let converter = playConverters[rate] ?? AVAudioConverter(from: source, to: playFormat)
    playConverters[rate] = converter
    guard let converter else { return }
    let capacity = AVAudioFrameCount(Double(frames) * playFormat.sampleRate / Double(rate)) + 64
    guard let out = AVAudioPCMBuffer(pcmFormat: playFormat, frameCapacity: capacity) else { return }
    var given = false
    var error: NSError?
    converter.convert(to: out, error: &error) { _, status in
      if given {
        status.pointee = .noDataNow
        return nil
      }
      given = true
      status.pointee = .haveData
      return input
    }
    guard error == nil, out.frameLength > 0 else { return }
    // Dvigatel to'xtab turgan bo'lsa (qurilma almashuvi) ham navbatga qo'yiladi.
    player.scheduleBuffer(out, completionHandler: nil)
    resumePlayer()
  }

  /// Barge-in: navbatdagi va o'ynayotgan ovoz darhol to'xtaydi; keyingi `play` yana ishlaydi.
  private func flush() {
    guard let player else { return }
    player.stop()
    for c in playConverters.values { c.reset() }
    resumePlayer()
  }

  /// `AVAudioPlayerNode.play()` dvigatel ishlamayotganda ushlab bo'lmaydigan ObjC istisno bilan yiqiladi
  /// (masalan, AirPods ulanganda dvigatel o'zi to'xtaydi) — faqat ishlayotganda.
  private func resumePlayer() {
    guard let engine, let player, engine.isRunning, !player.isPlaying else { return }
    player.play()
  }

  /// Oqimga xato, keyin `stop`dagidek yopish. O'zi qayta boshlanmaydi.
  private func lose(_ code: String, dead: Bool = false) {
    sink?(FlutterError(code: code, message: nil, details: nil))
    teardown(dead: dead)
  }

  /// Yagona yopish (`stop`, uzilish, tiklanmagan almashuv, media xizmatlari) — faqat shu ko'prik yoqqanini.
  /// [dead] — media xizmatlari o'lgan: eski dvigatelga tegilmaydi (faqat tashlanadi), sessiyani tizim yopgan.
  private func teardown(dead: Bool = false) {
    let wasRunning = Self.isRunning
    closeEngine(dead: dead)
    muted = false
    recoveries.removeAll()
    Self.isRunning = false
    if sessionOwned {
      sessionOwned = false
      // LiveKit sessiyani olgan bo'lsa — uning ovozi o'chmasin.
      if !dead, !CallTonesBridge.webrtcAudioActive() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
      }
    }
    if wasRunning { NotificationCenter.default.post(name: Self.didStopNotification, object: nil) }
  }

  /// Dvigatel, o'yinchi, tap va kuzatuvchilar — sessiyaga tegmaydi. [dead] — eski obyektlarga tegilmaydi.
  private func closeEngine(dead: Bool = false) {
    for observer in observers { NotificationCenter.default.removeObserver(observer) }
    observers.removeAll()
    if let engine, !dead {
      if tapFormat != nil { engine.inputNode.removeTap(onBus: 0) }
      player?.stop()
      engine.stop()
      try? engine.inputNode.setVoiceProcessingEnabled(false)
    }
    engine = nil
    player = nil
    playFormat = nil
    tapFormat = nil
    playConverters.removeAll()
    pending.removeAll()
  }
}

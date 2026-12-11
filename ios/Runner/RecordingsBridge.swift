import AVFoundation
import Flutter
import Foundation
import UIKit

/// Uchrashuv yozuvlari papkasi — kanal `tezkor/recordings`
/// (Dart: `lib/core/recording/recordings_platform.dart`).
///
/// - `excludeFromBackup {path}` → `Bool`: papka (va ichidagi fayllar) iCloud
///   zaxirasiga kirmaydi (`URLResourceValues.isExcludedFromBackup`). Telefondagi
///   nusxa zaxiraga kirmaydi (ilova o'chirilsa yo'qoladi); qo'ng'iroq yozuvi
///   to'xtagach Tezkor Himoyaga yuklanadi (`toM4a` pastda).
///
/// - `toM4a {src, dst}` → `Bool`: WAV yozuvni AAC (m4a, 32 kbit/s) ga siqadi — Tezkor Himoyaga yuklashdan oldin
///   (2026-12-03 MD §3.1: ≤ 100 MB, 4 soatlik yozuv ham sig'adi). Fon navbatida; o'tmasa — false, ilova WAV yuboradi.
///
/// - `bgBegin` → `Int` (−1 — berilmadi), `bgEnd {id}`: yuklash davomida iOS fon vazifasi — qo'ng'iroq tugashi
///   bilan foydalanuvchi ilovadan chiqsa ham yuklash tugashga ulguradi.
///
/// Ma'lumotlarni himoyalash darajasi standart qoladi
/// (`CompleteUntilFirstUserAuthentication`): ekran qulflanganda ham yozuv
/// davom etadi. Yo'llar va fayl nomlari log qilinmaydi.
final class RecordingsBridge: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "tezkor/recordings", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(RecordingsBridge(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "excludeFromBackup":
      let args = call.arguments as? [String: Any] ?? [:]
      guard let path = args["path"] as? String, !path.isEmpty else {
        result(false)
        return
      }
      result(Self.excludeFromBackup(path: path))
    case "toM4a":
      let args = call.arguments as? [String: Any] ?? [:]
      guard let src = args["src"] as? String, let dst = args["dst"] as? String, !src.isEmpty, !dst.isEmpty else {
        result(false)
        return
      }
      DispatchQueue.global(qos: .utility).async {
        let ok = Self.toM4a(src: URL(fileURLWithPath: src), dst: URL(fileURLWithPath: dst))
        DispatchQueue.main.async { result(ok) }
      }
    case "bgBegin":
      // Yuklash paytida ilova fonga o'tsa — iOS bir necha daqiqa beradi; vaqt tugasa vazifa yopiladi.
      var id = UIBackgroundTaskIdentifier.invalid
      id = UIApplication.shared.beginBackgroundTask(withName: "recording_upload") { [weak self] in
        self?.endBackground(id.rawValue)
      }
      if id != .invalid { tasks.insert(id.rawValue) }
      result(id == .invalid ? -1 : id.rawValue)
    case "bgEnd":
      let args = call.arguments as? [String: Any] ?? [:]
      if let raw = args["id"] as? Int { endBackground(raw) }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Ochiq fon vazifalari (har biri bir marta yopiladi).
  private var tasks = Set<Int>()

  private func endBackground(_ raw: Int) {
    guard tasks.remove(raw) != nil else { return }
    UIApplication.shared.endBackgroundTask(UIBackgroundTaskIdentifier(rawValue: raw))
  }

  /// WAV → AAC m4a. Avval 32 kbit/s, enkoder rad etsa — sifat bo'yicha (bit tezligisiz).
  static func toM4a(src: URL, dst: URL) -> Bool {
    try? FileManager.default.removeItem(at: dst)
    do {
      let input = try AVAudioFile(forReading: src)
      let format = input.processingFormat
      let base: [String: Any] = [
        AVFormatIDKey: kAudioFormatMPEG4AAC,
        AVSampleRateKey: format.sampleRate,
        AVNumberOfChannelsKey: format.channelCount,
      ]
      var output: AVAudioFile?
      for extra in [[AVEncoderBitRateKey: 32000], [AVEncoderAudioQualityKey: AVAudioQuality.medium.rawValue]] {
        output = try? AVAudioFile(
          forWriting: dst,
          settings: base.merging(extra) { a, _ in a },
          commonFormat: format.commonFormat,
          interleaved: format.isInterleaved
        )
        if output != nil { break }
        try? FileManager.default.removeItem(at: dst)
      }
      guard let out = output,
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 16384)
      else { return false }
      while input.framePosition < input.length {
        try input.read(into: buffer)
        if buffer.frameLength == 0 { break }
        try out.write(from: buffer)
      }
      return true
    } catch {
      try? FileManager.default.removeItem(at: dst)
      return false
    }
  }

  static func excludeFromBackup(path: String) -> Bool {
    var url = URL(fileURLWithPath: path, isDirectory: true)
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    do {
      try url.setResourceValues(values)
      return true
    } catch {
      return false
    }
  }
}

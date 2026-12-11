import Flutter
import UIKit

/// Tashqaridan ochish so'rovlari navbati (bosh ekran vidjetlari, Siri /
/// Shortcuts / Spotlight / Action tugmasi — App Intent'lar).
///
/// Bitta o'rin, oxirgisi ustun. Flutter hali ishga tushmagan bo'lsa ham
/// so'rov yo'qolmaydi: [LaunchBridge] ro'yxatdan o'tganda signal beradi, Dart
/// esa `take` bilan oladi. Faqat main thread'da ishlatiladi (App Intent'ning
/// `perform` va sahna delegati — `@MainActor`).
enum LaunchInbox {
  nonisolated(unsafe) static var pending: [String: String]?
  nonisolated(unsafe) static weak var bridge: LaunchBridge?

  static func post(_ payload: [String: String]) {
    pending = payload
    bridge?.signal()
  }
}

/// Flutter ↔ tashqi ochishlar ko'prigi. Kanal: `tezkor/launch`.
///
/// Dart → iOS: `take` → `{to, source, q?}` yoki null (o'rin bo'shaydi).
/// iOS → Dart: `opened` — faqat signal (ma'lumotni Dart `take` bilan oladi;
/// ilova yopiq bo'lganda ham yo'qolmaydi).
///
/// Havola: `tezkorhimoya://open?to=<kalit>` (vidjetlar). Havoladan faqat
/// manzil olinadi — `source` va savol (`q`) hech qachon olinmaydi: havolani
/// istalgan ilova yoki sayt ochishi mumkin, u hech narsa yubormasligi kerak.
/// Savol faqat App Intent'dan keladi (`LaunchIntents.swift`). Live Activity
/// havolalari (`tezkorhimoya://live`) — `LiveActivityBridge`.
///
/// To'lovdan qaytish (2026-11-23): `tezkorhimoya://pay/return` → `{to:
/// payment_return, source: link}` — faqat signal (Dart: `PaymentReturns`).
///
/// Taklif havolasi (2026-11-21): `tezkorhimoya://register?ref=<kod>` →
/// `{to: register, ref, source: link}`. Bu "faqat manzil" qoidasining ONGLI
/// kengaytmasi: kod qat'iy ko'rinishda (`^[A-Za-z0-9_-]{3,32}$`), u faqat
/// ro'yxatdan o'tish formasidagi ko'rinadigan, tahrirlanadigan maydonni
/// to'ldiradi — hech narsa yuborilmaydi (Dart: `LaunchRequest.referral`).
/// Sayt havolasi (`https://tezkorhimoya.uz/{uz,ru,en}/register?ref=`,
/// Universal Link) — [universalReferralLinks] yoqilganda; hozir o'chiq
/// (pullik Apple hisobi, Associated Domains va saytdagi
/// `apple-app-site-association` kerak — egasi qarori 12).
final class LaunchBridge: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate {
  private var channel: FlutterMethodChannel?

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = LaunchBridge()
    let channel = FlutterMethodChannel(name: "tezkor/launch", binaryMessenger: registrar.messenger())
    instance.channel = channel
    registrar.addMethodCallDelegate(instance, channel: channel)
    registrar.addSceneDelegate(instance)
    LaunchInbox.bridge = instance
    // App Intent Flutter'dan oldin bajarilgan bo'lsa.
    if LaunchInbox.pending != nil { instance.signal() }
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "take":
      result(LaunchInbox.pending)
      LaunchInbox.pending = nil
    #if DEBUG
    case "debugRenderWidgets":
      // Dizayn tekshiruvi: bosh ekran vidjetlari maketlari (PNG).
      Task { @MainActor in result(WidgetPreviews.render()) }
    #endif
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func signal() {
    channel?.invokeMethod("opened", arguments: nil)
  }

  // MARK: - Havolalar (tezkorhimoya://open?to=)

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    URLContexts.contains { open($0.url) }
  }

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    // Faqat ko'rib chiqiladi — ulanishni boshqa delegatlarga qoldiradi
    // (true qaytarilsa, keyingi plaginlar `connectionOptions` ni olmaydi).
    connectionOptions?.urlContexts.forEach { _ = open($0.url) }
    if Self.universalReferralLinks {
      connectionOptions?.userActivities.forEach { _ = openActivity($0) }
    }
    return false
  }

  // MARK: - Sayt havolasi (Universal Link) — o'chiq

  /// Sayt havolasi ilovani ochadimi (Dart'dagi `LaunchRequest.httpsReferralLinks`
  /// bilan bir xil kalit). Yoqishdan oldin: Runner.entitlements ga
  /// `applinks:tezkorhimoya.uz` va `applinks:www.tezkorhimoya.uz`, saytda
  /// yo'naltirishsiz `/.well-known/apple-app-site-association`.
  static let universalReferralLinks = false

  func scene(_ scene: UIScene, continue userActivity: NSUserActivity) -> Bool {
    guard Self.universalReferralLinks else { return false }
    return openActivity(userActivity)
  }

  private func openActivity(_ activity: NSUserActivity) -> Bool {
    guard activity.activityType == NSUserActivityTypeBrowsingWeb, let url = activity.webpageURL,
      url.scheme?.lowercased() == "https",
      let host = url.host?.lowercased(), host == "tezkorhimoya.uz" || host == "www.tezkorhimoya.uz",
      url.path.range(of: "^/(uz|ru|en)/register/?$", options: .regularExpression) != nil
    else { return false }
    postReferral(url)
    return true
  }

  // MARK: - Ilova havolalari

  private func open(_ url: URL) -> Bool {
    guard url.scheme?.lowercased() == "tezkorhimoya" else { return false }
    switch url.host?.lowercased() {
    case "open":
      let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
      let to = Self.key(items.first { $0.name == "to" }?.value)
      LaunchInbox.post(["to": to, "source": "widget"])
      return true
    case "register":
      postReferral(url)
      return true
    case "pay":
      // To'lovdan qaytish (Click/ATMOS `return_url`, 2026-11-23): faqat signal —
      // havoladagi hech narsa olinmaydi; Dart brauzer oynasini yopadi va to'lov
      // holatini backenddan qayta o'qiydi.
      LaunchInbox.post(["to": "payment_return", "source": "link"])
      return true
    default:
      return false
    }
  }

  /// Taklif kodi to'g'ri ko'rinishda bo'lsagina yuboriladi; aks holda ilova
  /// shunchaki ochiladi.
  private func postReferral(_ url: URL) {
    let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    guard let ref = Self.referral(items.first { $0.name == "ref" }?.value) else { return }
    LaunchInbox.post(["to": "register", "ref": ref, "source": "link"])
  }

  /// Manzil kaliti: faqat `^[a-z_]{1,24}$`, boshqasi — `home`.
  static func key(_ raw: String?) -> String {
    guard let raw, raw.range(of: "^[a-z_]{1,24}$", options: .regularExpression) != nil else { return "home" }
    return raw
  }

  /// Taklif kodi: faqat `^[A-Za-z0-9_-]{3,32}$` (web `law/lib/referral.ts`), boshqasi — nil.
  static func referral(_ raw: String?) -> String? {
    guard let code = raw?.trimmingCharacters(in: .whitespaces),
      code.range(of: "^[A-Za-z0-9_-]{3,32}$", options: .regularExpression) != nil
    else { return nil }
    return code
  }
}

// MARK: - Boshqa ilovadan kelgan fayllar

/// Boshqa ilovadan kelgan fayllar (2026-11-26, egasi: "har qanaqa ilovadan hujjatlarni qabul qila olishi kerak"):
/// "Tezkor Himoya'da ochish" / ulashish oynasidagi ilova belgisi (`Info.plist` → `CFBundleDocumentTypes`). iOS faylni
/// `Documents/Inbox` ga qo'yadi; u ilova kesh papkasiga ko'chiriladi (`tmp/incoming/<uuid>/<nom>`). Kanal:
/// `tezkor/incoming_files` (Android — `IncomingFilesPlugin`).
///
/// Dart → iOS: `take` → `[{path, name, size}]` (navbat bo'shaydi). iOS → Dart: `incoming` — faqat signal.
/// Cheklov: bir martada ≤ 10 fayl, har biri ≤ 1 GB.
final class IncomingFilesBridge: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate {
  private var channel: FlutterMethodChannel?
  nonisolated(unsafe) private static var pending: [[String: Any]] = []

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = IncomingFilesBridge()
    let channel = FlutterMethodChannel(name: "tezkor/incoming_files", binaryMessenger: registrar.messenger())
    instance.channel = channel
    registrar.addMethodCallDelegate(instance, channel: channel)
    registrar.addSceneDelegate(instance)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "take":
      result(Self.pending)
      Self.pending = []
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    accept(URLContexts.map(\.url))
  }

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    _ = accept(connectionOptions?.urlContexts.map(\.url) ?? [])
    return false
  }

  private func accept(_ urls: [URL]) -> Bool {
    let files = urls.filter(\.isFileURL).prefix(10)
    guard !files.isEmpty else { return false }
    var added = false
    for url in files {
      let scoped = url.startAccessingSecurityScopedResource()
      defer { if scoped { url.stopAccessingSecurityScopedResource() } }
      do {
        let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        if size > 1_073_741_824 { continue }
        let dir = FileManager.default.temporaryDirectory
          .appendingPathComponent("incoming", isDirectory: true)
          .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let name = url.lastPathComponent.isEmpty ? "document" : url.lastPathComponent
        let target = dir.appendingPathComponent(name)
        try FileManager.default.copyItem(at: url, to: target)
        // Inbox nusxasi kerak emas (iOS uni ilova Documents'iga qo'ygan).
        if url.path.contains("/Inbox/") { try? FileManager.default.removeItem(at: url) }
        let copied = (try? target.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? size
        Self.pending.append(["path": target.path, "name": name, "size": copied])
        added = true
      } catch {
        continue
      }
    }
    if added { channel?.invokeMethod("incoming", arguments: nil) }
    return added
  }
}

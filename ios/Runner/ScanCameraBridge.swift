import AVFoundation
import Flutter
import ImageIO
import UIKit
import Vision

/// O'zimizning skaner kamerasi (2026-12-02, egasi: "CamScanner'dagidek 1:1") — jonli hujjat chetlari bilan.
/// Dart: `lib/features/scanner/data/camera/scan_camera.dart`.
///
/// - Ko'rinish `tezkor/scan_camera_view` (`UiKitView`): `AVCaptureVideoPreviewLayer`, `resizeAspectFill`, tik.
/// - Kanal `tezkor/scan_camera`:
///   - `isAvailable` → Bool (orqa kamera bor; simulyatorda — false);
///   - `start` → true: ruxsat (so'ralmagan bo'lsa — tizim oynasi), sessiya sozlanadi va yoqiladi; xatolar
///     `camera_denied`, `camera_restricted`, `unavailable`;
///   - `stop`: sessiya to'xtaydi (chiroq ham o'chadi);
///   - `capture {maxSide, quality, flash: off|auto|on, crop, hd}` → bitta varaq — `DocScannerBridge.writePages`
///     bilan bir xil shakl (`path, width, height, bytes, original{…}, corners[8]`; Dart `DocScanPage.fromMap`):
///     surat tik qilinadi, hujjat chetlari Vision bilan topilsa — kesilib, perspektivasi to'g'rilanadi;
///     topilmasa — 0,5 s dan yosh jonli to'rtburchak bilan, u ham bo'lmasa — surat o'zi. Fayllar
///     `tmp/scan_pages/<uuid>/`. Xatolar: `busy`, `unavailable`, `write`;
///   - `focus {x, y}` — ko'rinishdagi nuqta (0…1) bo'yicha fokus va yorug'lik;
///   - `torch {on}` — doimiy chiroq.
/// - Hodisalar `tezkor/scan_camera/events` (≈ 10 kadr/s): `{quad: [tlx, tly, trx, try, brx, bry, blx, bly] | null,
///   imageW, imageH}` — tik kadrda, 0…1, chap yuqori boshlang'ich (`VNDetectDocumentSegmentationRequest`, fon
///   navbatida; band bo'lsa kadr tashlanadi). Ko'rinishga moslash (BoxFit.cover) — Dart'da.
///
/// Ilova fonga o'tsa sessiya to'xtaydi, qaytganda (Dart hali so'rab tursa) qayta yoqiladi. Hech narsa log
/// qilinmaydi (yo'l ham, rasm ham). Ro'yxatdan o'tkazish — `AppDelegate.didInitializeImplicitFlutterEngine`.
final class ScanCameraBridge: NSObject, FlutterPlugin, FlutterStreamHandler {
  private let camera = ScanCameraSession.shared

  static func register(with registrar: FlutterPluginRegistrar) {
    let bridge = ScanCameraBridge()
    let channel = FlutterMethodChannel(name: "tezkor/scan_camera", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(bridge, channel: channel)
    let events = FlutterEventChannel(name: "tezkor/scan_camera/events", binaryMessenger: registrar.messenger())
    events.setStreamHandler(bridge)
    registrar.register(ScanCameraViewFactory(), withId: "tezkor/scan_camera_view")
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "isAvailable":
      result(ScanCameraSession.isAvailable)
    case "start":
      camera.start { code in result(code.map(ScanCameraSession.error) ?? true) }
    case "stop":
      camera.stop()
      result(nil)
    case "capture":
      camera.capture(args, result: result)
    case "focus":
      let x = (args["x"] as? NSNumber)?.doubleValue ?? 0.5
      let y = (args["y"] as? NSNumber)?.doubleValue ?? 0.5
      camera.focus(x: x, y: y)
      result(nil)
    case "torch":
      camera.torch((args["on"] as? Bool) ?? false)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    camera.sink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    camera.sink = nil
    return nil
  }
}

/// Kamera sessiyasi (bitta, ilova bo'ylab): sozlash va yoqish — [sessionQueue] da, jonli tahlil — [videoQueue]
/// da, suratni varaq qilish — [workQueue] da (bittadan). Flutter bilan aloqa — asosiy oqimda.
final class ScanCameraSession: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, AVCapturePhotoCaptureDelegate {
  static let shared = ScanCameraSession()

  /// Orqa (keng burchakli) kamera bormi. Simulyatorda — yo'q.
  static var isAvailable: Bool {
    #if targetEnvironment(simulator)
      return false
    #else
      return AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) != nil
    #endif
  }

  static func error(_ code: String) -> FlutterError { FlutterError(code: code, message: nil, details: nil) }

  let session = AVCaptureSession()
  private let sessionQueue = DispatchQueue(label: "uz.tezkorhimoya.scan_camera.session")
  private let videoQueue = DispatchQueue(label: "uz.tezkorhimoya.scan_camera.video", qos: .userInitiated)
  private let workQueue = DispatchQueue(label: "uz.tezkorhimoya.scan_camera.work", qos: .userInitiated)
  private let photoOutput = AVCapturePhotoOutput()
  private let videoOutput = AVCaptureVideoDataOutput()

  /// [sessionQueue] da.
  private var device: AVCaptureDevice?
  private var configured = false
  /// Dart kamerani so'rab turibdi (fondan qaytganda qayta yoqiladi).
  private var wanted = false

  /// Jonli hodisalar (asosiy oqim).
  var sink: FlutterEventSink?

  /// Ekrandagi ko'rinish qatlami (asosiy oqim) — fokus nuqtasini kamera koordinatasiga o'tkazish uchun.
  weak var preview: AVCaptureVideoPreviewLayer?

  /// [videoQueue] da: oxirgi tahlil vaqti va bitta (qayta ishlatiladigan) so'rov.
  private var lastAnalysis: CFTimeInterval = 0
  private lazy var request = VNDetectDocumentSegmentationRequest()

  /// Oxirgi jonli to'rtburchak (tik kadrda, 0…1, chap yuqori boshlang'ich) va vaqti — [lock] bilan.
  private let lock = NSLock()
  private var liveQuad: [Double]?
  private var liveAt: CFTimeInterval = 0

  /// Kutilayotgan surat (asosiy oqim).
  private struct Pending {
    let result: FlutterResult
    let maxSide: CGFloat
    let quality: CGFloat
    let crop: Bool
    let fallback: [Double]?
  }

  private var pending: Pending?

  override init() {
    super.init()
    let center = NotificationCenter.default
    center.addObserver(
      self, selector: #selector(didEnterBackground), name: UIApplication.didEnterBackgroundNotification, object: nil)
    center.addObserver(
      self, selector: #selector(willEnterForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
    center.addObserver(
      self, selector: #selector(subjectAreaDidChange), name: AVCaptureDevice.subjectAreaDidChangeNotification, object: nil)
  }

  // MARK: - Yoqish / o'chirish

  /// Ruxsatni tekshiradi va sessiyani yoqadi. [done] — asosiy oqimda: nil (ishlayapti) yoki xato kodi.
  func start(_ done: @escaping (String?) -> Void) {
    guard Self.isAvailable else {
      done("unavailable")
      return
    }
    switch AVCaptureDevice.authorizationStatus(for: .video) {
    case .authorized:
      run(done)
    case .notDetermined:
      AVCaptureDevice.requestAccess(for: .video) { granted in
        DispatchQueue.main.async { granted ? self.run(done) : done("camera_denied") }
      }
    case .restricted:
      done("camera_restricted")
    default:
      done("camera_denied")
    }
  }

  private func run(_ done: @escaping (String?) -> Void) {
    sessionQueue.async {
      self.wanted = true
      guard self.configured || self.configure() else {
        DispatchQueue.main.async { done("unavailable") }
        return
      }
      if !self.session.isRunning { self.session.startRunning() }
      DispatchQueue.main.async {
        if let layer = self.preview { Self.portrait(layer.connection) }
        done(nil)
      }
    }
  }

  func stop() {
    lock.lock()
    liveQuad = nil
    lock.unlock()
    sessionQueue.async {
      self.wanted = false
      self.setTorch(false)
      if self.session.isRunning { self.session.stopRunning() }
    }
  }

  /// Sessiya: `.photo` (4:3, kadr va surat bir xil ko'rinishda), orqa keng kamera, surat va jonli kadrlar.
  private func configure() -> Bool {
    guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
          let input = try? AVCaptureDeviceInput(device: camera)
    else { return false }
    session.beginConfiguration()
    if session.canSetSessionPreset(.photo) { session.sessionPreset = .photo }
    guard session.canAddInput(input), session.canAddOutput(photoOutput), session.canAddOutput(videoOutput) else {
      session.commitConfiguration()
      return false
    }
    session.addInput(input)
    session.addOutput(photoOutput)
    if #available(iOS 16.0, *) {
      let sizes = camera.activeFormat.supportedMaxPhotoDimensions
      if let biggest = sizes.max(by: { Int($0.width) * Int($0.height) < Int($1.width) * Int($1.height) }) {
        photoOutput.maxPhotoDimensions = biggest
      }
    } else {
      photoOutput.isHighResolutionCaptureEnabled = true
    }
    photoOutput.maxPhotoQualityPrioritization = .quality
    videoOutput.alwaysDiscardsLateVideoFrames = true
    videoOutput.videoSettings = [
      kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
    ]
    videoOutput.setSampleBufferDelegate(self, queue: videoQueue)
    session.addOutput(videoOutput)
    session.commitConfiguration()
    if (try? camera.lockForConfiguration()) != nil {
      if camera.isFocusModeSupported(.continuousAutoFocus) { camera.focusMode = .continuousAutoFocus }
      // Hujjat yaqinda turadi — fokus yaqin masofani afzal ko'radi.
      if camera.isAutoFocusRangeRestrictionSupported { camera.autoFocusRangeRestriction = .near }
      if camera.isExposureModeSupported(.continuousAutoExposure) { camera.exposureMode = .continuousAutoExposure }
      camera.isSubjectAreaChangeMonitoringEnabled = true
      camera.unlockForConfiguration()
    }
    device = camera
    configured = true
    return true
  }

  /// Ulanishni tik (portret) qiladi: ko'rinish, surat (EXIF) — telefon tik turadi (ekran tik qulflangan).
  static func portrait(_ connection: AVCaptureConnection?) {
    guard let connection else { return }
    if #available(iOS 17.0, *) {
      if connection.isVideoRotationAngleSupported(90) { connection.videoRotationAngle = 90 }
    } else if connection.isVideoOrientationSupported {
      connection.videoOrientation = .portrait
    }
  }

  @objc private func didEnterBackground() {
    sessionQueue.async {
      if self.session.isRunning { self.session.stopRunning() }
    }
  }

  @objc private func willEnterForeground() {
    sessionQueue.async {
      if self.wanted, self.configured, !self.session.isRunning { self.session.startRunning() }
    }
  }

  // MARK: - Fokus va chiroq

  /// [x], [y] — ko'rinishdagi nuqta (0…1). Fokus va yorug'lik shu nuqtaga; sahna o'zgarsa — yana avtomatik.
  func focus(x: Double, y: Double) {
    guard let layer = preview, layer.bounds.width > 0, layer.bounds.height > 0 else { return }
    let point = layer.captureDevicePointConverted(
      fromLayerPoint: CGPoint(x: CGFloat(x) * layer.bounds.width, y: CGFloat(y) * layer.bounds.height))
    sessionQueue.async {
      guard let camera = self.device, (try? camera.lockForConfiguration()) != nil else { return }
      if camera.isFocusPointOfInterestSupported, camera.isFocusModeSupported(.autoFocus) {
        camera.focusPointOfInterest = point
        camera.focusMode = .autoFocus
      }
      if camera.isExposurePointOfInterestSupported, camera.isExposureModeSupported(.autoExpose) {
        camera.exposurePointOfInterest = point
        camera.exposureMode = .autoExpose
      }
      camera.isSubjectAreaChangeMonitoringEnabled = true
      camera.unlockForConfiguration()
    }
  }

  @objc private func subjectAreaDidChange() {
    sessionQueue.async {
      guard let camera = self.device, (try? camera.lockForConfiguration()) != nil else { return }
      let center = CGPoint(x: 0.5, y: 0.5)
      if camera.isFocusPointOfInterestSupported { camera.focusPointOfInterest = center }
      if camera.isFocusModeSupported(.continuousAutoFocus) { camera.focusMode = .continuousAutoFocus }
      if camera.isExposurePointOfInterestSupported { camera.exposurePointOfInterest = center }
      if camera.isExposureModeSupported(.continuousAutoExposure) { camera.exposureMode = .continuousAutoExposure }
      camera.unlockForConfiguration()
    }
  }

  func torch(_ on: Bool) {
    sessionQueue.async { self.setTorch(on) }
  }

  /// [sessionQueue] da.
  private func setTorch(_ on: Bool) {
    guard let camera = device, camera.hasTorch, camera.isTorchAvailable,
          (try? camera.lockForConfiguration()) != nil
    else { return }
    camera.torchMode = on ? .on : .off
    camera.unlockForConfiguration()
  }

  // MARK: - Jonli chetlar

  func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
    let now = CACurrentMediaTime()
    // ≈ 10 kadr/s; tahlil shu navbatda — band paytidagi kadrlar o'zi tashlanadi.
    guard now - lastAnalysis >= 0.1, let pixels = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
    lastAnalysis = now
    let bw = CVPixelBufferGetWidth(pixels)
    let bh = CVPixelBufferGetHeight(pixels)
    // Orqa kamera kadri yotiq keladi — telefon tik: Vision'ga ".right" (natija tik kadrda).
    let sideways = bw > bh
    let handler = VNImageRequestHandler(cvPixelBuffer: pixels, orientation: sideways ? .right : .up, options: [:])
    var quad: [Double]?
    if (try? handler.perform([request])) != nil, let found = request.results?.first, found.confidence >= 0.5 {
      func norm(_ p: CGPoint) -> [Double] { [Double(min(1, max(0, p.x))), Double(min(1, max(0, 1 - p.y)))] }
      let q = norm(found.topLeft) + norm(found.topRight) + norm(found.bottomRight) + norm(found.bottomLeft)
      if Self.area(q) >= 0.02 { quad = q }
    }
    lock.lock()
    liveQuad = quad
    liveAt = now
    lock.unlock()
    let w = sideways ? bh : bw
    let h = sideways ? bw : bh
    DispatchQueue.main.async {
      self.sink?(["quad": quad.map { $0 as Any } ?? NSNull(), "imageW": w, "imageH": h])
    }
  }

  /// Normallashgan to'rtburchak yuzasi.
  private static func area(_ q: [Double]) -> Double {
    var s = 0.0
    for i in 0..<4 {
      let j = (i + 1) % 4
      s += q[i * 2] * q[j * 2 + 1] - q[j * 2] * q[i * 2 + 1]
    }
    return abs(s) / 2
  }

  // MARK: - Suratga olish

  func capture(_ args: [String: Any], result: @escaping FlutterResult) {
    guard pending == nil else {
      result(Self.error("busy"))
      return
    }
    let maxSide = CGFloat(max(800, min(5000, (args["maxSide"] as? NSNumber)?.doubleValue ?? 2500)))
    let quality = CGFloat(max(0.3, min(0.95, (args["quality"] as? NSNumber)?.doubleValue ?? 0.8)))
    let crop = (args["crop"] as? Bool) ?? true
    let hd = (args["hd"] as? Bool) ?? false
    let flash: AVCaptureDevice.FlashMode
    switch args["flash"] as? String {
    case "on": flash = .on
    case "auto": flash = .auto
    default: flash = .off
    }
    // Suratda chetlar topilmasa — bosilgan paytdagi jonli to'rtburchak (0,5 s dan yosh bo'lsa).
    lock.lock()
    let fallback = CACurrentMediaTime() - liveAt < 0.5 ? liveQuad : nil
    lock.unlock()
    pending = Pending(result: result, maxSide: maxSide, quality: quality, crop: crop, fallback: fallback)
    sessionQueue.async {
      guard self.configured, self.session.isRunning else {
        DispatchQueue.main.async { self.finish(Self.error("unavailable")) }
        return
      }
      let settings: AVCapturePhotoSettings
      if self.photoOutput.availablePhotoCodecTypes.contains(.jpeg) {
        settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
      } else {
        settings = AVCapturePhotoSettings()
      }
      if self.photoOutput.supportedFlashModes.contains(flash) { settings.flashMode = flash }
      if #available(iOS 16.0, *) {
        settings.maxPhotoDimensions = self.photoOutput.maxPhotoDimensions
      } else {
        settings.isHighResolutionPhotoEnabled = true
      }
      settings.photoQualityPrioritization = hd ? .quality : .balanced
      Self.portrait(self.photoOutput.connection(with: .video))
      self.photoOutput.capturePhoto(with: settings, delegate: self)
    }
  }

  func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
    let data = error == nil ? photo.fileDataRepresentation() : nil
    DispatchQueue.main.async {
      guard let job = self.pending else { return }
      guard let data else {
        self.finish(Self.error("write"))
        return
      }
      self.workQueue.async {
        let value = Self.page(from: data, job: job)
        DispatchQueue.main.async { self.finish(value) }
      }
    }
  }

  /// Asosiy oqimda: javob va navbatdagi suratga joy.
  private func finish(_ value: Any) {
    let job = pending
    pending = nil
    job?.result(value)
  }

  /// Suratdan varaq: tik, ≤ ~1,3 × maxSide o'qiladi (keyin `writePages` o'zi kichraytiradi), hujjat kesiladi.
  private static func page(from data: Data, job: Pending) -> Any {
    let decodeSide = max(job.maxSide * 1.3, 2800)
    guard let photo = decode(data, maxSide: decodeSide) else { return error("write") }
    let pages = DocScannerBridge.writePages(count: 1, quality: job.quality, maxSide: job.maxSide) {
      _, original, corners in
      let full = UIImage(cgImage: photo, scale: 1, orientation: .up)
      guard job.crop else { return full }
      if let found = DocScannerBridge.documentCrop(photo) {
        original = full
        corners = found.corners
        return UIImage(cgImage: found.image, scale: 1, orientation: .up)
      }
      if let quad = job.fallback, let cut = DocScannerBridge.perspectiveCrop(photo, corners: quad) {
        original = full
        corners = quad
        return UIImage(cgImage: cut, scale: 1, orientation: .up)
      }
      return full
    }
    guard let page = pages?.first else { return error("write") }
    return page
  }

  /// Surat baytlarini (JPEG/HEIC) uzun tomoni ≤ [maxSide] qilib, EXIF burilishi bilan (tik) o'qiydi.
  private static func decode(_ data: Data, maxSide: CGFloat) -> CGImage? {
    guard let source = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache: false] as CFDictionary)
    else { return nil }
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceShouldCacheImmediately: true,
      kCGImageSourceThumbnailMaxPixelSize: Int(maxSide),
    ]
    return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
  }
}

// MARK: - Ko'rinish (`UiKitView`)

final class ScanCameraViewFactory: NSObject, FlutterPlatformViewFactory {
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    ScanCameraPlatformView(frame: frame)
  }
}

final class ScanCameraPlatformView: NSObject, FlutterPlatformView {
  private let preview: ScanCameraPreviewView

  init(frame: CGRect) {
    preview = ScanCameraPreviewView(frame: frame)
    super.init()
  }

  func view() -> UIView { preview }
}

/// Kamera ko'rinishi: qatlamning o'zi `AVCaptureVideoPreviewLayer` (to'ldirib, tik).
final class ScanCameraPreviewView: UIView {
  override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

  private var previewLayer: AVCaptureVideoPreviewLayer {
    // swiftlint:disable:next force_cast
    layer as! AVCaptureVideoPreviewLayer
  }

  override init(frame: CGRect) {
    super.init(frame: frame)
    backgroundColor = .black
    previewLayer.videoGravity = .resizeAspectFill
    previewLayer.session = ScanCameraSession.shared.session
    ScanCameraSession.shared.preview = previewLayer
  }

  required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

  override func layoutSubviews() {
    super.layoutSubviews()
    ScanCameraSession.portrait(previewLayer.connection)
  }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    if window != nil { ScanCameraSession.shared.preview = previewLayer }
  }
}

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/doc_requests/doc_scanner.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/navigator_keys.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/scanner/scan_camera_probe.dart';
import 'package:tezkor_himoya_app/core/scanner/scan_job.dart';
import 'package:tezkor_himoya_app/core/scanner/scan_launcher.dart';
import 'package:tezkor_himoya_app/core/security/app_lock_trip.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_theme.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/features/scanner/data/camera/scan_camera.dart';
import 'package:tezkor_himoya_app/features/scanner/data/camera/scan_quad_math.dart';
import 'package:tezkor_himoya_app/features/scanner/logic/scan_camera_settings.dart';
import 'package:tezkor_himoya_app/features/scanner/logic/scan_services.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/camera/widgets/scan_camera_controls.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/camera/widgets/scan_camera_painters.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/camera/widgets/scan_camera_sheets.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/camera/widgets/scan_mode_carousel.dart';

/// O'zimizning skaner kamerasi (2026-12-02, egasi: "CamScanner'dagidek 1:1"; 2026-11-25 dagi qotib turgan
/// 4 burchakli ramka rad etilgan — bu yerda ramka yo'q, kadrdagi HAQIQIY hujjat chegarasi jonli chiziladi).
///
/// - Qora ekran: tepada ✕, chiroq (o'chiq → avto → yoqiq), "HD", "⋯" (sozlamalar oynasi); o'rtada kamera —
///   ustida topilgan hujjat (brend ko'ki shaffof to'ldirish va chegara, burchaklar silliq ko'chadi, 180 ms
///   da paydo bo'ladi / yo'qoladi), ixtiyoriy to'r, yo'riqnoma kapsulasi; bosilsa — fokus (halqa).
/// - Pastda: rejimlar karuseli (ID karta · Hujjat · Kitob · Matn), qator: galereya, suratga olish tugmasi
///   (hujjat qimirlamay tursa — atrofida yoy to'lib, o'zi oladi), o'ngda "Bitta / Ko'p" (ko'p rejimda
///   birinchi sahifadan keyin — olingan sahifalar to'plami va soni; bosilsa — tugatish).
/// - Bitta rejim: chaqnash → kesilgan sahifa ustidan brend chizig'i o'tadi → studiya ([Routes.scanReview],
///   [ScanJob]). Ko'p rejim: sahifa kameradan to'plamga "uchib" tushadi, nishon sakraydi.
/// - [returnMax] berilsa ("Qayta olish", "Sahifa qo'shish" — [capture]) sahifalar studiyaga emas,
///   chaqiruvchiga qaytadi.
/// - Birinchi ochilishda bir marta — "Namuna bilan sinab ko'ring" ([showScanCameraTip]).
///
/// Hamma harakat "Harakatni kamaytirish"da — darhol; tinch turganda kadr so'ralmaydi.
class ScanCameraScreen extends ConsumerStatefulWidget {
  const ScanCameraScreen({super.key, this.mode = ScanMode.document, this.fromList = false, this.returnMax});

  final ScanMode mode;
  final bool fromList;

  /// "Qaytarish" rejimi: ko'pi bilan shuncha sahifa olinib, chaqiruvchiga qaytadi (null — studiyaga o'tadi).
  final int? returnMax;

  /// Kamerani ildiz navigatorida "qaytarish" rejimida ochadi (studiyadagi "Qayta olish", "Sahifa qo'shish"):
  /// [maxPages] gacha sahifa olinadi (1 — bitta suratdan keyin darhol), natija — olingan sahifalar
  /// (kesilgan JPEG'lar, `original` va `corners` bilan); bekor qilinsa — null. O'zimizning kamera yo'q
  /// telefonda (Android, simulyator) — tizim skaneri (VisionKit / ML Kit, [DocScanner.scanPages]); xato
  /// bo'lsa — o'zi ko'rsatadi va null.
  static Future<DocScanPages?> capture(
    BuildContext context, {
    ScanMode mode = ScanMode.document,
    int maxPages = 1,
  }) async {
    if (AppLockTrip.blocking) return null;
    final container = ProviderScope.containerOf(context, listen: false);
    final navigator = Navigator.of(context, rootNavigator: true);
    final max = maxPages.clamp(1, ScanLimits.maxPages);
    final probe = container.read(scanCameraProbeProvider);
    var own = false;
    if (ScanLauncher.useOwnCamera) {
      own = probe.known ?? await probe.isAvailable();
    }
    if (own) {
      return navigator.push<DocScanPages>(
        PageRouteBuilder<DocScanPages>(
          settings: const RouteSettings(name: ScanLauncher.capturePath),
          transitionDuration: const Duration(milliseconds: 260),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          pageBuilder: (_, _, _) => ScanCameraScreen(mode: mode, returnMax: max),
          transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
        ),
      );
    }
    final scanner = container.read(docScannerProvider);
    try {
      AppLockTrip.expectReturn();
      return await scanner.scanPages(maxPages: max, quality: ScanLimits.quality, maxSide: ScanLimits.maxSide);
    } on DocScanException catch (e) {
      if (e.code == 'unavailable') container.invalidate(scannerAvailableProvider);
      final ctx = context.mounted ? context : rootNavigatorKey.currentContext;
      if (ctx != null && ctx.mounted) await ScanLauncher.showScanError(ctx, e);
      return null;
    }
  }

  @override
  ConsumerState<ScanCameraScreen> createState() => _ScanCameraScreenState();
}

/// Karuseldagi rejimlar (tartibi CamScanner'dagidek).
const _modes = [ScanMode.idCard, ScanMode.document, ScanMode.book, ScanMode.text];

/// Kamera "qimirlamay turibdi" deb hisoblanishidan oldingi kutish va yoy to'lish vaqti.
const _settle = Duration(milliseconds: 250);
const _holdTime = Duration(milliseconds: 900);

class _ScanCameraScreenState extends ConsumerState<ScanCameraScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  late final ScanCamera _camera;
  late ScanMode _mode = widget.mode == ScanMode.idPhoto || _modes.contains(widget.mode)
      ? widget.mode
      : ScanMode.document;

  StreamSubscription<ScanDetection>? _sub;
  bool _ready = false;
  bool _failed = false;

  final _tracker = ScanQuadTracker();
  late final Duration Function() _now;
  Size _imageSize = const Size(3, 4);

  /// Ko'rsatilayotgan to'rtburchak: [_from] dan [_to] ga ([_morph]).
  List<double>? _from;
  List<double>? _to;

  late final _morph = AnimationController(vsync: this, duration: const Duration(milliseconds: 110));
  late final _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
  late final _hold = AnimationController(vsync: this, duration: _holdTime);
  late final _flashFx = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  late final _sweep = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final _focusFx = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final _flight = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  late final _bump = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));

  /// "Harakatni kamaytirish"da yoy o'rniga — taymer (kadrsiz).
  Timer? _holdTimer;
  Duration? _holdAnchor;

  ScanFlash _flash = ScanFlash.off;
  final _pages = <DocScanPage>[];

  /// Surat olinmoqda / galereya ochiq.
  bool _busy = false;

  /// Bitta rejim: varaq tayyorlanmoqda (chizig'li parda), [_shot] — tayyor varaq (studiyadan oldin).
  bool _processing = false;
  DocScanPage? _shot;

  /// Sahifalar chaqiruvchiga / studiyaga berildi (yopilganda fayllar o'chirilmaydi).
  bool _handedOver = false;
  bool _finishing = false;
  bool _sheetOpen = false;

  Offset? _focusAt;

  /// Uchayotgan sahifa: rasm va yo'l (ildiz qatlamida).
  ({String path, Rect from, Rect to})? _flying;

  final _rootKey = GlobalKey();
  final _previewKey = GlobalKey();
  final _slotKey = GlobalKey();

  bool get _returning => widget.returnMax != null;

  ScanCameraSettings get _settings => ref.read(scanCameraSettingsProvider);

  /// Bitta skanga ko'pi bilan.
  int get _limit {
    final r = widget.returnMax;
    if (r != null) return math.max(1, r);
    return switch (_mode) {
      ScanMode.idCard => 2,
      ScanMode.book => ScanLauncher.maxSpreads,
      ScanMode.text || ScanMode.idPhoto => 1,
      ScanMode.document => ScanLimits.maxPages,
    };
  }

  /// Ko'p sahifali: ID karta (old va orqa) doim, hujjat va kitob — tanlov bo'yicha.
  bool get _batch {
    if (_limit <= 1) return false;
    if (_returning || _mode == ScanMode.idCard) return true;
    return _settings.batch;
  }

  bool get _canToggleBatch =>
      !_returning && (_mode == ScanMode.document || _mode == ScanMode.book) && _pages.isEmpty && !_busy;

  bool get _crop => _mode != ScanMode.idPhoto;

  bool get _autoAllowed =>
      _settings.auto && (_mode == ScanMode.document || _mode == ScanMode.idCard || _mode == ScanMode.book);

  bool get _showModes => !_returning && widget.mode != ScanMode.idPhoto;

  bool get _holding => (_holdTimer?.isActive ?? false) || _hold.isAnimating;

  /// Qorong'i tema ostidagi joy: kamera ustidagi oynalar shu yerdan ochiladi (tema ular bilan ketadi).
  BuildContext get _dark => _rootKey.currentContext ?? context;

  @override
  void initState() {
    super.initState();
    _camera = ref.read(scanCameraProvider);
    _now = ref.read(scanCameraClockProvider);
    WidgetsBinding.instance.addObserver(this);
    unawaited(SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]));
    _hold.addStatusListener((s) {
      if (s == AnimationStatus.completed) _onHoldDone();
    });
    _focusFx.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _focusAt = null);
    });
    unawaited(_start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_sub?.cancel());
    unawaited(_camera.stop());
    unawaited(SystemChrome.setPreferredOrientations(const []));
    _holdTimer?.cancel();
    for (final c in [_morph, _fade, _hold, _flashFx, _sweep, _focusFx, _flight, _bump]) {
      c.dispose();
    }
    if (!_handedOver) {
      for (final p in _pages) {
        _deleteQuietly(p);
      }
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Sessiyani native qism o'zi to'xtatadi / qayta yoqadi; fonda avtomatik suratga olish kutmaydi.
    if (state == AppLifecycleState.paused) _stopHold();
  }

  static void _deleteQuietly(DocScanPage p) {
    for (final path in [p.path, ?p.original?.path]) {
      try {
        File(path).deleteSync();
      } catch (_) {}
    }
  }

  // ── Kamera ──

  Future<void> _start() async {
    try {
      await _camera.start();
    } on DocScanException catch (e) {
      if (!mounted) return;
      if (e.camera) {
        // Ruxsat yo'q: kamera yopiladi, tizim sozlamalari oynasi (yoki qisqa xabar) — ostidagi sahifada.
        Navigator.of(context).pop();
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null && ctx.mounted) await ScanLauncher.showScanError(ctx, e);
        return;
      }
      setState(() => _failed = true);
      return;
    }
    if (!mounted) {
      unawaited(_camera.stop());
      return;
    }
    _sub ??= _camera.detections.listen(_onDetection);
    setState(() {
      _ready = true;
      _failed = false;
    });
    _maybeTip();
  }

  void _retry() {
    setState(() => _failed = false);
    unawaited(_start());
  }

  /// Ko'rsatilayotgan to'rtburchak (silliq o'tishda — oraliq).
  List<double>? get _shown {
    final from = _from, to = _to;
    if (to == null) return null;
    if (from == null || _morph.value >= 1) return to;
    return ScanQuadMath.lerp(from, to, Curves.easeOut.transform(_morph.value));
  }

  void _onDetection(ScanDetection d) {
    if (!mounted) return;
    final now = _now();
    final wasVisible = _tracker.visible;
    _imageSize = d.imageSize;
    _tracker.add(_crop && _shot == null && !_processing ? d.quad : null, now);
    final q = _tracker.quad;
    if (q != null) {
      final shown = _shown;
      if (!wasVisible || shown == null) {
        _from = q;
        _to = q;
        _morph.value = 1;
      } else if (ScanQuadMath.maxShift(shown, q) > 0.003) {
        _from = shown;
        _to = q;
        if (reduceMotionOf(context)) {
          _morph.value = 1;
        } else {
          unawaited(_morph.forward(from: 0));
        }
      }
      if (_fade.value < 1 && _fade.status != AnimationStatus.forward) {
        if (reduceMotionOf(context)) {
          _fade.value = 1;
        } else {
          unawaited(_fade.forward());
        }
      }
    } else if (wasVisible) {
      if (reduceMotionOf(context)) {
        _fade.value = 0;
      } else {
        unawaited(_fade.reverse());
      }
    }
    _updateHold(now);
    if (wasVisible != _tracker.visible) setState(() {});
  }

  // ── Avtomatik suratga olish ──

  void _updateHold(Duration now) {
    final ok =
        _autoAllowed &&
        _ready &&
        !_busy &&
        !_finishing &&
        !_sheetOpen &&
        _shot == null &&
        !_processing &&
        _tracker.armed &&
        _pages.length < _limit;
    final anchor = _tracker.stableSince;
    if (!ok || anchor == null) {
      _stopHold();
      return;
    }
    if (_holdAnchor != null && anchor != _holdAnchor) _stopHold();
    if (_holding) return;
    if (_tracker.stableFor(now) < _settle) return;
    _holdAnchor = anchor;
    if (reduceMotionOf(context)) {
      _holdTimer = Timer(_holdTime, _onHoldDone);
      setState(() {});
    } else {
      unawaited(_hold.forward(from: 0));
      setState(() {});
    }
  }

  void _stopHold() {
    final was = _holding || _hold.value > 0;
    _holdTimer?.cancel();
    _holdTimer = null;
    _holdAnchor = null;
    if (_hold.isAnimating || _hold.value > 0) _hold.value = 0;
    if (was && mounted) setState(() {});
  }

  void _onHoldDone() {
    _holdTimer = null;
    _holdAnchor = null;
    _hold.value = 0;
    if (!mounted) return;
    unawaited(_shoot(auto: true));
  }

  // ── Suratga olish ──

  /// Topilgan hujjat (bo'lmasa — kameraning o'rtasi) ildiz qatlamidagi joyi: sahifa shu yerdan uchadi.
  Rect? _sourceRect() {
    final root = _rootKey.currentContext?.findRenderObject() as RenderBox?;
    final box = _previewKey.currentContext?.findRenderObject() as RenderBox?;
    if (root == null || box == null || !box.hasSize) return null;
    final q = _shown;
    final local = q != null && _tracker.visible
        ? ScanQuadMath.bounds(ScanQuadMath.quadToView(q, _imageSize, box.size))
        : Rect.fromCenter(
            center: box.size.center(Offset.zero),
            width: box.size.width * 0.7,
            height: box.size.height * 0.7,
          );
    final topLeft = root.globalToLocal(box.localToGlobal(local.topLeft));
    return topLeft & local.size;
  }

  Rect? _slotRect() {
    final root = _rootKey.currentContext?.findRenderObject() as RenderBox?;
    final box = _slotKey.currentContext?.findRenderObject() as RenderBox?;
    if (root == null || box == null || !box.hasSize) return null;
    return root.globalToLocal(box.localToGlobal(Offset.zero)) & box.size;
  }

  Future<void> _shoot({bool auto = false}) async {
    if (!_ready || _busy || _finishing || _shot != null || _pages.length >= _limit) return;
    final l = AppLocalizations.of(context);
    final reduce = reduceMotionOf(context);
    final hd = _settings.hd;
    final single = !_batch;
    _stopHold();
    final from = _sourceRect();
    setState(() {
      _busy = true;
      _processing = single;
    });
    unawaited(HapticFeedback.mediumImpact());
    if (!reduce) {
      unawaited(_flashFx.forward(from: 0));
      if (single) unawaited(_sweep.repeat());
    }
    final DocScanPage page;
    try {
      page = await _camera.capture(
        maxSide: hd ? 3500 : ScanLimits.maxSide,
        quality: hd ? 0.9 : ScanLimits.quality,
        flash: _flash,
        crop: _crop,
        hd: hd,
      );
    } on DocScanException catch (e) {
      if (!mounted) return;
      _sweep.stop();
      _sweep.value = 0;
      setState(() {
        _busy = false;
        _processing = false;
      });
      showSnack(context, scanErrorText(l, e) ?? l.scannerFailed);
      return;
    }
    if (!mounted) {
      _deleteQuietly(page);
      return;
    }
    if (auto) _tracker.markTaken();
    await _accept(page, from: from);
  }

  /// Olingan (yoki namuna / galereyadan kelgan) varaq: ko'p rejimda — to'plamga uchadi, bitta rejimda —
  /// ustidan chiziq o'tib, tugatiladi.
  Future<void> _accept(DocScanPage page, {Rect? from}) async {
    final reduce = reduceMotionOf(context);
    _pages.add(page);
    if (_batch) {
      setState(() {
        _busy = false;
        _processing = false;
      });
      final to = _slotRect();
      if (!reduce && from != null && to != null) {
        setState(() => _flying = (path: page.path, from: from, to: to));
        await _flight.forward(from: 0);
        if (!mounted) return;
        setState(() => _flying = null);
      }
      if (!reduce) unawaited(_bump.forward(from: 0));
      unawaited(HapticFeedback.selectionClick());
      if (_pages.length >= _limit) await _finish();
      return;
    }
    setState(() {
      _shot = page;
      _processing = false;
    });
    if (!reduce) {
      _sweep.stop();
      await _sweep.animateTo(1, duration: const Duration(milliseconds: 900), curve: Curves.linear);
      if (!mounted) return;
    }
    await _finish();
  }

  /// Sahifalar tayyor: chaqiruvchiga (qaytarish rejimi) yoki studiyaga.
  Future<void> _finish() async {
    if (_finishing || _pages.isEmpty || !mounted) return;
    _finishing = true;
    _handedOver = true;
    _stopHold();
    final out = DocScanPages(pages: List.of(_pages), total: _pages.length);
    if (_returning) {
      Navigator.of(context).pop(out);
      return;
    }
    _openStudio(expected: out.pages.length, result: Future.value(out));
  }

  void _openStudio({required int expected, required Future<DocScanPages?> result}) {
    ref.read(scanJobProvider.notifier).put(ScanJob(expected: expected, result: result, mode: _mode));
    // Kamera o'rnida — studiya (orqaga kamera emas, oldingi sahifaga qaytiladi).
    GoRouter.of(context).pushReplacement(Routes.scanReviewFor(fromList: widget.fromList));
  }

  // ── Galereya va namuna ──

  Future<void> _gallery() async {
    if (_busy || _finishing) return;
    final l = AppLocalizations.of(context);
    final gallery = ref.read(scanGalleryProvider);
    final scanner = ref.read(docScannerProvider);
    final hd = _settings.hd;
    final room = _limit - _pages.length;
    _stopHold();
    setState(() => _busy = true);
    var paths = const <String>[];
    try {
      paths = await gallery.pick();
    } catch (_) {
      paths = const [];
    }
    if (!mounted) {
      if (paths.isNotEmpty) unawaited(gallery.discard(paths));
      return;
    }
    if (paths.isEmpty) {
      setState(() => _busy = false);
      return;
    }
    final captured = List<DocScanPage>.of(_pages);
    Future<DocScanPages> load() async {
      try {
        final r = await scanner.importImages(
          paths,
          maxPages: room,
          quality: hd ? 0.9 : ScanLimits.quality,
          maxSide: hd ? 3500 : ScanLimits.maxSide,
        );
        return DocScanPages(pages: [...captured, ...r.pages], total: captured.length + r.total);
      } on DocScanException {
        // Olingan sahifalar yo'qolmasin.
        if (captured.isNotEmpty) return DocScanPages(pages: captured, total: captured.length);
        rethrow;
      } finally {
        unawaited(gallery.discard(paths));
      }
    }

    if (!_returning) {
      // Studiya darhol skelet bilan ochiladi, varaqlar keyin keladi.
      _finishing = true;
      _handedOver = true;
      final result = load();
      unawaited(result.then((_) {}, onError: (_) {}));
      _openStudio(expected: captured.length + math.min(paths.length, room), result: result);
      return;
    }
    try {
      final r = await load();
      if (!mounted) return;
      _pages
        ..clear()
        ..addAll(r.pages);
      setState(() => _busy = false);
      await _finish();
    } on DocScanException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showSnack(context, scanErrorText(l, e) ?? l.scannerImportFailed);
    }
  }

  void _maybeTip() {
    if (!ref.read(scanCameraTipEnabledProvider) || _returning || widget.mode == ScanMode.idPhoto) return;
    if (_settings.tipSeen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _sheetOpen || _busy) return;
      ref.read(scanCameraSettingsProvider.notifier).markTipSeen();
      _sheetOpen = true;
      _stopHold();
      final go = await showScanCameraTip(_dark);
      _sheetOpen = false;
      if (go && mounted) await _useSample();
    });
  }

  /// Namuna surati (ilova ichida) haqiqiy surat kabi: chetlari topilib kesiladi va studiyaga o'tadi.
  Future<void> _useSample() async {
    if (_busy || _finishing) return;
    final l = AppLocalizations.of(context);
    final reduce = reduceMotionOf(context);
    final scanner = ref.read(docScannerProvider);
    final single = !_batch;
    final from = _sourceRect();
    setState(() {
      _busy = true;
      _processing = single;
    });
    if (single && !reduce) unawaited(_sweep.repeat());
    Directory? dir;
    try {
      final data = await rootBundle.load(ScanCameraTipSheet.sample);
      dir = await Directory.systemTemp.createTemp('scan_sample_');
      final file = File('${dir.path}/sample.jpg');
      await file.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
      final r = await scanner.importImages(
        [file.path],
        maxPages: 1,
        quality: ScanLimits.quality,
        maxSide: ScanLimits.maxSide,
      );
      if (!mounted) {
        for (final p in r.pages) {
          _deleteQuietly(p);
        }
        return;
      }
      await _accept(r.pages.first, from: from);
    } catch (e) {
      if (!mounted) return;
      _sweep.stop();
      _sweep.value = 0;
      setState(() {
        _busy = false;
        _processing = false;
      });
      showSnack(context, e is DocScanException ? (scanErrorText(l, e) ?? l.scannerFailed) : l.scannerFailed);
    } finally {
      final d = dir;
      if (d != null) unawaited(d.delete(recursive: true).then((_) {}, onError: (_) {}));
    }
  }

  // ── Boshqaruv ──

  void _setMode(int i) {
    final m = _modes[i];
    if (m == _mode || _pages.isNotEmpty || _busy) return;
    unawaited(HapticFeedback.selectionClick());
    _stopHold();
    _tracker.reset();
    setState(() => _mode = m);
  }

  void _swipeMode(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (!_showModes || v.abs() < 150) return;
    final i = _modes.indexOf(_mode);
    if (i < 0) return;
    final next = (i + (v < 0 ? 1 : -1)).clamp(0, _modes.length - 1);
    if (next != i) _setMode(next);
  }

  void _focus(Offset p, Size size) {
    if (!_ready || size.isEmpty) return;
    unawaited(_camera.focus(Offset(p.dx / size.width, p.dy / size.height)));
    if (reduceMotionOf(context)) return;
    setState(() => _focusAt = p);
    unawaited(_focusFx.forward(from: 0));
  }

  Future<void> _openSettings() async {
    if (_sheetOpen) return;
    _sheetOpen = true;
    _stopHold();
    await showScanCameraSettings(_dark);
    _sheetOpen = false;
    if (mounted) setState(() {});
  }

  Future<void> _close() async {
    if (_finishing) return;
    if (_pages.isNotEmpty) {
      final l = AppLocalizations.of(context);
      _sheetOpen = true;
      _stopHold();
      final ok = await showActionSheet<bool>(
        _dark,
        builder: (sheet) => ActionSheet(
          icon: AppIcons.duoWarning,
          danger: true,
          title: l.scannerCameraDiscardTitle,
          lead: l.scannerCameraDiscardLead,
          confirmLabel: l.scannerCameraDiscardConfirm,
          onConfirm: () => Navigator.of(sheet).pop(true),
          cancelLabel: l.scannerCameraDiscardCancel,
          onCancel: () => Navigator.of(sheet).pop(false),
        ),
      );
      _sheetOpen = false;
      if (ok != true || !mounted) return;
      _pages.clear();
    }
    if (mounted) Navigator.of(context).pop();
  }

  String? _hint(AppLocalizations l) {
    if (!_ready || _shot != null || _processing) return null;
    if (_holding) return l.scannerCameraHintHold;
    final visible = _tracker.visible;
    return switch (_mode) {
      ScanMode.idCard => _pages.isEmpty ? l.scannerCameraHintIdFront : l.scannerCameraHintIdBack,
      ScanMode.book => visible ? null : l.scannerCameraHintBook,
      ScanMode.text => visible ? null : l.scannerCameraHintText,
      ScanMode.document => visible ? null : l.scannerCameraHintFind,
      ScanMode.idPhoto => null,
    };
  }

  String _modeLabel(AppLocalizations l, ScanMode m) => switch (m) {
    ScanMode.idCard => l.scannerCameraModeIdCard,
    ScanMode.book => l.scannerCameraModeBook,
    ScanMode.text => l.scannerCameraModeText,
    ScanMode.document || ScanMode.idPhoto => l.scannerCameraModeDocument,
  };

  // ── Ko'rinish ──

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(scanCameraSettingsProvider);
    final safe = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      // Kamera ustidagi oynalar ham qorong'i (ilova qorong'i temasi).
      child: Theme(
        data: AppTheme.dark(),
        child: PopScope(
          canPop: _pages.isEmpty && !_finishing,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) unawaited(_close());
          },
          child: Scaffold(
            backgroundColor: Colors.black,
            body: Stack(
              key: _rootKey,
              children: [
                Column(
                  children: [
                    SizedBox(height: safe.top),
                    _topBar(l, settings),
                    Expanded(child: _preview(l, settings)),
                    _bottom(l, safe.bottom),
                  ],
                ),
                if (_flying case final f?)
                  AnimatedBuilder(
                    animation: _flight,
                    builder: (_, _) {
                      final t = Curves.easeInOutCubic.transform(_flight.value);
                      return Positioned.fromRect(
                        rect: Rect.lerp(f.from, f.to, t)!,
                        child: IgnorePointer(
                          child: Transform.rotate(
                            angle: -0.1 * t,
                            child: ScanThumb(path: f.path),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(AppLocalizations l, ScanCameraSettings settings) {
    final (flashIcon, flashLabel) = switch (_flash) {
      ScanFlash.off => (AppIcons.flashOff, l.scannerCameraFlashOff),
      ScanFlash.auto => (AppIcons.flashAuto, l.scannerCameraFlashAuto),
      ScanFlash.on => (AppIcons.lightningFill, l.scannerCameraFlashOn),
    };
    final busy = _finishing || _shot != null || _processing;
    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: busy ? null : () => unawaited(_close()),
              icon: const Icon(AppIcons.close, color: Colors.white, size: 26),
            ),
            const Spacer(),
            IconButton(
              tooltip: flashLabel,
              onPressed: busy ? null : () => setState(() => _flash = _flash.next),
              icon: AnimatedSwitcher(
                duration: motionDurationOf(context, const Duration(milliseconds: 160)),
                child: Icon(flashIcon, key: ValueKey(_flash), color: Colors.white, size: 24),
              ),
            ),
            _HdToggle(
              label: l.scannerCameraHd,
              on: settings.hd,
              onTap: busy ? null : () => ref.read(scanCameraSettingsProvider.notifier).setHd(!settings.hd),
            ),
            IconButton(
              tooltip: l.scannerCameraSettings,
              onPressed: busy ? null : () => unawaited(_openSettings()),
              icon: const Icon(AppIcons.moreHorizontal, color: Colors.white, size: 26),
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview(AppLocalizations l, ScanCameraSettings settings) {
    final cs = Theme.of(context).colorScheme;
    final hint = _hint(l);
    final shot = _shot;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        return GestureDetector(
          key: _previewKey,
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => _focus(d.localPosition, size),
          onHorizontalDragEnd: _showModes && _pages.isEmpty ? _swipeMode : null,
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: Colors.black),
                if (_ready) _camera.buildView(),
                if (settings.grid) const IgnorePointer(child: CustomPaint(painter: ScanGridPainter())),
                if (_mode == ScanMode.book)
                  IgnorePointer(
                    child: CustomPaint(painter: ScanBookGuidePainter(color: Colors.white.withValues(alpha: 0.75))),
                  ),
                IgnorePointer(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_morph, _fade]),
                    builder: (_, _) => CustomPaint(
                      painter: ScanQuadPainter(
                        quad: _fade.value > 0 ? _shown : null,
                        image: _imageSize,
                        opacity: _fade.value,
                        line: cs.primary,
                        fill: AppColors.brandBlue,
                      ),
                    ),
                  ),
                ),
                if (_focusAt case final at?)
                  IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _focusFx,
                      builder: (_, _) {
                        final t = _focusFx.value;
                        final scale = 1.35 - 0.35 * Curves.easeOut.transform((t / 0.35).clamp(0.0, 1.0));
                        final alpha = t < 0.7 ? 1.0 : 1 - (t - 0.7) / 0.3;
                        return Stack(
                          children: [
                            Positioned(
                              left: at.dx - 34,
                              top: at.dy - 34,
                              child: Opacity(
                                opacity: alpha.clamp(0.0, 1.0),
                                child: Transform.scale(
                                  scale: scale,
                                  child: Container(
                                    width: 68,
                                    height: 68,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: cs.primary, width: 1.8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                if (_processing || shot != null) _processingLayer(l, shot),
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: IgnorePointer(
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: motionDurationOf(context, const Duration(milliseconds: 200)),
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(begin: const Offset(0, -0.25), end: Offset.zero).animate(a),
                            child: child,
                          ),
                        ),
                        child: hint == null ? const SizedBox.shrink() : _HintPill(key: ValueKey(hint), text: hint),
                      ),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _flashFx,
                    builder: (_, _) {
                      final v = _flashFx.value;
                      final a = v == 0 || v == 1 ? 0.0 : (v < 0.25 ? v / 0.25 : 1 - (v - 0.25) / 0.75);
                      return a == 0
                          ? const SizedBox.shrink()
                          : ColoredBox(color: Colors.white.withValues(alpha: a * 0.85));
                    },
                  ),
                ),
                if (_failed)
                  Center(
                    child: IconButton(
                      tooltip: l.commonRetry,
                      onPressed: _retry,
                      icon: const Icon(AppIcons.refresh, color: Colors.white, size: 32),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Bitta rejim: kamera ustida parda va brend chizig'i; varaq tayyor bo'lgach — o'rtada kesilgan varaq.
  Widget _processingLayer(AppLocalizations l, DocScanPage? shot) {
    final cs = Theme.of(context).colorScheme;
    final sweep = AnimatedBuilder(
      animation: _sweep,
      builder: (_, _) => CustomPaint(painter: ScanSweepPainter(_sweep.value, cs.primary)),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: Colors.black.withValues(alpha: shot == null ? 0.35 : 0.85)),
        if (shot == null)
          IgnorePointer(child: sweep)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 64, 28, 28),
            child: Center(
              child: AspectRatio(
                aspectRatio: shot.width > 0 && shot.height > 0 ? shot.width / shot.height : 0.707,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ScanThumb(path: shot.path),
                    IgnorePointer(child: sweep),
                  ],
                ),
              ),
            ),
          ),
        Positioned(
          top: 12,
          left: 16,
          right: 16,
          child: Center(child: _HintPill(text: l.scannerCameraProcessing, busy: true)),
        ),
      ],
    );
  }

  Widget _bottom(AppLocalizations l, double safeBottom) {
    final settings = ref.watch(scanCameraSettingsProvider);
    final batch = _batch;
    final idle = !_busy && !_finishing && _shot == null;
    final count = _pages.length;
    final Widget right;
    if (batch && count > 0) {
      right = ScanSideButton(
        label: l.scannerCameraDone,
        semantics: l.scannerCameraFinish(count),
        boxKey: _slotKey,
        onTap: idle ? () => unawaited(_finish()) : null,
        child: ScanPagesStack(path: _pages.last.path, count: count, bump: _bump),
      );
    } else if (_canToggleBatch || (batch && count == 0)) {
      right = ScanSideButton(
        label: batch ? l.scannerCameraBatch : l.scannerCameraSingle,
        boxKey: _slotKey,
        onTap: _canToggleBatch ? () => ref.read(scanCameraSettingsProvider.notifier).setBatch(!settings.batch) : null,
        child: ScanGlyphBox(icon: batch ? AppIcons.layers : AppIcons.file),
      );
    } else {
      right = SizedBox(key: _slotKey, width: 64, height: ScanSideButton.box);
    }
    final modeIndex = _modes.indexOf(_mode);
    return ColoredBox(
      color: Colors.black,
      child: Padding(
        padding: EdgeInsets.only(bottom: math.max(safeBottom, 12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_showModes && modeIndex >= 0)
              ScanModeCarousel(
                labels: [for (final m in _modes) _modeLabel(l, m)],
                selected: modeIndex,
                enabled: _pages.isEmpty && idle,
                onSelect: _setMode,
              )
            else
              const SizedBox(height: 16),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Center(
                    child: ScanSideButton(
                      label: l.scannerCameraGallery,
                      onTap: idle && _pages.length < _limit ? () => unawaited(_gallery()) : null,
                      child: const ScanGlyphBox(icon: AppIcons.gallery),
                    ),
                  ),
                ),
                ScanShutter(
                  label: l.scannerCameraShoot,
                  hold: _hold,
                  busy: _busy && batch && _shot == null && !_processing,
                  onTap: _ready && idle && _pages.length < _limit ? () => unawaited(_shoot()) : null,
                ),
                Expanded(child: Center(child: right)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "HD" — yumaloq to'rtburchak ichida yozuv; yoqilganda oq to'ldirilgan.
class _HdToggle extends StatelessWidget {
  const _HdToggle({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    toggled: on,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: AnimatedContainer(
            duration: motionDurationOf(context, const Duration(milliseconds: 160)),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
            decoration: BoxDecoration(
              color: on ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: Colors.white, width: 1.6),
            ),
            child: MediaQuery.withNoTextScaling(
              child: Text(
                'HD',
                style: TextStyle(
                  fontFamily: AppText.display,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  letterSpacing: 0.4,
                  color: on ? Colors.black : Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Kamera ustidagi qisqa yo'riqnoma (qora shaffof kapsula).
class _HintPill extends StatelessWidget {
  const _HintPill({super.key, required this.text, this.busy = false});

  final String text;
  final bool busy;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (busy) ...[
          const SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: AppText.display,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.25,
              color: Colors.white,
            ),
          ),
        ),
      ],
    ),
  );
}

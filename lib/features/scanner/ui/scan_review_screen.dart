import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/doc_requests/doc_scanner.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/recording/recording_text.dart';
import 'package:tezkor_himoya_app/core/router/navigator_keys.dart';
import 'package:tezkor_himoya_app/core/security/app_lock_trip.dart';
import 'package:tezkor_himoya_app/core/router/redirect.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/share/share_outbox.dart';
import 'package:tezkor_himoya_app/core/share/share_targets.dart';
import 'package:tezkor_himoya_app/core/scanner/scan_job.dart';
import 'package:tezkor_himoya_app/core/scanner/scan_camera_probe.dart';
import 'package:tezkor_himoya_app/core/scanner/scan_launcher.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/doc_viewer/doc_palette.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/scanner/data/docx_writer.dart';
import 'package:tezkor_himoya_app/features/scanner/logic/scan_files.dart';
import 'package:tezkor_himoya_app/features/scanner/logic/scan_names.dart';
import 'package:tezkor_himoya_app/features/scanner/logic/scan_review_controller.dart';
import 'package:tezkor_himoya_app/features/scanner/logic/scan_review_state.dart';
import 'package:tezkor_himoya_app/features/scanner/logic/scan_services.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/camera/scan_camera_screen.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/doc/scan_doc_view.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/scan_crop_screen.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/scan_page_preview.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/scan_text_screen.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/studio/scan_studio.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/widgets/scan_add_sheet.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/widgets/scan_page_image.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/widgets/scan_rename_sheet.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/widgets/scan_pages_grid.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/widgets/scan_share_sheet.dart';

enum _PageAct { view, crop, filter, rotate, delete }

enum _Export { view, share, word }

enum _More { view, images, elsewhere, rename }

/// Skanerdan keyingi hujjat (`Routes.scanReview`, 2026-11-21; CamScanner'dagidek tahrir — 2026-11-24; 2026-12-02 —
/// CamScanner'dagi hujjat sahifasi 1:1, egasi: "dizayn joylashuvlari, animatsiyalari birga bir"):
///
/// - rasmga olingach — darhol tahrir ([ScanStudio]); ✓ — hujjat "Skanerlarim"ga o'zi saqlanadi va hujjat
///   ko'rinishi ochiladi (keyingi o'zgarishlar shu hujjatga yoziladi, yangisi yaratilmaydi);
/// - hujjat ko'rinishi: tepada orqaga, nom (bosilsa — o'zgartirish) va "N sahifa · MB", to'r/ketma-ket,
///   tanlash, "⋯" (PDF'ni ko'rish, rasmlar sifatida ulashish, fayllar yoki chatga yuborish, nom); sahifalar
///   ketma-ket (yoki to'rda — bosib turib surish bilan tartib), oxirida «Sahifa qo'shishda davom etish»;
///   pastda Qo'shish · Tahrirlash · Ulashish · Word'ga · Imzolash; tanlash rejimida — Burish · O'chirish;
/// - "Skanerlarim"dan ochilgan hujjat ([ScanJob.saved]) — shu ko'rinishda, tahrirlari o'sha hujjatga.
///
/// Saqlanmagan o'zgarish bilan chiqishda so'raladi (saqlash yoki saqlamasdan chiqish). Hamma narsa shu telefonda.
class ScanReviewScreen extends ConsumerStatefulWidget {
  const ScanReviewScreen({super.key, this.fromList = false});

  /// "Skanerlarim"dan ochilgan: saqlangach o'sha ro'yxatga qaytiladi.
  final bool fromList;

  /// Testlar va ko'rinish uchun "hozir" (standart nomdagi vaqt; ilovada null).
  static DateTime Function()? debugClock;

  /// Tahrir studiyasi (rasmga olingach darhol; hujjatdagi sahifa ham shu yerda ochiladi). Eski to'liq ekranli
  /// sahifa testlari uchun o'chiriladi.
  static bool studio = true;

  @override
  ConsumerState<ScanReviewScreen> createState() => _ScanReviewScreenState();
}

class _ScanReviewScreenState extends ConsumerState<ScanReviewScreen> {
  final _scroll = ScrollController();
  late final DateTime _startedAt = ScanReviewScreen.debugClock?.call() ?? DateTime.now();
  ScanJob? _job;
  bool _attached = false;

  /// Hujjat nomi (bo'sh — standart "Skan 21.11.2026 17:30").
  String _name = '';
  bool _named = false;
  bool _leaving = false;

  /// Ko'rish, ulashish yoki Word uchun tayyorlanmoqda (o'sha tugmada aylana).
  _Export? _export;

  /// Tahrir studiyasi ochiq (rasmga olingach — darhol; hujjatdagi sahifa bosilsa ham).
  bool _studio = false;
  int? _studioKey;
  StudioTool? _studioTool;

  /// Hujjat ko'rinishi: to'r (true) yoki ketma-ket.
  bool _grid = false;

  /// Tanlash rejimi va tanlangan sahifalar.
  bool _selecting = false;
  final _picked = <int>{};

  @override
  void initState() {
    super.initState();
    // Ish shu yerda faqat o'qiladi (qurish paytida provayder o'zgartirilmaydi) —
    // birinchi kadrdan keyin olinadi va ko'rib chiqishga ulanadi.
    _job = ref.read(scanJobProvider);
    // Rasmga olingach — to'g'ridan-to'g'ri studiyada (matn rejimi o'z sahifasiga boradi; "Skanerlarim"dan
    // qayta ochilgan hujjat — hujjat ko'rinishida).
    _studio = ScanReviewScreen.studio && _job != null && _job!.mode != ScanMode.text && _job!.saved == null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final job = _job;
      if (job != null) {
        ref.read(scanJobProvider.notifier).take();
        ref.read(scanReviewProvider.notifier).attach(job);
      }
      setState(() => _attached = true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_named) {
      _named = true;
      final l = AppLocalizations.of(context);
      final saved = _job?.saved;
      _name = saved == null ? ScanNames.defaultName(l, _startedAt) : ScanNames.display(l, saved);
    }
  }

  @override
  void dispose() {
    ScanPageImage.evictAll();
    _scroll.dispose();
    super.dispose();
  }

  String _title(AppLocalizations l) {
    final typed = ScanNames.clean(_name);
    return typed.isEmpty ? ScanNames.defaultName(l, _startedAt) : typed;
  }

  String get _userId => ref.read(sessionProvider).user?.id ?? '';

  void _onNotice(ReviewNotice? prev, ReviewNotice? next) {
    if (next == null || next == prev || !mounted) return;
    final l = AppLocalizations.of(context);
    switch (next.kind) {
      case ReviewNoticeKind.dropped:
        showSnack(context, l.scannerDropped(ScanLimits.maxPages));
      case ReviewNoticeKind.scanError:
        final e = next.error ?? const DocScanException('scan');
        unawaited(ScanLauncher.showScanError(context, e));
      case ReviewNoticeKind.buildFailed:
        showSnack(context, l.scannerBuildFailed);
      case ReviewNoticeKind.saveFailed:
        showSnack(context, l.scannerSaveFailed);
      case ReviewNoticeKind.renderFailed:
        showSnack(context, l.scannerRenderFailed);
      case ReviewNoticeKind.exportFailed:
        showSnack(context, l.scannerExportFailed);
    }
  }

  /// Sahifa qo'shish (kamera yoki galereya). Hujjat ko'rinishidan qo'shilsa — yangi sahifa tahrirda ochiladi
  /// (CamScanner'dagidek).
  Future<void> _add() async {
    final ctrl = ref.read(scanReviewProvider.notifier);
    final scanner = ref.read(docScannerProvider);
    final camera = ref.read(scannerAvailableProvider).value ?? false;
    final gallery = scanner.galleryImport;
    final before = ref.read(scanReviewProvider).count;
    if (camera && !gallery) {
      await _addFromCamera();
    } else if (gallery && !camera) {
      await ctrl.addFromGallery();
    } else {
      final from = await showScanAddSheet(context);
      if (from == null || !mounted) return;
      switch (from) {
        case ScanAddSource.camera:
          await _addFromCamera();
        case ScanAddSource.gallery:
          await ctrl.addFromGallery();
      }
    }
    if (!mounted || _studio || !ScanReviewScreen.studio) return;
    final st = ref.read(scanReviewProvider);
    if (st.count > before) {
      ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
      setState(() {
        _studio = true;
        _studioKey = st.pages[before].key;
        _studioTool = null;
      });
    }
  }

  /// O'zimizning skaner kamerasi (iPhone, jonli hujjat chetlari bilan) shu telefonda bormi.
  Future<bool> _ownCamera() async {
    if (!ScanLauncher.useOwnCamera) return false;
    final probe = ref.read(scanCameraProbeProvider);
    return probe.known ?? await probe.isAvailable();
  }

  /// Kamera bilan yana sahifalar: iPhone'da — o'zimizning kamera (skandagidek, qolgan joy bilan),
  /// bo'lmasa — tizim skaneri.
  Future<void> _addFromCamera() async {
    final ctrl = ref.read(scanReviewProvider.notifier);
    final room = ref.read(scanReviewProvider).room;
    if (room <= 0 || !await _ownCamera() || !mounted) {
      if (mounted) await ctrl.addFromCamera();
      return;
    }
    final r = await ScanCameraScreen.capture(context, maxPages: room);
    if (r == null || r.pages.isEmpty) return;
    if (!mounted) {
      unawaited(
        ref.read(scanFilesProvider).discardPages([
          for (final p in r.pages) ...[p.path, ?p.original?.path],
        ]),
      );
      return;
    }
    ctrl.appendPages(r);
  }

  /// "Qayta olish": bitta yangi surat (kamera) shu sahifa o'rniga.
  Future<void> _retake(int key) async {
    if (AppLockTrip.blocking) return;
    final scanner = ref.read(docScannerProvider);
    final ctrl = ref.read(scanReviewProvider.notifier);
    try {
      AppLockTrip.expectReturn();
      final DocScanPages? r;
      if (await _ownCamera()) {
        if (!mounted) return;
        r = await ScanCameraScreen.capture(context);
      } else {
        r = await scanner.scanPages(maxPages: 1, quality: ScanLimits.quality, maxSide: ScanLimits.maxSide);
      }
      if (r == null || r.pages.isEmpty) return;
      final first = r.pages.first;
      final extra = r.pages.skip(1).toList();
      if (extra.isNotEmpty) {
        unawaited(
          ref.read(scanFilesProvider).discardPages([
            for (final p in extra) ...[p.path, ?p.original?.path],
          ]),
        );
      }
      if (!mounted) {
        unawaited(ref.read(scanFilesProvider).discardPages([first.path, ?first.original?.path]));
        return;
      }
      ctrl.retake(key, first);
      final st = ref.read(scanReviewProvider);
      final i = st.pages.indexWhere((p) => p.scan.path == first.path);
      if (i >= 0) setState(() => _studioKey = st.pages[i].key);
    } on DocScanException catch (e) {
      if (e.code == 'unavailable') ref.invalidate(scannerAvailableProvider);
      if (mounted) await ScanLauncher.showScanError(context, e);
    }
  }

  Future<void> _menu(ReviewPage page) async {
    final l = AppLocalizations.of(context);
    final st = ref.read(scanReviewProvider);
    final number = st.indexOf(page.key) + 1;
    if (number <= 0) return;
    final act = await showSelectSheet<_PageAct>(
      context,
      title: l.scannerPageTitle(number),
      options: [
        SelectOption(value: _PageAct.view, label: l.scannerDocEdit, icon: AppIcons.edit),
        SelectOption(value: _PageAct.crop, label: l.scannerToolCrop, icon: AppIcons.crop),
        SelectOption(value: _PageAct.filter, label: l.scannerToolFilter, icon: AppIcons.filters),
        SelectOption(value: _PageAct.rotate, label: l.scannerPageRotate, icon: AppIcons.rotateRight),
        SelectOption(value: _PageAct.delete, label: l.scannerPageDelete, icon: AppIcons.delete, destructive: true),
      ],
    );
    if (act == null || !mounted) return;
    final ctrl = ref.read(scanReviewProvider.notifier);
    switch (act) {
      case _PageAct.view:
        await _open(page);
      case _PageAct.crop:
        await ScanCropScreen.open(context, page.key);
      case _PageAct.filter:
        await _open(page, tool: ScanPageTool.filter);
      case _PageAct.rotate:
        ctrl.rotate(page.key);
      case _PageAct.delete:
        removeScanPage(context, ref, page.key);
    }
  }

  /// Sahifa studiyada ochiladi (o'sha sahifa o'rtaga "tushadi"); [studioTool] — darhol shu asbob (imzo).
  Future<void> _open(ReviewPage page, {ScanPageTool tool = ScanPageTool.none, StudioTool? studioTool}) async {
    if (!ScanReviewScreen.studio) return ScanPagePreview.open(context, page.key, tool: tool);
    // "Hujjat saqlandi" xabari studiyaning pastki panelini yopmasin.
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    setState(() {
      _studio = true;
      _studioKey = page.key;
      _studioTool = studioTool;
      _selecting = false;
      _picked.clear();
    });
  }

  Future<String?> _prepare(_Export kind, String title) async {
    setState(() => _export = kind);
    try {
      return await ref.read(scanReviewProvider.notifier).preparePdf(title: title);
    } finally {
      if (mounted) setState(() => _export = null);
    }
  }

  Future<void> _view() async {
    final l = AppLocalizations.of(context);
    final title = _title(l);
    final path = await _prepare(_Export.view, title);
    if (path == null || !mounted) return;
    await ref.read(scanFilesProvider).view(path, title: title, fileName: ScanNames.fileName(title));
  }

  /// "Ulashish": PDF (bitta fayl) yoki rasmlar (JPG, har sahifa alohida).
  Future<void> _share({ScanShareFormat? format}) async {
    final l = AppLocalizations.of(context);
    final st = ref.read(scanReviewProvider);
    format ??= await showScanShareSheet(context, pages: st.count, size: RecordingText.size(st.estimateBytes));
    if (format == null || !mounted) return;
    final title = _title(l);
    final files = ref.read(scanFilesProvider);
    switch (format) {
      case ScanShareFormat.pdf:
        final path = await _prepare(_Export.share, title);
        if (path == null || !mounted) return;
        final ok = await files.share(path, fileName: ScanNames.fileName(title));
        if (!ok && mounted) showSnack(context, l.docFilesShareFailed);
      case ScanShareFormat.images:
        setState(() => _export = _Export.share);
        try {
          final out = await ref.read(scanReviewProvider.notifier).prepareImages(title: title);
          if (out == null || !mounted) return;
          final ok = await files.shareImages(out.paths, dir: out.dir);
          if (!ok && mounted) showSnack(context, l.docFilesShareFailed);
        } finally {
          if (mounted) setState(() => _export = null);
        }
    }
  }

  /// "Word'ga" (CamScanner «В Word»): har sahifa matni telefonda o'qiladi (iPhone — Apple Vision, internetsiz)
  /// va Word hujjati (DOCX) ulashish oynasida ochiladi. Matn hech qayerga yuborilmaydi va saqlanmaydi.
  Future<void> _toWord() async {
    final l = AppLocalizations.of(context);
    final reader = ref.read(scanTextReaderProvider);
    if (!reader.available || _export != null) return;
    final title = _title(l);
    final lang = switch (Localizations.localeOf(context).languageCode) {
      'ru' => 'ru-RU',
      'en' => 'en-US',
      _ => 'uz-UZ',
    };
    final files = ref.read(scanFilesProvider);
    setState(() => _export = _Export.word);
    showSnack(context, l.scannerDocWordWorking);
    try {
      final pages = await ref.read(scanReviewProvider.notifier).readyPages();
      if (!mounted || pages.isEmpty) return;
      final texts = <String>[];
      for (final p in pages) {
        texts.add(await reader.read(p.image.path, turns: p.turns));
        if (!mounted) return;
      }
      if (texts.every((t) => t.trim().isEmpty)) {
        showSnack(context, l.scannerDocWordEmpty);
        return;
      }
      final bytes = DocxWriter.build(texts, title: title, lang: lang);
      ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
      final ok = await files.shareBytes(bytes, fileName: ScanNames.wordName(title), mime: DocxWriter.mime);
      if (!ok && mounted) showSnack(context, l.docFilesShareFailed);
    } catch (_) {
      if (mounted) showSnack(context, l.scannerDocWordFailed);
    } finally {
      if (mounted) setState(() => _export = null);
    }
  }

  /// Saqlash (o'zgarish bo'lsa): yangi hujjat — "Skanerlarim"ga, saqlangan — o'sha hujjatga; faqat nomi
  /// o'zgargan bo'lsa — nomi. Natija: true — saqlandi, false — saqlash shart emas edi, null — saqlanmadi.
  Future<bool?> _persist() async {
    final l = AppLocalizations.of(context);
    final ctrl = ref.read(scanReviewProvider.notifier);
    final st = ref.read(scanReviewProvider);
    final title = _title(l);
    if (!ctrl.needsSave(title)) return false;
    if (st.saved && !st.dirty) {
      await ctrl.renameSaved(userId: _userId, title: title);
      return true;
    }
    final saved = await ctrl.save(userId: _userId, title: title);
    return saved == null ? null : true;
  }

  /// "Hujjat saqlandi" (ro'yxatdan ochilmagan bo'lsa — «Skanerlarim» havolasi bilan).
  void _savedSnack(ScaffoldMessengerState? messenger, GoRouter? router, AppLocalizations l) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l.scannerDocSaved),
          action: widget.fromList || router == null
              ? null
              : SnackBarAction(label: l.scannerSavedAction, onPressed: () => unawaited(router.push(Routes.scans))),
        ),
      );
  }

  /// Studiyadagi ✓: hujjat saqlanadi va hujjat ko'rinishi ochiladi (CamScanner'dagidek).
  Future<void> _done() async {
    final l = AppLocalizations.of(context);
    final router = GoRouter.maybeOf(context);
    final result = await _persist();
    if (result == null || !mounted) return;
    setState(() {
      _studio = false;
      _studioTool = null;
    });
    if (result) _savedSnack(ScaffoldMessenger.maybeOf(context), router, l);
  }

  Future<void> _rename() async {
    final l = AppLocalizations.of(context);
    final name = await showScanRenameSheet(context, current: _title(l));
    if (name == null || !mounted) return;
    setState(() => _name = ScanNames.clean(name));
    final st = ref.read(scanReviewProvider);
    if (st.saved && !st.dirty) {
      await ref.read(scanReviewProvider.notifier).renameSaved(userId: _userId, title: _title(l));
    }
  }

  /// "Fayllarga yoki chatga yuborish" (2026-11-26, egasi: "saqlash bosilganda qayerga tushishini tanlashi
  /// kerak" — 2026-12-02 dan hujjat "Skanerlarim"ga o'zi saqlanadi, bu yerdan boshqa joyga ham yuboriladi):
  /// Fayllarimga (advokat/yurist) · Mijozga (chat). PDF alohida vaqtinchalik nusxada, sahifa yopiladi va o'sha
  /// joy ochiladi.
  Future<void> _sendElsewhere() async {
    final l = AppLocalizations.of(context);
    final session = ref.read(sessionProvider);
    final router = GoRouter.of(context);
    final target = await showShareTargets(context, ref, const [], title: l.shareTargetTitle, navigate: false);
    if (target == null || target == ShareTarget.scans || !mounted) return;
    await _persist();
    if (!mounted) return;
    final title = _title(l);
    final path = await _prepare(_Export.share, title);
    if (path == null || !mounted) return;
    final OutboxFile pdf;
    try {
      final dir = await Directory.systemTemp.createTemp('share_out');
      final name = ScanNames.fileName(title);
      final copy = await File(path).copy('${dir.path}/$name');
      pdf = OutboxFile(path: copy.path, name: name, size: await copy.length());
    } catch (_) {
      if (mounted) showSnack(context, l.scannerSaveFailed);
      return;
    }
    if (!mounted) return;
    ref.read(shareOutboxProvider.notifier).put([pdf]);
    setState(() => _leaving = true);
    Navigator.of(context).pop();
    unawaited(
      router.push(
        target == ShareTarget.files ? Routes.sellerFiles : (session.isSeller ? Routes.sellerChats : Routes.clientChats),
      ),
    );
  }

  bool get _canElsewhere {
    final session = ref.read(sessionProvider);
    bool can(String path) => appRedirect(session: session, consentRequired: false, path: path) == null;
    return (session.isSeller && can(Routes.sellerFiles)) ||
        can(session.isSeller ? Routes.sellerChats : Routes.clientChats);
  }

  Future<void> _more() async {
    final l = AppLocalizations.of(context);
    final act = await showSelectSheet<_More>(
      context,
      title: _title(l),
      options: [
        SelectOption(value: _More.view, label: l.scannerDocViewPdf, icon: AppIcons.filePdf),
        SelectOption(value: _More.images, label: l.scannerDocShareImages, icon: AppIcons.gallery),
        if (_canElsewhere) SelectOption(value: _More.elsewhere, label: l.scannerDocSendElsewhere, icon: AppIcons.send),
        SelectOption(value: _More.rename, label: l.scannerRename, icon: AppIcons.edit),
      ],
    );
    if (act == null || !mounted) return;
    switch (act) {
      case _More.view:
        await _view();
      case _More.images:
        await _share(format: ScanShareFormat.images);
      case _More.elsewhere:
        await _sendElsewhere();
      case _More.rename:
        await _rename();
    }
  }

  void _toggleSelect(ReviewPage p) {
    setState(() {
      _selecting = true;
      if (!_picked.remove(p.key)) _picked.add(p.key);
    });
  }

  void _endSelect() => setState(() {
    _selecting = false;
    _picked.clear();
  });

  void _deletePicked() {
    final l = AppLocalizations.of(context);
    final ctrl = ref.read(scanReviewProvider.notifier);
    final removed = ctrl.removeMany({..._picked});
    _endSelect();
    if (removed.isEmpty) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l.scannerDocPagesDeleted(removed.length)),
          action: SnackBarAction(label: l.scannerUndo, onPressed: () => ctrl.undoMany(removed)),
          duration: const Duration(seconds: 5),
        ),
      );
  }

  /// Saqlanmagan o'zgarish bilan chiqish — so'raladi: saqlash yoki saqlamasdan chiqish (oyna yopilsa — qoladi).
  Future<void> _confirmLeave() async {
    final l = AppLocalizations.of(context);
    final save = await showActionSheet<bool>(
      context,
      builder: (sheet) => ActionSheet(
        icon: AppIcons.filePdf,
        title: l.scannerDocLeaveTitle,
        lead: l.scannerDocLeaveLead,
        confirmLabel: l.scannerDocLeaveSave,
        onConfirm: () => Navigator.of(sheet).pop(true),
        cancelLabel: l.scannerDocLeaveDiscard,
        onCancel: () => Navigator.of(sheet).pop(false),
      ),
    );
    if (save == null || !mounted) return;
    var saved = false;
    if (save) {
      final result = await _persist();
      if (result == null || !mounted) return;
      saved = result;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final router = GoRouter.maybeOf(context);
    setState(() => _leaving = true);
    Navigator.of(context).pop();
    // Chiqishda xabarlar yopiladi — "saqlandi" undan keyin.
    if (saved) _savedSnack(messenger, router, l);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.listen<ReviewNotice?>(scanReviewProvider.select((s) => s.notice), _onNotice);
    // Matn rejimi: birinchi sahifa kelgach — darhol uning matni.
    ref.listen<int>(scanReviewProvider.select((s) => s.pages.length), (_, n) {
      if (n == 0 || !ref.read(scanReviewProvider.notifier).takeTextFirst()) return;
      final key = ref.read(scanReviewProvider).pages.first.key;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(ScanTextScreen.open(context, key));
      });
    });
    final st = ref.watch(scanReviewProvider);
    final camera = ref.watch(scannerAvailableProvider).value ?? false;
    final canAddAny = camera || ref.read(docScannerProvider).galleryImport;
    // Birinchi kadr: ish hali ulanmagan — kutilayotgan varaqlar skeleti shu yerdan.
    final pending = _attached ? st.pending : (_job?.expected ?? 0);
    final empty = st.pages.isEmpty && pending == 0;

    final Widget screen;
    if (_studio && !empty) {
      screen = PopScope(
        key: const ValueKey('studio'),
        canPop: false,
        // "Orqaga" — hujjat ko'rinishi (barcha sahifalar, nom, saqlash).
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) setState(() => _studio = false);
        },
        child: ScanStudio(
          key: const ValueKey('scan-studio'),
          initialKey: _studioKey,
          initialTool: _studioTool,
          pending: pending,
          saving: st.task == ReviewTask.saving,
          title: _title(l),
          onRename: st.busy ? null : () => unawaited(_rename()),
          onRetake: camera ? _retake : null,
          onSave: st.canExport ? () => unawaited(_done()) : null,
          onPages: () => setState(() {
            _studio = false;
            _studioTool = null;
          }),
          onAdd: canAddAny && st.canAdd ? () => unawaited(_add()) : null,
          onDelete: (key) => removeScanPage(context, ref, key),
        ),
      );
    } else {
      screen = _document(context, l, st, empty, pending, canAddAny);
    }
    return AnimatedSwitcher(duration: motionDurationOf(context, const Duration(milliseconds: 260)), child: screen);
  }

  Widget _document(
    BuildContext context,
    AppLocalizations l,
    ScanReviewState st,
    bool empty,
    int pending,
    bool canAddAny,
  ) {
    final ctrl = ref.read(scanReviewProvider.notifier);
    final guard =
        !_leaving && (_selecting || st.busy || pending > 0 || (st.pages.isNotEmpty && ctrl.needsSave(_title(l))));
    final ocr = ref.watch(scanTextReaderProvider).available;
    final cs = Theme.of(context).colorScheme;

    final Widget body;
    if (empty) {
      final failure = st.failure;
      body = Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: EmptyView(
            icon: AppIcons.duoDocument,
            title: failure == null ? l.scannerEmptyReviewTitle : null,
            message: failure == null ? l.scannerEmptyReviewText : (scanErrorText(l, failure) ?? l.scannerFailed),
            action: canAddAny
                ? WideButton(
                    label: failure == null ? l.scannerAddPage : l.scannerNew,
                    icon: failure == null ? AppIcons.add : AppIcons.camera,
                    busy: st.task == ReviewTask.adding,
                    onPressed: st.canAdd ? () => unawaited(_add()) : null,
                  )
                : null,
          ),
        ),
      );
    } else if (_grid && !_selecting) {
      body = ListView(
        key: const ValueKey('scan-doc-reorder'),
        controller: _scroll,
        padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          ScanPagesGrid(
            pages: st.pages,
            pending: pending,
            onOpen: (p) => unawaited(_open(p)),
            onMenu: (p) => unawaited(_menu(p)),
            onMove: ctrl.move,
            onAdd: canAddAny && st.canAdd ? () => unawaited(_add()) : null,
          ),
        ],
      );
    } else {
      body = ScanDocPages(
        pages: st.pages,
        pending: pending,
        grid: _grid,
        selecting: _selecting,
        picked: _picked,
        controller: _scroll,
        onOpen: (p) => unawaited(_open(p)),
        onSelect: _toggleSelect,
        onAdd: canAddAny && st.canAdd ? () => unawaited(_add()) : null,
      );
    }

    final allPicked = _picked.length == st.pages.length && st.pages.isNotEmpty;
    final busyExport = st.task == ReviewTask.building || st.task == ReviewTask.exporting;
    return PopScope(
      key: const ValueKey('document'),
      canPop: !guard,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          // Chiqildi: "Qaytarish" xabari keyingi sahifada qolib ketmasin.
          ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
          return;
        }
        if (_selecting) return _endSelect();
        if (st.busy) return;
        unawaited(_confirmLeave());
      },
      child: Scaffold(
        backgroundColor: DocPalette.desk(cs),
        appBar: AppBar(
          backgroundColor: DocPalette.desk(cs),
          surfaceTintColor: Colors.transparent,
          leading: _selecting
              ? IconButton(
                  key: const ValueKey('scan-doc-select-close'),
                  tooltip: l.commonBack,
                  onPressed: _endSelect,
                  icon: const Icon(AppIcons.close),
                )
              : null,
          titleSpacing: _selecting ? null : 0,
          title: _selecting
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(_picked.isEmpty ? l.scannerDocSelectHint : l.scannerDocSelected(_picked.length)),
                )
              : _DocTitle(
                  title: _title(l),
                  meta: [
                    l.scannerPages(st.count + pending),
                    if (st.pages.isNotEmpty) RecordingText.size(st.estimateBytes),
                  ],
                  working: st.processing > 0 || pending > 0 || st.task == ReviewTask.saving,
                  onTap: empty || st.busy ? null : () => unawaited(_rename()),
                ),
          actions: empty
              ? null
              : _selecting
              ? [
                  TextButton(
                    key: const ValueKey('scan-doc-select-all'),
                    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                    onPressed: () => setState(() {
                      if (allPicked) {
                        _picked.clear();
                      } else {
                        _picked.addAll(st.pages.map((p) => p.key));
                      }
                    }),
                    // Tor ekran, katta matn: sarlavha qatoriga sig'adi (kichrayadi, kesilmaydi).
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.42),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(allPicked ? l.scannerDocSelectNone : l.scannerDocSelectAll, maxLines: 1),
                      ),
                    ),
                  ),
                ]
              : [
                  IconButton(
                    key: const ValueKey('scan-doc-layout'),
                    tooltip: _grid ? l.scannerDocList : l.scannerDocGrid,
                    onPressed: () => setState(() => _grid = !_grid),
                    icon: Icon(_grid ? AppIcons.rows : AppIcons.gridFour),
                  ),
                  IconButton(
                    key: const ValueKey('scan-doc-select'),
                    tooltip: l.scannerDocSelect,
                    onPressed: st.pages.isEmpty ? null : () => setState(() => _selecting = true),
                    icon: const Icon(AppIcons.checkCircle),
                  ),
                  IconButton(
                    key: const ValueKey('scan-doc-more'),
                    tooltip: l.scannerDocMore,
                    onPressed: st.canExport ? () => unawaited(_more()) : null,
                    icon: const Icon(AppIcons.moreHorizontal),
                  ),
                ],
        ),
        body: FilterSwitcher(filterKey: (_grid, _selecting, empty), child: body),
        bottomNavigationBar: empty
            ? null
            : ScanDocBar(
                items: _selecting
                    ? [
                        ScanDocBarItem(
                          id: 'rotate',
                          icon: AppIcons.rotateRight,
                          label: l.scannerPageRotate,
                          onTap: _picked.isEmpty ? null : () => ctrl.rotateMany({..._picked}),
                        ),
                        ScanDocBarItem(
                          id: 'delete',
                          icon: AppIcons.delete,
                          label: l.scannerPageDelete,
                          danger: true,
                          onTap: _picked.isEmpty ? null : _deletePicked,
                        ),
                      ]
                    : [
                        ScanDocBarItem(
                          id: 'add',
                          icon: AppIcons.addPhoto,
                          label: l.scannerDocAdd,
                          busy: st.task == ReviewTask.adding,
                          onTap: canAddAny && st.canAdd ? () => unawaited(_add()) : null,
                        ),
                        ScanDocBarItem(
                          id: 'edit',
                          icon: AppIcons.edit,
                          label: l.scannerDocEdit,
                          onTap: st.pages.isEmpty ? null : () => unawaited(_open(st.pages.first)),
                        ),
                        ScanDocBarItem(
                          id: 'share',
                          icon: AppIcons.share,
                          label: l.scannerShare,
                          busy: busyExport && _export != _Export.word,
                          onTap: st.canExport ? () => unawaited(_share()) : null,
                        ),
                        if (ocr)
                          ScanDocBarItem(
                            id: 'word',
                            icon: AppIcons.fileWord,
                            label: l.scannerDocWord,
                            busy: _export == _Export.word,
                            onTap: st.canExport ? () => unawaited(_toWord()) : null,
                          ),
                        ScanDocBarItem(
                          id: 'sign',
                          icon: AppIcons.signature,
                          label: l.scannerDocSignAction,
                          onTap: st.pages.isEmpty || !ScanReviewScreen.studio
                              ? null
                              : () => unawaited(_open(st.pages.first, studioTool: StudioTool.sign)),
                        ),
                      ],
              ),
      ),
    );
  }
}

/// Sahifani o'chiradi va xabarda "Qaytarish" taklif qiladi (to'r va to'liq ekran).
void removeScanPage(BuildContext context, WidgetRef ref, int key) {
  final l = AppLocalizations.of(context);
  final ctrl = ref.read(scanReviewProvider.notifier);
  final removed = ctrl.remove(key);
  if (removed == null) return;
  final messenger = ScaffoldMessenger.maybeOf(context) ?? rootMessengerKey.currentState;
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l.scannerPageDeleted(removed.number)),
        action: SnackBarAction(label: l.scannerUndo, onPressed: () => ctrl.undo(removed)),
        duration: const Duration(seconds: 5),
      ),
    );
}

/// Hujjat ko'rinishi sarlavhasi: nom (uzuq chiziq ostida, qalam bilan; bosilsa — nomini o'zgartirish) va
/// ostida "5 sahifa · 2.1 MB" (sahifalar tayyorlanayotgan yoki saqlanayotgan bo'lsa — kichik aylana).
class _DocTitle extends StatelessWidget {
  const _DocTitle({required this.title, required this.meta, required this.working, required this.onTap});

  final String title;
  final List<String> meta;
  final bool working;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final reduce = reduceMotionOf(context);
    return Semantics(
      button: onTap != null,
      label: title,
      hint: onTap == null ? null : l.scannerRename,
      child: InkWell(
        key: const ValueKey('scan-doc-title'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            // Nom kesilmaydi ("…" yo'q): sig'masa — kichrayadi.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                          decorationStyle: TextDecorationStyle.dashed,
                          decorationColor: cs.onSurfaceVariant,
                        ),
                      ),
                      if (onTap != null) ...[
                        const SizedBox(width: 6),
                        ExcludeSemantics(child: Icon(AppIcons.edit, size: 16, color: cs.onSurfaceVariant)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        meta.join(' · '),
                        maxLines: 1,
                        style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                      AnimatedOpacity(
                        opacity: working ? 1 : 0,
                        duration: reduce ? Duration.zero : const Duration(milliseconds: 200),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(start: 6),
                          child: Semantics(
                            label: working ? l.scannerWriting : null,
                            child: SizedBox.square(
                              dimension: 12,
                              child: working ? const CircularProgressIndicator(strokeWidth: 1.6) : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

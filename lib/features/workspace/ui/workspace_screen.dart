import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tezkor_himoya_app/core/share/share_outbox_bar.dart';
import 'package:tezkor_himoya_app/core/share/share_outbox.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/ui/agent_link.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_screen_reporting.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_runtime.dart';
import 'package:tezkor_himoya_app/core/doc_requests/doc_scanner.dart' show DocScanException;
import 'package:tezkor_himoya_app/core/doc_requests/picked_doc_file.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/scanner/local_scans.dart';
import 'package:tezkor_himoya_app/core/scanner/scan_launcher.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/agent_filter_row.dart';
import 'package:tezkor_himoya_app/core/widgets/capsule_filter_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/focus_highlight.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/workspace/client_folder_names.dart';
import 'package:tezkor_himoya_app/core/workspace/client_folders.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/workspace/data/models/workspace_file.dart';
import 'package:tezkor_himoya_app/features/workspace/data/models/workspace_folder.dart';
import 'package:tezkor_himoya_app/features/workspace/data/models/workspace_policy.dart';
import 'package:tezkor_himoya_app/features/workspace/data/models/workspace_tree.dart';
import 'package:tezkor_himoya_app/features/workspace/data/models/ws_transcript.dart';
import 'package:tezkor_himoya_app/features/workspace/data/workspace_picker.dart';
import 'package:tezkor_himoya_app/features/workspace/data/workspace_repository.dart';
import 'package:tezkor_himoya_app/features/workspace/logic/upload_queue.dart';
import 'package:tezkor_himoya_app/features/workspace/logic/workspace_controller.dart';
import 'package:tezkor_himoya_app/features/workspace/logic/workspace_index.dart';
import 'package:tezkor_himoya_app/features/workspace/logic/workspace_names.dart';
import 'package:tezkor_himoya_app/features/workspace/logic/ws_link.dart';
import 'package:tezkor_himoya_app/features/workspace/logic/ws_stt_controller.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/workspace_file_screen.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/workspace_transcript_screen.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/ws_file_opener.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_bottom_bar.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_delete_sheet.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_empty_card.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_grid_cell.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_labels.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_name_sheet.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_path_bar.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_chat_files_tile.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_scans_tile.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/ws_chat_files_screen.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_search_field.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_select_bar.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_skeleton.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_storage_line.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_stt_badge.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_stt_offer.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_stt_sheet.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_stt_text.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/widgets/ws_upload_card.dart';

enum _Act { open, transcript, convert, share, comments, versions, rename, star, move, delete }

enum _Source { scan, gallery, files }

/// "Fayllar" — advokat/yuristning ish fayllari (1 GB; `/s/files?folder=&case=`,
/// 2-to'lqinda ulanadi). Web: `components/portal/FileManager.tsx`,
/// `desk/apps/FilesApp.tsx` (faqat funksiyalari; dizayn — ilovaniki).
///
/// - Bitta sahifa — bitta papka: papka bosilsa uning sahifasi ochiladi
///   ("orqaga" va iOS surishi — ota papkaga). Tepada qidiruv, kapsula filtr
///   (Hammasi · So'nggilar · Yulduzchali), joylashuv ("Fayllar › … ";
///   bo'lak bosilsa — o'sha papka) va xotira qatori.
/// - Ro'yxat: avval papkalar, keyin fayllar, nom bo'yicha. Papkada elementlar
///   soni; faylda tur, hajm va sana. "⋮" — ochish, ulashish, izohlar,
///   versiyalar, nomini o'zgartirish, yulduzcha, ko'chirish, o'chirish.
/// - Pastda "Yangi papka" va "Yuklash" (skaner — bo'lsa, galereya, fayllar;
///   bir nechta; navbat kartasi foizi bilan, 413 — "Xotira chegarasi to'ldi").
/// - [caseId] — faqat shu ishning fayllari; yuklash va yangi papka shu ishga bog'lanadi.
/// - 403 — "Hali ochilmagan" (tasdiqlanmagan hisob); boshqa xato — "Qayta urinish".
/// - Matnga o'girish (MOBILE STT 2026-11-23 §6, faqat tasdiqlangan advokat va
///   yurist): audio yoki video faylni bosib turish — tanlash rejimi (≤ 20 ta;
///   boshqalari xira), pastda "Matnga o'girish" → til oynasi; har faylda holat
///   (navbatda, o'girilmoqda, "Matn tayyor ›", xato va "Qayta urinish", audio
///   emas); "⋮" da ham. Yozuvlar yuklangach — taklif kartasi. Ko'rinib turgan
///   faol fayllar umumiy so'rovchiga beriladi ([WsSttController.watch]).
/// - Dizayn qoidalari (2026-11-24): kirishda «Hammasi», filtr — bitta qator,
///   filtr yoki qidiruv almashganda ro'yxat silliq almashadi ([FilterSwitcher]);
///   bo'sh holat — glifli karta ([WsEmptyCard], kerak bo'lsa bitta amal).
/// - Mijoz papkalari (2026-11-24): eng yuqori darajadagi «Mijozlar» va ichidagi
///   `<Ism> · <ID>` papkalari — o'z glifi (guruh / odam) va izohi; ildiz
///   ochilganda yangi mijozlarga papka fonda yaratiladi ([clientFoldersProvider]),
///   yaratilsa — ro'yxat jim yangilanadi.
/// - Agent havolasi (2026-12-07, MD `LexGo_Agent_Mobile_Implementation.md` §F, [WsLink]): `client` — mijoz
///   papkasi, `file` — fayl topilib (ko'rinmasa — o'z papkasi ochiladi, filtrlar olinadi), ko'rinadigan joyga
///   suriladi va ~2,5 s yoritiladi; `page`/`range` bo'lsa — fayl o'sha varaqdan ochiladi (audio — matni);
///   `q` — qidiruv, `type` va `date…` — olib tashlanadigan AI kapsulalari (papka ichidagi hamma fayllar bo'yicha).
class WorkspaceScreen extends ConsumerStatefulWidget {
  const WorkspaceScreen({
    super.key,
    this.folderId = '',
    this.caseId = '',
    this.parents = const [],
    this.fileId = '',
    this.link = const {},
  });

  /// Ochiladigan papka ('' — eng yuqori daraja).
  final String folderId;

  /// Ish ('' — hamma fayllar).
  final String caseId;

  /// Ichki: ostidagi "Fayllar" sahifalarining papkalari (papkaga kirilganda
  /// beriladi) — joylashuvdagi bo'lak bosilsa, o'sha sahifaga qaytiladi.
  final List<String> parents;

  /// Havoladagi fayl (`?file=`, agent): topilib, yoritiladi.
  final String fileId;

  /// Havolaning qolgan parametrlari ([WsLink]).
  final Map<String, String> link;

  @override
  ConsumerState<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends ConsumerState<WorkspaceScreen>
    with FocusHighlight<WorkspaceScreen>, AgentScreenReporting<WorkspaceScreen> {
  late String _folder = widget.folderId;
  WsFilter _filter = WsFilter.all;
  final _search = TextEditingController();
  String _query = '';

  /// Agent havolasi va u qo'ygan filtrlar (faqat sahifa ochiq turganda).
  WsLink _link = const WsLink();
  String _type = '';
  LinkDays? _days;

  /// Havoladan kutilayotgan ishlar: mijoz papkasini ochish va faylni yoritish.
  String _wantClient = '';
  String _wantFile = '';
  String _wantFolder = '';
  bool _resolving = false;
  bool _resolveQueued = false;

  /// Oxirgi yoritilgan fayl (agentga "tanlangan").
  String _selectedFile = '';

  /// Yuklanayotgan (ochilayotgan) fayllar — kartada aylana.
  final _opening = <String>{};

  /// Tanlangan fayllar (bo'sh emas — tanlash rejimi).
  final _selected = <String>{};

  /// Yuklangach matnga o'girishni taklif qilinadigan yozuvlar.
  List<WorkspaceFile> _offer = const [];

  /// Umumiy so'rovchi (sahifa yopilganda kuzatuvdan chiqiladi).
  WsSttController? _stt;

  /// Mijoz papkalari shu sahifada tekshirildi (faqat ildizda, bir marta).
  bool _foldersAsked = false;

  String get _caseId => widget.caseId;
  bool get _selecting => _selected.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _applyLink(WsLink.of(widget.link, file: widget.fileId));
  }

  @override
  void didUpdateWidget(WorkspaceScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = WsLink.of(widget.link, file: widget.fileId);
    // Shu sahifa yangi havola bilan qayta qurildi (agent boshqa papkani so'radi) — papka ham almashadi.
    final folderChanged = widget.folderId != oldWidget.folderId;
    if (next != _link || folderChanged) {
      setState(() {
        if (folderChanged) _folder = widget.folderId;
        _applyLink(next);
      });
    }
  }

  @override
  String get agentScreen => 'files';

  @override
  AgentScreenReport agentReport() => AgentScreenReport(
    screen: agentScreen,
    selectedType: _selectedFile.isNotEmpty ? 'file' : (_folder.isNotEmpty ? 'folder' : ''),
    selectedId: _selectedFile.isNotEmpty ? _selectedFile : _folder,
    filters: {
      if (_query.trim().isNotEmpty) 'q': _query.trim(),
      if (_type.isNotEmpty) 'type': _type,
      ...?_days?.report,
      if (_filter != WsFilter.all) 'view': _filter.name,
    },
  );

  /// Havola ko'rinishni belgilaydi: qidiruv, tur va sana filtrlari almashadi; mijoz papkasi va fayl — daraxt
  /// o'qilgach ([_resolve]).
  void _applyLink(WsLink k) {
    _link = k;
    _type = k.type;
    _days = k.days;
    _search.text = k.query;
    _query = k.query;
    if (k.query.isNotEmpty || k.type.isNotEmpty || k.days != null) _filter = WsFilter.all;
    _wantClient = widget.folderId.isEmpty ? k.client : '';
    _wantFile = k.file;
    _wantFolder = widget.folderId.isNotEmpty && k.file.isEmpty && k.client.isEmpty ? widget.folderId : '';
    _selectedFile = '';
    reportToAgent();
  }

  /// Daraxt o'qilgach — keyingi kadrda (bir kadrda bir marta).
  void _queueResolve() {
    if (_resolveQueued || _resolving) return;
    _resolveQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveQueued = false;
      if (mounted) unawaited(_resolve());
    });
  }

  /// Havoladagi mijoz papkasini ochadi va faylni yoritadi; agent kutayotgan bo'lsa — natijani aytadi
  /// ([AgentFocusHub]). Fayl ko'rinmasa — o'z papkasi ochiladi va uni yashirgan filtrlar olinadi.
  Future<void> _resolve() async {
    if (_resolving || !mounted) return;
    final async = ref.read(workspaceProvider(_caseId));
    final tree = async.value;
    final hub = ref.read(agentFocusHubProvider);
    if (tree == null) {
      if (async.hasError && !async.isLoading) {
        if (_wantClient.isNotEmpty) hub.report(clientFolderKey(_wantClient), found: false);
        if (_wantFile.isNotEmpty) hub.report(_wantFile, found: false);
        if (_wantFolder.isNotEmpty) hub.report(_wantFolder, found: false);
        _wantClient = '';
        _wantFile = '';
        _wantFolder = '';
      }
      return;
    }
    _resolving = true;
    try {
      final ix = WorkspaceIndex(tree);
      final client = _wantClient;
      if (client.isNotEmpty) {
        _wantClient = '';
        final folder = _clientFolderOf(ix, client);
        if (folder != null && folder != _folder) setState(() => _folder = folder);
        if (_wantFile.isEmpty) {
          if (folder != null) await _settle();
          if (!mounted) return;
          hub.report(clientFolderKey(client), found: folder != null);
          reportToAgent();
        }
      }
      final wantFolder = _wantFolder;
      if (wantFolder.isNotEmpty && _wantFile.isEmpty) {
        _wantFolder = '';
        final ok = ix.folders.containsKey(wantFolder);
        if (ok) await _settle();
        if (!mounted) return;
        hub.report(wantFolder, found: ok);
        reportToAgent();
      }
      final id = _wantFile;
      if (id.isEmpty) return;
      _wantFile = '';
      WorkspaceFile? file;
      for (final f in tree.files) {
        if (f.id == id) file = f;
      }
      if (file == null) {
        hub.report(id, found: false);
        return;
      }
      final shown = _itemsOf(ix, ix.hasFolder(_folder) ? _folder : '').any((i) => i.file?.id == id);
      if (!shown) {
        // Ko'rinmaydi: o'z papkasi ochiladi, yashirgan filtr va qidiruv olinadi.
        _search.clear();
        setState(() {
          _folder = ix.parentOf(WsItem.file(file!));
          _filter = WsFilter.all;
          _query = '';
          _type = '';
          _days = null;
        });
        await _settle();
        if (!mounted) return;
      }
      final ok = await focusRow('file', id);
      if (!mounted) return;
      _selectedFile = ok ? id : '';
      hub.report(id, found: ok);
      reportToAgent();
      // Fayl ichidagi joy (MD §H.5): yoritish ko'rinsin, keyin fayl o'sha varaqdan ochiladi.
      if (ok && _link.opensFile && _link.file == id) {
        await Future<void>.delayed(const Duration(milliseconds: 650));
        if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
        if (file.transcribable || file.isCallRecording) {
          await _openTranscript(file);
        } else {
          await _openFile(file, page: _link.page);
        }
      }
    } finally {
      _resolving = false;
    }
  }

  /// Ro'yxat almashishi tugaguncha (eski ro'yxat so'nib ketsin).
  Future<void> _settle() async {
    if (reduceMotionOf(context)) return;
    await Future<void>.delayed(const Duration(milliseconds: 340));
  }

  /// Mijozning papkasi: server bog'lagan (`client_user_id`) yoki shu telefonda yaratilgan; yo'q — null.
  String? _clientFolderOf(WorkspaceIndex index, String client) {
    for (final f in index.folders.values) {
      if (f.clientId == client) return f.id;
    }
    final known = ref.read(clientFoldersProvider).folders[client];
    if (known != null && index.folders.containsKey(known)) return known;
    return null;
  }

  /// Mijoz papkasi ochilgani haqidagi xabar kaliti (agent ijrochisi bilan bir xil).
  static String clientFolderKey(String clientId) => 'client:$clientId';

  /// Ko'rinadigan ro'yxat: odatdagi ko'rinish yoki agent qo'ygan tur/sana filtri bilan papka ichidagi hamma fayllar.
  List<WsItem> _itemsOf(WorkspaceIndex ix, String folder) {
    if (_type.isEmpty && _days == null) return ix.view(folder, _filter, _query);
    final base = switch (_filter) {
      WsFilter.all => _query.trim().isEmpty ? ix.filesUnder(folder) : ix.search(folder, _query),
      _ => ix.view(folder, _filter, _query),
    };
    final days = _days;
    return [
      for (final i in base)
        if (i.file case final f?
            when (_type.isEmpty || wsFileTypeOf(f) == _type) && (days == null || days.contains(f.createdAt)))
          i,
    ];
  }

  void _removeAgentFilter(String id) {
    setState(() {
      if (id == 'type') _type = '';
      if (id == 'date') _days = null;
    });
    reportToAgent();
  }

  /// "Fayllarim" ildizi ochildi: yangi mijozlarga «Mijozlar» ichida papka
  /// (fonda, jim; daraxt shu sahifadan beriladi — qayta so'ralmaydi).
  void _syncClientFolders(WorkspaceTree tree) {
    if (_foldersAsked || _caseId.isNotEmpty || widget.folderId.isNotEmpty || widget.parents.isNotEmpty) return;
    _foldersAsked = true;
    final refs = [for (final f in tree.folders) (id: f.id, name: f.name, parentId: f.parentId, clientId: f.clientId)];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(clientFoldersProvider.notifier).sync(folders: refs));
    });
  }

  /// «Mijozlar» papkasi: eng yuqori darajada, nomi «Mijozlar» yoki xotiradagi.
  bool _isClientsRoot(WorkspaceIndex index, WorkspaceFolder f, ClientFoldersState known) =>
      index.parentOf(WsItem.folder(f)).isEmpty && (f.id == known.rootId || ClientFolderNames.isRoot(f.name));

  /// Ochiq papka mijoz papkasi bo'lsa — mijozning "Mijozlarim" id'si (telefondagi bog'lanish, bo'lmasa server
  /// bog'lagan `client_id`); aks holda null.
  String? _chatClientOf(WorkspaceIndex index, String folder, ClientFoldersState known) {
    if (folder.isEmpty) return null;
    for (final e in known.folders.entries) {
      if (e.value == folder && e.key.isNotEmpty) return e.key;
    }
    final f = index.folders[folder];
    if (f == null || f.clientId.isEmpty) return null;
    return f.clientId;
  }

  /// Mijoz papkasi: server bog'lagan, shu sessiyada topilgan yoki «Mijozlar» ichida.
  bool _isClientFolder(WorkspaceIndex index, WorkspaceFolder f, ClientFoldersState known) {
    if (f.clientId.isNotEmpty || known.folders.containsValue(f.id)) return true;
    final parent = index.folders[index.parentOf(WsItem.folder(f))];
    return parent != null && _isClientsRoot(index, parent, known);
  }

  @override
  void dispose() {
    disposeFocus();
    _stt?.unwatch(this);
    _search.dispose();
    super.dispose();
  }

  static String _typeLabel(AppLocalizations l, String type) => switch (type) {
    'pdf' => l.agentFileTypePdf,
    'doc' => l.agentFileTypeDoc,
    'sheet' => l.agentFileTypeSheet,
    'image' => l.agentFileTypeImage,
    'audio' => l.agentFileTypeAudio,
    'video' => l.agentFileTypeVideo,
    'archive' => l.agentFileTypeArchive,
    _ => l.agentFileTypeOther,
  };

  WorkspaceController get _ctrl => ref.read(workspaceProvider(_caseId).notifier);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(workspaceProvider(_caseId));
    // Oldindan o'qiladi: "Yuklash" oynasi kutib qolmasin.
    ref.watch(workspacePolicyProvider);
    ref.watch(workspaceScannerProvider);
    final queue = ref.watch(uploadQueueProvider(_caseId));
    ref.listen(uploadQueueProvider(_caseId), _onQueue);
    final stt = ref.watch(wsSttProvider);
    final allowed = ref.watch(wsSttAllowedProvider);
    // Yangi mijoz papkasi yaratildi — daraxt jim yangilanadi.
    ref.listen(clientFoldersProvider.select((s) => s.revision), (prev, next) {
      if (prev != null && prev != next) unawaited(_quietRefresh());
    });
    final tree = async.value;
    if (tree != null) _syncClientFolders(tree);
    var title = WsLabels.root(l, _caseId);
    Widget body;
    WorkspaceIndex? index;
    var folder = '';
    var items = const <WsItem>[];
    if (tree == null && async.hasError) {
      body = _error(l, async.error);
    } else if (tree == null) {
      body = const WsSkeleton();
    } else {
      final ix = index = WorkspaceIndex(tree);
      folder = ix.hasFolder(_folder) ? _folder : '';
      if (folder.isNotEmpty) title = ix.folders[folder]!.name;
      items = _itemsOf(ix, folder);
      _dropGone(ix);
      body = KeyedSubtree(
        key: focusRoot,
        child: RefreshIndicator.adaptive(
          onRefresh: _refresh,
          child: _list(context, ix, folder, queue, items, stt, allowed),
        ),
      );
    }
    if (_wantClient.isNotEmpty || _wantFile.isNotEmpty || _wantFolder.isNotEmpty) _queueResolve();
    _watchVisible(items, allowed);
    final selecting = _selecting && index != null;
    return PopScope(
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selecting) setState(_selected.clear);
      },
      child: Scaffold(
        appBar: selecting
            ? _selectBar(l, items, stt)
            : AppBar(
                centerTitle: false,
                title: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(title, maxLines: 1),
                ),
                actions: const [HelpAction()],
              ),
        body: body,
        bottomNavigationBar: index == null
            ? null
            : selecting
            ? WsSelectBar(
                key: const ValueKey('ws-select-bar'),
                limitedUntil: stt.limitedUntil,
                onLimitOver: () => ref.read(wsSttProvider.notifier).clearLimitIfPast(),
                onMove: () => unawaited(_moveItems(index!, [for (final f in _selectedFiles(index)) WsItem.file(f)])),
                showConvert: _selectedFiles(index).every((f) => _convertible(f, stt, allowed)),
                onConvert: () => unawaited(_convert(_selectedFiles(index!))),
              )
            : ref.watch(shareOutboxProvider) != null
            // Fayl yo'lda (skan yoki boshqa ilovadan): papkaga kirib — "Shu yerga yuklash".
            ? ShareOutboxBar(
                hint: l.shareFolderBar,
                actionLabel: l.shareUploadHere,
                onAction: (out) => _uploadOutbox(out, folder),
              )
            : WsBottomBar(
                onNewFolder: () => unawaited(_newFolder(index!, folder)),
                onUpload: () => unawaited(_upload(folder)),
              ),
      ),
    );
  }

  /// Tanlash rejimidagi sarlavha: "×" (bekor), "N ta tanlandi", "Hammasini tanlash".
  PreferredSizeWidget _selectBar(AppLocalizations l, List<WsItem> items, WsSttState stt) => AppBar(
    key: const ValueKey('ws-select-appbar'),
    centerTitle: false,
    leading: IconButton(
      tooltip: l.workspaceSttSelectCancel,
      onPressed: () => setState(_selected.clear),
      icon: const Icon(AppIcons.close),
    ),
    title: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(l.workspaceSttSelected(_selected.length), maxLines: 1),
    ),
    actions: [
      IconButton(
        key: const ValueKey('ws-select-all'),
        tooltip: l.workspaceSttSelectAll,
        onPressed: () => _selectAll(items, stt),
        icon: const Icon(AppIcons.checks),
      ),
    ],
  );

  /// Ko'rinib turgan fayllar umumiy so'rovchiga beriladi (sahifa ustida boshqa
  /// sahifa yoki oyna bo'lsa — kuzatilmaydi).
  void _watchVisible(List<WsItem> items, bool allowed) {
    final stt = ref.read(wsSttProvider.notifier);
    _stt = stt;
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    if (!allowed || !current) {
      stt.unwatch(this);
      return;
    }
    stt.watch(this, {
      for (final item in items)
        if (item.file case final f? when f.transcribable) f.id: f.transcript,
    });
  }

  /// O'chirilgan yoki boshqa joyga ketgan fayllar tanlovdan chiqadi.
  void _dropGone(WorkspaceIndex index) {
    if (_selected.isEmpty) return;
    final ids = {for (final f in index.tree.files) f.id};
    _selected.removeWhere((id) => !ids.contains(id));
  }

  /// Matnga o'girsa bo'ladigan fayl: tasdiqlangan hisob, audio yoki video, "Audio emas" emas.
  bool _convertible(WorkspaceFile f, WsSttState stt, bool allowed) =>
      allowed && f.transcribable && !stt.notAudio.contains(f.id);

  /// Tanlash rejimida bosish: fayl — tanlanadi (2026-11-28 dan har qanday fayl — ko'chirish uchun); papka —
  /// bosilmaydi (xira).
  VoidCallback? _selectTap(WsItem item, WsSttState stt, bool allowed) {
    final f = item.file;
    if (f == null) return null;
    return () => _toggle(f);
  }

  List<WorkspaceFile> _selectedFiles(WorkspaceIndex index) => [
    for (final f in index.tree.files)
      if (_selected.contains(f.id)) f,
  ];

  void _toggle(WorkspaceFile f) {
    if (_selected.contains(f.id)) {
      setState(() => _selected.remove(f.id));
      return;
    }
    if (_selected.length >= WsSttController.maxBatch) {
      showSnack(context, AppLocalizations.of(context).workspaceSttSelectLimit(WsSttController.maxBatch));
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    setState(() => _selected.add(f.id));
  }

  void _selectAll(List<WsItem> items, WsSttState stt) {
    var over = false;
    setState(() {
      for (final item in items) {
        final f = item.file;
        if (f == null || _selected.contains(f.id)) continue;
        if (_selected.length >= WsSttController.maxBatch) {
          over = true;
          break;
        }
        _selected.add(f.id);
      }
    });
    if (over) showSnack(context, AppLocalizations.of(context).workspaceSttSelectLimit(WsSttController.maxBatch));
  }

  /// Bosib turish: fayl — tanlash rejimi (pastda «Ko'chirish», audio/videoda «Matnga o'girish» ham); papka —
  /// amallar oynasi.
  void _longPress(WorkspaceIndex index, WsItem item, WsSttState stt, bool allowed) {
    final f = item.file;
    if (f != null) {
      _toggle(f);
      return;
    }
    unawaited(_menu(index, item));
  }

  /// Faylning matn holati qatori (null — ko'rsatiladigan narsa yo'q).
  Widget? _sttFooter(WorkspaceFile f, WsSttState stt, bool allowed) {
    if (!allowed || !f.transcribable) return null;
    final notAudio = stt.notAudio.contains(f.id);
    final status = stt.statusOf(f);
    if (!WsSttBadge.shows(status, notAudio: notAudio)) return null;
    return WsSttBadge(
      status: status,
      errorCode: stt.of(f)?.errorCode ?? '',
      notAudio: notAudio,
      interactive: !_selecting,
      onOpen: () => unawaited(_openTranscript(f)),
      onRetry: () => unawaited(_retryStt(f)),
    );
  }

  Future<void> _openTranscript(WorkspaceFile f) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => WorkspaceTranscriptScreen(fileId: f.id, file: f),
    ),
  );

  /// "Matnga o'girish" oynasi; natija — qisqa xabar. Yuborilsa tanlov va taklif yopiladi.
  Future<void> _convert(List<WorkspaceFile> files) async {
    if (files.isEmpty) return;
    final r = await showWsSttSheet(context, files: files);
    if (r == null || !mounted) return;
    final e = r.error;
    if (e == null) {
      setState(() {
        _selected.clear();
        _offer = const [];
      });
    } else if (e is ApiError && e.status == 404) {
      // Fayl boshqa joyda o'chirilgan — ro'yxat yangilanadi.
      unawaited(_quietRefresh());
    }
    _report(r);
  }

  Future<void> _retryStt(WorkspaceFile f) async {
    final r = await ref.read(wsSttProvider.notifier).retry(f);
    if (mounted) _report(r);
  }

  /// So'rov natijasi haqida qisqa xabar.
  void _report(WsSttOutcome r) {
    final l = AppLocalizations.of(context);
    final e = r.error;
    final until = r.limitedUntil;
    final parts = <String>[];
    if (until != null) {
      final left = until.difference(DateTime.now());
      parts.add('${l.workspaceSttRateText} ${l.workspaceSttRateWait(WsSttText.stamp(left.inMilliseconds / 1000))}');
    } else if (e != null) {
      final text = WsSttText.requestError(l, e) ?? errorText(context, e);
      if (text.isNotEmpty) parts.add(text);
    } else if (r.queued > 0) {
      parts.add(l.workspaceSttSent(r.queued));
    } else if (r.ready > 0) {
      parts.add(l.workspaceSttAlreadyReady);
    }
    if (r.notAudio > 0) parts.add(l.workspaceSttSkipped(r.notAudio));
    if (parts.isNotEmpty) showSnack(context, parts.join(' '));
  }

  Future<void> _quietRefresh() async {
    try {
      await _ctrl.refresh();
    } catch (_) {}
  }

  Widget _error(AppLocalizations l, Object? error) {
    if (error is ApiError && error.isForbidden) {
      return EmptyView(icon: AppIcons.duoLock, title: l.workspaceForbiddenTitle, message: l.workspaceForbiddenText);
    }
    return ErrorView(error: error, onRetry: () => ref.invalidate(workspaceProvider(_caseId)));
  }

  Widget _list(
    BuildContext context,
    WorkspaceIndex index,
    String folder,
    UploadQueueState queue,
    List<WsItem> items,
    WsSttState stt,
    bool allowed,
  ) {
    final l = AppLocalizations.of(context);
    final selecting = _selecting;
    final offer = [
      for (final f in _offer)
        if (stt.statusOf(f) == WsSttStatus.notRequested && !stt.notAudio.contains(f.id)) f,
    ];
    final searching = _query.trim().isNotEmpty;
    final agentFiltered = _type.isNotEmpty || _days != null;
    final showPath = folder.isNotEmpty && _filter == WsFilter.all && !searching;
    final located = _filter != WsFilter.all || searching || agentFiltered;
    final policy = ref.watch(workspacePolicyProvider).value ?? WorkspacePolicy.defaults;
    final known = ref.watch(clientFoldersProvider);
    // «Mijozlar» — eng yuqori darajada papkalarning birinchisi (skanerlardan keyin).
    final pinned = folder.isEmpty && _filter == WsFilter.all && !searching
        ? [
            for (final i in items)
              if (i.folder case final f? when _isClientsRoot(index, f, known)) i,
          ]
        : const <WsItem>[];
    final shown = pinned.isEmpty ? items : [...pinned, ...items.where((i) => !pinned.contains(i))];
    const side = EdgeInsets.symmetric(horizontal: 16);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      children: [
        Padding(
          padding: side,
          child: AgentTarget(
            id: 'advocate.files.search.input',
            child: WsSearchField(
              controller: _search,
              onChanged: (v) {
                setState(() => _query = v);
                reportToAgent();
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Doim bitta qator; sig'masa ekran chetigacha suriladi.
        CapsuleFilterBar<WsFilter>(
          padding: side,
          value: _filter,
          onChanged: (f) {
            setState(() => _filter = f);
            reportToAgent();
          },
          items: [
            CapsuleFilter(value: WsFilter.all, label: l.commonAll),
            CapsuleFilter(value: WsFilter.recent, label: l.workspaceFilterRecent),
            CapsuleFilter(value: WsFilter.starred, label: l.workspaceFilterStarred),
          ],
        ),
        // Agent qo'ygan filtrlar: "✦ PDF ×", "✦ Shu hafta ×".
        AgentFilterRow(
          padding: side,
          chips: [
            if (_type.isNotEmpty) AgentFilterChipData(id: 'type', label: _typeLabel(l, _type)),
            if (_days case final d?) AgentFilterChipData(id: 'date', label: d.label(l)),
          ],
          onRemove: _removeAgentFilter,
        ),
        if (showPath) ...[
          const SizedBox(height: 2),
          WsPathBar(
            crumbs: [
              (id: '', name: WsLabels.root(l, _caseId)),
              for (final f in index.pathTo(folder))
                if (f.id != folder) (id: f.id, name: f.name),
            ],
            onTap: _goTo,
          ),
        ] else
          const SizedBox(height: 12),
        Padding(
          padding: side,
          child: WsStorageLine(quota: index.tree.quota),
        ),
        if (queue.running || queue.failedTasks.isNotEmpty) ...[
          const SizedBox(height: 14),
          Padding(
            padding: side,
            child: WsUploadCard(
              state: queue,
              policy: policy,
              onStop: () => ref.read(uploadQueueProvider(_caseId).notifier).stop(),
              onRetry: () => ref.read(uploadQueueProvider(_caseId).notifier).retry(),
              onDismiss: () => ref.read(uploadQueueProvider(_caseId).notifier).dismiss(),
            ),
          ),
        ],
        if (allowed && offer.isNotEmpty && !selecting) ...[
          const SizedBox(key: ValueKey('ws-stt-offer-gap'), height: 14),
          Padding(
            key: const ValueKey('ws-stt-offer-pad'),
            padding: side,
            child: WsSttOffer(
              key: const ValueKey('ws-stt-offer'),
              count: offer.length,
              onConvert: () => unawaited(_convert(offer)),
              onClose: () => setState(() => _offer = const []),
            ),
          ),
        ],
        const SizedBox(height: 14),
        // Telefondagi skanerlar (2026-11-23): eng yuqori darajada, hamma fayllar ko'rinishida — papka kabi.
        // Tanlash rejimida — boshqa papkalar kabi xira va bosilmaydi.
        if (folder.isEmpty && _caseId.isEmpty && _filter == WsFilter.all && !searching)
          Padding(
            key: const ValueKey('ws-scans-pad'),
            padding: side.copyWith(bottom: 10),
            child: Opacity(
              opacity: selecting ? 0.45 : 1,
              child: IgnorePointer(
                ignoring: selecting,
                child: WsScansTile(
                  key: const ValueKey('ws-scans'),
                  count: ref.watch(localScansProvider).value?.length,
                  onOpen: () => openRoute(context, Routes.scans),
                ),
              ),
            ),
          ),
        // Mijoz papkasi (2026-11-26): tepada "Chatdagi fayllar" — mijoz bilan chatlardagi hujjat, rasm va ovozli
        // xabarlar (matni bilan); fayllar nusxalanmaydi, chatdan o'qiladi.
        if (_chatClientOf(index, folder, known) case final clientId?
            when _filter == WsFilter.all && !searching && !selecting)
          Padding(
            key: const ValueKey('ws-chat-files-pad'),
            padding: side.copyWith(bottom: 10),
            child: WsChatFilesTile(
              key: const ValueKey('ws-chat-files'),
              clientId: clientId,
              onOpen: () =>
                  WsChatFilesScreen.open(context, clientId: clientId, title: index.folders[folder]?.name ?? ''),
            ),
          ),
        // Filtr, qidiruv yoki papka almashganda ro'yxat silliq almashadi (so'nish + kichik siljish).
        FilterSwitcher(
          filterKey: (_filter, searching, folder, _type, _days),
          child: items.isEmpty
              ? Padding(padding: side, child: _empty(l, index, folder))
              // iPhone "Fayllar"idek to'r (2026-11-26, egasi): qatorda 3 ta (katta matnda — 2 ta).
              : _grid(context, [
                  for (final item in shown)
                    KeyedSubtree(
                      key: ValueKey('pad-${item.key}'),
                      child: KeyedSubtree(
                        key: FocusHighlight.focusKey(item.isFolder ? 'folder' : 'file', item.id),
                        child: FocusGlow(
                          lit: isLit(item.id),
                          radius: 16,
                          child: _cell(l, index, item, known, located, selecting, stt, allowed),
                        ),
                      ),
                    ),
                ]),
        ),
      ],
    );
  }

  /// Katakchalar to'ri: [cells] qatorma-qator (bir xil enli ustunlar, chap chetdan).
  Widget _grid(BuildContext context, List<Widget> cells) {
    // Katta matn yoki juda tor ekran (katak 96 pt dan tor) — 2 ustun.
    final width = MediaQuery.sizeOf(context).width - 32;
    final narrow = (width - 24) / 3 < 96;
    final columns = MediaQuery.textScalerOf(context).scale(1) > 1.3 || narrow ? 2 : 3;
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += columns) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) const SizedBox(width: 12),
                Expanded(child: i + c < cells.length ? cells[i + c] : const SizedBox.shrink()),
              ],
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
    );
  }

  Widget _cell(
    AppLocalizations l,
    WorkspaceIndex index,
    WsItem item,
    ClientFoldersState known,
    bool located,
    bool selecting,
    WsSttState stt,
    bool allowed,
  ) {
    final folder = item.folder;
    final root = folder != null && _isClientsRoot(index, folder, known);
    final client = folder != null && !root && _isClientFolder(index, folder, known);
    // Fayl va o'z papkalari — bosib turib kompyuterdagidek sudraladi (2026-11-28, egasi: "sichqoncha bilan olib
    // sudrab yurgandek; papka ustiga qo'yib yuborsa — o'sha papkaga tushsin"); joyidan qimirlamay qo'yib yuborilsa —
    // avvalgidek (fayl — tanlash, papka — amallar). Tizim papkalari («Mijozlar» va mijoz papkalari) sudralmaydi.
    final draggable = !selecting && (item.file != null || (folder != null && !root && !client));
    Widget cell(bool hover) => WsGridCell(
      key: ValueKey(item.key),
      item: item,
      badge: root ? AppIcons.group : (client ? AppIcons.person : null),
      tag: root ? l.workspaceClientsRootTag : (client ? l.workspaceClientFolderTag : ''),
      // «Mijozlar» — tizim yaratgan nom: tanlangan yozuvda (kirill, yangi lotin).
      title: root ? serverText(context, folder.name) : null,
      childCount: item.isFolder ? index.childCount(item.id) : 0,
      location: located ? WsLabels.location(l, _caseId, index.pathTo(index.parentOf(item))) : '',
      opening: _opening.contains(item.id),
      selecting: selecting,
      selected: _selected.contains(item.id) && !item.isFolder,
      onOpen: selecting ? _selectTap(item, stt, allowed) : () => unawaited(_open(item)),
      onLongPress: selecting || draggable ? null : () => _longPress(index, item, stt, allowed),
      onMenu: () => unawaited(_menu(index, item)),
      footer: item.file == null ? null : _sttFooter(item.file!, stt, allowed),
      dropHover: hover,
    );
    Widget drag(Widget child) => _WsDraggable(
      key: ValueKey('ws-drag-${item.key}'),
      item: item,
      onPress: () => _longPress(index, item, stt, allowed),
      // Barmoq ostida katakning o'zi ko'tarilib yuradi (alohida nusxa, bosilmaydi).
      feedback: cell(false),
      child: child,
    );
    if (folder != null && !selecting) {
      // Papka — tashlash joyi (fayl ham, boshqa papka ham); o'z papkalari o'zi ham sudraladi.
      final target = DragTarget<WsItem>(
        key: ValueKey('ws-drop-${item.key}'),
        onWillAcceptWithDetails: (d) => _canDrop(index, d.data, folder.id),
        onAcceptWithDetails: (d) {
          unawaited(HapticFeedback.mediumImpact());
          unawaited(_dropInto(index, d.data, item));
        },
        builder: (context, candidates, _) => cell(candidates.isNotEmpty),
      );
      return draggable ? drag(target) : target;
    }
    return draggable ? drag(cell(false)) : cell(false);
  }

  /// Bo'sh holat — glifli karta; filtr yoki qidiruvda — qaytish amali bilan.
  Widget _empty(AppLocalizations l, WorkspaceIndex index, String folder) {
    final q = _query.trim();
    void showAll() {
      _search.clear();
      setState(() {
        _filter = WsFilter.all;
        _query = '';
      });
    }

    if (_type.isNotEmpty || _days != null) {
      return WsEmptyCard(
        key: const ValueKey('ws-empty-agent'),
        icon: AppIcons.duoSearch,
        title: l.agentFilterEmpty,
        text: l.agentFilterEmptyText,
        actionLabel: l.workspaceEmptyShowAll,
        onAction: () {
          _search.clear();
          setState(() {
            _filter = WsFilter.all;
            _query = '';
            _type = '';
            _days = null;
          });
          reportToAgent();
        },
      );
    }
    if (q.isNotEmpty) {
      return WsEmptyCard(
        key: const ValueKey('ws-empty-search'),
        icon: AppIcons.duoSearch,
        title: l.workspaceSearchEmpty(q),
        text: l.workspaceSearchEmptyText,
        actionLabel: l.workspaceSearchClear,
        onAction: showAll,
      );
    }
    return switch (_filter) {
      WsFilter.recent => WsEmptyCard(
        key: const ValueKey('ws-empty-recent'),
        icon: AppIcons.duoClock,
        title: l.workspaceRecentEmpty,
        text: l.workspaceRecentEmptyText,
        actionLabel: l.workspaceEmptyShowAll,
        onAction: showAll,
      ),
      WsFilter.starred => WsEmptyCard(
        key: const ValueKey('ws-empty-starred'),
        icon: AppIcons.duoStar,
        title: l.workspaceStarredEmpty,
        text: l.workspaceStarredEmptyText,
        actionLabel: l.workspaceEmptyShowAll,
        onAction: showAll,
      ),
      WsFilter.all =>
        folder.isEmpty
            ? WsEmptyCard(
                key: const ValueKey('ws-empty-root'),
                icon: AppIcons.duoFolder,
                title: l.workspaceEmptyRoot,
                text: l.workspaceEmptyRootText,
              )
            : WsEmptyCard(
                key: const ValueKey('ws-empty-folder'),
                icon: AppIcons.duoFolder,
                title: l.workspaceEmptyFolder,
                text: l.workspaceEmptyFolderText,
              ),
    };
  }

  Future<void> _refresh() async {
    try {
      await _ctrl.refresh();
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  void _onQueue(UploadQueueState? prev, UploadQueueState next) {
    if (prev == null || !prev.running || next.running) return;
    // Faqat ustdagi sahifa xabar beradi (papka sahifalari ustma-ust bo'lishi mumkin).
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    // Yuklangan yozuvlarni matnga o'girish taklifi (tasdiqlangan hisobda).
    final audio = [
      for (final f in next.uploadedFiles)
        if (f.transcribable && f.transcript == null) f,
    ];
    if (audio.isNotEmpty && ref.read(wsSttAllowedProvider)) {
      setState(() => _offer = [..._offer.where((o) => !audio.any((a) => a.id == o.id)), ...audio]);
    }
    if (next.allDone && next.uploadedInRun > 0) {
      showSnack(context, AppLocalizations.of(context).workspaceUploaded(next.uploadedInRun));
      ref.read(uploadQueueProvider(_caseId).notifier).dismiss();
    }
  }

  /// Joylashuvdagi bo'lak: ostidagi sahifa bo'lsa — unga qaytiladi, aks holda shu sahifada.
  void _goTo(String id) {
    if (id == _folder) return;
    final at = widget.parents.lastIndexOf(id);
    if (at >= 0) {
      final pops = widget.parents.length - at;
      var n = 0;
      Navigator.of(context).popUntil((_) => n++ >= pops);
      return;
    }
    setState(() => _folder = id);
  }

  Future<void> _open(WsItem item) async {
    final folder = item.folder;
    if (folder != null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => WorkspaceScreen(folderId: folder.id, caseId: _caseId, parents: [...widget.parents, _folder]),
        ),
      );
      return;
    }
    await _openFile(item.file!);
  }

  Future<void> _openFile(WorkspaceFile f, {int page = 0}) async {
    if (_opening.contains(f.id)) return;
    setState(() => _opening.add(f.id));
    String? msg;
    try {
      msg = await WsFileOpener.open(context, ref.read(workspaceRepositoryProvider), f, page: page);
    } finally {
      if (mounted) setState(() => _opening.remove(f.id));
    }
    if (mounted && msg != null && msg.isNotEmpty) showSnack(context, msg);
  }

  Future<void> _share(WorkspaceFile f) async {
    if (_opening.contains(f.id)) return;
    setState(() => _opening.add(f.id));
    String? msg;
    try {
      msg = await WsFileOpener.share(context, ref.read(workspaceRepositoryProvider), f);
    } finally {
      if (mounted) setState(() => _opening.remove(f.id));
    }
    if (mounted && msg != null && msg.isNotEmpty) showSnack(context, msg);
  }

  Future<void> _menu(WorkspaceIndex index, WsItem item) async {
    final l = AppLocalizations.of(context);
    final file = item.file;
    final stt = ref.read(wsSttProvider);
    final canStt =
        file != null && ref.read(wsSttAllowedProvider) && file.transcribable && !stt.notAudio.contains(file.id);
    final sttStatus = file == null ? WsSttStatus.notRequested : stt.statusOf(file);
    final act = await showSelectSheet<_Act>(
      context,
      title: WorkspaceNames.breakable(item.name),
      options: [
        if (file != null) ...[
          SelectOption(value: _Act.open, label: l.commonOpen, icon: AppIcons.visibility),
          if (canStt && (sttStatus == WsSttStatus.notRequested || sttStatus == WsSttStatus.failed))
            SelectOption(value: _Act.convert, label: l.workspaceSttConvert, icon: AppIcons.chatText),
          if (canStt && (sttStatus.active || sttStatus == WsSttStatus.ready))
            SelectOption(value: _Act.transcript, label: l.workspaceSttMenuView, icon: AppIcons.chatText),
          SelectOption(value: _Act.share, label: l.workspaceMenuShare, icon: AppIcons.share),
          SelectOption(value: _Act.comments, label: l.workspaceMenuComments, icon: AppIcons.chatText),
          SelectOption(value: _Act.versions, label: l.workspaceMenuVersions, icon: AppIcons.history),
        ],
        SelectOption(value: _Act.rename, label: l.workspaceMenuRename, icon: AppIcons.edit),
        SelectOption(
          value: _Act.star,
          label: item.starred ? l.workspaceMenuUnstar : l.workspaceMenuStar,
          icon: item.starred ? AppIcons.starFill : AppIcons.star,
        ),
        SelectOption(value: _Act.move, label: l.workspaceMenuMove, icon: AppIcons.folder),
        SelectOption(value: _Act.delete, label: l.commonDelete, icon: AppIcons.delete, destructive: true),
      ],
    );
    if (act == null || !mounted) return;
    switch (act) {
      case _Act.open:
        await _openFile(file!);
      case _Act.convert:
        await _convert([file!]);
      case _Act.transcript:
        await _openTranscript(file!);
      case _Act.share:
        await _share(file!);
      case _Act.comments:
        await _details(file!, WsFileFocus.comments);
      case _Act.versions:
        await _details(file!, WsFileFocus.versions);
      case _Act.rename:
        await _rename(item);
      case _Act.star:
        await _star(item);
      case _Act.move:
        await _move(index, item);
      case _Act.delete:
        await _delete(index, item);
    }
  }

  Future<void> _details(WorkspaceFile f, WsFileFocus focus) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => WorkspaceFileScreen(fileId: f.id, caseId: _caseId, focus: focus),
    ),
  );

  Future<void> _newFolder(WorkspaceIndex index, String folder) async {
    final l = AppLocalizations.of(context);
    final place = folder.isEmpty
        ? WsLabels.root(l, _caseId)
        : (index.folders[folder]?.name ?? WsLabels.root(l, _caseId));
    final ok = await showWsNameSheet(
      context,
      icon: AppIcons.duoFolder,
      title: l.workspaceNewFolder,
      lead: l.workspaceNewFolderLead(place),
      label: l.workspaceFolderName,
      confirmLabel: l.workspaceCreate,
      onSubmit: (name) => _ctrl.createFolder(name, parentId: folder),
    );
    if (!ok || !mounted) return;
    // Yangi papka ko'rinsin: filtr va qidiruv bo'lsa — oddiy ro'yxatga.
    if (_filter != WsFilter.all || _query.isNotEmpty) {
      _search.clear();
      setState(() {
        _filter = WsFilter.all;
        _query = '';
      });
    }
  }

  Future<void> _rename(WsItem item) async {
    final l = AppLocalizations.of(context);
    final ext = item.file?.extension ?? '';
    await showWsNameSheet(
      context,
      icon: item.isFolder ? AppIcons.duoFolder : AppIcons.duoDocument,
      title: l.workspaceMenuRename,
      lead: item.name,
      label: item.isFolder ? l.workspaceFolderName : l.workspaceFileName,
      initial: item.name,
      selectLength: item.isFolder ? null : WorkspaceNames.baseLength(item.name, ext),
      confirmLabel: l.commonSave,
      onSubmit: (name) async {
        final next = item.isFolder ? name : WorkspaceNames.withExtension(name, ext);
        if (next == item.name) return;
        await _ctrl.rename(item, next);
      },
    );
  }

  Future<void> _star(WsItem item) async {
    try {
      await _ctrl.toggleStar(item);
      unawaited(HapticFeedback.selectionClick());
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  Future<void> _move(WorkspaceIndex index, WsItem item) => _moveItems(index, [item]);

  /// «Yangi papka» qatori qiymati (papka id'si bo'la olmaydi).
  static const _newFolderTarget = '\u0000new';

  /// Ko'chirish (bitta yoki tanlanganlar): "Qayerga ko'chiramiz?" — tepada «Yangi papka» (yaratib, o'sha yerga),
  /// keyin eng yuqori daraja va papkalar (yo'li bilan). Elementlar allaqachon turgan joy ro'yxatda yo'q; papka
  /// o'zining ichiga ko'chmaydi. Hech qachon boshi berk emas: boshqa papka bo'lmasa ham «Yangi papka» bor.
  Future<void> _moveItems(WorkspaceIndex index, List<WsItem> items) async {
    if (items.isEmpty) return;
    final l = AppLocalizations.of(context);
    final parents = {for (final i in items) index.parentOf(i)};
    final banned = <String>{for (final i in items) ...?(i.isFolder ? index.subtree(i.id) : null)};
    final same = parents.length == 1 ? parents.single : null;
    final targets = <String>[
      if (same != '') '',
      ...(index.folders.values.where((f) => f.id != same && !banned.contains(f.id)).toList()
            ..sort((a, b) => index.pathLabel(a.id).compareTo(index.pathLabel(b.id))))
          .map((f) => f.id),
    ];
    final here = index.hasFolder(_folder) && !banned.contains(_folder) ? _folder : '';
    final root = WsLabels.root(l, _caseId);
    final picked = await showSelectSheet<String>(
      context,
      title: l.workspaceMoveTitle,
      options: [
        SelectOption(
          value: _newFolderTarget,
          label: l.workspaceNewFolder,
          subtitle: l.workspaceMoveNewFolderHint,
          icon: AppIcons.add,
        ),
        for (final id in targets)
          id.isEmpty
              ? SelectOption(value: '', label: l.workspaceMoveTop, subtitle: root, icon: AppIcons.folder)
              : SelectOption(
                  value: id,
                  label: index.folders[id]!.name,
                  subtitle: WsLabels.location(
                    l,
                    _caseId,
                    index.pathTo(index.parentOf(WsItem.folder(index.folders[id]!))),
                  ),
                  icon: AppIcons.folder,
                ),
      ],
    );
    if (picked == null || !mounted) return;
    var target = picked;
    var targetName = '';
    if (picked == _newFolderTarget) {
      final made = await _createFolderIn(index, here);
      if (made == null || !mounted) return;
      (target, targetName) = made;
    }
    await _moveTo(index, items, target, targetName: targetName);
  }

  /// Yangi papka ([parent] ichida) — nom oynasi; natija — yangi papka id'si va nomi (bekor — null).
  Future<(String, String)?> _createFolderIn(WorkspaceIndex index, String parent) async {
    final l = AppLocalizations.of(context);
    final place = parent.isEmpty
        ? WsLabels.root(l, _caseId)
        : (index.folders[parent]?.name ?? WsLabels.root(l, _caseId));
    WorkspaceFolder? made;
    final ok = await showWsNameSheet(
      context,
      icon: AppIcons.duoFolder,
      title: l.workspaceNewFolder,
      lead: l.workspaceNewFolderLead(place),
      label: l.workspaceFolderName,
      confirmLabel: l.workspaceCreate,
      onSubmit: (name) async => made = await _ctrl.createFolder(name, parentId: parent),
    );
    final folder = made;
    return ok && folder != null && folder.id.isNotEmpty ? (folder.id, folder.name) : null;
  }

  /// Elementlarni [target] ga (allaqachon o'sha yerda turgani — tegilmaydi); natija — bitta qisqa xabar.
  /// [targetName] — hozirgina yaratilgan papka nomi ([index] da hali yo'q).
  Future<void> _moveTo(WorkspaceIndex index, List<WsItem> items, String target, {String targetName = ''}) async {
    final l = AppLocalizations.of(context);
    var moved = 0;
    Object? error;
    for (final item in items) {
      if (index.parentOf(item) == target) continue;
      try {
        await _ctrl.move(item, target);
        moved++;
      } catch (e) {
        error ??= e;
      }
    }
    if (!mounted) return;
    if (moved > 0) unawaited(HapticFeedback.selectionClick());
    setState(_selected.clear);
    final failed = items.length - moved - items.where((i) => index.parentOf(i) == target).length;
    if (error != null && moved == 0) {
      showErrorSnack(context, error);
      return;
    }
    final folderName = target.isEmpty
        ? WsLabels.root(l, _caseId)
        : (targetName.isNotEmpty ? targetName : (index.folders[target]?.name ?? ''));
    final done = items.length == 1 && folderName.isNotEmpty
        ? l.workspaceMovedTo(items.single.name, folderName)
        : (items.length == 1 ? l.workspaceMoved(items.single.name) : l.workspaceMovedMany(moved));
    showSnack(context, failed > 0 ? '$done\n${l.workspaceMoveSomeFailed(failed)}' : done);
  }

  /// Faylni papka ustiga sudrab tashlash (2026-11-28): fayl o'sha papkaga ko'chadi.
  /// [dragged] ni [folderId] ga tashlash mumkinmi: o'zi emas, allaqachon o'sha yerda emas, papka o'z ichiga emas.
  bool _canDrop(WorkspaceIndex index, WsItem dragged, String folderId) {
    if (dragged.isFolder && dragged.id == folderId) return false;
    if (index.parentOf(dragged) == folderId) return false;
    if (dragged.isFolder && index.subtree(dragged.id).contains(folderId)) return false;
    return true;
  }

  Future<void> _dropInto(WorkspaceIndex index, WsItem dragged, WsItem folder) =>
      _moveTo(index, [dragged], folder.id, targetName: folder.name);

  Future<void> _delete(WorkspaceIndex index, WsItem item) async {
    final l = AppLocalizations.of(context);
    final inner = item.isFolder ? index.contentsOf(item.id) : (folders: 0, files: 0);
    final ok = await showWsDeleteSheet(
      context,
      name: item.name,
      folder: item.isFolder,
      innerFolders: inner.folders,
      innerFiles: inner.files,
      onConfirm: () => _ctrl.delete(item),
    );
    if (ok && mounted) showSnack(context, l.workspaceDeleted(item.name));
  }

  /// Qutidagi fayllar shu papkaga (navbat bilan, foiz va cheklovlar — oddiy yuklashdagidek).
  void _uploadOutbox(List<OutboxFile> out, String folder) {
    final policy = ref.read(workspacePolicyProvider).value ?? WorkspacePolicy.defaults;
    final files = [
      for (final f in out) PickedDocFile(path: f.path, name: f.name, size: f.size, source: DocPickSource.files),
    ];
    ref.read(uploadQueueProvider(_caseId).notifier).add(files, folderId: folder, policy: policy);
  }

  Future<void> _upload(String folder) async {
    final l = AppLocalizations.of(context);
    final scanner = ref.read(workspaceScannerProvider).value ?? false;
    final policy = ref.read(workspacePolicyProvider).value ?? WorkspacePolicy.defaults;
    final source = await showSelectSheet<_Source>(
      context,
      title: l.workspaceUploadTitle,
      options: [
        if (scanner)
          SelectOption(
            value: _Source.scan,
            label: l.workspaceUploadScan,
            subtitle: l.workspaceUploadScanHint,
            icon: AppIcons.scan,
          ),
        SelectOption(
          value: _Source.gallery,
          label: l.workspaceUploadGallery,
          subtitle: l.workspaceUploadGalleryHint,
          icon: AppIcons.gallery,
        ),
        SelectOption(
          value: _Source.files,
          label: l.workspaceUploadFiles,
          subtitle: l.workspaceUploadFilesHint(policy.fileMaxMb),
          icon: AppIcons.file,
        ),
      ],
    );
    if (source == null || !mounted) return;
    final picker = ref.read(workspacePickerProvider);
    List<PickedDocFile> files;
    try {
      switch (source) {
        case _Source.scan:
          final f = await picker.scan(title: l.workspaceScanName(_stamp(DateTime.now())));
          files = f == null ? const [] : [f];
        case _Source.gallery:
          files = await picker.gallery();
        case _Source.files:
          files = await picker.files(extensions: policy.pickerExtensions);
      }
    } on DocScanException catch (e) {
      if (e.code == 'unavailable') ref.invalidate(workspaceScannerProvider);
      if (mounted) await ScanLauncher.showScanError(context, e);
      return;
    } catch (_) {
      if (mounted) showSnack(context, l.workspaceErrPicker);
      return;
    }
    if (files.isEmpty) return;
    if (!mounted) {
      for (final f in files) {
        unawaited(picker.discard(f));
      }
      return;
    }
    ref.read(uploadQueueProvider(_caseId).notifier).add(files, folderId: folder, policy: policy);
    // Yuklanayotgan fayllar ko'rinsin: filtr va qidiruv bo'lsa — oddiy ro'yxatga.
    if (_filter != WsFilter.all || _query.isNotEmpty) {
      _search.clear();
      setState(() {
        _filter = WsFilter.all;
        _query = '';
      });
    }
  }

  /// Skan nomidagi vaqt: "23.11.2026 14.05" (fayl nomida ":" bo'lmaydi).
  static String _stamp(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${formatDate(t)} ${two(t.hour)}.${two(t.minute)}';
  }
}

/// Sudraladigan katakcha — fayl yoki o'z papkasi (2026-11-28, egasi: "kompyuterda sichqoncha bilan olib sudrab
/// yurgandek; papka ustiga qo'yib yuborsa — o'sha papkaga tushsin"). Bosib turilganda katakning o'zi ([feedback] —
/// o'sha ko'rinishdagi nusxa) biroz kattalashib, qiyshayib, soya bilan ko'tariladi (yengil tebranish) va barmoq
/// ortidan yuradi; joyidagi katakcha xiralashadi. Papka ustida qo'yib yuborilsa — o'sha papkaga ko'chadi (papkaning
/// [DragTarget] i); ekran tepa/past chetiga olib borilsa — ro'yxat o'zi suriladi. Joyidan qimirlamay qo'yib
/// yuborilsa — [onPress] (avvalgi "bosib turish"). Ekran o'quvchida — "bosib turish" amali o'sha [onPress].
class _WsDraggable extends StatefulWidget {
  const _WsDraggable({
    super.key,
    required this.item,
    required this.onPress,
    required this.feedback,
    required this.child,
  });

  final WsItem item;
  final VoidCallback onPress;
  final Widget feedback;
  final Widget child;

  @override
  State<_WsDraggable> createState() => _WsDraggableState();
}

class _WsDraggableState extends State<_WsDraggable> {
  /// Sudrash boshlangandan beri barmoq bosib o'tgan yo'l (pt).
  double _travel = 0;

  /// Sudralmoqda — joyidagi katakcha xira (o'sha katakcha, almashtirilmaydi: ichidagi bosish animatsiyasi
  /// yo'qolgan katakka murojaat qilmasin).
  bool _dragging = false;

  /// Shundan kam siljigan bo'lsa — sudrash emas, oddiy "bosib turish".
  static const _still = 12.0;

  /// Chetga yaqin turganda ro'yxatni suruvchi soat (faqat sudrash paytida).
  Timer? _scroller;
  double _speed = 0;

  /// Ekran chetidan shu masofada ro'yxat suriladi (pt) va eng katta qadam (pt / kadr).
  static const _edge = 80.0;
  static const _maxStep = 14.0;

  void _onMove(Offset global) {
    final scrollable = Scrollable.maybeOf(context);
    final box = scrollable?.context.findRenderObject();
    if (scrollable == null || box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final bottom = top + box.size.height;
    final double speed;
    if (global.dy > bottom - _edge) {
      speed = _maxStep * ((global.dy - (bottom - _edge)) / _edge).clamp(0.0, 1.0);
    } else if (global.dy < top + _edge) {
      speed = -_maxStep * (((top + _edge) - global.dy) / _edge).clamp(0.0, 1.0);
    } else {
      speed = 0;
    }
    _speed = speed;
    if (speed == 0) {
      _stopScroll();
      return;
    }
    _scroller ??= Timer.periodic(const Duration(milliseconds: 16), (_) {
      final p = scrollable.position;
      final next = (p.pixels + _speed).clamp(p.minScrollExtent, p.maxScrollExtent);
      if (next != p.pixels) p.jumpTo(next);
    });
  }

  void _stopScroll() {
    _scroller?.cancel();
    _scroller = null;
  }

  @override
  void dispose() {
    _stopScroll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final reduce = reduceMotionOf(context);
    return Semantics(
      onLongPress: widget.onPress,
      child: LayoutBuilder(
        builder: (context, c) => LongPressDraggable<WsItem>(
          data: widget.item,
          hapticFeedbackOnStart: true,
          onDragStarted: () => setState(() {
            _travel = 0;
            _dragging = true;
          }),
          onDragUpdate: (d) {
            _travel += d.delta.distance;
            _onMove(d.globalPosition);
          },
          onDragEnd: (_) {
            _stopScroll();
            if (mounted) setState(() => _dragging = false);
          },
          onDraggableCanceled: (_, _) {
            _stopScroll();
            if (_travel < _still) widget.onPress();
          },
          // Katakning o'zi: o'sha enda, biroz kattaroq va qiya, soya bilan — "qo'lda ko'tarilgan".
          feedback: Material(
            type: MaterialType.transparency,
            child: Transform.rotate(
              angle: reduce ? 0 : -0.04,
              child: Transform.scale(
                scale: reduce ? 1 : 1.06,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cs.primary.withValues(alpha: 0.6), width: 1.5),
                    boxShadow: [
                      BoxShadow(color: cs.shadow.withValues(alpha: 0.22), blurRadius: 22, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: SizedBox(
                      width: c.maxWidth.isFinite ? c.maxWidth - 12 : 110,
                      child: IgnorePointer(child: widget.feedback),
                    ),
                  ),
                ),
              ),
            ),
          ),
          child: AnimatedOpacity(
            opacity: _dragging ? 0.3 : 1,
            duration: motionDurationOf(context, const Duration(milliseconds: 120)),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

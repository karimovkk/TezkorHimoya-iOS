import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/workspace/data/models/workspace_file.dart';
import 'package:tezkor_himoya_app/features/workspace/logic/workspace_file_lookup.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/workspace_transcript_screen.dart';

/// «Fayllarim»dagi bitta faylning yozuv matni — alohida yo'l
/// (`Routes.sellerFileTranscriptPath`): qo'ng'iroq yozuvlari, mijoz kartasi,
/// bildirishnoma va chatdagi qo'ng'iroq kartasidan ochiladi, orqaga — o'sha
/// joyga.
///
/// Avval «Fayllarim» daraxtidan fayl topiladi (pleer uchun tur va hajm,
/// [findWorkspaceFile] — [workspaceFileLookupTimeout] gacha), keyin
/// [WorkspaceTranscriptScreen]. Topilmasa ham ochiladi: nom matn javobidan.
class WorkspaceFileTranscriptPage extends ConsumerStatefulWidget {
  const WorkspaceFileTranscriptPage({super.key, required this.fileId});

  final String fileId;

  @override
  ConsumerState<WorkspaceFileTranscriptPage> createState() => _WorkspaceFileTranscriptPageState();
}

class _WorkspaceFileTranscriptPageState extends ConsumerState<WorkspaceFileTranscriptPage> {
  bool _looked = false;
  WorkspaceFile? _file;

  @override
  void initState() {
    super.initState();
    unawaited(_find());
  }

  @override
  void didUpdateWidget(WorkspaceFileTranscriptPage old) {
    super.didUpdateWidget(old);
    if (old.fileId == widget.fileId) return;
    _looked = false;
    _file = null;
    unawaited(_find());
  }

  Future<void> _find() async {
    final id = widget.fileId;
    final file = await findWorkspaceFile(ref, id);
    if (!mounted || widget.fileId != id) return;
    setState(() {
      _file = file;
      _looked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_looked) return WorkspaceTranscriptScreen(key: ValueKey(widget.fileId), fileId: widget.fileId, file: _file);
    final l = AppLocalizations.of(context);
    // Matn sahifasining o'z boshi va skeleti — almashganda sakramaydi.
    return Scaffold(
      appBar: AppBar(
        actions: const [HelpAction()],
        centerTitle: false,
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(l.workspaceSttTitle, maxLines: 1)),
      ),
      body: const WorkspaceTranscriptSkeleton(),
    );
  }
}

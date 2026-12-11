import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/workspace/data/models/workspace_file.dart';
import 'package:tezkor_himoya_app/features/workspace/logic/workspace_controller.dart';

/// «Fayllarim» daraxtini kutish chegarasi: undan keyin matn sahifasi faylsiz
/// ochiladi (nom matn javobidan olinadi).
const workspaceFileLookupTimeout = Duration(seconds: 4);

/// Daraxtdagi fayl (matn sahifasidagi pleer uchun tur va hajm): daraxt
/// o'qilguncha kutiladi ([timeout] gacha). O'qib bo'lmasa, vaqt tugasa yoki
/// fayl daraxtda yo'q — null. [caseId] — shu ishning daraxti ('' — butun
/// «Fayllarim»).
Future<WorkspaceFile?> findWorkspaceFile(
  WidgetRef ref,
  String fileId, {
  String caseId = '',
  Duration timeout = workspaceFileLookupTimeout,
}) async {
  final id = fileId.trim();
  if (id.isEmpty) return null;
  final provider = workspaceProvider(caseId);
  // Daraxt `autoDispose`: kutish paytida tashlab yuborilmasin.
  final keep = ref.listenManual(provider, (_, _) {});
  try {
    final tree = await ref.read(provider.future).timeout(timeout);
    for (final f in tree.files) {
      if (f.id == id) return f;
    }
    return null;
  } catch (_) {
    return null;
  } finally {
    keep.close();
  }
}

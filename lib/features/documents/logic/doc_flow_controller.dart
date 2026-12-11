import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/realtime/user_socket.dart';

import 'package:tezkor_himoya_app/features/documents/data/documents_repository.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_flow_item.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_realtime_event.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_paged_state.dart';

/// "Yuridik hujjatlarim" tablari: `''` (hammasi), `manual`, `ai`, `lawyer`.
const docFlowModes = ['', 'manual', 'ai', 'lawyer'];

/// Mijozning hujjat so'rovlari (`GET /document-requests/service-flow`),
/// tayyorlash usuli bo'yicha, 20 tadan sahifalab. `document_request.*`
/// hodisalarida ro'yxat yangilanadi.
///
/// Web: `law/components/portal/ClientDocumentRequests.tsx`.
final docFlowProvider = AsyncNotifierProvider.autoDispose
    .family<DocFlowController, DocPagedState<DocFlowItem>, String>(DocFlowController.new);

class DocFlowController extends AsyncNotifier<DocPagedState<DocFlowItem>> {
  DocFlowController(this.mode);

  /// '' — hammasi.
  final String mode;

  Timer? _later;
  StreamSubscription<Map<String, dynamic>>? _events;
  StreamSubscription<void>? _reconnects;

  /// Oxirgi boshlangan [refresh] raqami: eskiroq javob yangisini bosmaydi.
  int _seq = 0;

  DocumentsRepository get _repo => ref.read(documentsRepositoryProvider);

  @override
  Future<DocPagedState<DocFlowItem>> build() async {
    ref.onDispose(() {
      _later?.cancel();
      _events?.cancel();
      _reconnects?.cancel();
    });
    final socket = ref.read(userSocketProvider);
    _events = socket.events.listen((ev) {
      if (DocRealtimeEvent.tryParse(ev) != null) _refreshSoon();
    });
    _reconnects = socket.reconnected.listen((_) => _refreshSoon());
    return _load();
  }

  Future<DocPagedState<DocFlowItem>> _load() async {
    final page = await ref.read(documentsRepositoryProvider).serviceFlow(mode: mode.isEmpty ? null : mode, offset: 0);
    return DocPagedState(items: page.items, total: page.total, hasMore: page.hasMore);
  }

  void _refreshSoon() {
    _later?.cancel();
    _later = Timer(const Duration(milliseconds: 600), () => unawaited(refresh().catchError((_) {})));
  }

  /// Pastga tortib yangilash. Ro'yxat bor bo'lsa, xato tashlanadi (ro'yxat qoladi).
  /// Faqat oxirgi boshlangan chaqiruvning natijasi qo'llanadi.
  Future<void> refresh() async {
    final my = ++_seq;
    try {
      final next = await _load();
      if (ref.mounted && my == _seq) state = AsyncData(next);
    } catch (e, st) {
      if (!ref.mounted || my != _seq) return;
      if (state.hasValue) rethrow;
      state = AsyncError(e, st);
    }
  }

  Future<void> loadMore() async {
    final s = state.value;
    if (s == null || !s.hasMore || s.loadingMore) return;
    state = AsyncData(s.copyWith(loadingMore: true, clearMoreError: true));
    try {
      final page = await _repo.serviceFlow(mode: mode.isEmpty ? null : mode, offset: s.items.length);
      if (!ref.mounted) return;
      final cur = state.value ?? s;
      // Shu orada ro'yxat qayta yuklangan: bu sahifa eski ro'yxatniki (yangi
      // holatda `loadingMore` allaqachon o'chiq).
      if (!identical(cur.items, s.items)) return;
      final seen = {for (final x in cur.items) x.id};
      final fresh = page.items.where((x) => seen.add(x.id)).toList();
      state = AsyncData(cur.copyWith(
        items: [...cur.items, ...fresh],
        total: page.total,
        hasMore: page.hasMore && fresh.isNotEmpty,
        loadingMore: false,
      ));
    } catch (e) {
      if (!ref.mounted) return;
      final cur = state.value ?? s;
      if (!identical(cur.items, s.items)) return;
      state = AsyncData(cur.copyWith(loadingMore: false, moreError: e));
    }
  }

  /// Tayyor fayl (Bearer bilan).
  Future<DownloadedFile> download(String requestId) => _repo.file(requestId);

  /// Hujjat chati xonasi (advokat ishni olmaguncha — null).
  Future<String?> chatRoom(String requestId) async {
    final c = await _repo.chat(requestId);
    return c.canOpen ? c.roomId : null;
  }
}

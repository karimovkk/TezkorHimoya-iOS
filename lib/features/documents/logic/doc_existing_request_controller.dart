import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/documents/data/documents_repository.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_request.dart';

/// Shu shablon bo'yicha davom etayotgan so'rov (bir shablonga bitta jonli
/// so'rov: yangisi yaratilmaydi, borini davom ettiramiz). Xato bo'lsa — null.
///
/// Web: `TemplateDocumentPage` (`DONE` to'plami, eng yangisi).
final docExistingRequestProvider = AsyncNotifierProvider.autoDispose
    .family<DocExistingRequestController, DocRequest?, String>(DocExistingRequestController.new);

class DocExistingRequestController extends AsyncNotifier<DocRequest?> {
  DocExistingRequestController(this.templateId);

  final String templateId;

  /// Bu holatdagi so'rov "tugagan" hisoblanadi.
  static const finished = {'cancelled', 'canceled', 'payment_cancelled', 'payment_rejected'};

  @override
  Future<DocRequest?> build() async {
    try {
      final list = await ref.watch(documentsRepositoryProvider).requests();
      final mine = list.where((r) => r.templateId == templateId && !finished.contains(r.status)).toList()
        ..sort((a, b) {
          final at = a.createdAt?.millisecondsSinceEpoch ?? 0;
          final bt = b.createdAt?.millisecondsSinceEpoch ?? 0;
          return bt.compareTo(at);
        });
      return mine.isEmpty ? null : mine.first;
    } catch (_) {
      return null;
    }
  }

  /// Yangi so'rov yaratilgach yoki "yangidan boshlash" bosilganda.
  void set(DocRequest? request) => state = AsyncData(request);
}

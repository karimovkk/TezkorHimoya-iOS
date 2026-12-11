import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/features/documents/data/documents_repository.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_template.dart';

/// Shablon tafsiloti: `GET /document-templates/{id}` (404 — topilmadi).
final docTemplateProvider =
    AsyncNotifierProvider.autoDispose.family<DocTemplateController, DocTemplate, String>(DocTemplateController.new);

class DocTemplateController extends AsyncNotifier<DocTemplate> {
  DocTemplateController(this.templateId);

  final String templateId;

  @override
  Future<DocTemplate> build() => ref.watch(documentsRepositoryProvider).template(templateId);
}

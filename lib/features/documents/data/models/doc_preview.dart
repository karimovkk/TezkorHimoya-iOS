import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Javoblar bilan to'ldirilgan hujjat ko'rinishi va to'liqlik tekshiruvi:
/// `POST /document-requests/{id}/preview {answers}`.
///
/// Web: `previewDocumentRequest` (`law/lib/services/backend.ts`).
class DocPreview {
  const DocPreview({
    required this.previewText,
    required this.missingRequiredFields,
    required this.canGenerate,
    required this.completionPercent,
  });

  /// `preview_text ?? final_text`.
  final String previewText;
  final List<DocMissingField> missingRequiredFields;
  final bool canGenerate;

  /// 0..100 (son bo'lmasa 0).
  final num completionPercent;

  factory DocPreview.fromJson(Map<String, dynamic> j) {
    final pct = j['completion_percent'];
    return DocPreview(
      previewText: str(j['preview_text'] ?? j['final_text']),
      missingRequiredFields: mapList(j['missing_required_fields'], DocMissingField.fromJson),
      canGenerate: boolOf(j['can_generate']),
      completionPercent: pct is num ? pct : 0,
    );
  }
}

/// To'ldirilmagan majburiy maydon (server ko'rinishi).
class DocMissingField {
  const DocMissingField({required this.name, required this.key, required this.label});

  final String name;

  /// `key ?? name`.
  final String key;
  final String label;

  factory DocMissingField.fromJson(Map<String, dynamic> j) => DocMissingField(
        name: str(j['name']),
        key: str(j['key'] ?? j['name']),
        label: str(j['label']),
      );
}

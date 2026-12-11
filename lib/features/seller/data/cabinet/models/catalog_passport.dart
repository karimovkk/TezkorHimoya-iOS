import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Katalogdagi xizmat pasporti (`GET /services/{id}/passport`) — «Xizmat qo'shish» katalogida xizmat sahifasi uchun:
/// tavsif, odatiy muddat (kunlar, "3-5" ham), format va kerakli hujjatlar.
///
/// Javob `{service: {...}, passport: {...}}`; `passport` bo'lmasa maydonlar yuqori darajadan. `seller_income` va
/// `platform_fee` o'qilmaydi.
class CatalogPassport {
  const CatalogPassport({
    required this.description,
    required this.requiredDocuments,
    required this.documentsListed,
    required this.duration,
    required this.format,
  });

  /// Tavsif (backend matni); '' — yo'q.
  final String description;

  /// Kerakli hujjatlar (backend matni).
  final List<String> requiredDocuments;

  /// `required_documents` ro'yxat bo'lib kelgan: bo'sh ro'yxat — "talab qilinmaydi"; maydon yo'q — noma'lum.
  final bool documentsListed;

  /// Odatiy muddat, kunlarda ("10", "3-5"); '' — yo'q.
  final String duration;

  /// `online` | `offline` | `hybrid` yoki katalog matni; '' — yo'q.
  final String format;

  bool get isEmpty => description.isEmpty && !documentsListed && duration.isEmpty && format.isEmpty;

  factory CatalogPassport.fromJson(Object? body) {
    final root = dict(body);
    final service = dict(root['service']);
    final p = root['passport'] is Map ? dict(root['passport']) : root;
    final docs = p['required_documents'];
    return CatalogPassport(
      description: (strOrNull(service['description']) ?? strOrNull(p['description']) ?? '').trim(),
      requiredDocuments: [
        for (final d in strList(docs))
          if (d.trim().isNotEmpty) d.trim(),
      ],
      documentsListed: docs is List,
      duration: _days(p['standard_duration']),
      format: str(p['format']).trim(),
    );
  }

  /// Son bo'lsa kasrsiz ("10"); "0" — yo'q.
  static String _days(Object? v) {
    final s = v is num ? (v == v.roundToDouble() ? '${v.round()}' : '$v') : str(v).trim();
    return s == '0' ? '' : s;
  }
}

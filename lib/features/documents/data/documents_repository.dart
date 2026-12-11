import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/payments/payment_info.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

import 'package:tezkor_himoya_app/features/documents/data/documents_api.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_chat_info.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_flow_item.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_lawyer_submit.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_preview.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_request.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_template.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_template_card.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_template_category.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_unlock_policy.dart';

/// Hujjat to'lovi natijasi: yangilangan so'rov va to'lov yozuvi.
typedef DocPayResult = ({DocRequest request, PaymentInfo payment});

/// Sahifa: elementlar, umumiy son (ko'rsatish uchun) va "yana bormi".
typedef DocPage<T> = ({List<T> items, int total, bool hasMore});

final documentsRepositoryProvider = Provider<DocumentsRepository>(
  (ref) => DocumentsRepository(DocumentsApi(ref.watch(apiClientProvider))),
);

/// JSON → model. UI va controllerlar faqat shu klass bilan ishlaydi.
class DocumentsRepository {
  const DocumentsRepository(this._api);

  final DocumentsApi _api;

  /// Katalog sahifasi (web: `CATALOG_PAGE`).
  static const catalogPageSize = 48;

  /// "Yuridik hujjatlarim" sahifasi (web: `DOC_FLOW_PAGE`, server 1..100).
  static const flowPageSize = 20;

  Future<List<DocTemplateCategory>> categories() async => DocTemplateCategory.listFromJson(await _api.categories());

  /// Shablonlar sahifasi: `is_active == false` va id/nomsiz kartalar tashlanadi.
  Future<DocPage<DocTemplateCard>> catalog({
    required int offset,
    String? category,
    String? language,
    String? query,
  }) async {
    final body = dict(
      await _api.catalog(limit: catalogPageSize, offset: offset, category: category, language: language, query: query),
    );
    final items = listOf(body['items'])
        .whereType<Map>()
        .map(dict)
        .where((j) => j['is_active'] != false)
        .map(DocTemplateCard.fromJson)
        .where((c) => c.id.isNotEmpty && c.title.isNotEmpty)
        .toList();
    return (items: items, total: intOf(body['total'], items.length), hasMore: body['has_more'] == true);
  }

  Future<DocTemplate> template(String id) async => DocTemplate.fromJson(dict(await _api.template(id)));

  /// Backend chizgan matn: `rendered_text | preview_text | text | content |
  /// preview.rendered_text | preview.text | template_text` dan birinchi
  /// bo'sh bo'lmagani ('' — hech biri yo'q).
  Future<String> renderTemplate(String id) async {
    final d = dict(await _api.renderTemplate(id));
    final p = dict(d['preview']);
    for (final v in [
      d['rendered_text'],
      d['preview_text'],
      d['text'],
      d['content'],
      p['rendered_text'],
      p['text'],
      d['template_text'],
    ]) {
      final s = str(v);
      if (s.trim().isNotEmpty) return s;
    }
    return '';
  }

  Future<DownloadedFile> cleanTemplateFile(String id) => _api.cleanSourceFile(id);

  Future<List<DocRequest>> requests() async => DocRequest.listFromJson(await _api.requests());

  /// Shablondan yangi so'rov (o'zi to'ldirish yoki advokatga yuborishdan oldin).
  Future<DocRequest> createRequest({required String templateId, required String title}) async => DocRequest.fromJson(
    dict(
      await _api.createRequest({
        'currency': 'UZS',
        'template_id': templateId,
        'document_type': 'document',
        'title': title,
        'questionnaire': const <Object>[],
        'answers': const <String, Object>{},
        'price': 0,
      }),
    ),
  );

  Future<DocRequest> request(String id) async => DocRequest.fromJson(dict(await _api.request(id)));

  Future<DocRequest> saveAnswers(String id, Map<String, String> answers) async =>
      DocRequest.fromJson(dict(await _api.saveAnswers(id, answers)));

  Future<DocPreview> preview(String id, Map<String, String> answers) async =>
      DocPreview.fromJson(dict(await _api.preview(id, answers)));

  Future<DocPayResult> pay(String id, {required String provider, required num amount}) async {
    final body = dict(await _api.pay(id, provider: provider, amount: amount));
    return (request: DocRequest.fromJson(body), payment: PaymentInfo.fromJson(body));
  }

  Future<DocUnlockPolicy> unlockPolicy(String id) async => DocUnlockPolicy.fromJson(dict(await _api.unlockPolicy(id)));

  Future<DocRequest> generate(String id) async => DocRequest.fromJson(dict(await _api.generate(id)));

  Future<DownloadedFile> file(String id) => _api.file(id);

  Future<DocChatInfo> chat(String id) async => DocChatInfo.fromJson(dict(await _api.chat(id)));

  /// Advokat tekshiruvi / navbatchi advokat so'rovi. [paymentProvider] — '' bo'lsa
  /// yuborilmaydi. Javobdagi havolaning yoshi — shu javob olingan vaqt.
  Future<DocLawyerSubmit> lawyerReview(
    String id, {
    required String need,
    String? requestedDocumentType,
    String paymentProvider = '',
  }) async => DocLawyerSubmit.fromJson(
    dict(
      await _api.lawyerReview(
        id,
        need: need,
        requestedDocumentType: requestedDocumentType,
        paymentProvider: paymentProvider,
      ),
    ),
    at: DateTime.now(),
  );

  /// "Yuridik hujjatlarim" sahifasi. `total` faqat sahifali javobda bor;
  /// oddiy massiv — "hammasi shu".
  Future<DocPage<DocFlowItem>> serviceFlow({String? mode, String? status, required int offset}) async {
    final raw = await _api.serviceFlow(mode: mode, status: status, limit: flowPageSize, offset: offset);
    final d = dict(raw);
    final items = mapList(listFrom(raw, const ['items', 'data']), DocFlowItem.fromJson);
    final total = d['total'] == null ? offset + items.length : intOf(d['total']);
    return (items: items, total: total, hasMore: offset + items.length < total && items.length >= flowPageSize);
  }
}

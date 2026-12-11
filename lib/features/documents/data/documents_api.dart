import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';

/// Huquqiy hujjatlar API'si (faqat HTTP, JSON o'qilmaydi).
///
/// Web: `law/lib/services/docTemplates.ts` va `law/lib/services/backend.ts`
/// (hujjat so'rovlari bo'limi). `docs/web_contract_report.md` → docs_orders.
class DocumentsApi {
  const DocumentsApi(this._api);

  final ApiClient _api;

  static String _enc(String id) => Uri.encodeComponent(id);

  // ── Katalog va shablonlar ─────────────────────────────────────────

  Future<dynamic> categories() => _api.get('/document-template-categories');

  Future<dynamic> catalog({
    required int limit,
    required int offset,
    String? category,
    String? language,
    String? query,
  }) => _api.get(
    '/document-templates-catalog',
    query: {'limit': limit, 'offset': offset, 'category': category, 'language': language, 'q': query?.trim()},
  );

  Future<dynamic> template(String id) => _api.get('/document-templates/${_enc(id)}');

  /// Backend chizgan shablon matni (bo'sh javoblar bilan).
  Future<dynamic> renderTemplate(String id) =>
      _api.post('/document-templates/${_enc(id)}/render', body: {'answers': <String, String>{}});

  /// Maydon belgilarisiz toza DOCX (Bearer). 402 — tarif kerak.
  Future<DownloadedFile> cleanSourceFile(String id) =>
      _api.download('/document-templates/${_enc(id)}/clean-source-file');

  // ── Hujjat so'rovlari ─────────────────────────────────────────────

  Future<dynamic> requests() => _api.get('/document-requests');

  Future<dynamic> createRequest(Map<String, dynamic> body) => _api.post('/document-requests', body: body);

  Future<dynamic> request(String id) => _api.get('/document-requests/${_enc(id)}');

  Future<dynamic> saveAnswers(String id, Map<String, String> answers) =>
      _api.put('/document-requests/${_enc(id)}/answers', body: {'answers': answers});

  Future<dynamic> preview(String id, Map<String, String> answers) =>
      _api.post('/document-requests/${_enc(id)}/preview', body: {'answers': answers});

  /// HAQIQIY PUL: faqat foydalanuvchi bosganda. Provayder — Click yoki ATMOS
  /// (`docPayProvider`). Click/ATMOS da summa 0: backend saqlangan narxni
  /// oladi (Click shartnomasi §11; ATMOS uchun ham — backend savoli 9).
  Future<dynamic> pay(String id, {required String provider, required num amount}) => _api.post(
    '/document-requests/${_enc(id)}/payments',
    body: {
      'provider': provider,
      'amount': hostedCheckoutProviders.contains(provider) ? 0 : amount.round(),
      'currency': 'UZS',
      'provider_payload': <String, dynamic>{},
    },
  );

  Future<dynamic> unlockPolicy(String id) => _api.get('/document-requests/${_enc(id)}/unlock-policy');

  /// Tanasiz. Idempotent emas — bir vaqtda faqat bitta chaqiruv.
  Future<dynamic> generate(String id) =>
      _api.post('/document-requests/${_enc(id)}/generate', receiveTimeout: ApiClient.longReceiveTimeout);

  /// Tayyor fayl (PDF yoki DOCX). 402 — to'lanmagan, 409 — hali yaratilmagan.
  Future<DownloadedFile> file(String id) => _api.download('/document-requests/${_enc(id)}/file');

  Future<dynamic> chat(String id) => _api.get('/document-requests/${_enc(id)}/chat');

  /// HAQIQIY PUL (darvoza ochilsa to'lov yaratiladi): faqat foydalanuvchi
  /// bosganda. [paymentProvider] — `click`/`atmos`; bo'sh bo'lsa yuborilmaydi
  /// va backend o'zi tanlaydi (BACKEND 2026-11-21 §1: "optional payment_provider").
  Future<dynamic> lawyerReview(
    String id, {
    required String need,
    String? requestedDocumentType,
    String paymentProvider = '',
  }) {
    final type = requestedDocumentType?.trim() ?? '';
    final provider = paymentProvider.trim();
    return _api.post(
      '/document-requests/${_enc(id)}/lawyer-review',
      body: {
        'need': need,
        if (type.isNotEmpty) 'requested_document_type': type,
        if (provider.isNotEmpty) 'payment_provider': provider,
      },
    );
  }

  Future<dynamic> serviceFlow({String? mode, String? status, required int limit, required int offset}) => _api.get(
    '/document-requests/service-flow',
    query: {'mode': mode, 'status': status, 'limit': limit, 'offset': offset},
  );
}

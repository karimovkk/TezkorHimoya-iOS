import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';

import 'package:tezkor_himoya_app/features/documents/data/documents_repository.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_lawyer_submit.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_request.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_template.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_errors.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_existing_request_controller.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_gate_cache.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_pay_provider.dart';

/// Shablon sahifasida hozir bajarilayotgan amal.
enum DocTemplateBusy { none, fill, lawyer, download }

/// Shablon sahifasidagi uch yo'l: o'zim to'ldiraman, navbatchi advokatga
/// yuborish, toza DOCX ni yuklab olish.
///
/// Web: `TemplateDocumentPage` (`startFill`, `sendToLawyer`, `download`).
final docTemplateActionsProvider = NotifierProvider.autoDispose.family<DocTemplateActions, DocTemplateBusy, String>(
  DocTemplateActions.new,
);

class DocTemplateActions extends Notifier<DocTemplateBusy> {
  DocTemplateActions(this.templateId);

  final String templateId;

  DocumentsRepository get _repo => ref.read(documentsRepositoryProvider);

  @override
  DocTemplateBusy build() => DocTemplateBusy.none;

  /// Davom etayotgan so'rov: tekshiruv tugashini kutamiz (aks holda tez
  /// bosilganda ikkinchi so'rov yaratilib qolardi).
  Future<DocRequest?> _existing() async {
    try {
      return await ref.read(docExistingRequestProvider(templateId).future);
    } catch (_) {
      return null;
    }
  }

  Future<DocRequest> _newRequest(DocTemplate tpl) =>
      _repo.createRequest(templateId: templateId, title: tpl.requestTitle);

  /// O'zim to'ldiraman: davom etayotgan so'rov, bo'lmasa yangisi.
  /// Natija — ochiladigan so'rov id'si. 402 — tarif kerak (tashlanadi).
  Future<String?> startFill(DocTemplate tpl) async {
    if (state != DocTemplateBusy.none) return null;
    state = DocTemplateBusy.fill;
    try {
      final req = await _existing() ?? await _newRequest(tpl);
      if (ref.mounted) ref.read(docExistingRequestProvider(templateId).notifier).set(req);
      return req.id;
    } finally {
      if (ref.mounted) state = DocTemplateBusy.none;
    }
  }

  /// To'lov provayderi (`payment_provider`): yoqilgan Click/ATMOS; ro'yxatni
  /// o'qib bo'lmasa — '' (yuborilmaydi, backend o'zi tanlaydi).
  Future<String> _reviewProvider() async => docReviewProvider(await readPaymentProviders(ref));

  /// Navbatchi advokatga: so'rov (bor yoki yangi), keyin `lawyer-review`
  /// (HAQIQIY PUL — darvoza ochilsa to'lov yaratiladi). To'lov darvozasi
  /// ochilsa (havola va `payment` bilan), u so'rov ekrani uchun saqlab
  /// qo'yiladi: to'lov kartasi o'sha yerda sahifani o'zi ochadi. Provayder
  /// rad etilsa (422/410) — provayderlar ro'yxati qayta o'qiladi, xato tashlanadi.
  Future<DocLawyerSubmit?> sendToLawyer(DocTemplate tpl, {required String need, String? documentType}) async {
    if (state != DocTemplateBusy.none) return null;
    state = DocTemplateBusy.lawyer;
    try {
      final base = await _existing() ?? await _newRequest(tpl);
      final provider = await _reviewProvider();
      final r = await _repo.lawyerReview(
        base.id,
        need: need.trim(),
        requestedDocumentType: documentType,
        paymentProvider: provider,
      );
      if (ref.mounted) {
        ref.read(docGateCacheProvider.notifier).put(r.request.id.isNotEmpty ? r.request.id : base.id, r.gate);
        ref.read(docExistingRequestProvider(templateId).notifier).set(r.request.id.isNotEmpty ? r.request : base);
      }
      return r;
    } catch (e) {
      if (ref.mounted && isDocProviderStale(e)) ref.invalidate(paymentProvidersProvider);
      rethrow;
    } finally {
      if (ref.mounted) state = DocTemplateBusy.none;
    }
  }

  /// Ko'ruvchi uchun asl Word nusxasi (toza DOCX, belgilarsiz) — sahifa
  /// holatiga tegmaydi (tugmalar band bo'lmaydi). Tarifsiz — 402 (tashlanadi;
  /// ko'ruvchi matnli namunaga qaytadi). Pul olinmaydi: imkoniyat cheksiz
  /// (`template_download`/`manual_document_fill` — limitsiz), web ham
  /// "Hujjatni ko'rish"da shu faylni chizadi (`ServiceDocumentView`).
  Future<DownloadedFile> originalForView() => _repo.cleanTemplateFile(templateId);

  /// Toza DOCX (faqat `has_source_file` bo'lsa). 402 — tarif kerak.
  Future<DownloadedFile?> downloadClean() async {
    if (state != DocTemplateBusy.none) return null;
    state = DocTemplateBusy.download;
    try {
      return await _repo.cleanTemplateFile(templateId);
    } finally {
      if (ref.mounted) state = DocTemplateBusy.none;
    }
  }
}

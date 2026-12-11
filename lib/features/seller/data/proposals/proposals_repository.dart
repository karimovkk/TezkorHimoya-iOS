import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

import 'author_share.dart';
import 'contribution_policy.dart';
import 'proposals_api.dart';
import 'service_proposal.dart';

final proposalsRepositoryProvider = Provider<ProposalsRepository>(
  (ref) => ProposalsRepository(ProposalsApi(ref.watch(apiClientProvider))),
);

/// JSON → model ([ProposalsApi] ustida).
class ProposalsRepository {
  const ProposalsRepository(this._api);

  final ProposalsApi _api;

  /// null — backendda hali yo'q (404/405): kirish joylari chizilmaydi.
  Future<ProposalEligibility?> eligibility(ProposalKind kind) async {
    try {
      return ProposalEligibility.fromJson(await _api.eligibility(kind.wire));
    } on ApiError catch (e) {
      if (e.isRouteMissing) return null;
      rethrow;
    }
  }

  /// Muallif ulushi jarayoni; null — backendda hali yo'q (404/405), blok chizilmaydi.
  Future<List<AuthorShareProgress>?> authorShare() async {
    try {
      return AuthorShareProgress.parseAll(await _api.contributions());
    } on ApiError catch (e) {
      if (e.isRouteMissing || e.status == 403) return null;
      rethrow;
    }
  }

  /// Muallif ulushi foizi va shartlari («O'z xizmatimni yaratish» formasidagi ma'lumotnoma uchun); null — backendda
  /// yo'q (404/405, 403) yoki javobda `policy` yo'q.
  Future<ContributionPolicy?> contributionPolicy() async {
    try {
      return ContributionPolicy.fromBody(await _api.contributions());
    } on ApiError catch (e) {
      if (e.isRouteMissing || e.status == 403) return null;
      rethrow;
    }
  }

  Future<ProposalPage> list() async => ProposalPage.fromBody(await _api.list());

  Future<ServiceProposal> detail(String id) async => ServiceProposal.fromJson(dict(await _api.detail(id)));

  /// Yangi xizmat qoralamasi.
  Future<ServiceProposal> createService({required String aiNote, required ServiceDefinition definition}) async =>
      ServiceProposal.fromJson(
        dict(
          await _api.create({
            'kind': ProposalKind.newService.wire,
            'ai_assistance_note': aiNote.trim(),
            'definition': definition.toJson(),
          }),
        ),
      );

  /// Yaxshilash qoralamasi (faqat o'zgargan maydonlar).
  Future<ServiceProposal> createImprovement({
    required String serviceId,
    required String aiNote,
    required String rationale,
    required ImprovementChanges changes,
  }) async => ServiceProposal.fromJson(
    dict(
      await _api.create({
        'kind': ProposalKind.improvement.wire,
        'service_id': serviceId,
        'ai_assistance_note': aiNote.trim(),
        'improvement_rationale': rationale.trim(),
        'changes': changes.toJson(),
      }),
    ),
  );

  /// Qoralama yoki qaytarilgan taklifni tahrirlash.
  Future<ServiceProposal> update(ServiceProposal p, Map<String, dynamic> body) async =>
      ServiceProposal.fromJson(dict(await _api.update(p.id, {...body, 'lock_version': p.lockVersion})));

  Future<ServiceProposal> submit(ServiceProposal p) async => _after(p, await _api.submit(p.id, p.lockVersion));

  Future<ServiceProposal> withdraw(ServiceProposal p) async => _after(p, await _api.withdraw(p.id, p.lockVersion));

  Future<ServiceProposal> rebase(ServiceProposal p) async => _after(p, await _api.rebase(p.id, p.lockVersion));

  /// Yaxshilanadigan xizmatning hozirgi tavsifi va kerakli hujjatlari (`GET /services/{id}/passport`). O'qilmasa —
  /// null (forma bo'sh ochiladi).
  Future<({String description, List<String> documents})?> serviceBasics(String serviceId) async {
    try {
      final j = dict(await _api.passport(serviceId));
      return (
        description: str(dict(j['service'])['description']).trim(),
        documents: strList(dict(j['passport'])['required_documents']),
      );
    } on ApiError {
      return null;
    }
  }

  /// Javob taklifning o'zi bo'lsa — u; bo'lmasa qayta o'qiladi.
  Future<ServiceProposal> _after(ServiceProposal p, Object? body) async {
    final j = dict(body);
    if (str(j['id']).isNotEmpty && j.containsKey('status')) return ServiceProposal.fromJson(j);
    final inner = dict(j['proposal']);
    if (str(inner['id']).isNotEmpty) return ServiceProposal.fromJson(inner);
    return detail(p.id);
  }
}

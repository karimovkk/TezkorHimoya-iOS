import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/config/release_stage.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';

import 'package:tezkor_himoya_app/features/seller/data/proposals/author_share.dart';
import 'package:tezkor_himoya_app/features/seller/data/proposals/contribution_policy.dart';
import 'package:tezkor_himoya_app/features/seller/data/proposals/proposals_repository.dart';
import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';

/// `lock_version` eskirgan (boshqa qurilmada o'zgargan) — taklif qayta o'qiladi va amal bir marta takrorlanadi.
const proposalVersionConflict = 'service_proposal_version_conflict';

/// Taklif qila olamanmi (MD §3.1 `eligibility`). null — backendda hali yo'q (kirish joylari chizilmaydi);
/// tasdiqlanmagan hisobda — so'rovsiz null.
final proposalEligibilityProvider = FutureProvider.autoDispose.family<ProposalEligibility?, ProposalKind>((
  ref,
  kind,
) async {
  final open = ref.watch(sessionProvider.select((s) => s.isSeller && !s.sellerLimited));
  // Play Market relizi: takliflar 1.8 dan ([ReleaseStage]) — kirish joylari chizilmaydi.
  if (!open || ReleaseStage.hides(Routes.sellerProposals)) return null;
  return ref.read(proposalsRepositoryProvider).eligibility(kind);
});

/// Muallif ulushi jarayoni (MD §6); null yoki xato — blok chizilmaydi.
final authorShareProvider = FutureProvider.autoDispose<List<AuthorShareProgress>?>((ref) async {
  final open = ref.watch(sessionProvider.select((s) => s.isSeller && !s.sellerLimited));
  if (!open) return null;
  return ref.read(proposalsRepositoryProvider).authorShare();
});

/// Muallif ulushi foizi va shartlari (forma ma'lumotnomasi); null yoki xato — raqamsiz matn.
final contributionPolicyProvider = FutureProvider.autoDispose<ContributionPolicy?>((ref) async {
  final open = ref.watch(sessionProvider.select((s) => s.isSeller && !s.sellerLimited));
  if (!open) return null;
  return ref.read(proposalsRepositoryProvider).contributionPolicy();
});

/// Mening takliflarim (hamma holat; filtr ilovada — kapsulalardagi sonlar uchun).
final proposalsProvider = AsyncNotifierProvider.autoDispose<ProposalsController, ProposalPage>(ProposalsController.new);

class ProposalsController extends AsyncNotifier<ProposalPage> {
  @override
  Future<ProposalPage> build() => ref.read(proposalsRepositoryProvider).list();
}

/// Bitta taklif va uning amallari (yuborish, qaytarib olish, yangilash).
final proposalProvider = AsyncNotifierProvider.autoDispose.family<ProposalController, ServiceProposal, String>(
  ProposalController.new,
);

class ProposalController extends AsyncNotifier<ServiceProposal> {
  ProposalController(this.id);

  final String id;

  @override
  Future<ServiceProposal> build() => ref.read(proposalsRepositoryProvider).detail(id);

  Future<void> submit() => _act((repo, p) => repo.submit(p));

  Future<void> withdraw() => _act((repo, p) => repo.withdraw(p));

  /// Xizmat o'zgargan (409 `proposal_base_outdated`) — yaxshilash yangi versiyaga ko'chiriladi.
  Future<void> rebase() => _act((repo, p) => repo.rebase(p));

  Future<void> _act(Future<ServiceProposal> Function(ProposalsRepository repo, ServiceProposal p) action) async {
    final repo = ref.read(proposalsRepositoryProvider);
    var current = state.value ?? await repo.detail(id);
    ServiceProposal next;
    try {
      next = await action(repo, current);
    } on ApiError catch (e) {
      if (e.errorCode != proposalVersionConflict) rethrow;
      current = await repo.detail(id);
      if (ref.mounted) state = AsyncData(current);
      next = await action(repo, current);
    }
    if (!ref.mounted) return;
    state = AsyncData(next);
    ref.invalidate(proposalsProvider);
  }
}

/// Qoralamani saqlash: yangisi — `POST`, mavjudi — `PATCH` (`lock_version` bilan; eskirgan bo'lsa bir marta
/// qayta o'qib takrorlanadi). Ro'yxat va tafsilot yangilanadi. autoDispose emas: forma uni `ref.read` bilan oladi,
/// kuzatuvchisiz autoDispose provayder saqlash paytida yopilib, `Ref` ishlatib bo'lmay qolardi.
final proposalEditorProvider = Provider<ProposalEditor>(ProposalEditor.new);

class ProposalEditor {
  ProposalEditor(this._ref);

  final Ref _ref;

  ProposalsRepository get _repo => _ref.read(proposalsRepositoryProvider);

  Future<ServiceProposal> saveService({
    ServiceProposal? existing,
    required String aiNote,
    required ServiceDefinition definition,
  }) => _save(
    existing,
    create: () => _repo.createService(aiNote: aiNote, definition: definition),
    body: {'ai_assistance_note': aiNote.trim(), 'definition': definition.toJson()},
  );

  Future<ServiceProposal> saveImprovement({
    ServiceProposal? existing,
    required String serviceId,
    required String aiNote,
    required String rationale,
    required ImprovementChanges changes,
  }) => _save(
    existing,
    create: () => _repo.createImprovement(serviceId: serviceId, aiNote: aiNote, rationale: rationale, changes: changes),
    body: {'ai_assistance_note': aiNote.trim(), 'improvement_rationale': rationale.trim(), 'changes': changes.toJson()},
  );

  Future<ServiceProposal> _save(
    ServiceProposal? existing, {
    required Future<ServiceProposal> Function() create,
    required Map<String, dynamic> body,
  }) async {
    ServiceProposal saved;
    if (existing == null) {
      saved = await create();
    } else {
      try {
        saved = await _repo.update(existing, body);
      } on ApiError catch (e) {
        if (e.errorCode != proposalVersionConflict) rethrow;
        saved = await _repo.update(await _repo.detail(existing.id), body);
      }
      _ref.invalidate(proposalProvider(existing.id));
    }
    _ref.invalidate(proposalsProvider);
    return saved;
  }
}

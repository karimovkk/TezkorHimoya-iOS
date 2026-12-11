import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/app_user.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_payout_plan.dart';
import 'package:tezkor_himoya_app/features/seller/data/proposals/proposal_rules.dart';
import 'package:tezkor_himoya_app/features/seller/data/proposals/proposals_repository.dart';
import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/reference_data.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_payout_plan.dart';
import 'package:tezkor_himoya_app/features/seller/logic/proposals/proposals_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/checklist_item_page.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/payout_plan_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_benefits_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/payout_section_page.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_errors.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_labels.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_tap_row.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/string_list_editor.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/form_rows.dart' show GroupedDigitsFormatter;

/// Xizmat taklifi konstruktori (2026-12-03 MD §3.1) — to'liq sahifa, oq kartalar, pastda bitta «Qoralamani saqlash»:
///
/// - **yangi xizmat**: kategoriya, nom, tavsif; narx, muddat va kim bajaradi; kerakli hujjatlar va qidiruv so'zlari;
///   nazorat ro'yxati (har band — o'z sahifasida: ijrochi va mijoz ko'radigan nom, majburiyligi, tasdiqlash
///   usullari, to'lov bosqichi); to'lov rejasi (qabul — 40 %, bosqichlar — jami 60 %, qolgani jonli ko'rinadi);
///   TH AI qanday yordam bersin;
/// - **yaxshilash**: nima va nima uchun, yangi tavsif, hujjatlar va nazorat ro'yxati — faqat o'zgargani yuboriladi.
///
/// [proposalId] — qoralama yoki qaytarilgan taklifni tahrirlash (`PATCH`, `lock_version` bilan).
class ProposalFormScreen extends ConsumerWidget {
  const ProposalFormScreen({
    super.key,
    this.kind = ProposalKind.newService,
    this.serviceId = '',
    this.serviceName = '',
    this.proposalId,
  });

  final ProposalKind kind;
  final String serviceId;
  final String serviceName;
  final String? proposalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = proposalId;
    if (id == null) return ProposalForm(kind: kind, serviceId: serviceId, serviceName: serviceName);
    final value = ref.watch(proposalProvider(id));
    final p = value.value;
    if (p != null) return ProposalForm(kind: p.kind, serviceId: p.serviceId, serviceName: p.serviceTitle, existing: p);
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.sellerProposalsEdit)),
      body: AsyncView<ServiceProposal>(
        value: value,
        onRetry: () => ref.invalidate(proposalProvider(id)),
        data: (_) => const SizedBox.shrink(),
      ),
    );
  }
}

class ProposalForm extends ConsumerStatefulWidget {
  const ProposalForm({super.key, required this.kind, this.serviceId = '', this.serviceName = '', this.existing});

  final ProposalKind kind;
  final String serviceId;
  final String serviceName;
  final ServiceProposal? existing;

  @override
  ConsumerState<ProposalForm> createState() => _ProposalFormState();
}

class _ProposalFormState extends ConsumerState<ProposalForm> {
  // Umumiy.
  final _ai = TextEditingController();

  // Yangi xizmat.
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _duration = TextEditingController(text: '1');
  String? _category;
  DurationUnit _unit = DurationUnit.day;
  ExecutorChoice? _executor;
  List<String> _documents = const [];
  List<String> _terms = const [];
  List<ChecklistDraft> _checklist = const [];
  List<PayoutSectionDraft> _sections = const [];

  // Yaxshilash.
  final _rationale = TextEditingController();
  String _baseDescription = '';
  List<String> _baseDocuments = const [];
  bool _changeDocuments = false;
  bool _changeChecklist = false;

  /// Yaxshilanadigan xizmatning to'lov bosqichlari (`GET /marketplace/services/{id}/payout-plan`): yangi nazorat
  /// ro'yxatining har bandi shulardan biriga biriktiriladi, har bosqichda kamida bitta band (backend
  /// `payout_plan_section_empty`). O'qilmasa — bo'sh (bosqich tanlanmaydi, backend oxirgi bosqichga qo'yadi).
  List<PayoutSectionDraft> _baseSections = const [];

  bool _busy = false;
  bool _done = false;
  bool _touched = false;

  /// Hech bir maydonga tegishli bo'lmagan xato (pastda).
  String _problem = '';

  /// Maydon xatolari ([ProposalField] kalitlari) — o'z joyi ostida; sahifa birinchisiga suriladi.
  Map<String, String> _errors = const {};

  /// Nazorat bandlari xatosi (indeks bo'yicha) — band qatorida qizil.
  Map<int, String> _itemErrors = const {};
  final _anchors = <String, GlobalKey>{};
  ServiceProposal? _saved;

  bool get _isNew => widget.kind == ProposalKind.newService;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _ai.text = p?.aiNote ?? '';
    final d = p?.definition;
    if (d != null) {
      _category = d.categoryId.isEmpty ? null : d.categoryId;
      _title.text = d.title;
      _description.text = d.description;
      _price.text = GroupedDigitsFormatter.format(d.basePrice);
      _duration.text = '${d.durationValue}';
      _unit = d.durationUnit;
      _executor = ExecutorChoice.parse(d.executorTypes);
      _documents = [...d.requiredDocuments];
      _terms = [...d.discoveryTerms];
      _checklist = [...d.checklist];
      _sections = [...d.payout.sections];
    }
    if (p != null && !_isNew) {
      _rationale.text = p.rationale;
      final c = p.changes;
      if (c.description != null) _description.text = c.description!;
      if (c.requiredDocuments != null) {
        _changeDocuments = true;
        _documents = [...c.requiredDocuments!];
      }
      if (c.checklist != null) {
        _changeChecklist = true;
        _checklist = [...c.checklist!];
      }
    }
    if (_isNew && p == null) {
      _executor = ref.read(sessionProvider).user?.appRole == AppRole.advocate
          ? ExecutorChoice.advokat
          : ExecutorChoice.yurist;
    }
    if (!_isNew && widget.serviceId.isNotEmpty) {
      unawaited(_loadBase());
      _listenBaseSections();
    }
    for (final c in [_ai, _title, _description, _price, _duration, _rationale]) {
      c.addListener(_touch);
    }
  }

  void _touch() {
    if (!_touched && mounted) setState(() => _touched = true);
  }

  /// Maydon (yoki karta) joyi — xato bo'lsa sahifa shu yerga suriladi.
  Widget _at(String key, Widget child) => KeyedSubtree(key: _anchors.putIfAbsent(key, GlobalKey.new), child: child);

  /// Maydon o'zgardi — uning xatosi yo'qoladi (pastdagi ro'yxat ham yangilanadi).
  void _clear(String key) {
    if (!_errors.containsKey(key)) return;
    setState(() => _errors = {..._errors}..remove(key));
  }

  /// Nazorat ro'yxati yoki to'lov rejasi o'zgardi — ularning xatolari qayta tekshiruvgacha olib tashlanadi.
  void _clearPlanErrors() {
    _errors = {..._errors}
      ..remove(ProposalField.checklist)
      ..remove(ProposalField.payout);
    _itemErrors = const {};
  }

  List<String> get _order => _isNew ? ProposalField.newService : ProposalField.improvement;

  /// Bandlar biriktiriladigan bosqichlar: yangi xizmatda — o'z rejasi, yaxshilashda — xizmatning hozirgi rejasi.
  List<PayoutSectionDraft> get _sectionsForItems => _isNew ? _plan : _baseSections;

  /// Pastdagi xato: maydonlar bo'lsa — "Quyidagilarni to'g'irlang: Tavsif, Nazorat ro'yxati.", bo'lmasa umumiy.
  String _summary(AppLocalizations l) {
    final keys = [
      for (final k in _order)
        if (_errors.containsKey(k) || (k == ProposalField.checklist && _itemErrors.isNotEmpty)) k,
    ];
    if (keys.isEmpty) return _problem;
    return l.sellerProposalsFixIn(keys.map((k) => ProposalField.label(l, k)).join(', '));
  }

  /// Birinchi xatoli joyga suriladi (tepadan pastga tartibda).
  void _reveal() {
    final first = _order
        .where((k) => _errors.containsKey(k) || (k == ProposalField.checklist && _itemErrors.isNotEmpty))
        .firstOrNull;
    if (first == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _anchors[first]?.currentContext;
      if (!mounted || target == null || !target.mounted) return;
      unawaited(
        Scrollable.ensureVisible(
          target,
          alignment: 0.08,
          duration: reduceMotionOf(context) ? Duration.zero : const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  /// Yaxshilanadigan xizmatning hozirgi tavsifi va hujjatlari — forma shular bilan ochiladi.
  Future<void> _loadBase() async {
    final base = await ref.read(proposalsRepositoryProvider).serviceBasics(widget.serviceId);
    if (!mounted || base == null) return;
    setState(() {
      _baseDescription = base.description;
      _baseDocuments = base.documents;
      final c = widget.existing?.changes;
      if (c?.description == null && _description.text.isEmpty) _description.text = base.description;
      if (c?.requiredDocuments == null && _documents.isEmpty) _documents = [...base.documents];
    });
    _touched = false;
  }

  /// Xizmatning hozirgi to'lov bosqichlari — forma ochiq turganda tinglanadi (provayder tirik qoladi).
  void _listenBaseSections() {
    ref.listenManual<AsyncValue<ServicePayoutPlan>>(servicePayoutPlanProvider(widget.serviceId), (_, next) {
      final plan = next.value;
      if (plan == null || !mounted) return;
      setState(() {
        _baseSections = [
          for (final x in plan.sections)
            PayoutSectionDraft(key: x.key, title: x.title, percent: x.percent.round(), delayed: x.delayed),
        ];
      });
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    for (final c in [_ai, _title, _description, _price, _duration, _rationale]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Nazorat ro'yxati va to'lov rejasi ─────────────────────────────

  List<PayoutSectionDraft> get _plan {
    if (_sections.isNotEmpty || widget.existing != null || !_isNew) return _sections;
    final l = AppLocalizations.of(context);
    return PayoutPlan.starter(first: l.sellerProposalsSectionFirst, last: l.sellerProposalsSectionFinal).sections;
  }

  String _nextKey(String prefix, Iterable<String> taken) {
    var i = 1;
    while (taken.contains('$prefix$i')) {
      i++;
    }
    return '$prefix$i';
  }

  Future<void> _editItem(int? index) async {
    final sections = _sectionsForItems;
    final item = index == null
        ? ChecklistDraft(
            key: _nextKey('item', _checklist.map((c) => c.key)),
            executorTitle: '',
            clientTitle: '',
            // Hali bandi yo'q bosqichga (boshlang'ich 2 bosqichli reja ikkinchi band bilan o'zi to'g'ri bo'ladi).
            sectionKey: ProposalRules.defaultSection(sections, _checklist),
          )
        : _checklist[index];
    final r = await openChecklistItemPage(context, item: item, sections: sections, isNew: index == null);
    if (!mounted || r == null) return;
    setState(() {
      _touched = true;
      _clearPlanErrors();
      if (_isNew && _sections.isEmpty) _sections = [...sections];
      final next = [..._checklist];
      switch (r) {
        case ChecklistSaved(:final item):
          if (index == null) {
            next.add(item);
          } else {
            next[index] = item;
          }
        case ChecklistRemoved():
          if (index != null) next.removeAt(index);
      }
      _checklist = next;
    });
  }

  Future<void> _editSection(int? index) async {
    final plan = [..._plan];
    final section = index == null
        ? PayoutSectionDraft(key: _nextKey('part', plan.map((s) => s.key)), title: '', percent: 0)
        : plan[index];
    final others = PayoutPlan(sections: [...plan]..removeWhere((s) => s.key == section.key));
    final r = await openPayoutSectionPage(
      context,
      section: section,
      free: others.remaining.clamp(0, PayoutPlan.sectionsTotal),
      isNew: index == null,
      removable: index != null && plan.length > 1,
    );
    if (!mounted || r == null) return;
    setState(() {
      _touched = true;
      _clearPlanErrors();
      switch (r) {
        case SectionSaved(:final section):
          if (index == null) {
            plan.add(section);
          } else {
            plan[index] = section;
          }
        case SectionRemoved():
          if (index != null) {
            final gone = plan.removeAt(index);
            // Shu bosqichdagi bandlar birinchi bosqichga o'tadi (bog'lanmagan band qolmasin).
            _checklist = [
              for (final c in _checklist) c.sectionKey == gone.key ? c.copyWith(sectionKey: plan.first.key) : c,
            ];
          }
      }
      _sections = plan;
    });
  }

  // ── Saqlash ───────────────────────────────────────────────────────

  /// Backend qoidalari bilan bir xil tekshiruv ([ProposalRules]): xato o'z maydoni ostida, sahifa birinchisiga
  /// suriladi, pastda — qaysi maydonlar ekani.
  bool _validate() {
    final l = AppLocalizations.of(context);
    final errors = <String, String>{};
    final items = <int, String>{};
    void check(String key, String? message) {
      if (message != null && !errors.containsKey(key)) errors[key] = message;
    }

    String? text(String value, int min) {
      final n = ProposalRules.length(value);
      if (n == 0) return l.commonRequired;
      return n < min ? l.sellerProposalsRationaleShort(min) : null;
    }

    String? list(List<String> values) =>
        values.length > ProposalRules.listMax ? l.sellerProposalsListMax(ProposalRules.listMax) : null;

    var problem = '';
    if (_isNew) {
      check(ProposalField.category, _category == null ? l.commonRequired : null);
      check(ProposalField.title, text(_title.text, ProposalRules.titleMin));
      check(ProposalField.description, text(_description.text, ProposalRules.descriptionMin));
      final price = GroupedDigitsFormatter.digitsOf(_price.text);
      check(
        ProposalField.price,
        price <= 0
            ? l.sellerProposalsPriceInvalid
            : (price > ProposalRules.priceMax
                  ? l.sellerProposalsPriceMax(GroupedDigitsFormatter.format(ProposalRules.priceMax))
                  : null),
      );
      final duration = int.tryParse(_duration.text) ?? 0;
      final most = ProposalRules.durationMax(_unit);
      check(
        ProposalField.duration,
        duration <= 0
            ? l.sellerProposalsDurationInvalid
            : (duration > most ? l.sellerProposalsDurationMax(most) : null),
      );
      check(ProposalField.executor, _executor == null ? l.commonRequired : null);
      check(ProposalField.documents, list(_documents));
      check(ProposalField.terms, list(_terms));
      final plan = _plan;
      if (_checklist.isEmpty) {
        check(ProposalField.checklist, l.sellerProposalsChecklistEmpty);
      } else {
        for (final (i, c) in _checklist.indexed) {
          if (ProposalRules.length(c.executorTitle, newlines: true) < ProposalRules.itemTitleMin) {
            items[i] = l.sellerProposalsRationaleShort(ProposalRules.itemTitleMin);
          }
        }
        for (final i in ProposalRules.orphanItems(plan, _checklist)) {
          items.putIfAbsent(i, () => l.sellerProposalsItemPickSection);
        }
        if (items.isNotEmpty) check(ProposalField.checklist, items.values.first);
        final empty = ProposalRules.emptySections(plan, _checklist);
        if (empty.isNotEmpty) {
          check(
            ProposalField.checklist,
            l.sellerProposalsSectionNoItems(empty.map((s) => '«${_sectionName(l, s)}»').join(', ')),
          );
        }
      }
      final payout = PayoutPlan(sections: plan);
      if (payout.issues.isNotEmpty) check(ProposalField.payout, payoutIssueText(l, payout.issues.first, payout));
    } else {
      check(ProposalField.rationale, text(_rationale.text, ProposalRules.rationaleMin));
      final changes = _changes();
      if (changes.description case final d?) check(ProposalField.description, text(d, ProposalRules.descriptionMin));
      if (_changeDocuments) check(ProposalField.documents, list(_documents));
      if (_changeChecklist && _checklist.isNotEmpty) {
        for (final (i, c) in _checklist.indexed) {
          if (ProposalRules.length(c.executorTitle, newlines: true) < ProposalRules.itemTitleMin) {
            items[i] = l.sellerProposalsRationaleShort(ProposalRules.itemTitleMin);
          }
        }
        for (final i in ProposalRules.orphanItems(_baseSections, _checklist)) {
          items.putIfAbsent(i, () => l.sellerProposalsItemPickSection);
        }
        if (items.isNotEmpty) check(ProposalField.checklist, items.values.first);
        final empty = ProposalRules.emptySections(_baseSections, _checklist);
        if (empty.isNotEmpty) {
          check(
            ProposalField.checklist,
            l.sellerProposalsSectionNoItems(empty.map((s) => '«${_sectionName(l, s)}»').join(', ')),
          );
        }
      }
      if (changes.isEmpty) problem = l.sellerProposalsNoChanges;
    }
    check(ProposalField.ai, _ai.text.trim().isEmpty ? l.commonRequired : null);
    setState(() {
      _errors = errors;
      _itemErrors = items;
      _problem = problem;
    });
    _reveal();
    return errors.isEmpty && items.isEmpty && problem.isEmpty;
  }

  String _sectionName(AppLocalizations l, PayoutSectionDraft s) =>
      s.title.trim().isEmpty ? l.sellerProposalsSectionUntitled : s.title.trim();

  ImprovementChanges _changes() {
    final description = _description.text.trim();
    bool sameList(List<String> a, List<String> b) => a.length == b.length && a.indexed.every((e) => b[e.$1] == e.$2);
    return ImprovementChanges(
      description: description.isNotEmpty && description != _baseDescription ? description : null,
      requiredDocuments: _changeDocuments && !sameList(_documents, _baseDocuments) ? _documents : null,
      checklist: _changeChecklist && _checklist.isNotEmpty ? _checklist : null,
    );
  }

  ServiceDefinition _definition() => ServiceDefinition(
    categoryId: _category ?? '',
    title: _title.text.trim(),
    description: _description.text.trim(),
    basePrice: GroupedDigitsFormatter.digitsOf(_price.text),
    durationValue: int.tryParse(_duration.text) ?? 1,
    durationUnit: _unit,
    executorTypes: [?_executor?.wire],
    requiredDocuments: _documents,
    discoveryTerms: _terms,
    checklist: _checklist,
    payout: PayoutPlan(sections: _plan),
  );

  Future<void> _save() async {
    if (_busy || _done || !_validate()) return;
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final editor = ref.read(proposalEditorProvider);
      _saved = _isNew
          ? await editor.saveService(existing: widget.existing, aiNote: _ai.text, definition: _definition())
          : await editor.saveImprovement(
              existing: widget.existing,
              serviceId: widget.serviceId,
              aiNote: _ai.text,
              rationale: _rationale.text,
              changes: _changes(),
            );
      if (mounted) setState(() => _done = true);
    } catch (e) {
      if (!mounted) return;
      // Backend xatosi o'z maydoniga (`field`, `index`, bosqichlar) — pastda faqat qaysi maydon ekani.
      final r = proposalErrorsOf(
        l,
        Localizations.localeOf(context).toString(),
        e,
        checklist: _checklist,
        sections: _sectionsForItems,
      );
      setState(() {
        _errors = r.fields;
        _itemErrors = r.items;
        _problem = r.general;
      });
      _reveal();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _finish() {
    final saved = _saved;
    if (saved == null || widget.existing != null) {
      context.pop();
      return;
    }
    context.pushReplacement(Routes.sellerProposal(saved.id));
  }

  // ── Ko'rinish ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locked = _busy || _done;
    final head = _isNew
        ? null
        : FormHeadCard(
            icon: AppIcons.duoLightbulb,
            title: widget.serviceName.isEmpty ? l.sellerProposalsKindImprove : serverText(context, widget.serviceName),
            subtitle: l.sellerProposalsImproveLead,
          );
    return FormPage(
      title: widget.existing != null
          ? l.sellerProposalsEdit
          : (_isNew ? l.sellerProposalsNewTitle : l.sellerProposalsImproveTitle),
      icon: AppIcons.duoLightbulb,
      lead: _isNew ? l.sellerProposalsNewLead : '',
      head: head,
      framed: false,
      busy: _busy,
      done: _done,
      onDone: _finish,
      error: _summary(l),
      dirty: _touched,
      confirmLabel: l.sellerProposalsSaveDraft,
      confirmKey: const ValueKey('proposal-save'),
      onConfirm: _save,
      children: _isNew ? _serviceCards(l, locked) : _improvementCards(l, locked),
    );
  }

  List<Widget> _serviceCards(AppLocalizations l, bool locked) {
    final categories = ref.watch(serviceCategoriesProvider);
    final isAdvocate = ref.watch(sessionProvider.select((s) => s.user?.appRole == AppRole.advocate));
    return [
      // «Bu sizga nima beradi» (2026-12-05, egasi) — birinchi kartada, maydonlardan oldin.
      const ProposalBenefitsCard(),
      FormCard(
        title: l.sellerProposalsCardService,
        children: [
          _at(
            ProposalField.category,
            FormSelect<String>(
              key: const ValueKey('proposal-category'),
              label: l.sellerProposalsCategory,
              required: true,
              value: _category,
              placeholder: categories.isLoading ? l.commonLoading : l.sellerProposalsCategoryPick,
              error: _errors['category'],
              prefixIcon: AppIcons.folder,
              options: [
                for (final c in categories.value ?? const [])
                  SelectOption(value: c.id, label: serverText(context, c.title)),
              ],
              onChanged: locked
                  ? null
                  : (v) => setState(() {
                      _category = v;
                      _touched = true;
                      _errors = {..._errors}..remove(ProposalField.category);
                    }),
            ),
          ),
          _at(
            ProposalField.title,
            FormInput(
              key: const ValueKey('proposal-title'),
              controller: _title,
              label: l.sellerProposalsName,
              hint: l.sellerProposalsNameHint,
              required: true,
              enabled: !locked,
              error: _errors[ProposalField.title],
              onChanged: (_) => _clear(ProposalField.title),
              maxLength: 160,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              inputFormatters: [LengthLimitingTextInputFormatter(160)],
            ),
          ),
          _at(
            ProposalField.description,
            FormInput(
              key: const ValueKey('proposal-description'),
              controller: _description,
              label: l.sellerProposalsDescription,
              hint: l.sellerProposalsDescriptionHint,
              // Backend: kamida 20 belgi — yozishdan oldin aytiladi, xato kutilmaydi.
              helper: l.sellerProposalsRationaleShort(ProposalRules.descriptionMin),
              required: true,
              enabled: !locked,
              error: _errors[ProposalField.description],
              onChanged: (_) => _clear(ProposalField.description),
              minLines: 3,
              maxLines: 8,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [LengthLimitingTextInputFormatter(2000)],
            ),
          ),
        ],
      ),
      FormCard(
        title: l.sellerProposalsCardPrice,
        children: [
          _at(
            ProposalField.price,
            FormInput(
              key: const ValueKey('proposal-price'),
              controller: _price,
              label: l.sellerProposalsPrice,
              required: true,
              enabled: !locked,
              error: _errors[ProposalField.price],
              onChanged: (_) => _clear(ProposalField.price),
              keyboardType: TextInputType.number,
              // "350 000 so'm": raqamlar uchtadan, "so'm" doim ko'rinadi (suffixText faqat yozilganda chiqardi).
              suffix: Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    l.sellerProposalsSom,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ),
              ),
              prefix: const Icon(AppIcons.coins, size: 20),
              inputFormatters: const [GroupedDigitsFormatter(maxDigits: 10)],
            ),
          ),
          _at(
            ProposalField.duration,
            FormInput(
              key: const ValueKey('proposal-duration'),
              controller: _duration,
              label: l.sellerProposalsDuration,
              required: true,
              enabled: !locked,
              error: _errors[ProposalField.duration],
              onChanged: (_) => _clear(ProposalField.duration),
              keyboardType: TextInputType.number,
              prefix: const Icon(AppIcons.timer, size: 20),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
            ),
          ),
          FormSelect<DurationUnit>(
            key: const ValueKey('proposal-unit'),
            label: l.sellerProposalsUnit,
            value: _unit,
            prefixIcon: AppIcons.calendar,
            options: [for (final u in DurationUnit.values) SelectOption(value: u, label: durationUnitLabel(l, u))],
            onChanged: locked
                ? null
                : (v) => setState(() {
                    _unit = v;
                    _errors = {..._errors}..remove(ProposalField.duration);
                  }),
          ),
          _at(
            ProposalField.executor,
            FormSelect<ExecutorChoice>(
              key: const ValueKey('proposal-executor'),
              label: l.sellerProposalsExecutor,
              required: true,
              value: _executor,
              error: _errors[ProposalField.executor],
              prefixIcon: AppIcons.person,
              options: [
                for (final e in ExecutorChoice.values)
                  if (isAdvocate || e != ExecutorChoice.advokat) SelectOption(value: e, label: executorLabel(l, e)),
              ],
              onChanged: locked
                  ? null
                  : (v) => setState(() {
                      _executor = v;
                      _errors = {..._errors}..remove(ProposalField.executor);
                    }),
            ),
          ),
        ],
      ),
      _at(
        ProposalField.documents,
        FormCard(
          title: l.sellerProposalsCardDocuments,
          caption: l.sellerProposalsDocumentsCaption,
          children: [
            StringListEditor(
              fieldKey: const ValueKey('proposal-documents'),
              label: l.sellerProposalsDocument,
              hint: l.sellerProposalsDocumentHint,
              items: _documents,
              enabled: !locked,
              maxItems: ProposalRules.listMax,
              error: _errors[ProposalField.documents],
              onChanged: (v) => setState(() {
                _documents = v;
                _touched = true;
                _errors = {..._errors}..remove(ProposalField.documents);
              }),
            ),
          ],
        ),
      ),
      _at(
        ProposalField.terms,
        FormCard(
          title: l.sellerProposalsCardTerms,
          caption: l.sellerProposalsTermsCaption,
          children: [
            StringListEditor(
              fieldKey: const ValueKey('proposal-terms'),
              label: l.sellerProposalsTerm,
              hint: l.sellerProposalsTermHint,
              items: _terms,
              enabled: !locked,
              maxLength: 60,
              maxItems: ProposalRules.listMax,
              error: _errors[ProposalField.terms],
              onChanged: (v) => setState(() {
                _terms = v;
                _touched = true;
                _errors = {..._errors}..remove(ProposalField.terms);
              }),
            ),
          ],
        ),
      ),
      _at(ProposalField.checklist, _checklistCard(l, locked, sections: _plan)),
      _at(
        ProposalField.payout,
        PayoutPlanCard(
          plan: PayoutPlan(sections: _plan),
          enabled: !locked,
          onEdit: _editSection,
          onAdd: _plan.length < ProposalRules.sectionsMax ? () => _editSection(null) : null,
          // Har bosqichdagi bandlar soni — bandsiz bosqich darhol qizil (backend uni rad etadi).
          itemCounts: _checklist.isEmpty
              ? null
              : {for (final s in _plan) s.key: _checklist.where((c) => c.sectionKey == s.key).length},
          error: _errors[ProposalField.payout],
        ),
      ),
      _aiCard(l, locked),
    ];
  }

  List<Widget> _improvementCards(AppLocalizations l, bool locked) => [
    _at(
      ProposalField.rationale,
      FormCard(
        title: l.sellerProposalsCardWhy,
        children: [
          FormInput(
            key: const ValueKey('proposal-rationale'),
            controller: _rationale,
            label: l.sellerProposalsRationale,
            hint: l.sellerProposalsRationaleHint,
            required: true,
            enabled: !locked,
            error: _errors[ProposalField.rationale],
            onChanged: (_) => _clear(ProposalField.rationale),
            minLines: 3,
            maxLines: 8,
            maxLength: 2000,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(2000)],
          ),
        ],
      ),
    ),
    _at(
      ProposalField.description,
      FormCard(
        title: l.sellerProposalsCardDescription,
        children: [
          FormInput(
            key: const ValueKey('proposal-description'),
            controller: _description,
            label: l.sellerProposalsDescription,
            hint: l.sellerProposalsDescriptionHint,
            enabled: !locked,
            error: _errors[ProposalField.description],
            onChanged: (_) => _clear(ProposalField.description),
            minLines: 3,
            maxLines: 10,
            maxLength: 2000,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(2000)],
          ),
        ],
      ),
    ),
    _at(
      ProposalField.documents,
      FormCard(
        title: l.sellerProposalsCardDocuments,
        children: [
          FormSwitch(
            key: const ValueKey('proposal-change-documents'),
            label: l.sellerProposalsChangeDocuments,
            icon: AppIcons.document,
            value: _changeDocuments,
            onChanged: locked ? null : (v) => setState(() => _changeDocuments = v),
          ),
          if (_changeDocuments)
            StringListEditor(
              fieldKey: const ValueKey('proposal-documents'),
              label: l.sellerProposalsDocument,
              hint: l.sellerProposalsDocumentHint,
              items: _documents,
              enabled: !locked,
              maxItems: ProposalRules.listMax,
              error: _errors[ProposalField.documents],
              onChanged: (v) => setState(() {
                _documents = v;
                _touched = true;
                _errors = {..._errors}..remove(ProposalField.documents);
              }),
            ),
        ],
      ),
    ),
    _at(
      ProposalField.checklist,
      FormCard(
        title: l.sellerProposalsCardChecklist,
        children: [
          FormSwitch(
            key: const ValueKey('proposal-change-checklist'),
            label: l.sellerProposalsChangeChecklist,
            icon: AppIcons.checklist,
            value: _changeChecklist,
            onChanged: locked ? null : (v) => setState(() => _changeChecklist = v),
          ),
          if (_changeChecklist) ..._checklistRows(l, locked, _baseSections),
        ],
      ),
    ),
    _aiCard(l, locked),
  ];

  Widget _checklistCard(AppLocalizations l, bool locked, {required List<PayoutSectionDraft> sections}) => FormCard(
    title: l.sellerProposalsCardChecklist,
    caption: l.sellerProposalsChecklistCaption,
    children: _checklistRows(l, locked, sections),
  );

  List<Widget> _checklistRows(AppLocalizations l, bool locked, List<PayoutSectionDraft> sections) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return [
      for (final (i, c) in _checklist.indexed)
        ProposalTapRow(
          key: ValueKey('proposal-item-$i'),
          icon: AppIcons.checklist,
          title: c.executorTitle,
          // Xatoli band — izoh o'rnida qizil sababi (bosilsa — band sahifasi).
          subtitle:
              _itemErrors[i] ??
              [
                c.required ? l.sellerProposalsRequired : l.sellerProposalsOptional,
                if (sections.where((s) => s.key == c.sectionKey).firstOrNull case final s?) _sectionName(l, s),
                for (final m in CheckMethods.extras)
                  if (c.methods.contains(m)) checkMethodLabel(l, m),
              ].join(' · '),
          subtitleColor: _itemErrors.containsKey(i) ? cs.error : null,
          onTap: locked ? null : () => _editItem(i),
        ),
      if (_checklist.length < ProposalRules.checklistMax)
        ProposalTapRow(
          key: const ValueKey('proposal-item-add'),
          icon: AppIcons.add,
          title: l.sellerProposalsItemAdd,
          color: cs.primary,
          onTap: locked ? null : () => _editItem(null),
        ),
      if (_errors[ProposalField.checklist] case final e?)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: FormErrorNote(e, key: const ValueKey('proposal-checklist-error')),
        ),
    ];
  }

  Widget _aiCard(AppLocalizations l, bool locked) => _at(
    ProposalField.ai,
    FormCard(
      title: l.sellerProposalsCardAi,
      children: [
        FormInput(
          key: const ValueKey('proposal-ai'),
          controller: _ai,
          label: l.sellerProposalsAi,
          hint: l.sellerProposalsAiHint,
          required: true,
          enabled: !locked,
          error: _errors[ProposalField.ai],
          onChanged: (_) => _clear(ProposalField.ai),
          minLines: 2,
          maxLines: 6,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          prefix: const Icon(AppIcons.aiFill, size: 20),
          inputFormatters: [LengthLimitingTextInputFormatter(1000)],
        ),
      ],
    ),
  );
}

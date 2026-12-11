import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/application_card.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/inline_action.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/status_chip.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';
import 'package:tezkor_himoya_app/features/seller/logic/proposals/proposals_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/payout_plan_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_labels.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_tap_row.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_bottom_bar.dart';

/// Bitta xizmat taklifi (MD §3.1): tepada raqam, nom va holat; qaytarilgan/rad etilganda tekshiruvchi izohi; xizmat
/// o'zgargan bo'lsa (yaxshilash) — «Yangilash»; keyin mazmun kartalari (xizmat, narx va muddat, hujjatlar, nazorat
/// ro'yxati, to'lov rejasi, TH AI) va jarayon tarixi. Pastda: qoralama yoki qaytarilganda — «Tahrirlash» va
/// «Ko'rib chiqishga yuborish», yuborilganda — «Qaytarib olish».
class ProposalDetailScreen extends ConsumerWidget {
  const ProposalDetailScreen({super.key, required this.proposalId});

  final String proposalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(proposalProvider(proposalId));
    final p = value.value;
    return Scaffold(
      appBar: AppBar(
        title: FormBarTitle(l.sellerProposalsOne),
        actions: [
          // Qoralama va qaytarilgan taklif ham ochiq takliflar soniga kiradi (10 tagacha) — kerak bo'lmasa qaytarib
          // olinadi («⋮» oynasida); yuborilganda bu amal pastdagi tugmada.
          if (p != null && p.status.editable)
            IconButton(
              key: const ValueKey('proposal-more'),
              tooltip: l.sellerProposalsMore,
              onPressed: () => unawaited(_more(context, ref, p.id)),
              icon: const Icon(AppIcons.more),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator.adaptive(
              onRefresh: () =>
                  ref.refresh(proposalProvider(proposalId).future).then<void>((_) {}, onError: (Object _) {}),
              child: AsyncView<ServiceProposal>(
                value: value,
                onRetry: () => ref.invalidate(proposalProvider(proposalId)),
                codes: proposalErrorCodes(l),
                loading: ListView(
                  padding: const EdgeInsets.all(16),
                  children: const [
                    Skeleton(height: 120, radius: 20),
                    SizedBox(height: 12),
                    Skeleton(height: 180, radius: 20),
                  ],
                ),
                data: (p) => _Body(proposal: p),
              ),
            ),
          ),
          if (p != null && (p.status.editable || p.status == ProposalStatus.submitted)) _Actions(proposal: p),
        ],
      ),
    );
  }
}

/// «⋮» oynasi: «Qaytarib olish» (qizil).
Future<void> _more(BuildContext context, WidgetRef ref, String id) async {
  final l = AppLocalizations.of(context);
  final choice = await showSelectSheet<String>(
    context,
    title: l.sellerProposalsOne,
    options: [
      SelectOption(value: 'withdraw', label: l.sellerProposalsWithdraw, icon: AppIcons.undo, destructive: true),
    ],
  );
  if (choice == 'withdraw' && context.mounted) await withdrawProposal(context, ref, id);
}

class _Body extends ConsumerWidget {
  const _Body({required this.proposal});

  final ServiceProposal proposal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = proposal;
    final d = p.definition;
    final cards = <Widget>[
      _Head(proposal: p),
      if (p.reviewNote.isNotEmpty &&
          (p.status == ProposalStatus.changesRequested || p.status == ProposalStatus.rejected))
        _Note(
          key: const ValueKey('proposal-review-note'),
          title: p.status == ProposalStatus.rejected ? l.sellerProposalsRejectedNote : l.sellerProposalsChangesNote,
          text: p.reviewNote,
          danger: p.status == ProposalStatus.rejected,
        ),
      if (p.kind == ProposalKind.improvement && p.baseOutdated && p.status.open) _Outdated(proposal: p),
      if (d != null) ..._serviceCards(context, ref, l, d),
      if (p.kind == ProposalKind.improvement) ..._improvementCards(context, l, p),
      if (p.aiNote.isNotEmpty) _TextCard(title: l.sellerProposalsCardAi, icon: AppIcons.aiFill, text: p.aiNote),
      if (p.history.isNotEmpty) _History(events: p.history),
    ];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        for (final (i, c) in cards.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: FadeSlideIn(
              delay: Duration(milliseconds: 30 * i.clamp(0, 6)),
              child: c,
            ),
          ),
      ],
    );
  }

  List<Widget> _serviceCards(BuildContext context, WidgetRef ref, AppLocalizations l, ServiceDefinition d) {
    final lang = ref.watch(langCodeProvider);
    return [
      _Section(
        title: l.sellerProposalsCardService,
        children: [
          if (d.categoryTitle.isNotEmpty)
            ProposalTapRow(
              icon: AppIcons.folder,
              title: serverText(context, d.categoryTitle),
              subtitle: l.sellerProposalsCategory,
            ),
          if (d.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(d.description, style: Theme.of(context).textTheme.bodyMedium),
            ),
        ],
      ),
      _Section(
        title: l.sellerProposalsCardPrice,
        children: [
          ProposalTapRow(icon: AppIcons.coins, title: formatSom(d.basePrice, lang), subtitle: l.sellerProposalsPrice),
          ProposalTapRow(
            icon: AppIcons.timer,
            title: '${d.durationValue} ${durationUnitLabel(l, d.durationUnit)}',
            subtitle: l.sellerProposalsDuration,
          ),
          if (ExecutorChoice.parse(d.executorTypes) case final e?)
            ProposalTapRow(icon: AppIcons.person, title: executorLabel(l, e), subtitle: l.sellerProposalsExecutor),
        ],
      ),
      if (d.requiredDocuments.isNotEmpty) _Bullets(title: l.sellerProposalsCardDocuments, items: d.requiredDocuments),
      if (d.discoveryTerms.isNotEmpty) _Tags(title: l.sellerProposalsCardTerms, items: d.discoveryTerms),
      if (d.checklist.isNotEmpty) _Checklist(items: d.checklist, sections: d.payout.sections),
      PayoutPlanCard(plan: d.payout),
    ];
  }

  List<Widget> _improvementCards(BuildContext context, AppLocalizations l, ServiceProposal p) => [
    if (p.rationale.isNotEmpty) _TextCard(title: l.sellerProposalsCardWhy, icon: AppIcons.lightbulb, text: p.rationale),
    if (p.changes.description case final t? when t.isNotEmpty)
      _TextCard(title: l.sellerProposalsCardDescription, icon: AppIcons.document, text: t),
    if (p.changes.requiredDocuments case final docs? when docs.isNotEmpty)
      _Bullets(title: l.sellerProposalsCardDocuments, items: docs),
    if (p.changes.checklist case final items? when items.isNotEmpty) _Checklist(items: items, sections: const []),
  ];
}

/// Bosh karta: raqam (nusxa), sana, nom, turi va holat kapsulasi.
class _Head extends StatelessWidget {
  const _Head({required this.proposal});

  final ServiceProposal proposal;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = proposal;
    return ApplicationCard(
      number: p.number,
      title: p.title.isEmpty ? proposalKindLabel(l, p.kind) : serverText(context, p.title),
      date: p.updatedAt ?? p.createdAt,
      leadIcon: proposalKindIcon(p.kind),
      leadText: proposalKindLabel(l, p.kind),
      status: proposalPill(l, p.status),
    );
  }
}

/// Tekshiruvchi izohi.
class _Note extends StatelessWidget {
  const _Note({super.key, required this.title, required this.text, this.danger = false});

  final String title;
  final String text;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = danger ? cs.error : cs.primary;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(danger ? AppIcons.cancelFill : AppIcons.info, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: color),
                ),
                const SizedBox(height: 4),
                Text(text, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Yaxshilanadigan xizmat taklif yozilgandan keyin o'zgargan — «Yangilash» (rebase).
class _Outdated extends ConsumerStatefulWidget {
  const _Outdated({required this.proposal});

  final ServiceProposal proposal;

  @override
  ConsumerState<_Outdated> createState() => _OutdatedState();
}

class _OutdatedState extends ConsumerState<_Outdated> {
  bool _busy = false;

  Future<void> _rebase() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(proposalProvider(widget.proposal.id).notifier).rebase();
      if (mounted) showSnack(context, l.sellerProposalsRebased);
    } catch (e) {
      if (mounted) showErrorSnack(context, e, codes: proposalErrorCodes(l));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FormHeadCard(
      key: const ValueKey('proposal-outdated'),
      icon: AppIcons.duoWarning,
      title: l.sellerProposalsOutdatedTitle,
      subtitle: l.sellerProposalsOutdatedText,
      footer: InlineAction(
        key: const ValueKey('proposal-rebase'),
        label: l.sellerProposalsRebase,
        icon: AppIcons.refresh,
        chevron: false,
        busy: _busy,
        onPressed: _rebase,
      ),
    );
  }
}

/// Sarlavhali oq karta.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 6),
        ...children,
      ],
    ),
  );
}

class _TextCard extends StatelessWidget {
  const _TextCard({required this.title, required this.icon, required this.text});

  final String title;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => _Section(
    title: title,
    children: [Text(text, style: Theme.of(context).textTheme.bodyMedium)],
  );
}

class _Bullets extends StatelessWidget {
  const _Bullets({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return _Section(
      title: title,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hujjat belgisi — ro'yxat bandi, bajarilgan ish emas (✓ emas).
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(AppIcons.document, size: 18, color: cs.primary),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(item, style: Theme.of(context).textTheme.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Qidiruv so'zlari — teg kapsulalari (matn oqimidek o'raladi; bajarilgan band emas).
class _Tags extends StatelessWidget {
  const _Tags({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) => _Section(
    title: title,
    children: [
      const SizedBox(height: 4),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final t in items) StatusChip(label: t, icon: AppIcons.search, wrap: true)],
      ),
    ],
  );
}

class _Checklist extends StatelessWidget {
  const _Checklist({required this.items, required this.sections});

  final List<ChecklistDraft> items;
  final List<PayoutSectionDraft> sections;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _Section(
      title: l.sellerProposalsCardChecklist,
      children: [
        for (final c in items)
          ProposalTapRow(
            icon: AppIcons.checklist,
            title: c.executorTitle,
            // 1-qator — mijoz nima ko'radi; 2-qator — majburiylik va tasdiq usuli; 3-qator — to'lov bosqichi (nomi
            // uzun bo'lsa ham bitta so'z yolg'iz pastga tushmasin).
            subtitle: [
              if (c.clientTitle.isNotEmpty) l.sellerProposalsClientSees(c.clientTitle),
              [
                c.required ? l.sellerProposalsRequired : l.sellerProposalsOptional,
                if (_methodsOf(l, c) case final m when m.isNotEmpty) l.sellerProposalsCheckBy(m),
              ].join(' · '),
              if (sections.where((s) => s.key == c.sectionKey).firstOrNull case final s? when s.title.isNotEmpty)
                l.sellerProposalsStageOf(s.title),
            ].join('\n'),
          ),
      ],
    );
  }
}

/// Qo'shimcha tasdiq usullari ("izoh, fayl"); faqat belgilash — bo'sh.
String _methodsOf(AppLocalizations l, ChecklistDraft c) => [
  for (final m in CheckMethods.extras)
    if (c.methods.contains(m)) checkMethodLabel(l, m).toLowerCase(),
].join(', ');

/// Jarayon tarixi: holat yoki amal, sana, izoh.
class _History extends StatelessWidget {
  const _History({required this.events});

  final List<ProposalEvent> events;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _Section(
      title: l.sellerProposalsHistory,
      children: [
        for (final e in events)
          ProposalTapRow(
            icon: AppIcons.history,
            title: e.status != null ? proposalStatusLabel(l, e.status!) : _actionLabel(l, e.action),
            subtitle: [_when(context, e.at), if (e.note.isNotEmpty) e.note].where((s) => s.isNotEmpty).join(' · '),
          ),
      ],
    );
  }

  /// Bosh kartadagi sana uslubida ("3 dek 2026") va vaqt — "3 dek 2026, 14:30".
  static String _when(BuildContext context, DateTime? at) {
    if (at == null) return '';
    final day = formatDatePattern(at, 'd MMM y', Localizations.localeOf(context).toString()).replaceAll('.', '');
    return '$day, ${formatTime(at)}';
  }

  static String _actionLabel(AppLocalizations l, String action) => switch (action) {
    'created' || 'create' => l.sellerProposalsEventCreated,
    'updated' || 'update' => l.sellerProposalsEventUpdated,
    'rebased' || 'rebase' => l.sellerProposalsEventRebased,
    _ => l.sellerProposalsEventUpdated,
  };
}

/// Taklifni qaytarib olish (tasdiq bilan). true — qaytarib olindi.
Future<bool> withdrawProposal(BuildContext context, WidgetRef ref, String id) async {
  final l = AppLocalizations.of(context);
  final ok = await confirmDialog(
    context,
    icon: AppIcons.undo,
    title: l.sellerProposalsWithdrawTitle,
    message: l.sellerProposalsWithdrawText,
    confirmLabel: l.sellerProposalsWithdraw,
    danger: true,
  );
  if (!ok || !context.mounted) return false;
  try {
    await ref.read(proposalProvider(id).notifier).withdraw();
    if (context.mounted) showSnack(context, l.sellerProposalsWithdrawn);
    return true;
  } catch (e) {
    if (context.mounted) showErrorSnack(context, e, codes: proposalErrorCodes(l));
    return false;
  }
}

/// Pastki amallar: qoralama yoki qaytarilgan — «Tahrirlash» va «Ko'rib chiqishga yuborish»; yuborilgan — «Qaytarib
/// olish» (tasdiq bilan).
class _Actions extends ConsumerStatefulWidget {
  const _Actions({required this.proposal});

  final ServiceProposal proposal;

  @override
  ConsumerState<_Actions> createState() => _ActionsState();
}

class _ActionsState extends ConsumerState<_Actions> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String done) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) showSnack(context, done);
    } catch (e) {
      if (mounted) showErrorSnack(context, e, codes: proposalErrorCodes(l));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    final ok = await confirmDialog(
      context,
      icon: AppIcons.paperPlane,
      title: l.sellerProposalsSubmitTitle,
      message: l.sellerProposalsSubmitText,
      confirmLabel: l.sellerProposalsSubmit,
    );
    if (!ok || !mounted) return;
    await _run(() => ref.read(proposalProvider(widget.proposal.id).notifier).submit(), l.sellerProposalsSubmitted);
  }

  Future<void> _withdraw() async {
    setState(() => _busy = true);
    await withdrawProposal(context, ref, widget.proposal.id);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = widget.proposal;
    if (p.status == ProposalStatus.submitted) {
      return CabinetBottomBar(
        child: WideButton(
          key: const ValueKey('proposal-withdraw'),
          label: l.sellerProposalsWithdraw,
          icon: AppIcons.undo,
          kind: WideButtonKind.dangerOutline,
          busy: _busy,
          onPressed: _busy ? null : _withdraw,
        ),
      );
    }
    final edit = WideButton(
      key: const ValueKey('proposal-edit'),
      label: l.commonEdit,
      kind: WideButtonKind.secondary,
      onPressed: _busy ? null : () => unawaited(context.push(Routes.sellerProposalEdit(p.id))),
    );
    final submit = WideButton(
      key: const ValueKey('proposal-submit'),
      label: l.sellerProposalsSubmit,
      busy: _busy,
      onPressed: _busy ? null : _submit,
    );
    // Ikkala nom yarim enga bir qatorda sig'sa — yonma-yon, aks holda ustma-ust (asosiysi tepada); so'z bo'linmaydi.
    return CabinetBottomBar(
      child: LayoutBuilder(
        builder: (context, c) {
          final half = (c.maxWidth - 10) / 2;
          if (_fits(context, l.commonEdit, half) && _fits(context, l.sellerProposalsSubmit, half)) {
            return Row(
              children: [
                Expanded(child: edit),
                const SizedBox(width: 10),
                Expanded(child: submit),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [submit, const SizedBox(height: 8), edit],
          );
        },
      ),
    );
  }

  /// [label] tugmada (ichki chetlari bilan) [width] ga bir qatorda sig'adimi.
  static bool _fits(BuildContext context, String label, double width) {
    final theme = Theme.of(context);
    final style =
        theme.filledButtonTheme.style?.textStyle?.resolve(const <WidgetState>{}) ?? theme.textTheme.labelLarge;
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w + 40 <= width;
  }
}

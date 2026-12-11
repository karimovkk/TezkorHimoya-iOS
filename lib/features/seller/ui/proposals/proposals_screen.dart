import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/app_user.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/application_card.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/capsule_filter_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/inline_action.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';
import 'package:tezkor_himoya_app/features/seller/logic/proposals/proposals_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/author_share_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_eligibility.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_labels.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_bottom_bar.dart';

/// «Xizmat takliflarim» (2026-12-03 MD §3): tepada qisqa tushuntirish va ochiq takliflar soni (10 tagacha),
/// taklif qila olmasa — sababi va tuzatish havolasi; kapsulalar (kirishda «Hammasi»), ariza kartalari; pastda
/// bitta «Xizmat taklif qilish». Yaxshilash taklifi — Xizmatlarim'dagi xizmat oynasidan.
class ProposalsScreen extends ConsumerStatefulWidget {
  const ProposalsScreen({super.key});

  @override
  ConsumerState<ProposalsScreen> createState() => _ProposalsScreenState();
}

class _ProposalsScreenState extends ConsumerState<ProposalsScreen> {
  ProposalStatus? _status;

  bool get _advocate => ref.read(sessionProvider).user?.appRole == AppRole.advocate;

  Future<void> _create() async {
    final l = AppLocalizations.of(context);
    final eligibility = await ref
        .read(proposalEligibilityProvider(ProposalKind.newService).future)
        .catchError((Object _) => null);
    if (!mounted) return;
    if (eligibility != null && !eligibility.eligible) {
      await showProposalEligibilitySheet(context, eligibility, advocate: _advocate);
      return;
    }
    if (ref.read(proposalsProvider).value?.atLimit ?? false) {
      showSnack(context, l.sellerProposalsErrLimit);
      return;
    }
    unawaited(context.push(Routes.sellerProposalNew()));
  }

  /// Ro'yxat o'qilgan, limit to'lmagan va taklif qila oladi (yo'l yo'q yoki tekshiruv o'tmasa — qoladi).
  static bool _canCreate(ProposalEligibility? e, ProposalPage? page) =>
      page != null && !page.atLimit && (e == null || e.eligible);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final eligibility = ref.watch(proposalEligibilityProvider(ProposalKind.newService)).value;
    return Scaffold(
      appBar: AppBar(title: FormBarTitle(l.sellerProposalsTitle), actions: const [HelpAction(), SizedBox(width: 4)]),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator.adaptive(
              onRefresh: () async {
                ref.invalidate(proposalEligibilityProvider(ProposalKind.newService));
                ref.invalidate(authorShareProvider);
                await ref.refresh(proposalsProvider.future).then<void>((_) {}, onError: (_) {});
              },
              child: AsyncView<ProposalPage>(
                value: ref.watch(proposalsProvider),
                onRetry: () => ref.invalidate(proposalsProvider),
                loading: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      const Skeleton(height: 112, radius: 20),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
                data: (page) => _list(l, page, eligibility),
              ),
            ),
          ),
          // Taklif qila olmasa yoki limit to'lsa — tugma yo'q: yagona amal sabab kartasidagi tuzatish.
          if (_canCreate(eligibility, ref.watch(proposalsProvider).value))
            CabinetBottomBar(
              child: WideButton(
                key: const ValueKey('proposal-create'),
                label: l.sellerProposalsCreate,
                icon: AppIcons.add,
                onPressed: _create,
              ),
            ),
        ],
      ),
    );
  }

  Widget _list(AppLocalizations l, ProposalPage page, ProposalEligibility? eligibility) {
    final counts = <ProposalStatus, int>{};
    for (final p in page.items) {
      counts[p.status] = (counts[p.status] ?? 0) + 1;
    }
    // Tanlangan holat ro'yxatdan yo'qolsa (masalan, yuborildi) — «Hammasi».
    final status = _status != null && counts.containsKey(_status) ? _status : null;
    final shown = [
      for (final p in page.items)
        if (status == null || p.status == status) p,
    ];
    final fix = eligibility == null ? null : eligibilityFix(l, eligibility, advocate: _advocate);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        FadeSlideIn(
          child: _Intro(open: page.openCount, limit: page.openLimit, full: page.atLimit),
        ),
        if (fix != null) ...[
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: const Duration(milliseconds: 40),
            child: FormHeadCard(
              key: const ValueKey('proposal-not-eligible'),
              icon: AppIcons.duoLock,
              title: l.sellerProposalsNotEligibleTitle,
              subtitle: fix.text,
              footer: InlineAction(label: fix.action, onPressed: () => unawaited(context.push(fix.route))),
            ),
          ),
        ],
        const AuthorShareSection(),
        const SizedBox(height: 14),
        if (page.items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: EmptyView(icon: AppIcons.duoLightbulb, message: l.sellerProposalsEmpty),
          )
        else ...[
          CapsuleFilterBar<ProposalStatus?>(
            key: const ValueKey('proposal-filter'),
            value: status,
            semanticLabel: l.sellerProposalsTitle,
            onChanged: (v) => setState(() => _status = v),
            items: [
              CapsuleFilter<ProposalStatus?>(value: null, label: l.commonAll, count: page.items.length),
              for (final s in ProposalStatus.values)
                if (counts[s] case final n?)
                  CapsuleFilter<ProposalStatus?>(value: s, label: proposalStatusLabel(l, s), count: n),
            ],
          ),
          const SizedBox(height: 12),
          FilterSwitcher(
            filterKey: '${status?.wire}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final p in shown)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ApplicationCard(
                      key: ValueKey('proposal-${p.id}'),
                      number: p.number,
                      title: p.title.isEmpty ? proposalKindLabel(l, p.kind) : serverText(context, p.title),
                      date: p.updatedAt,
                      leadIcon: proposalKindIcon(p.kind),
                      leadText: proposalKindLabel(l, p.kind),
                      status: proposalPill(l, p.status),
                      onTap: () => unawaited(context.push(Routes.sellerProposal(p.id))),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Tepadagi qisqa tushuntirish (glifli bosh karta — tor ekranda glif matn ustiga o'tadi, so'z bo'linmaydi) va ochiq
/// takliflar soni.
class _Intro extends StatelessWidget {
  const _Intro({required this.open, required this.limit, required this.full});

  final int open;
  final int limit;

  /// Limit to'lgan: son qizil, ostida nima qilish kerakligi (pastda tugma yo'q).
  final bool full;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return FormHeadCard(
      icon: AppIcons.duoLightbulb,
      title: l.sellerProposalsIntroTitle,
      subtitle: l.sellerProposalsIntroText,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.sellerProposalsOpenCount(open, limit),
            key: const ValueKey('proposal-open-count'),
            style: theme.textTheme.labelLarge?.copyWith(
              color: full ? cs.error : cs.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (full) ...[
            const SizedBox(height: 4),
            Text(
              l.sellerProposalsErrLimit,
              key: const ValueKey('proposal-limit'),
              style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35),
            ),
          ],
        ],
      ),
    );
  }
}

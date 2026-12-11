import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/family_member.dart';
import 'package:tezkor_himoya_app/features/profile/logic/family_controller.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/action_error.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/add_family_sheet.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/bottom_action_bar.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/family_member_tile.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/info_note.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/scrollable_fill.dart';

/// Oila a'zolari: ro'yxat (har biri alohida karta), qo'shish (pastdagi
/// tugma), tarifdan foydalanish ruxsati (402 — avval faol tarif kerak) va
/// o'chirish.
class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});

  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  final _busy = <String>{};

  Future<void> _add() async {
    final added = await showAddFamilyPage(context);
    if (added == true && mounted) showSnack(context, AppLocalizations.of(context).profileSaved);
  }

  Future<void> _toggle(FamilyMember m, bool shared) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy.add(m.id));
    try {
      await ref.read(familyProvider.notifier).setShared(m.id, shared);
    } on ApiError catch (e) {
      if (!mounted) return;
      if (e.isPaymentRequired) {
        // Tarif yo'q: tariflar sahifasini taklif qilamiz.
        final go = await confirmDialog(
          context,
          title: l.profileFamilyShareFailed,
          message: l.profileFamilyPlanRequired,
          confirmLabel: l.profileChoosePlan,
        );
        // Oila qamrovi — "Shaxsiy advokat" tarifining imkoniyati: shu bo'lim ochiladi.
        if (go && mounted) context.push(Routes.plansPersonal);
      } else {
        showActionError(context, l.profileFamilyShareFailed, e);
      }
    } catch (e) {
      if (mounted) showActionError(context, l.profileFamilyShareFailed, e);
    } finally {
      if (mounted) setState(() => _busy.remove(m.id));
    }
  }

  Future<void> _remove(FamilyMember m) async {
    final l = AppLocalizations.of(context);
    final ok = await confirmDialog(
      context,
      title: l.profileFamilyRemoveTitle,
      message: l.profileFamilyRemoveText(m.name),
      confirmLabel: l.commonDelete,
      danger: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy.add(m.id));
    try {
      await ref.read(familyProvider.notifier).remove(m.id);
    } catch (e) {
      if (mounted) showActionError(context, l.profileRemoveFailed, e);
    } finally {
      if (mounted) setState(() => _busy.remove(m.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(actions: const [HelpAction()], title: Text(l.profileMenuFamily)),
      bottomNavigationBar: BottomActionBar(
        child: AppButton(label: l.profileFamilyAdd, icon: AppIcons.personAdd, onPressed: _add),
      ),
      body: RefreshIndicator.adaptive(
        // Xato ekranda ko'rsatiladi.
        onRefresh: () => ref.refresh(familyProvider.future).then<void>((_) {}, onError: (_) {}),
        child: AsyncView<List<FamilyMember>>(
          value: ref.watch(familyProvider),
          onRetry: () => ref.invalidate(familyProvider),
          loading: const _ListSkeleton(),
          isEmpty: (list) => list.isEmpty,
          empty: ScrollableFill(
            child: EmptyView(icon: AppIcons.duoFamily, title: l.profileFamilyEmpty, message: l.profileFamilyEmptyText),
          ),
          data: (list) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              FadeSlideIn(
                child: InfoNote(text: l.profileFamilyShareNote, icon: AppIcons.premium),
              ),
              const SizedBox(height: 14),
              for (final (i, m) in list.indexed) ...[
                if (i > 0) const SizedBox(height: 10),
                FadeSlideIn(
                  delay: Duration(milliseconds: 40 * math.min(i + 1, 6)),
                  child: FamilyMemberTile(
                    member: m,
                    busy: _busy.contains(m.id),
                    onShare: _busy.contains(m.id) ? null : (v) => _toggle(m, v),
                    onRemove: _busy.contains(m.id) ? null : () => _remove(m),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Yuklanish: ikki kartali skelet.
class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
    children: [
      const Skeleton(height: 56, radius: 16),
      for (var i = 0; i < 2; i++) ...[
        const SizedBox(height: 12),
        const AppCard(
          child: Row(
            children: [
              Skeleton(width: 46, height: 46, radius: 23),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Skeleton(width: 150), SizedBox(height: 8), Skeleton(width: 110, height: 12)],
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

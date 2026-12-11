import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/capsule_filter_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/activity_entry.dart';
import 'package:tezkor_himoya_app/features/profile/logic/account_log_controller.dart';
import 'package:tezkor_himoya_app/features/profile/ui/security_events_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/activity_entry_tile.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/profile_page_title.dart';

/// «Hisob faolligi» (web `AccountAudit`, `GET /users/me/activity`): o'z
/// harakatlarim jurnali — qidiruv, guruh kapsulalari (Barchasi · Kirish ·
/// Buyurtmalar · Hujjatlar · Profil · Boshqa, har birida son) va qatorlar.
/// Qidiruv va filtr faqat yuklangan yozuvlar ichida (server so'rovi yo'q).
/// IP va qurilma faqat egasiga ko'rinadi. Xavfsizlik sahifasidan ochiladi.
class AccountActivityScreen extends ConsumerStatefulWidget {
  const AccountActivityScreen({super.key});

  @override
  ConsumerState<AccountActivityScreen> createState() => _AccountActivityScreenState();
}

class _AccountActivityScreenState extends ConsumerState<AccountActivityScreen> {
  /// Bir vaqtda ko'rsatiladigan qatorlar (web `rows.slice(0, 100)`).
  static const maxRows = 100;

  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() => ref.refresh(accountActivityProvider.future).then<void>((_) {}, onError: (_) {});

  void _clear() {
    _search.clear();
    ref.read(activityFilterProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(accountActivityProvider);
    final filter = ref.watch(activityFilterProvider);
    return Scaffold(
      appBar: AppBar(actions: const [HelpAction()], title: ProfilePageTitle(l.profileActivityTitle)),
      body: value.when(
        skipLoadingOnRefresh: true,
        skipLoadingOnReload: true,
        loading: () => const AccountLogSkeleton(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(accountActivityProvider)),
        data: (all) => RefreshIndicator.adaptive(onRefresh: _refresh, child: _body(l, all, filter)),
      ),
    );
  }

  Widget _body(AppLocalizations l, List<ActivityEntry> all, ActivityFilter filter) {
    final bottom = 24 + MediaQuery.paddingOf(context).bottom;
    if (all.isEmpty) {
      return LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: EmptyView(
              icon: AppIcons.duoClock,
              title: l.profileActivityEmptyTitle,
              message: l.profileActivityEmptyText,
            ),
          ),
        ),
      );
    }
    final found = searchActivity(all, filter.query, (a) => activityTitle(l, a));
    final counts = activityGroupCounts(found);
    final rows = groupActivity(found, filter.group);
    final header = <Widget>[
      AccountLogNote(text: l.profileActivityLead),
      const SizedBox(height: 12),
      _ActivitySearchField(controller: _search, onChanged: ref.read(activityFilterProvider.notifier).setQuery),
      const SizedBox(height: 10),
      CapsuleFilterBar<ActivityGroup>(
        items: [
          for (final g in ActivityGroup.values) CapsuleFilter(value: g, label: _groupLabel(l, g), count: counts[g]),
        ],
        value: filter.group,
        onChanged: ref.read(activityFilterProvider.notifier).setGroup,
      ),
      const SizedBox(height: 12),
    ];
    if (rows.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 8, 16, bottom),
        children: [
          ...header,
          EmptyView(
            icon: AppIcons.duoSearch,
            title: l.profileActivityNoMatch,
            message: l.profileActivityNoMatchText,
            action: OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: _clear,
              child: Text(l.profileActivityClear),
            ),
          ),
        ],
      );
    }
    // Web kabi ko'pi bilan 100 qator (qolganini qidiruv yoki filtr toraytiradi).
    final shown = rows.length > maxRows ? rows.sublist(0, maxRows) : rows;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottom),
      children: [
        ...header,
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, a) in shown.indexed) ...[
                if (i > 0) const AccountLogDivider(),
                ActivityEntryTile(entry: a),
              ],
            ],
          ),
        ),
        if (rows.length > shown.length) ...[
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l.profileActivityMore(shown.length, rows.length),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ],
    );
  }

  String _groupLabel(AppLocalizations l, ActivityGroup g) => switch (g) {
    ActivityGroup.all => l.profileActivityGroupAll,
    ActivityGroup.auth => l.profileActivityGroupAuth,
    ActivityGroup.orders => l.profileActivityGroupOrders,
    ActivityGroup.documents => l.profileActivityGroupDocuments,
    ActivityGroup.profile => l.profileActivityGroupProfile,
    ActivityGroup.other => l.profileActivityGroupOther,
  };
}

/// Jurnal qidiruvi: yozilganda ro'yxat darhol toraytiriladi; "×" — tozalash.
class _ActivitySearchField extends StatefulWidget {
  const _ActivitySearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  State<_ActivitySearchField> createState() => _ActivitySearchFieldState();
}

class _ActivitySearchFieldState extends State<_ActivitySearchField> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    OutlineInputBorder border([BorderSide side = BorderSide.none]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: side);
    return TextField(
      controller: widget.controller,
      onChanged: (v) {
        setState(() {});
        widget.onChanged(v);
      },
      textInputAction: TextInputAction.search,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: InputDecoration(
        hintText: l.profileActivitySearchHint,
        hintMaxLines: 2,
        isDense: true,
        filled: true,
        fillColor: dark ? cs.surfaceContainerLow : cs.surface,
        prefixIcon: Icon(AppIcons.search, size: 20, color: cs.onSurfaceVariant),
        suffixIcon: widget.controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: l.profileActivityClear,
                icon: const Icon(AppIcons.close, size: 18),
                onPressed: () {
                  widget.controller.clear();
                  setState(() {});
                  widget.onChanged('');
                },
              ),
        border: border(),
        enabledBorder: dark ? border(BorderSide(color: cs.outlineVariant)) : border(),
        focusedBorder: border(BorderSide(color: cs.primary, width: 1.4)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}

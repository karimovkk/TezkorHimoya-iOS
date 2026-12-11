import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/ui/agent_screen_reporting.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_runtime.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_screens.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/capsule_filter_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/focus_highlight.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/seller_clients/data/models/seller_client.dart';
import 'package:tezkor_himoya_app/features/seller_clients/logic/client_access.dart';
import 'package:tezkor_himoya_app/features/seller_clients/logic/client_groups.dart';
import 'package:tezkor_himoya_app/features/seller_clients/logic/seller_clients_controller.dart';
import 'package:tezkor_himoya_app/features/seller_clients/ui/seller_clients_nav.dart';
import 'package:tezkor_himoya_app/features/seller_clients/ui/widgets/client_page_title.dart';
import 'package:tezkor_himoya_app/features/seller_clients/ui/widgets/client_tile.dart';
import 'package:tezkor_himoya_app/features/seller_clients/ui/widgets/clients_empty_card.dart';
import 'package:tezkor_himoya_app/features/seller_clients/ui/widgets/clients_locked_view.dart';
import 'package:tezkor_himoya_app/features/seller_clients/ui/widgets/clients_search_field.dart';
import 'package:tezkor_himoya_app/features/seller_clients/ui/widgets/clients_skeleton.dart';

/// "Mijozlar" — advokat/yuristning mijozlar bazasi (`GET /lawyers/me/clients`):
/// Tezkor Himoya buyurtmalaridan kelgan va o'zi qo'shgan mijozlar bir joyda.
///
/// 2026-12-02 (egasi namunasi `design/references/2026-12-02/7.png` — Telegram chatlar ro'yxati): oq sahifa,
/// kulrang kapsula qidiruv, ostida Telegram papkalaridek matnli tablar (son nishonlari, tanlangani ostida ko'k
/// chiziq, pastda ingichka chiziq — [CapsuleTone.tabs]), ro'yxat chetdan chetga: katta standart avatar
/// ([ClientAvatar], namuna `8.png`), ism, sana, kulrang qatorlar, faol ishlar — ko'k nishon ([ClientTile]).
///
/// Tepada qidiruv (ism yoki telefon; yo'riqnoma maydonga sig'adigan variant)
/// va kapsula filtr — doim BITTA qator: Hammasi · Faol · So'nggi ·
/// Ziddiyatli (sonlari bilan); kirishda «Hammasi» tanlangan (avtomatik filtr
/// yo'q). Filtr almashganda ro'yxat silliq almashadi ([SliverFilterSwitcher]).
/// "Ziddiyatni tekshirish" — glifli karta, keyin mijoz kartalari
/// ([ClientTile] — bosilsa mijoz kartasi). Bo'sh holat — glifli karta.
/// Pastda bitta ko'k "Mijoz qo'shish" (Tezkor Himoyadan tashqari mijoz).
/// Ro'yxat yuklanganda "Fayllarim"dagi mijoz papkalari fonda tekshiriladi
/// ([sellerClientsProvider]).
///
/// Holatlar: skelet, xato ("Qayta urinish"), bo'sh, ma'lumot; tortib
/// yangilash (xato bo'lsa eski ro'yxat qoladi, qisqa xabar). Tasdiqlanmagan
/// hisob — qulf va "Tasdiqdan o'tish" (so'rov yuborilmaydi); 403 — "bo'lim
/// yopilgan". Tinch turganda kadr yo'q.
///
/// Agent havolasi (2026-12-07, MD §F `clients`): `q` — qidiruv, `focus` — mijoz topilib, ko'rinadigan joyga
/// suriladi va ~2,5 s yoritiladi (yashirgan tab va qidiruv olinadi).
///
/// Web: `components/portal/ClientsPanel.tsx`, `desk/apps/ClientsApp.tsx`.
class SellerClientsScreen extends ConsumerWidget {
  const SellerClientsScreen({super.key, this.link = const {}});

  /// Havola parametrlari (`q`, `focus`).
  final Map<String, String> link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final (open, limited) = ref.watch(sessionProvider.select((s) => (ClientAccess.open(s), s.sellerLimited)));
    if (open) return _Clients(link: link);
    return Scaffold(
      appBar: AppBar(actions: const [HelpAction()], title: ClientPageTitle(l.sellerClientsTitle)),
      body: ClientsLockedView(limited: limited),
    );
  }
}

class _Clients extends ConsumerStatefulWidget {
  const _Clients({this.link = const {}});

  final Map<String, String> link;

  @override
  ConsumerState<_Clients> createState() => _ClientsState();
}

class _ClientsState extends ConsumerState<_Clients> with FocusHighlight<_Clients>, AgentScreenReporting<_Clients> {
  final _search = TextEditingController();
  ClientGroup _group = ClientGroup.all;
  String _query = '';
  bool _adding = false;

  /// Havoladan yoritiladigan mijoz va oxirgi yoritilgani (agentga "tanlangan").
  String _want = '';
  String _selected = '';
  bool _focusing = false;
  bool _queued = false;

  @override
  void initState() {
    super.initState();
    _applyLink();
  }

  @override
  void didUpdateWidget(_Clients oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_sameLink(oldWidget.link, widget.link)) setState(_applyLink);
  }

  static bool _sameLink(Map<String, String> a, Map<String, String> b) =>
      (a['q'] ?? '') == (b['q'] ?? '') && (a['focus'] ?? '') == (b['focus'] ?? '');

  void _applyLink() {
    final q = (widget.link['q'] ?? '').trim();
    final focus = (widget.link['focus'] ?? '').trim();
    if (q.isEmpty && focus.isEmpty) return;
    _group = ClientGroup.all;
    _search.text = q;
    _query = q;
    _want = AgentPlace.validId(focus) ? focus : '';
    _selected = '';
    reportToAgent();
  }

  @override
  String get agentScreen => 'clients';

  @override
  AgentScreenReport agentReport() => AgentScreenReport(
    screen: agentScreen,
    selectedType: _selected.isEmpty ? '' : 'client',
    selectedId: _selected,
    filters: {'group': _group.name, if (_query.trim().isNotEmpty) 'q': _query.trim()},
  );

  void _queueFocus() {
    if (_queued || _focusing) return;
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      if (mounted) unawaited(_focus());
    });
  }

  /// Havoladagi mijozni topib yoritadi; ko'rinmasa — tab va qidiruv olinadi. Natija agentga ([AgentFocusHub]).
  Future<void> _focus() async {
    final id = _want;
    if (id.isEmpty || _focusing || !mounted) return;
    final value = ref.read(sellerClientsProvider);
    final all = value.value;
    final hub = ref.read(agentFocusHubProvider);
    if (all == null) {
      if (value.hasError && !value.isLoading) {
        _want = '';
        hub.report(id, found: false);
      }
      return;
    }
    _want = '';
    if (!all.any((c) => c.id == id)) {
      hub.report(id, found: false);
      return;
    }
    _focusing = true;
    try {
      if (!ClientGroups.shown(all, _group, _query).any((c) => c.id == id)) {
        _search.clear();
        setState(() {
          _group = ClientGroup.all;
          _query = '';
        });
        await Future<void>.delayed(const Duration(milliseconds: 320));
        if (!mounted) return;
      }
      final ok = await focusRow('client', id);
      if (!mounted) return;
      if (ok) _selected = id;
      hub.report(id, found: ok);
      reportToAgent();
    } finally {
      _focusing = false;
    }
  }

  @override
  void dispose() {
    disposeFocus();
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      await ref.read(sellerClientsProvider.notifier).refresh();
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  Future<void> _add() async {
    if (_adding) return;
    _adding = true;
    try {
      final saved = await SellerClientsNav.openForm(context);
      if (!saved || !mounted) return;
      showSnack(context, AppLocalizations.of(context).sellerClientsAdded);
      await _refresh();
    } finally {
      _adding = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(sellerClientsProvider);
    final list = value.value;
    final Widget body;
    var canAdd = true;
    if (list == null) {
      final error = value.error;
      if (value.hasError && error is ApiError && error.isForbidden) {
        canAdd = false;
        body = const ClientsLockedView(limited: false);
      } else if (value.hasError) {
        body = ErrorView(error: error, onRetry: () => ref.invalidate(sellerClientsProvider));
      } else {
        body = const ClientsSkeleton();
      }
    } else {
      body = _list(context, list);
    }
    if (_want.isNotEmpty) _queueFocus();
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Telegram'dagidek oq sahifa (qorong'ida — tema foni).
    final page = dark ? null : cs.surface;
    return Scaffold(
      backgroundColor: page,
      appBar: AppBar(
        backgroundColor: page,
        title: ClientPageTitle(l.sellerClientsTitle),
        actions: [const HelpAction(), const SizedBox(width: 4)],
      ),
      body: body,
      floatingActionButton: canAdd
          ? AgentTarget(
              id: 'advocate.clients.add',
              child: FloatingActionButton.extended(
                key: const ValueKey('seller-clients-add'),
                tooltip: l.sellerClientsAdd,
                onPressed: _add,
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                icon: const Icon(AppIcons.personAdd),
                label: Text(l.sellerClientsAdd),
              ),
            )
          : null,
    );
  }

  Widget _list(BuildContext context, List<SellerClient> all) {
    final l = AppLocalizations.of(context);
    final shown = ClientGroups.shown(all, _group, _query);
    final searching = _query.trim().isNotEmpty;
    const side = EdgeInsets.symmetric(horizontal: 16);
    // Pastdagi "Mijoz qo'shish" tugmasi oxirgi qatorni yopmasin.
    final bottom = 96 + MediaQuery.paddingOf(context).bottom;
    final List<Widget> slivers;
    if (all.isEmpty) {
      slivers = [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, bottom),
          sliver: SliverList.list(
            children: [
              FadeSlideIn(
                child: ClientsEmptyCard(
                  key: const ValueKey('seller-clients-empty'),
                  icon: AppIcons.duoUsers,
                  title: l.sellerClientsEmptyTitle,
                  text: l.sellerClientsEmptyText,
                ),
              ),
            ],
          ),
        ),
      ];
    } else {
      final Widget? empty = shown.isNotEmpty
          ? null
          : ClientsEmptyCard(
              key: ValueKey('seller-clients-empty-${searching ? 'search' : _group.name}'),
              icon: searching ? AppIcons.duoSearch : AppIcons.duoUsers,
              title: searching
                  ? l.sellerClientsNoResults
                  : switch (_group) {
                      ClientGroup.active => l.sellerClientsEmptyActive,
                      ClientGroup.recent => l.sellerClientsEmptyRecent,
                      ClientGroup.all => l.sellerClientsNoResults,
                    },
            );
      final cs = Theme.of(context).colorScheme;
      slivers = [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          sliver: SliverToBoxAdapter(
            child: ClientsSearchField(
              controller: _search,
              onChanged: (v) {
                setState(() => _query = v);
                reportToAgent();
              },
              onClear: () {
                setState(() {
                  _search.clear();
                  _query = '';
                });
                reportToAgent();
              },
            ),
          ),
        ),
        // Telegram papkalaridek tablar: tanlangani ostida ko'k chiziq, butun en bo'ylab ingichka chiziq.
        SliverToBoxAdapter(
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.8), width: 0.6)),
            ),
            child: CapsuleFilterBar<ClientGroup>(
              key: const ValueKey('seller-clients-filters'),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              tone: CapsuleTone.tabs,
              underline: true,
              paddings: CapsuleFilterBar.tabPaddings,
              semanticLabel: l.sellerClientsTitle,
              value: _group,
              onChanged: (g) {
                setState(() => _group = g);
                reportToAgent();
              },
              items: [
                CapsuleFilter(value: ClientGroup.all, label: l.commonAll, count: all.length),
                CapsuleFilter(
                  value: ClientGroup.active,
                  label: l.sellerClientsFilterActive,
                  count: ClientGroups.count(all, ClientGroup.active),
                ),
                CapsuleFilter(value: ClientGroup.recent, label: l.sellerClientsFilterRecent),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(0, empty != null ? 16 : 0, 0, bottom),
          sliver: empty != null
              ? SliverToBoxAdapter(
                  child: Padding(
                    padding: side,
                    child: FilterSwitcher(filterKey: (_group, searching), child: empty),
                  ),
                )
              : SliverFilterSwitcher(
                  filterKey: _group,
                  // Ro'yxat katta bo'lishi mumkin — kartalar ekranga kelganda quriladi.
                  sliver: SliverList.builder(itemCount: shown.length, itemBuilder: (context, i) => _tile(shown, i)),
                ),
        ),
      ];
    }
    return KeyedSubtree(
      key: focusRoot,
      child: RefreshIndicator.adaptive(
        onRefresh: _refresh,
        child: AgentTarget(
          id: 'advocate.clients',
          child: CustomScrollView(
            key: const ValueKey('seller-clients-list'),
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: slivers,
          ),
        ),
      ),
    );
  }

  Widget _tile(List<SellerClient> rows, int i) {
    final c = rows[i];
    final last = i == rows.length - 1;
    // Telegram'dagidek: qatorlar chetdan chetga, sahifa fonida; ajratuvchi chiziq matn boshidan.
    final t = KeyedSubtree(
      key: FocusHighlight.focusKey('client', c.id),
      child: FocusGlow(
        lit: isLit(c.id),
        radius: 12,
        child: Material(
          type: MaterialType.transparency,
          child: ClientTile(
            key: ValueKey('seller-client-${c.id}'),
            client: c,
            divider: !last,
            onTap: () => SellerClientsNav.openClient(context, c.id),
          ),
        ),
      ),
    );
    // Birinchi oltitasi navbat bilan yumshoq chiqadi (faqat sahifa ochilganda).
    return i < 6
        ? FadeSlideIn(
            delay: Duration(milliseconds: 40 * i),
            child: t,
          )
        : t;
  }
}

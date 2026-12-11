import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/chats_button.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';
import 'package:tezkor_himoya_app/core/widgets/notification_bell.dart';
import 'package:tezkor_himoya_app/core/widgets/search_filter_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

import 'package:tezkor_himoya_app/features/orders/data/models/market_order.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_case.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_filter.dart';
import 'package:tezkor_himoya_app/features/orders/logic/orders_controller.dart';
import 'package:tezkor_himoya_app/features/orders/logic/orders_state.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_list_skeleton.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_tile.dart';

/// «Arizalarim» — mijozning xizmat buyurtmalari (`GET /marketplace/me/orders?role_view=client`, sahifalab, pastga
/// yetganda keyingi sahifa).
///
/// - 2026-11-18 dan pastki menyudagi bo'lim: sarlavhada "Xabarlar" (o'qilmaganlar soni bilan) va bildirishnomalar.
///   iOS'da kontent shisha menyu ostidan o'tadi — ro'yxat va bo'sh holat pastdan shuncha joy qoldiradi.
/// - 2026-12-02 (egasi: "buyurtmalarim pageni nomi arizalarim bo'lsin, dizayni bu ko'rinishda" — namuna
///   `design/references/2026-12-02/9.png`): tepada qidiruv ("Ariza raqami yoki xizmat nomi") va filtr tugmasi
///   (pastki oyna: Hammasi / Faol / Yakunlangan; sahifa doim «Hammasi» bilan ochiladi), ostida ariza kartalari
///   ([OrderTile]: "№ raqam", sana, nom, mutaxassis, holat kapsulasi). Amallar (to'lash, tanlash, chat) — buyurtma
///   sahifasida; baholash oynasi ochiq kartа — sahifani baholash bo'limiga surib ochadi.
/// - Filtr ichida navbat mijozda bo'lgan arizalar (to'lash, davomini tanlash, baholash) birinchi turadi; qolgani
///   backend tartibida. Tepaga faqat birinchi sahifadagilar chiqadi: keyingi sahifa yuklanganda o'qilayotgan kartalar
///   sakramaydi. Filtr almashganda ro'yxat silliq almashadi ([FilterSwitcher]); qidiruv — joyida.
/// - Birinchi 6 tasi ketma-ket yumshoq chiqadi. Yuklanayotganda — skelet.
/// - Pastga tortib yangilash; buyurtma hodisalarida ro'yxat o'zi yangilanadi.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  OrderFilter _filter = OrderFilter.all;
  final _query = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _pickFilter() async {
    final l = AppLocalizations.of(context);
    final picked = await showSelectSheet<OrderFilter>(
      context,
      title: l.ordersFilterTitle,
      selected: _filter,
      options: [
        SelectOption(value: OrderFilter.all, label: l.ordersTabAll, icon: AppIcons.checklist),
        SelectOption(value: OrderFilter.active, label: l.ordersTabActive, icon: AppIcons.schedule),
        SelectOption(value: OrderFilter.done, label: l.ordersTabCompleted, icon: AppIcons.success),
      ],
    );
    if (picked != null && mounted) setState(() => _filter = picked);
  }

  /// Filtrdagi buyurtmalar: navbat mijozda bo'lganlari birinchi, qolgani o'z
  /// tartibida. Tepaga faqat [head] (birinchi sahifa) ichidagilar chiqadi —
  /// keyingi sahifadagisi o'z joyida qoladi (ro'yxat tepasi sakramaydi).
  static List<MarketOrder> _ordered(Iterable<MarketOrder> orders, Set<String> head) {
    final now = DateTime.now().toUtc();
    final first = <MarketOrder>[];
    final rest = <MarketOrder>[];
    for (final o in orders) {
      (head.contains(o.id) && OrderCase.of(o).needsYouAt(now) ? first : rest).add(o);
    }
    return [...first, ...rest];
  }

  Future<void> _refresh() async {
    try {
      await ref.read(ordersProvider.notifier).refresh();
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final orders = ref.watch(ordersProvider);
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        // Uzun nom ("My applications") tor ekranda kesilmaydi — sig'guncha kichrayadi.
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(l.ordersTitle),
        ),
        actions: const [ChatsButton(), NotificationBell(), SizedBox(width: 4), HelpAction()],
      ),
      body: AsyncView<OrdersState>(
        value: orders,
        onRetry: () => ref.invalidate(ordersProvider),
        loading: const OrderListSkeleton(),
        isEmpty: (s) => s.items.isEmpty,
        empty: _NoOrders(onRefresh: _refresh),
        data: (s) => _list(context, s),
      ),
    );
  }

  Widget _list(BuildContext context, OrdersState s) {
    final l = AppLocalizations.of(context);
    final notifier = ref.read(ordersProvider.notifier);
    final q = _q.trim();
    String display(String t) => serverText(context, t);
    final shown = _ordered(s.items.where((o) => _filter.matches(o) && orderMatchesQuery(o, q, display: display)), {
      for (final o in s.head) o.id,
    });
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: SearchFilterBar(
            key: const ValueKey('orders-search'),
            controller: _query,
            hints: l.ordersSearchHints,
            onChanged: (v) => setState(() => _q = v),
            onFilters: _pickFilter,
            filterCount: _filter == OrderFilter.all ? 0 : 1,
          ),
        ),
        Expanded(
          child: RefreshIndicator.adaptive(
            onRefresh: _refresh,
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n.depth == 0 && n.metrics.extentAfter < 400 && s.hasMore && !s.loadingMore && s.moreError == null) {
                  unawaited(notifier.loadMore());
                }
                return false;
              },
              child: FilterSwitcher(
                filterKey: _filter,
                alignment: Alignment.topCenter,
                child: ListView.builder(
                  key: ValueKey(_filter),
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(16, 2, 16, 24 + bottom),
                  itemCount: shown.length + 1,
                  itemBuilder: (context, i) {
                    if (i == shown.length) {
                      return _Footer(
                        empty: shown.isEmpty,
                        emptyText: q.isEmpty ? l.ordersEmptyTab : l.ordersSearchEmpty,
                        emptyIcon: q.isEmpty ? AppIcons.checklist : AppIcons.search,
                        loading: s.loadingMore,
                        failed: s.moreError != null,
                        hasMore: s.hasMore,
                        onMore: notifier.loadMore,
                      );
                    }
                    final o = shown[i];
                    final tile = Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OrderTile(
                        key: ValueKey(o.id),
                        order: o,
                        onTap: () => context.push(Routes.order(o.id)),
                        // Baholash oynasi ochiq — sahifa baholash bo'limiga surilgan holda.
                        onRate: () => context.push(Routes.orderRate(o.id)),
                      ),
                    );
                    // Faqat birinchi ekrandagilar ketma-ket chiqadi.
                    return i < 6
                        ? FadeSlideIn(
                            delay: Duration(milliseconds: 40 * i),
                            child: tile,
                          )
                        : tile;
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Hali birorta buyurtma yo'q: jonli "Buyurtmalar" belgisi, izoh va
/// "Xizmatlarni ko'rish" (Xizmatlar tabi — yo'nalish kartalari). Pastga tortib
/// yangilash shu holatda ham ishlaydi.
class _NoOrders extends StatelessWidget {
  const _NoOrders({required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Tab ildizi: iOS'da shisha menyu ostidagi joy — izoh ko'rinadigan qismda o'rtada.
    final bottom = MediaQuery.paddingOf(context).bottom;
    return RefreshIndicator.adaptive(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: bottom),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: math.max(0.0, c.maxHeight - bottom)),
            child: EmptyView(
              icon: AppIcons.checklist,
              title: l.ordersEmptyTitle,
              message: l.ordersEmptyText,
              action: FilledButton.icon(
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                onPressed: () => context.go(Routes.lawyersFiltered(view: 'areas')),
                icon: const Icon(AppIcons.lawyersNav, size: 20),
                label: Text(l.ordersEmptyCta, textAlign: TextAlign.center),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ro'yxat oxiri: filtrda yoki qidiruvda ariza yo'qligi, keyingi sahifa yuklanishi yoki xatosi.
class _Footer extends StatelessWidget {
  const _Footer({
    required this.empty,
    required this.emptyText,
    required this.emptyIcon,
    required this.loading,
    required this.failed,
    required this.hasMore,
    required this.onMore,
  });

  final bool empty;
  final String emptyText;
  final IconData emptyIcon;
  final bool loading;
  final bool failed;
  final bool hasMore;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2.4, strokeCap: StrokeCap.round),
          ),
        ),
      );
    }
    return Column(
      children: [
        if (empty)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 56, 24, 8),
            child: Column(
              children: [
                // `EmptyView` bilan bir o'lchamda (boshqa bo'sh holatlardan sakramasin).
                IconBadge(icon: emptyIcon, size: EmptyView.badgeSize),
                const SizedBox(height: EmptyView.badgeGap),
                Text(
                  emptyText,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        if (failed || (empty && hasMore))
          TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: onMore,
            icon: Icon(failed ? AppIcons.refresh : AppIcons.arrowDown, size: 18),
            label: Text(failed ? l.commonRetry : l.commonLoadMore),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}

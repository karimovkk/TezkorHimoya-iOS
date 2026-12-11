import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/agent_providers.dart' show agentKnownClosed;
import 'package:tezkor_himoya_app/core/agent/ui/agent_screen_reporting.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_runtime.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_screens.dart';
import 'package:tezkor_himoya_app/core/widgets/click_pay_card.dart';
import 'package:tezkor_himoya_app/core/payments/click_pay_controller.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/focus_highlight.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/notifications/data/models/notification_category.dart';
import 'package:tezkor_himoya_app/features/notifications/data/models/notification_item.dart';
import 'package:tezkor_himoya_app/features/notifications/logic/notification_counts_provider.dart';
import 'package:tezkor_himoya_app/features/notifications/logic/notification_filter_controller.dart';
import 'package:tezkor_himoya_app/features/notifications/logic/notification_route.dart';
import 'package:tezkor_himoya_app/features/notifications/logic/notifications_controller.dart';
import 'package:tezkor_himoya_app/features/notifications/logic/notifications_page.dart';
import 'package:tezkor_himoya_app/features/notifications/ui/widgets/notification_day.dart';
import 'package:tezkor_himoya_app/features/notifications/ui/widgets/notification_day_group.dart';
import 'package:tezkor_himoya_app/features/notifications/ui/widgets/notification_filter_bar.dart';
import 'package:tezkor_himoya_app/features/notifications/ui/widgets/notification_search.dart';
import 'package:tezkor_himoya_app/features/notifications/ui/widgets/notifications_skeleton.dart';

/// Bildirishnomalar (ikkala rol uchun): bo'lim filtri (Hammasi, Buyurtmalar,
/// To'lovlar, Xabarlar, Hujjatlar — 2026-11-18), kunlar bo'yicha guruhlangan
/// kartalar, sahifalash, jonli yangilar. Kanal nusxalari bitta elementga
/// yig'ilgan; ochilganda hammasi o'qilgan deb belgilanadi va tegishli ekran
/// ochiladi (pastki menyu bo'limi bo'lsa — o'sha tabga o'tib). Filtr ostida
/// qidiruv (2026-11-23): yuklanganlar ichida, ekrandagi sarlavha va matn
/// bo'yicha — serverga yuborilmaydi.
///
/// Agent havolasi (2026-12-07, MD §F `notifications`, §I.3): `category` — bo'lim oldindan tanlanadi, `focus` —
/// bildirishnoma topiladi (yashirgan bo'lim va
/// qidiruv olinadi, kerak bo'lsa keyingi sahifalar o'qiladi), ko'rinadigan joyga suriladi va ~2,5 s yoritiladi.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key, this.link = const {}});

  /// Havola parametrlari (`focus`).
  final Map<String, String> link;

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen>
    with FocusHighlight<NotificationsScreen>, AgentScreenReporting<NotificationsScreen> {
  final _scroll = ScrollController();

  /// Havoladan yoritiladigan bildirishnoma, qidiruvda o'qilgan qo'shimcha sahifalar va yoritilgani.
  String _want = '';
  int _pagesRead = 0;
  String _litItem = '';
  bool _focusing = false;
  bool _focusQueued = false;

  /// Topilmasa ko'pi bilan shuncha qo'shimcha sahifa o'qiladi.
  static const _maxExtraPages = 4;

  @override
  String get agentScreen => 'notifications';

  @override
  AgentScreenReport agentReport() => AgentScreenReport(
    screen: agentScreen,
    filters: {
      if (ref.read(notificationFilterProvider).category case final c?) 'category': c.name,
      if (ref.read(notificationSearchProvider).trim().isNotEmpty) 'q': ref.read(notificationSearchProvider).trim(),
    },
  );

  void _queueFocus() {
    if (_focusQueued || _focusing) return;
    _focusQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusQueued = false;
      if (mounted) unawaited(_focus());
    });
  }

  /// Havoladagi bildirishnomani topib yoritadi; natija agentga ([AgentFocusHub]).
  Future<void> _focus() async {
    final id = _want;
    if (id.isEmpty || _focusing || !mounted) return;
    final value = ref.read(notificationsProvider);
    if (value.isReloading || (value.isLoading && !value.hasValue)) return;
    final hub = ref.read(agentFocusHubProvider);
    final page = value.value;
    if (page == null) {
      if (value.hasError) {
        _want = '';
        hub.report(id, found: false);
      }
      return;
    }
    NotificationItem? item;
    for (final i in page.items) {
      if (i.id == id || i.ids.contains(id)) item ??= i;
    }
    if (item == null) {
      // Keyingi sahifalarda bo'lishi mumkin (ro'yxat yangidan eskiga).
      if (page.hasMore && page.moreError == null && _pagesRead < _maxExtraPages) {
        _pagesRead++;
        _focusing = true;
        try {
          await ref.read(notificationsProvider.notifier).loadMore();
        } catch (_) {
        } finally {
          _focusing = false;
        }
        if (mounted) _queueFocus();
        return;
      }
      _want = '';
      hub.report(id, found: false);
      return;
    }
    _focusing = true;
    try {
      final filter = ref.read(notificationFilterProvider);
      final query = ref.read(notificationSearchProvider);
      final l = AppLocalizations.of(context);
      final hidden =
          (filter.category != null && filter.category != item.category) ||
          (query.trim().isNotEmpty && !notificationsMatching(l, [item], query).contains(item));
      if (hidden) {
        // Bo'lim almashsa ro'yxat qayta o'qiladi — tayyor bo'lgach yana.
        final reload = filter.category != null;
        ref.read(notificationSearchProvider.notifier).clear();
        ref.read(notificationFilterProvider.notifier).setCategory(null);
        if (reload) return;
        await Future<void>.delayed(const Duration(milliseconds: 340));
        if (!mounted) return;
      }
      _want = '';
      final ok = await focusRow('notification', item.id);
      if (!mounted) return;
      if (ok) setState(() => _litItem = item!.id);
      hub.report(id, found: ok);
      reportToAgent();
    } finally {
      _focusing = false;
    }
  }

  @override
  void initState() {
    super.initState();
    final focus = (widget.link['focus'] ?? '').trim();
    _want = AgentPlace.validId(focus) ? focus : '';
    // `?category=` — faqat havola bo'limni oldindan tanlaydi (kirishda odatda «Hammasi»). Havola (agent) ko'rinishni
    // to'liq belgilaydi: bo'limsiz havolada oldingi bo'lim qolib ketmaydi (sahifa o'rnida almashtirilganda filtr
    // provayderi yopilmay qolardi).
    final category = NotificationCategory.fromWire(widget.link['category'] ?? '');
    if (category != null || _want.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (ref.read(notificationFilterProvider).category == category) return;
        ref.read(notificationFilterProvider.notifier).setCategory(category);
      });
    }
    _scroll.addListener(() {
      if (!_scroll.hasClients || _scroll.position.extentAfter >= 400) return;
      // Xatodan keyin avtomatik qayta urinilmaydi — pastdagi tugma bilan.
      final page = ref.read(notificationsProvider).value;
      if (page == null || page.moreError != null) return;
      unawaited(ref.read(notificationsProvider.notifier).loadMore());
    });
  }

  @override
  void dispose() {
    disposeFocus();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      await ref.read(notificationsProvider.notifier).refresh();
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  void _open(NotificationItem item) {
    unawaited(ref.read(notificationsProvider.notifier).markRead(item));
    // To'lov kartasi (Click yoki ATMOS — MOBILE §1.3): SOS to'lovi va advokat
    // so'ragan qo'shimcha to'lov, har biri o'z domeni bilan
    // ([notificationPaymentOf]); havola server ma'lumotidan, o'zgarmagan holda.
    final pay = notificationPaymentOf(item.event, item.data);
    if (pay != null) {
      unawaited(_openClick(pay, item.createdAt));
      return;
    }
    final route = notificationRoute(item, ref.read(sessionProvider));
    if (route == null) return;
    // «AI yordamchi» shu hisobga yopiqligi ma'lum (pilotda emas, kd2.md): sahifa ochilib-yopilmasin.
    if (route == Routes.agent && agentKnownClosed(ref)) return;
    // Pastki menyu bo'limi (buyurtmalar, so'rovlar, chatlar ro'yxati) — `go`:
    // shu sahifa ustiga `push` qilinsa router buziladi.
    if (Routes.isTabRoot(route)) {
      context.go(route);
    } else {
      unawaited(context.push(route));
    }
  }

  /// [issuedAt] — bildirishnoma vaqti: havola shundan beri eskirgan bo'lishi
  /// mumkin (18 daqiqa); vaqt noma'lum bo'lsa — eskirgan deb, avval yangisi olinadi.
  /// Ilova oynalarining umumiy qobig'ida ([showActionSheet]): ildiz navigatori,
  /// tutqich va pastki xavfsiz hudud.
  Future<void> _openClick(NotificationPayment pay, DateTime? issuedAt) {
    void refresh() => unawaited(ref.read(notificationsProvider.notifier).refresh());
    return showActionSheet<void>(
      context,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: SingleChildScrollView(
          child: ClickPayCard(
            args: ClickPayArgs(
              payment: pay.payment,
              domainType: pay.domainType,
              domainId: pay.domainId,
              issuedAt: issuedAt ?? DateTime.fromMillisecondsSinceEpoch(0),
            ),
            onPaid: refresh,
            onRefresh: refresh,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final filter = ref.watch(notificationFilterProvider);
    final current = ref.watch(notificationsProvider);
    // Filtr almashdi (qayta yuklash): yangi sahifa kelguncha eski filtrning
    // qatorlari emas, "yuklanmoqda" ko'rsatiladi (web ham shunday).
    final value = current.isReloading ? const AsyncLoading<NotificationsPage>() : current;
    final page = value.value;
    final server = ref.watch(notificationCountsProvider).value;
    // Ro'yxat to'liq yuklangan va qidirilmayapti — o'qilganlar nishonda qolmasin.
    final counts = server == null || page == null || current.isReloading
        ? server
        : server.withLoaded(
            [for (final i in page.items) (category: i.category, read: i.read)],
            complete: !page.hasMore,
            shown: filter.category,
          );
    // Qidiruv (w3-account): yuklanganlar ichida, serverga yuborilmaydi.
    final query = ref.watch(notificationSearchProvider);
    // Hech narsa yo'q va qidirilmayapti — qidiruv maydoni ham kerak emas.
    final searchable = query.isNotEmpty || !(value.hasValue && value.requireValue.items.isEmpty);
    final hasUnread = value.value?.hasUnread ?? false;
    final emptyText = filter.category != null ? l.notificationsNoMatch : l.notificationsEmpty;
    if (_want.isNotEmpty) _queueFocus();
    // Matnning birinchi qatori — sarlavha, qolgani — izoh.
    final emptyLines = emptyText.split('\n');

    return Scaffold(
      appBar: AppBar(
        // Nom "…" bilan kesilmaydi (kirill, tor ekran, katta matn) — biroz kichrayadi.
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(l.notificationsTitle, maxLines: 1),
        ),
        actions: [
          if (hasUnread)
            IconButton(
              tooltip: filter.allCategories ? l.notificationsMarkAll : l.notificationsMarkShown,
              onPressed: () => ref.read(notificationsProvider.notifier).markAllShown(),
              icon: const Icon(AppIcons.checks),
            ),
          IconButton(
            tooltip: l.notificationsSettings,
            onPressed: () => context.push(Routes.settingsNotifications),
            icon: const Icon(AppIcons.settings),
          ),
          const HelpAction(),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          NotificationFilterBar(
            selected: filter.category,
            counts: counts,
            onSelected: (c) {
              ref.read(notificationFilterProvider.notifier).setCategory(c);
              reportToAgent();
            },
          ),
          if (searchable) const Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 8), child: NotificationSearchField()),
          // Bo'lim almashganda ro'yxat silliq almashadi (eski so'nadi, yangisi — skelet, keyin
          // ma'lumot — pastdan ko'tariladi); bir bo'lim ichida yangilanish — joyida.
          Expanded(
            key: focusRoot,
            child: FilterSwitcher(
              filterKey: filter.category,
              child: AsyncView<NotificationsPage>(
                value: value,
                onRetry: () => ref.invalidate(notificationsProvider),
                loading: const NotificationsSkeleton(),
                isEmpty: (page) => page.items.isEmpty,
                empty: RefreshIndicator.adaptive(
                  onRefresh: _refresh,
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: EmptyView(
                          icon: AppIcons.duoBell,
                          title: emptyLines.length > 1 ? emptyLines.first.replaceFirst(RegExp(r'\.$'), '') : null,
                          message: emptyLines.length > 1 ? emptyLines.skip(1).join('\n') : emptyText,
                        ),
                      ),
                    ),
                  ),
                ),
                data: (page) => _list(page, query),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(NotificationsPage page, String query) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final searching = query.trim().isNotEmpty;
    final items = notificationsMatching(l, page.items, query);
    // Yuklanganlar ichida mos yo'q va boshqa sahifa ham yo'q — "topilmadi".
    if (searching && items.isEmpty && !page.hasMore) {
      return RefreshIndicator.adaptive(
        onRefresh: _refresh,
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: const NotificationSearchEmpty(),
            ),
          ),
        ),
      );
    }
    final groups = groupNotificationsByDay(items);
    return RefreshIndicator.adaptive(
      onRefresh: _refresh,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        itemCount: groups.length + (page.hasMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i < groups.length) {
            final g = groups[i];
            final group = Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 20),
              child: NotificationDayGroup(
                label: notificationDayLabel(l, g.day, lang, now),
                items: g.items,
                onOpen: _open,
                lit: isLit(_litItem) ? _litItem : '',
              ),
            );
            // Birinchi kunlar ketma-ket yumshoq paydo bo'ladi.
            return KeyedSubtree(
              key: ValueKey(g.day),
              child: i < 6
                  ? FadeSlideIn(
                      delay: Duration(milliseconds: 40 * i),
                      child: group,
                    )
                  : group,
            );
          }
          final theme = Theme.of(context);
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Column(
              children: [
                // Qidiruv faqat yuklanganlar ichida — ko'proq yuklash ham mumkin.
                if (searching) ...[
                  Text(
                    l.notificationsSearchLoadedOnly,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                ],
                Center(
                  child: page.loadingMore
                      ? const SizedBox.square(
                          dimension: 26,
                          child: CircularProgressIndicator(strokeWidth: 2.4, strokeCap: StrokeCap.round),
                        )
                      : TextButton.icon(
                          onPressed: () => ref.read(notificationsProvider.notifier).loadMore(),
                          icon: Icon(page.moreError != null ? AppIcons.refresh : AppIcons.arrowDown, size: 18),
                          label: Text(page.moreError != null ? l.commonRetry : l.commonLoadMore),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

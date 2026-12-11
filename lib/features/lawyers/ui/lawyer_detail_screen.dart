import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/lawyer_profile.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/client_order_ref.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_seller.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_seller_detail.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_service.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/display_names.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/lawyer_achievements_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/lawyer_detail_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_labels.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_style.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/achievements_section.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/lawyer_detail_bottom_bar.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/lawyer_detail_skeleton.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/notice_banner.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/rating_breakdown_section.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/review_tile.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/reviews_empty_card.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/safe_purchase_card.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/seller_about_section.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/seller_header.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/seller_service_tile.dart';

/// Mutaxassis profili: `GET /marketplace/lawyers/{id}` (sharhlar bilan),
/// xizmatlar (`/services`), reyting tarkibi, yutuqlar, sharhlar.
///
/// - Tepada sarlavha kartasi; pastga aylantirilganda ism `AppBar` da
///   yumshoq paydo bo'ladi.
/// - Pastda qotirilgan panel: "Maxfiy chat" (pullik xususiy chat oynasi) va
///   asosiy amal — bitta xizmat bo'lsa "Sotib olish", bo'lmasa "Xizmat
///   tanlash" (xizmatlar bo'limiga silliq suriladi).
/// - Litsenziya raqami, ma'lumoti va tekshiruv holati ko'rsatilmaydi.
/// - Xarid yopiq: o'z profili, mijoz bo'lmagan akkaunt, tasdiqlanmagan yoki band sotuvchi.
/// - Xizmat qatori → xizmat sahifasi ([Routes.lawyerService], 2026-11-19);
///   "Sotib olish" tugmalari → to'g'ridan-to'g'ri xarid formasi
///   ([Routes.lawyerServiceBuy]) — tugma nomi xaridni va'da qiladi.
class LawyerDetailScreen extends ConsumerStatefulWidget {
  const LawyerDetailScreen({super.key, required this.lawyerId});

  final String lawyerId;

  @override
  ConsumerState<LawyerDetailScreen> createState() => _LawyerDetailScreenState();
}

class _LawyerDetailScreenState extends ConsumerState<LawyerDetailScreen> {
  final _scroll = ScrollController();
  final _servicesKey = GlobalKey();

  /// Sarlavha kartasidan o'tilganda ism `AppBar` da ko'rinadi.
  final _titleShown = ValueNotifier(false);

  String get _id => widget.lawyerId;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => _titleShown.value = _scroll.hasClients && _scroll.offset > 170);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _titleShown.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(lawyerServicesProvider(_id));
    ref.invalidate(lawyerRatingProvider(_id));
    ref.invalidate(lawyerAchievementsProvider(_id));
    ref.invalidate(openOrdersByServiceProvider);
    ref.invalidate(lawyerDetailProvider(_id));
    try {
      await ref.read(lawyerDetailProvider(_id).future);
    } catch (_) {
      // Xato ekranda ko'rsatiladi.
    }
  }

  /// Xarid nima uchun yopiq ('' — ochiq). Qoida — [purchaseBlockedReason]
  /// (xizmat sahifasi bilan umumiy).
  static String blockedReason(AppLocalizations l, SessionState session, MarketSeller seller) =>
      purchaseBlockedReason(l, session.user, seller);

  /// Xizmatlar bo'limiga silliq suriladi.
  void _toServices() {
    final ctx = _servicesKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: motionOf(context, const Duration(milliseconds: 450)),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final detail = ref.watch(lawyerDetailProvider(_id));
    final notFound = !detail.hasValue && detail.error is ApiError && (detail.error as ApiError).isNotFound;
    final d = detail.value;

    // Xarid holati (panel va xizmatlar uchun bir xil).
    final session = ref.watch(sessionProvider);
    final seller = d?.seller;
    final blocked = seller == null ? '' : blockedReason(l, session, seller);
    final services = seller == null
        ? const <MarketService>[]
        : ref.watch(lawyerServicesProvider(_id)).value ?? seller.services;
    final isClient = session.user?.isClient ?? false;
    final bought = seller != null && isClient && blocked.isEmpty
        ? ref.watch(openOrdersByServiceProvider).value ?? const <String, ClientOrderRef>{}
        : const <String, ClientOrderRef>{};
    final showChat = seller != null && isClient && seller.verified && session.user?.id != seller.userId;

    String? primaryLabel;
    VoidCallback? onPrimary;
    if (seller != null && blocked.isEmpty && services.isNotEmpty) {
      final only = services.length == 1 ? services.first : null;
      if (only != null && only.price > 0 && bought[only.id] == null) {
        primaryLabel = l.lawyersDetailBuy;
        onPrimary = () => context.push(Routes.lawyerServiceBuy(seller.userId, only.id));
      } else {
        primaryLabel = l.lawyersDetailChooseService;
        onPrimary = _toServices;
      }
    }

    return Scaffold(
      appBar: AppBar(
        actions: const [HelpAction()],
        title: seller == null
            ? null
            : ValueListenableBuilder<bool>(
                valueListenable: _titleShown,
                builder: (context, shown, child) =>
                    AnimatedOpacity(opacity: shown ? 1 : 0, duration: motionOf(context), child: child),
                child: Text(personName(seller.name)),
              ),
      ),
      body: notFound
          ? EmptyView(
              icon: AppIcons.duoUser,
              title: l.lawyersDetailNotFound,
              message: l.lawyersDetailNotFoundText,
              action: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  foregroundColor: Theme.of(context).colorScheme.primary,
                ),
                onPressed: () => context.canPop() ? context.pop() : context.go(Routes.lawyersFiltered(view: 'all')),
                child: Text(l.lawyersDetailBack),
              ),
            )
          : AsyncView<MarketSellerDetail>(
              value: detail,
              onRetry: () => ref.invalidate(lawyerDetailProvider(_id)),
              loading: const LawyerDetailSkeleton(),
              data: (d) => RefreshIndicator.adaptive(
                onRefresh: _refresh,
                child: _Body(
                  detail: d,
                  scroll: _scroll,
                  servicesKey: _servicesKey,
                  blocked: blocked,
                  services: services,
                  bought: bought,
                ),
              ),
            ),
      bottomNavigationBar: seller == null || (!showChat && primaryLabel == null)
          ? null
          : LawyerDetailBottomBar(
              sellerUserId: seller.userId,
              showChat: showChat,
              primaryLabel: primaryLabel,
              onPrimary: onPrimary,
            ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.detail,
    required this.scroll,
    required this.servicesKey,
    required this.blocked,
    required this.services,
    required this.bought,
  });

  final MarketSellerDetail detail;
  final ScrollController scroll;
  final GlobalKey servicesKey;
  final String blocked;
  final List<MarketService> services;
  final Map<String, ClientOrderRef> bought;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final seller = detail.seller;
    final reviews = detail.reviews;
    var order = 0;
    // Bo'limlar ketma-ket yumshoq chiqadi (40 ms oraliq, ko'pi bilan 6 ta).
    Widget appear(Widget child) {
      final i = order++;
      return i < 6
          ? FadeSlideIn(
              delay: Duration(milliseconds: 40 * i),
              child: child,
            )
          : child;
    }

    return SingleChildScrollView(
      controller: scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          appear(SellerHeader(seller: seller)),
          if (blocked.isNotEmpty) ...[
            const SizedBox(height: 12),
            NoticeBanner(tone: AppTone.neutral, icon: AppIcons.lock, text: blocked),
          ],
          const SizedBox(height: 22),
          appear(SellerAboutSection(seller: seller)),
          // Oraliq bo'lim ichida: "Xizmat tanlash" bosilganda sarlavha tepada
          // yopishib qolmaydi.
          appear(
            Column(
              key: servicesKey,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 22),
                LawyerProfileHeading(
                  title: l.lawyersServicesTitle,
                  count: services.length,
                  lead: l.lawyersServicesLead,
                ),
                if (services.isEmpty)
                  LawyerProfileEmptyCard(icon: AppIcons.store, title: l.lawyersServicesEmpty)
                else
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < services.length; i++) ...[
                          if (i > 0) Divider(height: 1, indent: 64, color: cs.outlineVariant.withValues(alpha: 0.6)),
                          SellerServiceTile(
                            service: services[i],
                            canBuy: blocked.isEmpty,
                            bought: bought[services[i].id],
                            onOpenOrder: () => context.push(Routes.order(bought[services[i].id]!.id)),
                            onOpen: () => context.push(Routes.lawyerService(seller.userId, services[i].id)),
                            onBuy: () => context.push(Routes.lawyerServiceBuy(seller.userId, services[i].id)),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          appear(const SafePurchaseCard()),
          // Bu ikki bo'lim bo'sh/xato bo'lsa ko'rinmaydi — oralig'i ham o'zida.
          appear(RatingBreakdownSection(sellerUserId: seller.userId, padding: const EdgeInsets.only(top: 22))),
          AchievementsSection(sellerUserId: seller.userId, padding: const EdgeInsets.only(top: 22)),
          const SizedBox(height: 22),
          appear(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LawyerProfileHeading(title: l.lawyersReviewsTitle, count: reviews.length),
                if (reviews.isEmpty)
                  const ReviewsEmptyCard()
                else
                  for (final r in reviews) ...[
                    if (r != reviews.first) const SizedBox(height: 10),
                    ReviewTile(review: r),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

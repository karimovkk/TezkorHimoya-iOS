import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/cabinet_data.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/cabinet_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/seller_stats.dart';
import 'package:tezkor_himoya_app/features/seller/logic/payouts/balance_privacy.dart';
import 'package:tezkor_himoya_app/features/seller/logic/payouts/balance_sync.dart';
import 'package:tezkor_himoya_app/features/seller/logic/payouts/money_orders.dart';
import 'package:tezkor_himoya_app/features/seller/logic/payouts/seller_balance.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_style.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/page_title.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/balance_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/seller_home_header.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/money/money_income_group.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/money/money_recent_orders.dart';

/// "Hisob-kitob" (2026-11-21) — bosh sahifadagi balans kartasi bosilganda
/// ochiladi; faqat o'qish uchun:
///
/// - tepada o'sha balans kartasi ([SellerBalanceCard], bosilmaydi);
/// - "Daromad" — bugungi daromad, shu oy tushumi, Tezkor Himoya orqali
///   daromad ([MoneyIncomeGroup]) va bir qator izoh: Tezkor Himoya har bir
///   buyurtma bo'yicha to'lovni bosqichma-bosqich o'tkazadi (foizlar va
///   kunlar yo'q — ular har buyurtmaning o'z rejasi);
/// - "So'nggi buyurtmalar" ([MoneyRecentOrders]) — narxi bor buyurtmalarning
///   to'liq ro'yxati, oylar bo'yicha: avval beshtasi, "Yana N ta" — hammasi.
///
/// Yechib olish, to'lov yoki karta ulash tugmalari va endpointlari yo'q —
/// o'tkazmalarni Tezkor Himoya o'zi qiladi; ilova hech narsa hisoblamaydi.
/// `payable` va `GET /payouts/me` ishlatilmaydi ([SellerBalance] izohi).
///
/// Ma'lumot: sessiyadagi kabinet (`GET /lawyers/me/cabinet`; sahifa ochilganda
/// qayta o'qiladi — xato bo'lsa kesh qoladi va qisqa xabar chiqadi) va
/// sotuvchi buyurtmalari ("Natijalarim" bilan bitta manba: bosh sahifa
/// ro'yxati, uzun bo'lsa — to'liq o'qilgani). Tortib yangilash — ikkalasi.
/// To'lov hodisalarida o'zi yangilanadi ([sellerBalanceSyncProvider]).
/// Sahifa — dangasa ro'yxat (oy kartalari ekranga yaqinlashganda quriladi).
/// Holatlar: skelet, xato ("Qayta urinish"), tasdiqlanmagan hisob — qulf
/// (so'rovsiz; router ham bosh sahifaga qaytaradi), ma'lumot.
class PayoutsScreen extends ConsumerStatefulWidget {
  const PayoutsScreen({super.key});

  @override
  ConsumerState<PayoutsScreen> createState() => _PayoutsScreenState();
}

class _PayoutsScreenState extends ConsumerState<PayoutsScreen> {
  @override
  void initState() {
    super.initState();
    // Summalar eskirmasin — sahifa ochilganda kabinet qayta o'qiladi.
    Future.microtask(() async {
      if (!mounted || ref.read(sessionProvider).sellerLimited) return;
      try {
        await ref.read(cabinetProvider.notifier).refresh();
      } catch (e) {
        // Keshdagi summalar ko'rinib turibdi — yangilanmagani aytiladi; kesh
        // bo'lmasa xatoni sahifaning o'zi ko'rsatadi.
        if (mounted && ref.read(cabinetProvider).hasValue) showErrorSnack(context, e);
      }
    });
  }

  Future<void> _refresh() async {
    try {
      // «To'lovlar holati» ham (bo'lim puli chiqqandan keyin summalar shu yig'madan).
      ref.invalidate(sellerStatsReportProvider);
      await Future.wait([
        ref.read(cabinetProvider.notifier).refresh(),
        ref.read(sellerMoneyLedgerProvider.notifier).refresh(),
      ]);
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.watch(sellerBalanceSyncProvider);
    final limited = ref.watch(sessionProvider.select((s) => s.sellerLimited));
    return Scaffold(
      appBar: AppBar(actions: const [HelpAction()], title: PageTitle(l.sellerMoneyTitle)),
      body: limited
          ? EmptyView(icon: AppIcons.duoLock, message: l.sellerMoneyLocked)
          : ref
                .watch(cabinetProvider)
                .when(
                  skipLoadingOnRefresh: true,
                  skipLoadingOnReload: true,
                  loading: () => const _PageSkeleton(),
                  error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(cabinetProvider)),
                  data: (c) => RefreshIndicator.adaptive(
                    onRefresh: _refresh,
                    child: _Body(cabinet: c),
                  ),
                ),
    );
  }
}

/// Sahifa tanasi: balans kartasi, "Daromad" va "So'nggi buyurtmalar".
class _Body extends ConsumerWidget {
  const _Body({required this.cabinet});

  final CabinetData cabinet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final finance = sellerFinanceOf(cabinet.stats);
    final id = ref.watch(sessionProvider.select((s) => s.user?.lexgoId ?? ''));
    final bottom = MediaQuery.paddingOf(context).bottom;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          sliver: SliverList.list(
            children: [
              FadeSlideIn(
                child: SellerBalanceCard(
                  finance: finance,
                  accountId: id,
                  hidden: ref.watch(balanceHiddenProvider),
                  onToggleHidden: () => ref.read(balanceHiddenProvider.notifier).toggle(),
                ),
              ),
              const SizedBox(height: 22 - SellerHomeHeader.inset),
              FadeSlideIn(
                delay: staggerOf(1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SellerHomeHeader(title: l.sellerMoneyIncome),
                    MoneyIncomeGroup(finance: finance),
                    const SizedBox(height: 12),
                    const _StagesNote(),
                  ],
                ),
              ),
              const _PayoutState(),
              const SizedBox(height: 22 - SellerHomeHeader.inset),
            ],
          ),
        ),
        SliverPadding(padding: EdgeInsets.fromLTRB(16, 0, 16, 28 + bottom), sliver: const MoneyRecentOrders()),
      ],
    );
  }
}

/// «To'lovlar holati» — backend yig'masi yangi summalarni bersa (yangi to'lov jadvali); aks holda hech narsa.
class _PayoutState extends ConsumerWidget {
  const _PayoutState();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Faqat shu hisobniki: chiqib boshqa advokat kirganda avvalgisining summalari ko'rinmasin.
    final gate = ref.watch(sessionProvider.select(sellerStatsGateOf));
    final b = ref.watch(sellerStatsReportProvider).value;
    final r = gate.open && b != null && b.viewer == gate.viewer ? b.report : null;
    if (r == null || !r.hasPayouts) return const SizedBox.shrink();
    return FadeSlideIn(
      delay: staggerOf(2),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 22 - SellerHomeHeader.inset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SellerHomeHeader(title: AppLocalizations.of(context).sellerMoneyPayoutState),
            MoneyPayoutStateGroup(
              released: r.payoutReleased,
              pending: r.payoutPending,
              held: r.payoutHeld,
              authorReleased: r.authorReleased,
              authorPending: r.authorPending,
            ),
          ],
        ),
      ),
    );
  }
}

/// Bir qator izoh: to'lov bosqichma-bosqich (kulrang "i" glifi bilan).
class _StagesNote extends StatelessWidget {
  const _StagesNote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: TintedGlyph(icon: AppIcons.info, size: 16, color: muted),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppLocalizations.of(context).sellerMoneyStages,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Yuklanish (kabinet hali o'qilmagan): karta, "Daromad" va buyurtmalar shaklida.
class _PageSkeleton extends StatelessWidget {
  const _PageSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: const [
      Skeleton(height: SellerBalanceCard.skeletonHeight, radius: SellerBalanceCard.radius),
      SizedBox(height: 30),
      Skeleton(width: 110, height: 18),
      SizedBox(height: 16),
      Skeleton(height: 190, radius: 20),
      SizedBox(height: 30),
      Skeleton(width: 170, height: 18),
      SizedBox(height: 16),
      Skeleton(height: 240, radius: 20),
    ],
  );
}

import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/security/app_lock_trip.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/session/lawyer_ai_access.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/home_top_bar.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/seller_home.dart' show sellerHomeCalendarOpen;
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/cabinet_data.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/cabinet_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/onboarding_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/seller_stats.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/answer_queue.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/offers_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_orders_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/work_sections.dart';
import 'package:tezkor_himoya_app/features/seller/logic/org/org_invitations_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_style.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/seller_home_calendar.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/home_ai_field.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/home_balance.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/home_cases.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/home_new_orders.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/home_notice_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/org_invitation_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/home_trial_line.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/home_sections_grid.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/home_skeleton.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/home_verify_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/seller_home_header.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/seller_home_tour.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/seller_stats_section.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/tour/seller_tour_state.dart';

/// Advokat/yurist bosh sahifasi — pastki menyudagi birinchi bo'lim (v3 "A",
/// egasi tasdiqlagan prototip; 2026-11-21 kechqurun egasi qo'shdi: balans,
/// AI maydoni va "Natijalarim" — namunalar `design/references/image copy
/// 48–50.png`). Tasdiqlangan hisobda tepadan pastga:
///
/// - sarlavha ([HomeTopBar]: burger, yordam, "Xabarlar", bildirishnomalar);
/// - balans — "Tezkor Himoya balansi" ([SellerHomeBalance]: ikki qavatli ko'k
///   karta, faqat o'qish; panel bosilsa — "Hisob-kitob", [Routes.sellerMoney]);
///   2026-12-02 dan kartaning pastki tasmasida AI maydoni ([SellerHomeAiField]:
///   mijozdagi maydon, yo'riqnomasi advokat va yurist uchun; TH AI sahifasini
///   ochadi, [Routes.sellerAi]). TH AI hisobga rad etilgan bo'lsa
///   (`LawyerAiAccess`) — tasma yo'q;
/// - "Bo'limlar" — mijozning "Xizmatlar" to'ri bilan bir xil kartalar
///   ([SellerHomeSectionsGrid]);
/// - "Yangi buyurtmalar · N / Barchasi" — faqat javob kutilganda, BITTA karta
///   ([SellerHomeNewOrders]: muddat sanog'i, "Rad etish" / "Qabul qilish");
/// - "Jarayondagi ishlar / Barchasi" ([SellerHomeCases]; 2026-12-02 dan sonsiz);
/// - "Natijalarim" — 6 karta: mijozlar, buyurtmalar, daromad, bajarilgan,
///   javob vaqti, reyting ([SellerStatsSection]);
///   karta bosilsa — "Natijalarim" sahifasining o'sha bo'limi
///   ([Routes.sellerResultsAt], `SellerResultsScreen`).
///
/// Tasdiqlanmagan hisob: bitta "Tasdiqdan o'tish" kartasi ([SellerVerifyCard])
/// va tayyorgarlik bo'limlari to'ri; ish so'rovlari, balans, AI va natijalar
/// yo'q (so'rovlar ham yuborilmaydi). Eski kabinetdagi "Bugun", moliya
/// plitkalari, reyting kartasi va promo yo'q.
///
/// Ma'lumot: `GET /lawyers/me/cabinet` (sessiya orqali; ochilganda qayta
/// o'qiladi — xato bo'lsa kesh qoladi va xabar chiqadi; balans ham shundan),
/// javob navbati ([answerQueueProvider]), marketplace buyurtmalari va
/// reyting ([sellerStatsProvider]), TH AI ruxsati ([lawyerAiAccessProvider]).
/// Tortib yangilash — hammasi qayta o'qiladi. Bo'limlar ketma-ket yumshoq
/// paydo bo'ladi.
///
/// Ilovaning har ochilishida bir marta (2026-11-24, egasi: "mijoz rolidagi AI
/// instruktori advokat va yurist rollariga ham") — tanishtiruv
/// ([runSellerHomeTour]): robotli oyna, keyin balans, TH AI maydoni,
/// "Bo'limlar", kalendar va pastki menyuga ko'rsatkichlar (tasdiqlanmagan
/// hisobda — tasdiqdan o'tish kartasi, tayyorgarlik bo'limlari va pastki
/// menyu). Kabinet o'qilgach, sahifa ko'ringanda boshlanadi; ustida oyna,
/// klaviatura, yozilayotgan maydon yoki ilova qulfi bo'lsa — keyinroq; ekran
/// o'quvchida — yo'q. Tanishtiruv davomida sahifa bosilmaydi va surilmaydi.
class CabinetScreen extends ConsumerStatefulWidget {
  const CabinetScreen({super.key});

  @override
  ConsumerState<CabinetScreen> createState() => _CabinetScreenState();
}

class _CabinetScreenState extends ConsumerState<CabinetScreen> {
  /// Tanishtiruv nishonlari (bloklar shu kalitlar bilan o'raladi).
  final _tour = SellerTourKeys();
  Timer? _tourTimer;
  bool _touring = false;

  /// Sahifa ekranda ko'rinadimi (tab faol va ustida boshqa ekran yo'q).
  ValueListenable<TickerModeData>? _shown;
  bool _wasShown = true;

  /// Ko'k bosh (balans) status bar ostidan chiqib ketdi — u yerda sahifa rangidagi qatlam va qora yozuvlar.
  final _pastHero = ValueNotifier(false);

  /// Tepadan tortilganda (iOS "rezina") ko'k bosh ustida ochilgan joy — ko'k bilan to'ldiriladi (oq tirqish yo'q).
  final _pull = ValueNotifier(0.0);
  final _heroKey = GlobalKey();

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final px = n.metrics.pixels;
    _pull.value = px < 0 ? -px : 0;
    final box = _heroKey.currentContext?.findRenderObject();
    final height = box is RenderBox && box.hasSize ? box.size.height : 0.0;
    _pastHero.value = height > 0 && px > height - MediaQuery.paddingOf(context).top;
    return false;
  }

  @override
  void initState() {
    super.initState();
    // Ekran ochilganda kabinet holati serverdan qayta o'qiladi.
    Future.microtask(() async {
      if (!mounted) return;
      try {
        await ref.read(cabinetProvider.notifier).refresh();
      } catch (e) {
        // Keshdagi kabinet ko'rinib turibdi — yangilanmagani aytiladi. Kesh
        // bo'lmasa xatoni ekranning o'zi ko'rsatadi.
        if (mounted && ref.read(cabinetProvider).hasValue) showErrorSnack(context, e);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _planTour());
    // Kabinet kechroq kelsa (yuklanish, xatodan keyin) — kelganida tanishtiruv rejalashtiriladi.
    ref.listenManual(cabinetProvider, (previous, next) {
      if (next.hasValue && !(previous?.hasValue ?? false)) _planTour();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _listenShown();
  }

  @override
  void activate() {
    super.activate();
    _listenShown();
  }

  @override
  void dispose() {
    _tourTimer?.cancel();
    _shown?.removeListener(_onShownChanged);
    _pastHero.dispose();
    _pull.dispose();
    super.dispose();
  }

  /// Tanishtiruv — sahifa ko'ringach (bloklar paydo bo'lib bo'lgach).
  void _planTour({Duration delay = const Duration(milliseconds: 1200)}) {
    if (_touring || !mounted) return;
    if (!ref.read(sellerTourEnabledProvider) || ref.read(sellerTourSeenProvider)) return;
    _tourTimer?.cancel();
    _tourTimer = Timer(delay, _startTour);
  }

  Future<void> _startTour() async {
    if (!mounted || _touring || ref.read(sellerTourSeenProvider)) return;
    // Kabinet hali kelmagan (yuklanmoqda yoki xato) — kelganida ([initState] dagi tinglovchi).
    final cabinet = ref.read(cabinetProvider).value;
    if (cabinet == null) return;
    // Sahifa boshqa tab ortida — u yana ko'ringanda ([_onShownChanged]).
    if (!(_shown?.value.enabled ?? true)) return;
    // Ekran o'quvchida xira qatlam va strelkalar foyda bermaydi: ko'rsatilmaydi va qayta taklif qilinmaydi.
    if (context.getInheritedWidgetOfExactType<MediaQuery>()?.data.accessibleNavigation ?? false) {
      ref.read(sellerTourSeenProvider.notifier).mark();
      return;
    }
    // Ustida oyna/sahifa (masalan, yangi buyurtma oynasi), klaviatura, yozilayotgan maydon yoki ilova qulfi — keyinroq.
    if (Navigator.of(context, rootNavigator: true).canPop() || _typing || AppLockTrip.blocking) {
      _planTour(delay: const Duration(seconds: 3));
      return;
    }
    // Tanishtiruv davomida sahifa bosilmaydi va surilmaydi (`_Home` — IgnorePointer): ko'rsatkichlar orasidagi
    // lahzada tez bosish kartani ochib yubormasin.
    setState(() => _touring = true);
    var answered = true;
    try {
      answered = await runSellerHomeTour(
        context,
        keys: _tour,
        limited: cabinet.limitedAccess,
        onAnswer: () async => ref.read(sellerTourSeenProvider.notifier).mark(),
      );
    } finally {
      if (mounted) {
        setState(() => _touring = false);
      } else {
        _touring = false;
      }
    }
    // Oyna javobsiz olib tashlandi (yo'naltirish, chiqish) — ko'rilmagan: keyinroq yana taklif qilinadi.
    if (!answered && mounted) _planTour(delay: const Duration(seconds: 3));
  }

  /// Klaviatura ochiq yoki matn maydoni fokusda (qobiq `Scaffold` i klaviaturani
  /// sahifaning `MediaQuery` sidan olib tashlaydi — ekranning o'zidan o'qiladi).
  bool get _typing {
    if (View.of(context).viewInsets.bottom > 0) return true;
    final focus = FocusManager.instance.primaryFocus?.context;
    return focus != null &&
        (focus.widget is EditableText || focus.findAncestorWidgetOfExactType<EditableText>() != null);
  }

  void _listenShown() {
    final next = TickerMode.getValuesNotifier(context);
    if (identical(next, _shown)) return;
    _shown?.removeListener(_onShownChanged);
    _shown = next..addListener(_onShownChanged);
    _wasShown = next.value.enabled;
  }

  void _onShownChanged() {
    final shown = _shown?.value.enabled ?? true;
    final back = shown && !_wasShown;
    _wasShown = shown;
    if (back) _planTour();
  }

  /// Tortib yangilash: kabinet (balans ham), tasdiqlanmagan hisobda — tasdiq
  /// qadamlari, tasdiqlanganda — buyurtmalar, (ochiq bo'lsa) takliflar,
  /// "Natijalarim" (reyting, uzun ro'yxat) va o'tmagan TH AI tekshiruvi.
  Future<void> _refresh(CabinetData current) async {
    final tasks = <Future<void>>[ref.read(cabinetProvider.notifier).refresh()];
    if (current.limitedAccess) {
      ref.invalidate(onboardingProgressProvider);
    } else {
      tasks.add(ref.read(sellerOrdersProvider.notifier).refresh());
      if (visibleWorkSections(ref.read(sessionProvider)).contains(WorkSection.offers)) {
        tasks.add(ref.read(offersProvider.notifier).refresh());
      }
      tasks.add(ref.read(sellerStatsProvider.notifier).refresh());
      tasks.add(ref.read(orgInvitationsProvider.notifier).refresh());
      ref.read(lawyerAiAccessProvider.notifier).retry();
    }
    try {
      await Future.wait(tasks);
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(cabinetProvider);

    // Yuklanish va xato holatida ham tepada sarlavha (yon menyu, yordam, xabarlar).
    Widget framed(Widget body) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(padding: EdgeInsets.fromLTRB(16, 8, 16, 0), child: HomeTopBar()),
        Expanded(child: body),
      ],
    );

    Widget safe(Widget child) => SafeArea(bottom: false, child: child);
    final limitedNow = ref.watch(sessionProvider.select((s) => s.sellerLimited));

    return Scaffold(
      body: async.when(
        skipLoadingOnRefresh: true,
        skipLoadingOnReload: true,
        // Tasdiqlangan hisob yuklanayotganda ham sahifa boshi ko'k (o'qilgach sakramaydi).
        loading: () => limitedNow ? safe(framed(const SellerHomeSkeleton(limited: true))) : const SellerHomeSkeleton(),
        error: (e, _) => safe(framed(ErrorView(error: e, onRetry: () => ref.invalidate(cabinetProvider)))),
        data: (c) {
          final home = _Home(
            cabinet: c,
            onRefresh: () => _refresh(c),
            tour: _tour,
            touring: _touring,
            heroKey: _heroKey,
          );
          if (c.limitedAccess) return safe(home);
          final theme = Theme.of(context);
          final top = MediaQuery.paddingOf(context).top;
          return NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: Stack(
              children: [
                home,
                // Tepadan tortilganda ochilgan joy — panelning o'z ko'ki.
                ValueListenableBuilder<double>(
                  valueListenable: _pull,
                  builder: (context, pull, _) => pull <= 0
                      ? const SizedBox.shrink()
                      : Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: pull + 1,
                          child: IgnorePointer(
                            child: ColoredBox(color: AppColors.menuGradient(theme.colorScheme).first),
                          ),
                        ),
                ),
                // Status bar osti: ko'k bosh surilib ketgach — sahifa rangidagi qatlam (profil tabidagidek).
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: top,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _pastHero,
                    builder: (context, past, _) => past
                        ? AnnotatedRegion<SystemUiOverlayStyle>(
                            value: theme.brightness == Brightness.dark
                                ? SystemUiOverlayStyle.light
                                : SystemUiOverlayStyle.dark,
                            child: ColoredBox(color: theme.scaffoldBackgroundColor),
                          )
                        : const SizedBox.shrink(),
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

/// Sahifa tanasi: sarlavha va bo'limlar.
class _Home extends ConsumerWidget {
  const _Home({required this.cabinet, required this.onRefresh, required this.tour, this.touring = false, this.heroKey});

  /// Ko'k bosh (balans) kaliti — status bar qatlami uning balandligini o'lchaydi.
  final Key? heroKey;

  final CabinetData cabinet;
  final Future<void> Function() onRefresh;

  /// Tanishtiruv nishonlari: bloklar shu kalitlar bilan o'raladi, sahifadagilari [SellerTourKeys.present] ga yoziladi.
  final SellerTourKeys tour;

  /// Tanishtiruv ketmoqda: sahifa bosilmaydi va surilmaydi (dasturiy surish ishlaydi).
  final bool touring;

  /// Sahifa chetidan chekinish (har blokda; "Natijalarim" qatori o'zi chekinadi).
  static const _side = 16.0;

  /// Bo'lim ustidagi oraliq (ko'rinadigan masofa; prototipdagi kabi birinchi
  /// bo'lim oldidan 18, keyingilari oldidan 22). TH AI maydoni 2026-12-02 dan
  /// balans kartasining pastki tasmasida (alohida blok emas).
  static double gapAbove(String? previous, String key) => previous == null ? 18 : 22;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = cabinet;
    final limited = c.limitedAccess;
    // Tasdiqlanmagan hisobda navbat, natijalar va TH AI o'qilmaydi (so'rovlar yuborilmaydi).
    final fresh = limited ? null : ref.watch(answerQueueProvider(AnswerQueueScope.home)).headline;
    final ai = limited ? LawyerAiAccess.hidden : ref.watch(lawyerAiAccessProvider);
    final stats = limited ? null : ref.watch(sellerStatsProvider);
    // Bitta eslatma (qoidalar → guvohnoma); tasdiqlanmagan hisobda so'rovsiz.
    final notice = limited ? null : SellerHomeNotice.watchKind(ref, ref.watch(sessionProvider));
    // Tashkilotga a'zolik taklifi (push yo'q — sahifa ochilganda o'qiladi); tasdiqlanmagan hisobda so'rovsiz.
    final invitation = limited ? null : OrgInvitationCard.watch(ref);
    final calendar = !limited && sellerHomeCalendarOpen(ref.watch(sessionProvider));
    // Tanishtiruv nishonlari: blok o'z kaliti bilan o'raladi, sahifada borlari yoziladi (ro'yxat dangasa — ekrandan
    // uzoqdagi blok hali qurilmagan bo'lishi mumkin).
    Widget spot(SellerTourSpot s, Widget child) => KeyedSubtree(key: tour.keyOf(s), child: child);
    tour.present = {
      if (limited) ...{
        SellerTourSpot.verify,
        SellerTourSpot.sections,
      } else ...{
        SellerTourSpot.balance,
        if (ai.visible) SellerTourSpot.ai,
        SellerTourSpot.sections,
        if (calendar) SellerTourSpot.calendar,
      },
    };
    // (kalit, sarlavha bilan boshlanadimi, bo'lim)
    final blocks = <(String, bool, Widget)>[
      if (limited) ...[
        ('verify', false, spot(SellerTourSpot.verify, SellerVerifyCard(cabinet: c))),
        ('grid', true, spot(SellerTourSpot.sections, const SellerHomeSectionsGrid())),
      ] else ...[
        // Balans va TH AI — bitta karta (2026-12-02, egasi namunasi): tepada balans paneli, pastki tasmada AI
        // maydoni (TH AI ochiq bo'lsa). Tanishtiruv nishonlari alohida: panel va maydon.
        // 2026-12-03 (egasi): balans karta emas — sahifa boshi: ko'k panel ekran tepasidan chetdan chetga, sarlavha
        // belgilari uning ichida (`HomeTopBar(onBlue: true)`), ostidagi och tasmada AI maydoni.
        (
          'balance',
          false,
          KeyedSubtree(
            key: heroKey,
            child: SellerHomeBalance(
              cabinet: c,
              onTap: () => openRoute(context, Routes.sellerMoney),
              panelKey: tour.keyOf(SellerTourSpot.balance),
              ai: ai.visible ? spot(SellerTourSpot.ai, const SellerHomeAiField()) : null,
              header: HomeTopBar(verified: c.approved, onBlue: true),
            ),
          ),
        ),
        // TH AI bepul davri (MD 2026-11-26 §6): qolgan kunlar yoki "tugadi" va tariflar.
        // Bepul davr tugagan bo'lsa — tarif kartasi; davom etayotgani TH AI sarlavhasida (2026-11-28).
        if (ai.visible && c.trial != null && !c.trial!.runningAt(DateTime.now()))
          ('trial', false, SellerHomeTrial(trial: c.trial!)),
        // Javob kutayotgan buyurtma (sanoqli karta) — "Bo'limlar"dan oldin:
        // to'r 3 qatorga o'sgach (2026-11-23) u hech bir telefonda birinchi
        // ekranga sig'masdi; javob kutilmasa tartib egasi tasdiqlagandek.
        if (fresh != null) ('new', true, SellerHomeNewOrders(item: fresh)),
        // Eslatma (qoidalar → guvohnoma) — vaqtga bog'liq kartadan keyin.
        if (invitation != null) ('invite', false, OrgInvitationCard(invitation: invitation)),
        if (notice != null) ('notice', false, SellerHomeNotice(kind: notice)),
        ('grid', true, spot(SellerTourSpot.sections, const SellerHomeSectionsGrid())),
        // Kalendar (2026-11-23, egasi: "bo'limlardan keyin kalendar qo'sh") — kalendar sahifasi ochiq bo'lsa.
        if (calendar) ('calendar', true, spot(SellerTourSpot.calendar, const SellerHomeCalendar())),
        ('cases', true, SellerHomeCases(waiting: fresh != null)),
        if (stats != null)
          (
            'stats',
            true,
            SellerStatsSection(
              stats: stats,
              // Kartalar qatori sahifa chetidan chetiga suriladi (2026-12-02, egasi: "1 ta qatorda tursin").
              inset: _side,
              onRetry: () => ref.read(sellerStatsProvider.notifier).retry(),
              // Karta → "Natijalarim" sahifasining o'sha bo'limi (menyu ustida).
              onOpen: (tab) => openRoute(context, Routes.sellerResultsAt(tab.name)),
            ),
          ),
      ],
    ];
    return RefreshIndicator.adaptive(
      onRefresh: onRefresh,
      // Tanishtiruv paytida bosilmaydi va surilmaydi (dasturiy surish ishlaydi): ko'rsatkichlar orasida ham harakatsiz.
      child: IgnorePointer(
        ignoring: touring,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          // iOS'da kontent shisha menyu ostidan o'tadi: oxiri uning ustida tugaydi.
          // Yon chekinish har blokda: "Natijalarim" qatori sahifa chetidan chetiga suriladi (o'zi chekinadi).
          // Tasdiqlangan hisobda sahifa ko'k boshdan (balans) boshlanadi — status bar ostidan, tepada chekinish yo'q.
          padding: EdgeInsets.fromLTRB(0, limited ? 8 : 0, 0, 28 + MediaQuery.paddingOf(context).bottom),
          children: [
            // Tasdiqlanmagan hisob: oddiy sarlavha (tasdiqlangan hisobda u ko'k bosh ichida).
            if (limited)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _side),
                child: HomeTopBar(verified: c.approved),
              ),
            for (final (i, (key, header, block)) in blocks.indexed)
              // Ko'k bosh paydo bo'lish harakatisiz (sahifaning o'zi) — kaliti testlar va tartib uchun.
              if (key == 'balance')
                KeyedSubtree(key: const ValueKey('seller-home-block-balance'), child: block)
              else
                FadeSlideIn(
                  key: ValueKey('seller-home-block-$key'),
                  delay: staggerOf(i + 1),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: gapAbove(i == 0 ? null : blocks[i - 1].$1, key) - (header ? SellerHomeHeader.inset : 0),
                      left: key == 'stats' ? 0 : _side,
                      right: key == 'stats' ? 0 : _side,
                    ),
                    child: block,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

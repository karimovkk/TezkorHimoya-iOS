import 'dart:async';

import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/security/app_lock_trip.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/client_order_ref.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_seller.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/market_service.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/service_passport.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/category_tree_provider.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/display_names.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/lawyer_detail_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/lawyers_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/lawyers_filter_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/private_chat_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/purchase_draft_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/service_categories_provider.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/service_category_key.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/service_offers.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/service_passport_provider.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/service_purchase_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/service_share.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_labels.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_style.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/notice_banner.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/private_chat_panel.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_about_sheet.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_action_button.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_detail_bottom_bar.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_detail_header.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_detail_skeleton.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_info_row.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_offers_section.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_price_details.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_provider_line.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_reviews_section.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_reviews_sheet.dart';

/// Xizmat sahifasi (2026-11-19, foydalanuvchi namunasi
/// `design/references/image copy 38.png` — joylashuvi, ilovaning o'z
/// qismlari va backend ma'lumoti bilan). Xarid formasi ([Routes.serviceBuy],
/// [Routes.lawyerServiceBuy]) shu sahifadan ochiladi.
///
/// Tepadan pastga:
/// 1. `AppBar`: orqaga; o'ngda "Ulashish" (faqat mutaxassis xizmatida —
///    ommaviy havola web'dagi mutaxassis sahifasi, `?buy=`). Sahifa boshi
///    surilib ketgach — xizmat nomi.
/// 2. Bosh: kategoriya belgisi va qalin nom, ostida kategoriya; kim bajaradi
///    (mutaxassis — profilga o'tadi; [lawyerId] bo'sh — "Tezkor Himoya
///    tanlaydi").
/// 3. Bitta to'liq enli asosiy tugma (namunadagidek):
///    - odatda "Buyurtma berish" → xarid formasi; mutaxassis tanlanmaganda
///      ostida "Mutaxassisni o'zim tanlayman ›" havolasi (taklif bo'lsagina —
///      katalogdagi xizmatni hech kim ko'rsatmasa havola yo'q, 2026-11-21);
///    - shu xizmat bo'yicha ochiq buyurtma — "Mavjud buyurtmani ochish";
///    - xarid yopiq bo'lsa ham boshi berk emas: mutaxassis band yoki
///      tasdiqlanmagan — "Boshqa mutaxassislar" (shu xizmatni boshqalar
///      taklif qilsa); narx kelishiladigan mutaxassis xizmati — "Mutaxassisga
///      yozish" (profildagi maxfiy chat); mutaxassis tanlanmagan, narxi
///      noma'lum — "Mutaxassisni o'zim tanlayman". Muqobil yo'q (o'z profili,
///      mijoz emas) — tugma nofaol. Sababi tugma ostida yoziladi.
/// 4. Ochiladigan qatorlar: "Xizmat narxi" (asosiy narx, opsiyalar, "Xavfsiz
///    xarid"), "Xizmat ko'rsatish muddati" (bitta qiymat), "Xizmatni olish
///    uchun kerakli hujjatlar" (pasport).
/// 5. "Xizmat haqida batafsil ›" — pastdan oyna (tavsif, format, ijrochi,
///    mutaxassis izohi).
/// 6. Mutaxassis xizmatida — mutaxassis bahosi va sharhlari ("Batafsil" —
///    hamma sharhlar oynasi); tanlanmaganda — shu xizmatni ko'rsatadigan
///    mutaxassislar (Xizmatlar ro'yxatidagi faol filtrlar bilan).
///
/// Asosiy tugma ekrandan chiqib ketganda pastdan o'sha tugmali panel chiqadi.
///
/// Namunadagi "sevimli" yulduzcha, "Xizmatni baholang" va sharhning
/// "foydali bo'ldimi?" tugmalari yo'q — backendda bunday ma'lumot yo'q.
///
/// Ma'lumot: [purchaseSetupProvider] (forma bilan umumiy — forma qayta
/// so'ramaydi), [servicePassportProvider] (ixtiyoriy), mijozning ochiq
/// buyurtmalari, mutaxassis tanlanmaganda (yoki muqobil kerak bo'lsa) —
/// yuklangan Xizmatlar ro'yxati. Formaning qoralamasi ([purchaseDraftProvider])
/// sahifa ochiq turganda saqlanadi. Sahifa hech qachon POST yubormaydi.
class ServiceDetailScreen extends ConsumerStatefulWidget {
  const ServiceDetailScreen({super.key, required this.lawyerId, required this.serviceId});

  /// Bo'sh — mutaxassisni backend tanlaydi (`POST /orders`).
  final String lawyerId;
  final String serviceId;

  @override
  ConsumerState<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends ConsumerState<ServiceDetailScreen> {
  /// Asosiy tugma, sahifa boshi va ro'yxat oynasi (pastki panel va `AppBar`
  /// dagi nom qachon chiqishini o'lchash uchun).
  final _ctaKey = GlobalKey();
  final _headerKey = GlobalKey();
  final _viewportKey = GlobalKey();

  /// Pastki panel ko'rinadi (asosiy tugma ekrandan chiqib ketgan).
  ///
  /// Ikkalasi alohida bildirgich (2026-11-21, iPhone 11 Pro'dagi qotish):
  /// chegaradan o'tilganda faqat panel va `AppBar` dagi nom qayta quriladi —
  /// avval butun sahifa surish o'rtasida qayta qurilib, kadr tushib qolardi.
  final _sticky = ValueNotifier<bool>(false);

  /// `AppBar` da xizmat nomi (sahifa boshi ekrandan chiqib ketgan).
  final _titled = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _sticky.dispose();
    _titled.dispose();
    super.dispose();
  }

  /// Ustiga sahifa ochilmoqda: sahifa hali ustki turganda qayta bosish
  /// e'tiborsiz (ikkita forma ochilmasin). Ustidagi sahifa yopilib, bu sahifa
  /// yana ustki bo'lganda tushadi.
  bool _opening = false;
  bool _covered = false;

  PurchaseKey get _key => (lawyerId: widget.lawyerId, serviceId: widget.serviceId);

  bool get _auto => widget.lawyerId.isEmpty;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.isCurrentOf(context) ?? true;
    if (!current) {
      _covered = true;
    } else if (_covered) {
      _covered = false;
      _opening = false;
    }
  }

  void _open(String location) {
    if (_opening) return;
    _opening = true;
    unawaited(
      context.push(location).whenComplete(() {
        if (!mounted) return;
        _opening = false;
        // Formadan (yoki buyurtmadan) qaytildi: "ochiq buyurtma" holati serverdan
        // qayta o'qiladi — forma yuborish tugamay yopilgan bo'lsa ham.
        ref.invalidate(openOrdersByServiceProvider);
      }),
    );
  }

  /// Mutaxassisni o'zi tanlaydi: Xizmatlar ro'yxati shu xizmat bo'yicha (web `onChooseMyself`).
  void _chooseMyself() {
    ref.read(lawyersFilterProvider.notifier).setService(widget.serviceId);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.lawyers);
    }
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(_auto ? Routes.lawyers : Routes.lawyer(widget.lawyerId));
    }
  }

  void _retry() {
    // Ro'yxat xatosi keshda qoladi — avval u qayta o'qiladi.
    if (_auto && ref.read(lawyersListProvider).hasError) ref.invalidate(lawyersListProvider);
    ref.invalidate(purchaseSetupProvider(_key));
  }

  /// Tortib yangilash: eski ma'lumot qoladi, xato bo'lsa — qisqa xabar.
  Future<void> _refresh() async {
    ref.invalidate(openOrdersByServiceProvider);
    ref.invalidate(servicePassportProvider(widget.serviceId));
    try {
      // Mutaxassis tanlanmagan xizmat va takliflar ro'yxatdan — avval u yangilanadi.
      if (_auto) await ref.read(lawyersListProvider.notifier).refresh();
      ref.invalidate(purchaseSetupProvider(_key));
      await ref.read(purchaseSetupProvider(_key).future);
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  /// [anchor] — tugmaning konteksti (iPad'da oyna shu tugmadan ochiladi).
  /// Tizim oynasi ochilmasa — matn va havola nusxalanadi.
  Future<void> _share(BuildContext anchor, MarketSeller seller, MarketService service) async {
    final l = AppLocalizations.of(anchor);
    final url = serviceShareUrl(
      lang: Localizations.localeOf(anchor).languageCode,
      sellerUserId: seller.userId,
      serviceId: service.id,
    );
    final text = '${l.lawyersServiceShareText(serverText(anchor, service.title), personName(seller.name))}\n$url';
    final box = anchor.findRenderObject();
    final origin = box is RenderBox && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
    if (AppLockTrip.blocking) return;
    AppLockTrip.expectReturn();
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: l.commonAppName, sharePositionOrigin: origin));
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (anchor.mounted) showSnack(anchor, l.commonCopied);
    }
  }

  /// Pastki panel (asosiy tugma ro'yxat oynasi tepasidan chiqib ketgan) va
  /// `AppBar` dagi nom (sahifa boshi chiqib ketgan).
  void _measure({required bool stickyOn}) {
    var sticky = false;
    var titled = false;
    final view = _viewportKey.currentContext?.findRenderObject();
    if (view is RenderBox && view.attached && view.hasSize) {
      final top = view.localToGlobal(Offset.zero).dy;
      bool gone(GlobalKey key) {
        final box = key.currentContext?.findRenderObject();
        return box is RenderBox &&
            box.attached &&
            box.hasSize &&
            box.localToGlobal(Offset(0, box.size.height)).dy <= top;
      }

      sticky = stickyOn && gone(_ctaKey);
      titled = gone(_headerKey);
    }
    if (sticky == _sticky.value && titled == _titled.value) return;
    // Xabar joylashuv paytida kelsa (o'lcham o'zgardi) — keyingi kadrda.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _measure(stickyOn: stickyOn);
      });
      return;
    }
    _sticky.value = sticky;
    _titled.value = titled;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final setup = ref.watch(purchaseSetupProvider(_key));
    // Formaning qoralamasi sahifa ochiq turganda saqlanadi (formadan qaytib,
    // yana "Buyurtma berish" bosilsa — yozilganlar joyida).
    ref.listen(purchaseDraftProvider(_key), (_, _) {});
    // Tortib yangilash xato bilan tugasa ham eski ma'lumot qoladi.
    final s = setup.value;
    final service = s?.service;
    final seller = s?.seller;
    final notFound = !_auto && !setup.hasValue && setup.error is ApiError && (setup.error! as ApiError).isNotFound;

    // Sahifaning qolgan ma'lumoti — hammasi shu yerda kuzatiladi. Pasport
    // xizmat bilan parallel so'raladi (ixtiyoriy; xato — null).
    final passport = ref.watch(servicePassportProvider(widget.serviceId));
    final cats = ref.watch(serviceCategoriesProvider).value ?? const [];
    final rows = ref.watch(categoryRowsProvider).value ?? const [];

    // Xarid holati: yopiq sababi, ochiq buyurtma.
    final user = ref.watch(sessionProvider).user;
    final isClient = user?.isClient ?? false;
    final blocked = s == null ? '' : purchaseBlockedReason(l, user, seller);
    // Xarid mutaxassis holati tufayli yopiq (tasdiqlanmagan yoki band) — mijoz boshqasini tanlay oladi.
    final sellerClosed = seller != null && blocked.isNotEmpty && isClient && user?.id != seller.userId;
    // Ochiq buyurtmalar faqat mijozga va xarid ochiq bo'lsa o'qiladi (profil kabi).
    final openOrders = service != null && isClient && blocked.isEmpty
        ? ref.watch(openOrdersByServiceProvider).value
        : null;
    final ClientOrderRef? bought = service == null ? null : openOrders?[service.id];

    // Yuklangan Xizmatlar ro'yxati: mutaxassis tanlanmagan xizmat (xizmat va
    // takliflar) va yopiq xarid uchun muqobil (boshqa mutaxassislar).
    final list = _auto || sellerClosed ? ref.watch(lawyersListProvider).value?.items ?? const <MarketSeller>[] : null;
    final offers = _auto && service != null
        ? filteredServiceOffers(
            items: list ?? const [],
            filter: ref.watch(lawyersFilterProvider),
            labels: sellerLabels(l),
            treeRows: rows,
            serviceId: service.id,
          )
        : const <ServiceOffer>[];
    var others = false;
    if (sellerClosed && list != null) {
      others = serviceOffers(
        list,
        widget.serviceId,
      ).any((o) => o.seller.userId != seller.userId && o.seller.verified && o.seller.available);
    }

    // Narx kelishiladigan mutaxassis xizmati: maxfiy chat (profildagidek); uning
    // holati (kutilayotgan to'lov) sahifa ochiq turganda saqlanadi.
    final chatWith = !_auto && blocked.isEmpty && isClient && bought == null && (service?.price ?? 1) <= 0
        ? seller
        : null;
    if (chatWith != null) ref.watch(privateChatProvider(chatWith.userId));

    final _Cta cta;
    if (service == null) {
      cta = _Cta(l.lawyersServiceOrder, null);
    } else if (bought != null) {
      cta = _Cta(
        l.lawyersBuyActiveOpen,
        () => _open(Routes.order(bought.id)),
        hint: l.lawyersServiceBought,
        hintIcon: AppIcons.receipt,
        caption: true,
      );
    } else if (blocked.isNotEmpty) {
      cta = _Cta(
        others ? l.lawyersServiceOtherSpecialists : l.lawyersServiceOrder,
        others ? () => _open(Routes.serviceDetail(widget.serviceId)) : null,
        hint: blocked,
        hintIcon: AppIcons.lock,
      );
    } else if (service.price <= 0) {
      if (chatWith != null) {
        cta = _Cta(
          l.lawyersServiceWrite,
          () => PrivateChatPanel.show(context, sellerUserId: chatWith.userId),
          hint: l.lawyersServicePriceAskChatHint,
        );
      } else if (_auto && offers.isNotEmpty) {
        cta = _Cta(l.lawyersBuyChooseMyself, _chooseMyself, hint: l.lawyersServiceAutoPriceHint, choose: true);
      } else {
        cta = _Cta(l.lawyersServiceOrder, null, hint: l.lawyersServicePriceAskHint);
      }
    } else {
      cta = _Cta(
        l.lawyersServiceOrder,
        () => _open(
          _auto ? Routes.serviceBuy(widget.serviceId) : Routes.lawyerServiceBuy(widget.lawyerId, widget.serviceId),
        ),
      );
    }
    // "Mutaxassisni o'zim tanlayman ›" — asosiy tugma ostida havola (asosiy amal o'zi bo'lmasa).
    // Taklif yo'q (katalogdagi xizmatni hech kim ko'rsatmaydi yoki filtrlar
    // hammasini yashirgan) — havola yo'q: bo'sh ro'yxatga olib bormasin.
    final chooseLink = _auto && service != null && bought == null && !cta.choose && offers.isNotEmpty;
    final stickyOn = service != null && cta.onPressed != null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _measure(stickyOn: stickyOn);
    });

    final Widget body;
    if (notFound) {
      body = EmptyView(
        icon: AppIcons.duoUser,
        title: l.lawyersDetailNotFound,
        message: l.lawyersDetailNotFoundText,
        action: OutlinedButton(onPressed: _back, child: Text(l.commonBack)),
      );
    } else if (setup.hasError && !setup.hasValue) {
      body = ErrorView(error: setup.error, onRetry: _retry);
    } else if (s == null) {
      body = ServiceDetailSkeleton(auto: _auto);
    } else if (service == null) {
      body = EmptyView(
        icon: AppIcons.duoSearch,
        message: _auto ? l.lawyersServiceGone : l.lawyersBuyStaleService,
        action: OutlinedButton(onPressed: _back, child: Text(l.commonBack)),
      );
    } else {
      body = NotificationListener<ScrollNotification>(
        onNotification: (_) {
          _measure(stickyOn: stickyOn);
          return false;
        },
        child: RefreshIndicator.adaptive(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            key: _viewportKey,
            physics: const AlwaysScrollableScrollPhysics(),
            // Pastki panel (bo'lsa) va tizim chizig'i ostida qolmasin: Scaffold
            // `extendBody` bilan ularning balandligini shu yerga beradi.
            padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.paddingOf(context).bottom),
            child: _content(
              context,
              setup: s,
              service: service,
              passport: passport,
              categoryKey: serviceCategoryKey(service.categoryId, cats: cats, rows: rows),
              cta: cta,
              chooseLink: chooseLink,
              offers: offers,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      extendBody: stickyOn,
      appBar: AppBar(
        title: service == null
            ? null
            : ValueListenableBuilder<bool>(
                valueListenable: _titled,
                builder: (context, titled, _) => AnimatedSwitcher(
                  duration: motionOf(context),
                  // Kalitsiz o'tish: tez surib-qaytarilganda ikkita bo'sh nom bir vaqtda so'nib
                  // turadi — standart (bola kaliti bilan) o'tish kalitlari takrorlanardi.
                  transitionBuilder: _fade,
                  child: titled
                      ? _BarTitle(key: const ValueKey('service-bar-title'), text: serverText(context, service.title))
                      : const SizedBox.shrink(),
                ),
              ),
        actions: [
          if (!_auto && seller != null && service != null)
            Builder(
              builder: (anchor) => IconButton(
                tooltip: l.lawyersServiceShare,
                icon: const Icon(AppIcons.share),
                onPressed: () => _share(anchor, seller, service),
              ),
            ),
          const HelpAction(),
        ],
      ),
      body: body,
      bottomNavigationBar: stickyOn
          ? ValueListenableBuilder<bool>(
              valueListenable: _sticky,
              builder: (context, sticky, _) =>
                  ServiceDetailBottomBar(visible: sticky, label: cta.label, onPressed: cta.onPressed),
            )
          : null,
    );
  }

  Widget _content(
    BuildContext context, {
    required PurchaseSetup setup,
    required MarketService service,
    required AsyncValue<ServicePassport?> passport,
    required String categoryKey,
    required _Cta cta,
    required bool chooseLink,
    required List<ServiceOffer> offers,
  }) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final seller = setup.seller;
    final p = passport.value;

    // Bosh: belgi (kategoriya kaliti), nom, kategoriya va "Faqat advokat".
    final category = service.categoryTitle.isEmpty ? '' : serverText(context, categoryLabel(l, service.categoryTitle));
    final advokat = service.advokatRequired || (p?.advokatRequired ?? false);
    final meta = [if (category.isNotEmpty) category, if (advokat) l.lawyersServiceAdvokatOnly].join(' · ');

    // Muddat — bitta qiymat. Mutaxassis xizmatida — u belgilagan muddat (yo'q
    // bo'lsa katalogdagi odatiy muddat); tanlanmaganda — faqat katalog
    // (pasport) muddati: bitta mutaxassisniki emas, pasport kelguncha qator
    // ko'rinmaydi. Katalogdagi shoshilinch muddat ko'rsatilmaydi — xaridda
    // shoshilinchlik tanlovi yo'q (bog'lanish tezligi — boshqa narsa).
    final catalogTerm = passportDays(l, p?.standardDuration ?? '');
    final sellerTerm = _auto ? '' : deliveryLabel(l, service.deliveryMinutes);
    final term = sellerTerm.isNotEmpty ? sellerTerm : catalogTerm;
    final docs = p != null && p.documentsListed ? p.requiredDocuments : null;
    final note = _auto ? '' : service.experienceNote;
    // Oynada ko'rsatiladigan narsa bo'lsagina (noma'lum ijrochi kodi — yo'q).
    final about =
        (p != null &&
            (p.description.isNotEmpty ||
                p.format.isNotEmpty ||
                passportExecutorsLabel(l, p.executorTypes).isNotEmpty)) ||
        note.isNotEmpty;
    final title = serverText(context, service.title);

    var order = 0;
    // Bloklar ketma-ket yumshoq chiqadi (40 ms oraliq, ko'pi bilan 6 ta).
    Widget appear(Widget child) {
      final i = order++;
      return i < 6
          ? FadeSlideIn(
              delay: Duration(milliseconds: 40 * i),
              child: child,
            )
          : child;
    }

    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        appear(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeyedSubtree(
                key: _headerKey,
                child: ServiceDetailHeader(
                  title: title,
                  meta: meta,
                  image: categoryKey.isEmpty ? '' : categoryImage(categoryKey),
                  icon: categoryIcon(categoryKey),
                ),
              ),
              const SizedBox(height: 14),
              ServiceProviderLine(
                seller: seller,
                onTap: seller == null ? null : () => openRoute(context, Routes.lawyer(seller.userId)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        appear(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeyedSubtree(
                key: _ctaKey,
                // Nom almashsa ("Mavjud buyurtmani ochish") — yumshoq almashadi.
                child: AnimatedSwitcher(
                  duration: motionOf(context, const Duration(milliseconds: 200)),
                  child: KeyedSubtree(
                    key: ValueKey(cta.label),
                    child: ServiceActionButton(
                      key: const ValueKey('service-cta'),
                      label: cta.label,
                      onPressed: cta.onPressed,
                    ),
                  ),
                ),
              ),
              if (chooseLink)
                Center(
                  child: _MoreLink(
                    key: const ValueKey('service-choose-myself'),
                    label: l.lawyersBuyChooseMyself,
                    onTap: _chooseMyself,
                    center: true,
                  ),
                ),
              if (cta.hint.isNotEmpty) ...[
                const SizedBox(height: 10),
                if (cta.caption)
                  // Ochiq buyurtma — qisqa izoh (ogohlantirish emas).
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(AppIcons.receipt, size: 16, color: cs.primary),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(cta.hint, style: muted)),
                    ],
                  )
                else
                  NoticeBanner(tone: AppTone.neutral, icon: cta.hintIcon, text: cta.hint),
              ],
            ],
          ),
        ),
        SizedBox(height: chooseLink && cta.hint.isEmpty ? 16 : 28),
        appear(
          ServiceInfoRow(
            key: const ValueKey('service-row-price'),
            icon: AppIcons.card,
            title: l.lawyersServicePriceTitle,
            summary: service.price > 0 ? formatSom(service.price, lang) : l.lawyersPriceAsk,
            emphasize: service.price > 0,
            child: ServicePriceDetails(service: service, auto: _auto),
          ),
        ),
        // Pasport kelgach qatorlar silliq qo'shiladi (skeletsiz).
        _Grow(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (term.isNotEmpty) ...[
                const SizedBox(height: 10),
                appear(
                  ServiceInfoRow(
                    key: const ValueKey('service-row-term'),
                    icon: AppIcons.schedule,
                    title: l.lawyersServiceTermTitle,
                    summary: term,
                  ),
                ),
              ],
              if (docs != null) ...[
                const SizedBox(height: 10),
                appear(
                  ServiceInfoRow(
                    key: const ValueKey('service-row-docs'),
                    icon: AppIcons.document,
                    title: l.lawyersServiceDocsTitle,
                    summary: docs.isEmpty ? l.lawyersServiceDocsNone : l.lawyersServiceDocsCount(docs.length),
                    child: docs.isEmpty ? null : _DocsList(docs: docs),
                  ),
                ),
              ],
              if (about) ...[
                const SizedBox(height: 2),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: _MoreLink(
                    key: const ValueKey('service-about'),
                    label: l.lawyersServiceAbout,
                    onTap: () => ServiceAboutSheet.show(context, title: title, passport: p, sellerNote: note),
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: about ? 18 : 28),
        appear(
          seller != null
              ? ServiceReviewsSection(
                  seller: seller,
                  reviews: setup.reviews,
                  onMore: () => ServiceReviewsSheet.show(context, seller: seller, reviews: setup.reviews),
                )
              : ServiceOffersSection(
                  offers: offers,
                  onAll: _chooseMyself,
                  onOpen: (o) => _open(Routes.lawyerService(o.seller.userId, widget.serviceId)),
                ),
        ),
      ],
    );
  }
}

/// Asosiy tugma: nomi, amali (null — nofaol) va ostidagi izoh.
class _Cta {
  const _Cta(
    this.label,
    this.onPressed, {
    this.hint = '',
    this.hintIcon = AppIcons.info,
    this.caption = false,
    this.choose = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Tugma ostidagi izoh ('' — yo'q): sababi yoki keyingi qadam.
  final String hint;
  final IconData hintIcon;

  /// [hint] — oddiy izoh (ochiq buyurtma), ogohlantirish kartasi emas.
  final bool caption;

  /// Asosiy amal — "Mutaxassisni o'zim tanlayman" (ostidagi havola kerak emas).
  final bool choose;
}

/// `AppBar` dagi xizmat nomi (sahifa boshi surilib ketgach): kesilmaydi —
/// eng uzun so'z va butun nom panelga sig'guncha shrift kichrayadi (katta
/// matn ×1,3 gacha — to'liq nom sahifa boshida). Ekran o'quvchiga takrorlanmaydi.
/// Sarlavha almashinuvi: [AnimatedSwitcher] ning standart so'nishi, lekin
/// kalitsiz — har yozuv o'z tartib raqami bilan kalitlanadi (bo'sh nomlar
/// bir vaqtda ikkita bo'lsa ham kalitlar takrorlanmaydi).
Widget _fade(Widget child, Animation<double> animation) => FadeTransition(opacity: animation, child: child);

class _BarTitle extends StatelessWidget {
  const _BarTitle({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: kToolbarHeight - 8),
        // AppBar nomni bir qatorda "…" bilan kesadi — bu yerda o'raladi.
        child: DefaultTextStyle.merge(
          softWrap: true,
          overflow: TextOverflow.clip,
          child: FitText(
            text,
            minScale: 0.5,
            fitHeight: true,
            style: Theme.of(context).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700, height: 1.2),
          ),
        ),
      ),
    ),
  );
}

/// Bola o'lchami o'zgarsa silliq o'sadi; "Harakatni kamaytirish"da — darhol
/// (`AnimatedSize` nol davomiylikda o'z joylashuvi ichida xato beradi).
class _Grow extends StatelessWidget {
  const _Grow({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : AnimatedSize(
          duration: motionOf(context),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: child,
        );
}

/// Havola ("Xizmat haqida batafsil ›", "Mutaxassisni o'zim tanlayman ›"):
/// ko'k matn va "›", bosish maydoni kamida 48 pt; [center] — matn o'rtada
/// (o'ralsa ham), aks holda o'ngga tekislanadi.
class _MoreLink extends StatelessWidget {
  const _MoreLink({super.key, required this.label, required this.onTap, this.center = false});

  final String label;
  final VoidCallback onTap;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  // O'ralsa ham matn eni — eng uzun qatoricha: "›" matnga yopishib turadi.
                  child: Text(
                    label,
                    textAlign: center ? TextAlign.center : TextAlign.end,
                    textWidthBasis: TextWidthBasis.longestLine,
                    style: theme.textTheme.labelLarge?.copyWith(color: cs.primary),
                  ),
                ),
                const SizedBox(width: 2),
                Icon(AppIcons.chevronRight, size: 16, color: cs.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kerakli hujjatlar ro'yxati (har biri — backend matni, ilova yozuvida).
class _DocsList extends StatelessWidget {
  const _DocsList({required this.docs});

  final List<String> docs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final d in docs)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(AppIcons.document, size: 18, color: cs.primary),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(serverText(context, d), style: theme.textTheme.bodyMedium?.copyWith(height: 1.4))),
              ],
            ),
          ),
      ],
    );
  }
}

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/app_user.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_theme.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/glass_segments.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_features.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/my_subscription.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';
import 'package:tezkor_himoya_app/features/payments/logic/my_features_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/autopay_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/my_subscription_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/payment_history_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_catalog.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_family.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_pricing.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_section.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plans_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/selected_period_controller.dart';
import 'package:tezkor_himoya_app/features/payments/logic/subscription_contract_controller.dart';
import 'package:tezkor_himoya_app/features/payments/ui/payments_text.dart';
import 'package:tezkor_himoya_app/features/payments/ui/plan_capability.dart';
import 'package:tezkor_himoya_app/features/payments/ui/plans_motion.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/autopay_card.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/current_plan_strip.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/my_plan_card.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/payment_history_section.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_cards_pager.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_includes.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_note.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_offer_card.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_period_switch.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_showcase.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plan_sticky_bar.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plans_skeleton.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/plans_top_bar.dart';

/// Tariflar — "Vitrina" (2026-11-20, foydalanuvchi namunasi
/// `design/references/image copy 43.png`: "maqsad — tarif ichidagi
/// qobiliyatni ko'rsatib bera olish"). Ikkala rol uchun; sahifa doim AI
/// sahifasidagi tungi ko'k mavzuda (status bar oq). Tepadan pastga:
///
/// - "orqaga", oila tanlagichi (mijoz: "Shaxsiy advokat | TH AI", advokat/
///   yurist: "TH AI | Boshqa tariflar") va to'lovlar tarixi tugmasi — qator
///   qotirilgan; tanlagich tugmalar orasiga sig'masa (tor ekran, katta matn)
///   kontent boshida turadi va u bilan suriladi, qatorda esa "Tariflar";
/// - joriy tarif boshqa oilada bo'lsa — ixcham qator (bosilsa — o'sha oila);
/// - vitrina ([PlanShowcase]): 3D telefonda oila imkoniyatlarining haqiqiy
///   ekranlari, sarlavha, izoh, nuqtalar ("Boshqa tariflar"da yo'q);
/// - muddat ([PlanPeriodSwitch]; AI — 1 / 6 / 12 oy, qolganlari — 6 / 12 oy
///   va 12 oyda yilni oldindan to'lash);
/// - gorizontal tarif kartalari ([PlanOfferCard]): tavsiya etilgani birinchi;
///   joriy tarif kartasi — keyingi to'lov, limit va "Tarifni boshqarish";
/// - ko'rinib turgan tarifga nimalar kiradi (backend matni to'liq);
/// - izoh (SOS yoki AI qoidalari), "Mening tarifim" (obuna bo'lsa —
///   shartnoma va yangi shartlarga rozilik, yangilanish, limitlar, bekor
///   qilish), avtoto'lov kartasi ([AutopayCard]; 403 — yo'q) va to'lovlar tarixi.
///
/// Karta tugmasi ekrandan chiqsa — pastki panel. "Tarifni tanlash" →
/// `Routes.checkout(planId)` (muddat bo'lim holatida — [selectedPeriodProvider];
/// to'lov oqimi o'zgarmagan).
///
/// [focus] = [Routes.plansFocusPersonal] ([Routes.plansPersonal]: bosh
/// sahifadagi "Shaxsiy advokatim tariflari", SOS'dagi "Tarifni tanlash",
/// oila a'zolari 402) — "Shaxsiy advokat" oilasi; [Routes.plansFocusAi]
/// ([Routes.plansAi]: AI'dagi toj, AI limiti) — TH AI; oddiy yo'l (profil,
/// yon menyu) — joriy obuna oilasi (obuna aniqlanguncha skelet), obuna
/// bo'lmasa — TH AI.
class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key, this.focus});

  /// Sahifa qaysi oila bilan ochiladi: [Routes.plansFocusPersonal],
  /// [Routes.plansFocusAi] yoki null (joriy obuna oilasi). Noma'lum qiymat — oddiy.
  final String? focus;

  /// Oila tanlagichi va pastki panel (testlar uchun).
  static const familySwitchKey = ValueKey('plans-family-switch');
  static const stickyBarKey = ValueKey('plans-sticky-bar');

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  static final _theme = AppTheme.aiNight();

  /// Oila nomlari tugmalar orasida bir qatorda qolishi uchun shrift shu ulushgacha kichrayadi.
  static const _familyLineScale = 0.88;

  final _scroll = ScrollController();
  final _showcase = GlobalKey();
  final _myPlan = GlobalKey();
  final _autopay = GlobalKey();
  final _history = GlobalKey();
  final _bar = GlobalKey();

  /// Tarif id si → kartadagi asosiy tugma.
  final _cta = <String, GlobalKey>{};

  /// Tanlangan oila (null — ochilish qoidasi bo'yicha).
  PlanFamily? _family;

  /// Ochilish qoidasi bir marta hal qilgan oila (keyin obuna yangilansa ham sahifa "sakramaydi").
  PlanFamily? _opened;

  /// Ko'rinib turgan karta.
  int _card = 0;

  /// Pastki panel ko'rinadi (karta tugmasi ekrandan chiqqan).
  ///
  /// Ikkalasi alohida bildirgich (2026-11-21, iPhone 11 Pro'dagi qotish):
  /// surish chegarasidan o'tilganda faqat panel va vitrina yangilanadi —
  /// avval butun sahifa (vitrina, kartalar, imkoniyatlar) surish o'rtasida
  /// qayta qurilib, kadr tushib qolardi.
  final _sticky = ValueNotifier<bool>(false);

  /// Vitrina ekranda (pastga surilsa — telefon harakati to'xtaydi).
  final _showcaseActive = ValueNotifier<bool>(true);
  double _barHeight = 0;
  bool _checking = false;

  /// Qotirilgan tepa qismining pastki cheti (status bar bilan) — kontent shundan boshlanadi.
  double _headerBottom = 0;

  /// Oxirgi qurilishda ko'rinib turgan kartaning tugmasi (pastki panel uchun).
  GlobalKey? _visibleCta;
  bool _stickyAllowed = false;

  @override
  void didUpdateWidget(PlansScreen old) {
    super.didUpdateWidget(old);
    // Shu sahifa boshqa `focus` bilan qayta ochilsa — ochilish qoidasi qaytadan.
    if (old.focus != widget.focus) {
      _family = null;
      _opened = null;
      _card = 0;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _sticky.dispose();
    _showcaseActive.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Muddat tanlovi ikkala bo'limda saqlanadi (oila almashsa yo'qolmaydi;
    // to'lov sahifasi shundan boshlaydi).
    for (final s in PlanSection.values) {
      ref.watch(selectedPeriodProvider(s));
    }
    // Hamma `ref.watch` shu yerda — sahifaning o'z qurilishida (ichki `Builder` da emas).
    final role = ref.watch(sessionProvider.select((s) => s.user?.appRole)) ?? AppRole.client;
    final subscription = ref.watch(mySubscriptionProvider);
    // Oddiy yo'l joriy obuna oilasi bilan ochiladi: obuna aniqlanguncha skelet (oila ko'z oldida almashmasin).
    final waitFamily =
        _family == null &&
        _opened == null &&
        _focusOf(role) == null &&
        !subscription.hasValue &&
        !subscription.hasError;
    final content = ref
        .watch(plansProvider)
        .when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => _skeleton(context, role),
          error: (e, _) => _error(context, e),
          data: (list) => waitFamily ? _skeleton(context, role) : _page(context, list, role, subscription),
        );
    return Theme(
      data: _theme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.aiNightBackground,
          body: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: AppColors.aiNight(_theme.colorScheme),
                    ),
                  ),
                ),
              ),
              Positioned.fill(child: content),
            ],
          ),
        ),
      ),
    );
  }

  /// `?focus=` bo'yicha oila (mijozda "Shaxsiy advokat", hammada TH AI); null — oddiy yo'l.
  PlanFamily? _focusOf(AppRole role) => switch (widget.focus) {
    Routes.plansFocusPersonal when role == AppRole.client => PlanFamily.personal,
    Routes.plansFocusAi => PlanFamily.ai,
    _ => null,
  };

  Widget _topBar(BuildContext context, {Widget? switcher, bool history = false, Widget? trailing}) {
    final l = AppLocalizations.of(context);
    return PlansTopBar(
      backTooltip: MaterialLocalizations.of(context).backButtonTooltip,
      title: l.paymentsTitle,
      switcher: switcher,
      history: history ? l.paymentsHistoryTitle : null,
      onHistory: history ? () => _scrollTo(_history) : null,
      trailing: trailing,
    );
  }

  /// Oila nomlari (tanlagich tartibida).
  List<String> _familyLabels(AppLocalizations l, List<PlanFamily> families) => [
    for (final f in families) _familyLabel(l, f),
  ];

  /// Tanlagich tugmalar orasiga bir qatorda sig'adimi (sig'masa — kontent boshida, o'z qatorida).
  bool _inline(BuildContext context, List<String> labels) => GlassSegments.fitsOneLine(
    context,
    labels: labels,
    width: MediaQuery.sizeOf(context).width - PlansTopBar.sideWidth,
    minScale: _familyLineScale,
  );

  /// Yuklanish skeleti: tepasi sahifadagidek (tanlagich o'rni — qatorda yoki uning ostida, xuddi shu
  /// balandlikda) — ma'lumot kelganda hech narsa sakramaydi; "orqaga" ishlaydi.
  Widget _skeleton(BuildContext context, AppRole role) {
    final l = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final labels = _familyLabels(l, [
      if (role == AppRole.client) PlanFamily.personal,
      PlanFamily.ai,
      if (role != AppRole.client) PlanFamily.other,
    ]);
    final inline = _inline(context, labels);
    final pillHeight = inline
        ? GlassSegments.minHeight
        : GlassSegments.heightOf(context, labels: labels, width: width - 32, lineScale: _familyLineScale);
    final pill = Skeleton(height: pillHeight, radius: 24);
    final dot = Center(child: Skeleton(width: 40, height: 40, radius: 20));
    return PlansSkeleton(
      top: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: _topBar(context, switcher: inline ? pill : null, trailing: dot),
      ),
      switcher: inline ? null : pill,
    );
  }

  Widget _error(BuildContext context, Object e) {
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
      child: Column(
        children: [
          _topBar(context),
          Expanded(
            child: ErrorView(error: e, onRetry: () => ref.invalidate(plansProvider)),
          ),
        ],
      ),
    );
  }

  Widget _page(
    BuildContext context,
    List<SubscriptionPlan> plans,
    AppRole role,
    AsyncValue<MySubscription?> subscriptionValue,
  ) {
    final l = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    final focus = _focusOf(role);
    final personalFocus = focus == PlanFamily.personal;
    final catalog = PlanCatalog.of(plans, role);
    final families = PlanFamily.available(catalog, role, personalFocus: personalFocus);
    final subscription = subscriptionValue.value;
    final features = ref.watch(myFeaturesProvider).value;
    final showMyPlan = subscriptionValue.hasError || subscription != null || (features?.hasSubscription ?? false);

    if (families.isEmpty) {
      _stickyAllowed = false;
      _headerBottom = media.padding.top + PlansTopBar.height;
      return _frame(
        context,
        header: _topBar(context, history: true),
        children: [
          EmptyView(icon: AppIcons.duoCrown, title: l.paymentsEmptyTitle),
          if (showMyPlan) _block(_myPlan, MyPlanCard(plans: plans), top: 8),
          // Avtoto'lov kartasi (2026-11-23): 403 bo'lsa o'zi chizilmaydi; tarif yo'q bo'lsa — umuman yo'q (C1).
          if (showMyPlan) _block(_autopay, AutopayCard(plans: plans, topGap: 14), top: 0),
          _block(_history, const PaymentHistorySection(), top: 26),
        ],
      );
    }

    // Joriy tarif (faol obuna) va uning oilasi.
    final current = subscription != null && subscription.isActive
        ? plans.where((p) => isCurrentPlan(p, subscription)).firstOrNull
        : null;
    final currentFamily = current == null ? null : PlanFamily.ofPlan(current, role);
    final opened = _opened != null && families.contains(_opened)
        ? _opened!
        : PlanFamily.initial(
            families,
            personalFocus: personalFocus,
            aiFocus: focus == PlanFamily.ai,
            current: currentFamily,
          );
    _opened = opened;
    final family = _family != null && families.contains(_family) ? _family! : opened;
    final section = family.section;
    final period = ref.watch(selectedPeriodProvider(section));
    final ordered = family.ordered(catalog);
    final card = ordered.isEmpty ? 0 : _card.clamp(0, ordered.length - 1);
    final visible = ordered.isEmpty ? null : ordered[card];
    final capabilities = PlanCapability.of(family);
    final paid = [
      for (final p in ordered)
        if (!p.isFree) p,
    ];

    // Joriy tarif boshqa oilada — tepada ixcham qator.
    final elsewhere = current != null && currentFamily != family && families.contains(currentFamily);

    _stickyAllowed = visible != null && !visible.isFree && !isCurrentPlan(visible, subscription);
    _visibleCta = visible == null ? null : _cta.putIfAbsent(visible.id, GlobalKey.new);
    _scheduleChecks();

    final labels = _familyLabels(l, families);
    final switcher = families.length < 2
        ? null
        : GlassSegments(
            key: PlansScreen.familySwitchKey,
            labels: labels,
            selected: families.indexOf(family),
            semanticLabel: l.paymentsFamilyLabel,
            lineScale: _familyLineScale,
            onChanged: (i) => _setFamily(families[i]),
          );
    final inline = switcher != null && _inline(context, labels);

    // Qotirilgan qator ("orqaga", tarix va — sig'sa — oila tanlagichi): balandligi oldindan o'lchanadi.
    // Tanlagich sig'masa u kontent boshida (surilib ketadi) — kichik ekranda o'qish joyi qisqarmaydi.
    final header = inline
        ? math.max(
            PlansTopBar.height,
            GlassSegments.heightOf(
              context,
              labels: labels,
              width: media.size.width - PlansTopBar.sideWidth,
              lineScale: _familyLineScale,
            ),
          )
        : PlansTopBar.height;
    _headerBottom = media.padding.top + header;

    final still = plansStill(context);
    var stagger = 0;
    Widget appear(Widget child) => still
        ? child
        : FadeSlideIn(
            delay: Duration(milliseconds: 40 * (stagger < 6 ? stagger++ : 6)),
            child: child,
          );

    final barReserve = _stickyAllowed ? (_barHeight > 0 ? _barHeight : 76 + media.padding.bottom) : 0.0;
    return _frame(
      context,
      header: _topBar(context, switcher: inline ? switcher : null, history: true),
      bottomReserve: barReserve,
      bar: _stickyAllowed && visible != null
          ? Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ValueListenableBuilder<bool>(
                valueListenable: _sticky,
                builder: (context, sticky, child) => _StickyBarSlot(shown: sticky, child: child!),
                child: KeyedSubtree(
                  key: _bar,
                  child: PlanStickyBar(
                    key: PlansScreen.stickyBarKey,
                    plan: visible,
                    period: period,
                    quoted: section.quoted,
                    onChoose: () => _choose(visible),
                  ),
                ),
              ),
            )
          : null,
      children: [
        if (switcher != null && !inline) Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 0), child: switcher),
        if (elsewhere)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: CurrentPlanStrip(text: _currentLine(l, current, features), onTap: () => _setFamily(currentFamily!)),
          ),
        if (capabilities.isNotEmpty)
          KeyedSubtree(
            key: _showcase,
            child: ValueListenableBuilder<bool>(
              valueListenable: _showcaseActive,
              builder: (context, active, _) =>
                  PlanShowcase(key: ValueKey(family), capabilities: capabilities, active: active),
            ),
          )
        else
          _OtherHeader(title: l.paymentsOtherTitle, subtitle: l.paymentsOtherSubtitle),
        if (paid.isNotEmpty) ...[
          const SizedBox(height: 14),
          appear(
            PlanPeriodSwitch(
              terms: section.terms,
              period: period,
              yearBadge: _bestSave(paid, BillingPeriod.yearly),
              upfrontBadge: _bestSave(paid, BillingPeriod.prepaidYearly),
              onChanged: (p) => ref.read(selectedPeriodProvider(section).notifier).select(p),
            ),
          ),
        ],
        const SizedBox(height: 14),
        if (ordered.isEmpty)
          appear(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: PlanNote(icon: AppIcons.info, text: l.paymentsPersonalEmpty),
            ),
          )
        else
          appear(
            PlanCardsPager(
              key: ValueKey(family),
              count: ordered.length,
              onVisible: (i) => setState(() => _card = i),
              itemBuilder: (context, i) => _offer(ordered[i], family, catalog, period, subscription, features),
            ),
          ),
        if (visible != null) ...[const SizedBox(height: 30), appear(PlanIncludes(plan: visible))],
        // "Shaxsiy advokat" kartalari ostidagi SOS eslatmasi olib tashlandi (C1, 2026-11-23): SOS vitrinaning
        // birinchi slaydida va "nimalar kiradi" ro'yxatida bor.
        if (family == PlanFamily.ai) ...[
          const SizedBox(height: 10),
          appear(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: PlanNote(icon: AppIcons.info, text: l.paymentsAiRules),
            ),
          ),
        ],
        if (showMyPlan) _block(_myPlan, MyPlanCard(plans: plans), top: 26),
        // Avtoto'lov kartasi (2026-11-23): 403 bo'lsa o'zi chizilmaydi (bo'shliq ham yo'q). Tarif yo'q bo'lsa —
        // umuman yo'q (C1): "Faol tarif yo'q", "Keyingi to'lov sanasi —" kabi bo'sh qatorlar kerak emas.
        if (showMyPlan) _block(_autopay, AutopayCard(plans: plans, topGap: 14), top: 0),
        _block(_history, const PaymentHistorySection(), top: 26),
      ],
    );
  }

  /// Sahifa ramkasi — bo'sh katalogda ham, tariflarda ham aynan bir xil daraxt (`ScrollController` bitta
  /// surish ko'rinishiga ulangan qoladi; katalog bo'sh ⇄ to'la almashganda ikkinchisi ulanmaydi).
  /// Surish ko'rinishi qotirilgan qator ostidan boshlanadi: ekran o'quvchi yoki klaviatura fokuslagan
  /// element qator ostida qolmaydi. Kontent qator ostiga chizilaveradi (yuqoriga surilganda qator
  /// to'q rangga kiradi), lekin bosish va o'qish — faqat ko'rinish ichida.
  Widget _frame(
    BuildContext context, {
    required Widget header,
    required List<Widget> children,
    double bottomReserve = 0,
    Widget? bar,
  }) {
    final media = MediaQuery.of(context);
    return Stack(
      children: [
        Positioned(
          top: _headerBottom,
          left: 0,
          right: 0,
          bottom: 0,
          child: RefreshIndicator.adaptive(
            onRefresh: _refresh,
            // Surilganda va kontent balandligi o'zgarganda (muddat qatori ochilishi va h.k.) — pastki panel va
            // vitrina harakati qayta tekshiriladi.
            child: NotificationListener<Notification>(
              onNotification: (n) {
                if ((n is ScrollNotification && n.depth == 0) || (n is ScrollMetricsNotification && n.depth == 0)) {
                  _scheduleChecks();
                }
                return false;
              },
              child: SingleChildScrollView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                // Vitrina nuri va telefon sahifa boshida qator ortiga ham chiqadi (qator u yerda shaffof).
                clipBehavior: Clip.none,
                padding: EdgeInsets.only(bottom: media.padding.bottom + 32 + bottomReserve),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
              ),
            ),
          ),
        ),
        _PinnedHeader(scroll: _scroll, child: header),
        ?bar,
      ],
    );
  }

  Widget _offer(
    SubscriptionPlan plan,
    PlanFamily family,
    PlanCatalog catalog,
    BillingPeriod period,
    MySubscription? subscription,
    MyFeatures? features,
  ) {
    final current = isCurrentPlan(plan, subscription);
    return PlanOfferCard(
      plan: plan,
      period: period,
      quoted: family.section.quoted,
      featured: family.isFeatured(catalog, plan),
      current: current,
      subscription: subscription,
      // Limitlar faqat joriy tarif kartasida (boshqa tarifniki bo'lsa — ko'rsatilmaydi).
      features: current && (features == null || features.planId.isEmpty || features.planId == plan.id)
          ? features
          : null,
      ctaKey: _cta.putIfAbsent(plan.id, GlobalKey.new),
      onChoose: () => _choose(plan),
      onManage: () => _scrollTo(_myPlan),
    );
  }

  Widget _block(GlobalKey key, Widget child, {required double top}) => KeyedSubtree(
    key: key,
    child: Padding(padding: EdgeInsets.fromLTRB(16, top, 16, 0), child: child),
  );

  String _familyLabel(AppLocalizations l, PlanFamily f) => switch (f) {
    PlanFamily.personal => l.paymentsFamilyPersonal,
    PlanFamily.ai => l.paymentsFamilyAi,
    PlanFamily.other => l.paymentsOtherTitle,
  };

  /// "Joriy tarifingiz: Tezkor Himoya.AI Lite · 37 / 100".
  String _currentLine(AppLocalizations l, SubscriptionPlan plan, MyFeatures? features) {
    final usage = features?.planId == plan.id
        ? features?.items.where((f) => f.allowed && f.isLimited && (f.limit ?? 0) > 0).firstOrNull
        : null;
    final line = l.paymentsCurrentPlanLine(planNameOf(l, plan));
    // Raqamlar bir-biridan ajralmasin (bo'linmas bo'shliq).
    return usage == null ? line : '$line · ${usage.used ?? 0}\u00A0/\u00A0${usage.limit}';
  }

  /// Oiladagi pullik tariflar orasida shu davrdagi eng katta tejash ("−10%").
  String? _bestSave(List<SubscriptionPlan> plans, BillingPeriod period) {
    var best = 0;
    for (final p in plans) {
      final save = PlanPricing.listed(p, period).savePct;
      if (save > best) best = save;
    }
    return best > 0 ? '−$best%' : null;
  }

  /// Boshqa oila: sahifa boshiga qaytadi (vitrina, muddat va kartalar — yangi oilaniki).
  void _setFamily(PlanFamily family) {
    if (family == _family) return;
    setState(() {
      _family = family;
      _card = 0;
    });
    _sticky.value = false;
    _showcaseActive.value = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _scroll.positions.length != 1) return;
      if (plansStill(context)) {
        _scroll.jumpTo(0);
      } else {
        unawaited(_scroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic));
      }
      _scheduleChecks();
    });
  }

  void _choose(SubscriptionPlan plan) => context.push(Routes.checkout(plan.id));

  /// Bo'limga suradi (qotirilgan qatordan biroz pastroqqa — ko'rinish o'sha qator ostidan boshlanadi).
  void _scrollTo(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || _scroll.positions.length != 1) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;
    final position = _scroll.position;
    final target = (viewport.getOffsetToReveal(box, 0).offset - 8).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (plansStill(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(target, duration: const Duration(milliseconds: 450), curve: Curves.easeInOutCubic);
    }
  }

  /// Kadrdan keyin: pastki panel, vitrina harakati va panel balandligi.
  void _scheduleChecks() {
    if (_checking) return;
    _checking = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checking = false;
      if (!mounted) return;
      final media = MediaQuery.of(context);
      var sticky = false;
      final cta = _visibleCta?.currentContext?.findRenderObject();
      if (_stickyAllowed && cta is RenderBox && cta.attached && cta.hasSize) {
        final top = cta.localToGlobal(Offset.zero).dy;
        final bottom = top + cta.size.height;
        sticky = bottom > media.size.height - media.padding.bottom - 8 || bottom < _headerBottom + 8;
      }
      var active = _showcaseActive.value;
      final showcase = _showcase.currentContext?.findRenderObject();
      if (showcase is RenderBox && showcase.attached && showcase.hasSize) {
        active = showcase.localToGlobal(Offset(0, showcase.size.height)).dy > _headerBottom;
      }
      var barHeight = _barHeight;
      final bar = _bar.currentContext?.findRenderObject();
      if (bar is RenderBox && bar.attached && bar.hasSize) barHeight = bar.size.height;
      _sticky.value = sticky;
      _showcaseActive.value = active;
      // Panel balandligi (pastki zaxira joy) kamdan-kam o'zgaradi — sahifa bilan.
      if ((barHeight - _barHeight).abs() > 0.5) setState(() => _barHeight = barHeight);
    });
  }

  Future<void> _refresh() async {
    // Shartnoma (rozilik holati) ham qayta o'qiladi — keyingi qurilishda.
    ref.invalidate(subscriptionContractProvider);
    final pending = <Future<Object?>>[
      ref.refresh(plansProvider.future),
      ref.refresh(mySubscriptionProvider.future),
      ref.refresh(myFeaturesProvider.future),
      ref.refresh(paymentHistoryProvider.future),
      ref.refresh(autopayCardsProvider.future),
    ];
    try {
      await Future.wait(pending);
    } catch (_) {
      // Xatolar har bir bo'limda "Qayta urinish" bilan ko'rsatiladi.
    }
  }
}

/// Pastki panel: pastdan chiqadi va so'nadi; yashirin bo'lsa — bosilmaydi va
/// ekran o'quvchiga ko'rinmaydi.
class _StickyBarSlot extends StatelessWidget {
  const _StickyBarSlot({required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = plansDuration(context, const Duration(milliseconds: 220));
    return IgnorePointer(
      ignoring: !shown,
      child: ExcludeSemantics(
        excluding: !shown,
        child: AnimatedSlide(
          offset: shown ? Offset.zero : const Offset(0, 1),
          duration: duration,
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(opacity: shown ? 1 : 0, duration: duration, child: child),
        ),
      ),
    );
  }
}

/// "Boshqa tariflar" (vitrinasiz oila): sarlavha va izoh.
class _OtherHeader extends StatelessWidget {
  const _OtherHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final white = Theme.of(context).colorScheme.onPrimary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: FitText(
              title,
              style: TextStyle(
                fontFamily: AppText.display,
                fontSize: 24,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: white,
              ),
            ),
          ),
          const SizedBox(height: 6),
          FitText(
            subtitle,
            style: TextStyle(
              fontFamily: AppText.body,
              fontSize: 14.5,
              height: 1.38,
              color: white.withValues(alpha: 0.74),
            ),
          ),
        ],
      ),
    );
  }
}

/// Qotirilgan tepa qismi (status bar bilan): sahifa boshida shaffof — vitrina
/// foni ko'rinadi; kontent ostiga surilganda tungi panel rangida qoplanadi.
class _PinnedHeader extends StatelessWidget {
  const _PinnedHeader({required this.scroll, required this.child});

  final ScrollController scroll;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: scroll,
        builder: (context, child) {
          // Bir lahzaga ikkita ko'rinish ulangan bo'lsa ham (`position` xato beradi) — xavfsiz o'qish.
          final positions = scroll.positions;
          final offset = positions.length == 1 && positions.first.hasPixels ? positions.first.pixels : 0.0;
          final t = (offset / 24).clamp(0.0, 1.0);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.nightBar(cs).withValues(alpha: t),
              border: Border(
                bottom: BorderSide(color: cs.onPrimary.withValues(alpha: 0.08 * t)),
              ),
            ),
            child: child,
          );
        },
        child: Padding(
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
          child: child,
        ),
      ),
    );
  }
}

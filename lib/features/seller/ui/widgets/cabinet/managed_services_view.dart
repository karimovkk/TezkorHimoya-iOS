import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter/foundation.dart';

import 'package:tezkor_himoya_app/core/security/app_lock_trip.dart';
import 'package:tezkor_himoya_app/core/widgets/folder_tabs.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_labels.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/inline_action.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_service.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_services.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_error.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_statuses.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/config_sync.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/managed_services_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/rules_gate_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_groups.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_status_rules.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/accepting_orders_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_bottom_bar.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_style.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/catalog/catalog_flow.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/category_names.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/managed_service_tile.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/packages_section.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/rules_gate_row.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/rules_review_sheet.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_error_text.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_form_sheet.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_rules_sheet.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/services_tour.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/seller_home_tour.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/home/tour/seller_tour_state.dart';
import 'package:tezkor_himoya_app/core/widgets/search_filter_bar.dart';
import 'package:tezkor_himoya_app/core/session/app_user.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';
import 'package:tezkor_himoya_app/features/seller/logic/proposals/proposals_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_eligibility.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposals_entry_card.dart';

/// Tasdiqlangan sotuvchining xizmatlari — "Xizmatlarim" tabi. Tepadan pastga (2026-12-04, egasi rasmlari):
///
/// - ixcham "Buyurtma qabul qilish" kaliti ([AcceptingOrdersCard], butun hisob uchun, faqat o'zimnikida, belgisiz);
///   umumiy qoidalar qatori ([RulesGateRow]); profil tasdiqlanmagan bo'lsa — bitta eslatma;
/// - qidiruv (8 tadan ko'p xizmatda; nom, toifa, izoh);
/// - papka tablari ([FolderTabs], faqat matn): Hammasi · Faol · Pauzada · Nofaol · Narx qo'yilmagan · Qoidalar
///   qabul qilinmagan — har qator kartasidagi holat yozuvi bilan bir xil ([serviceFilterOf]). Kirishda doim
///   «Hammasi» (1-qoida); tab almashganda mazmun silliq almashadi ([FilterSwitcher]). Xizmatlar tanlangan tab
///   ostidagi oq kartada, qatorlar orasida ingichka chiziq;
/// - «Hammasi»da va qidiruv bo'sh bo'lsa — "Xizmat paketlari" ([PackagesSection]) va "Xizmat taklif qilish";
/// - pastda yopishgan "Xizmat qo'shish" (katalog → forma).
///
/// Qator bosilsa — xizmat sahifasi ([ServiceDetailsPage]): holat tanlagichi, narx, chatlar, qo'shimcha qatorlar,
/// "Tahrirlash". Sahifa ochiq turganda qator o'z joyida qoladi (holati o'zgarib tabdan chiqsa ham); sahifa
/// yopilgach ro'yxat qayta taqsimlanadi.
///
/// Xizmatni yoqish qoidalar sababli rad etilsa — qoidalar oynasi ochiladi; hammasi qabul qilinsa, yoqish o'zi
/// qayta urinadi (bir marta). Qoida qabul qilinsa, ro'yxat qayta o'qiladi. Server 403 + `account_status` (hisob
/// hali tasdiqlanmagan) qaytarsa — [fallback]. `managedServicesProvider` zanjiri o'zgarmagan. Umumiy qoidalar
/// darvozasi yopiq bo'lsa xizmatni yoqishdan OLDIN shu xizmat qoidalari ochiladi (server rad etishini kutmasdan).
///
/// [scope] — tashkilot egasi rejimi (a'zoning xizmatlari): kalit, darvoza, paketlar, narx kelishuvi va
/// tanishtiruv yo'q; qoidalarni a'zo o'zi qabul qiladi.
///
/// Tanishtiruv (2026-12-04, egasi: "Xizmatlarimga kirganda AI instruktor chiqsin… bosh sahifadagidek"): ilovaning
/// har ochilishida bir marta ([servicesTourSeenProvider]) — robotli oyna, keyin kalit → tablar → birinchi xizmat →
/// "Xizmat qo'shish" ([runServicesTour]).
class ManagedServicesView extends ConsumerStatefulWidget {
  const ManagedServicesView({
    super.key,
    required this.lawyer,
    required this.fallback,
    this.scope = ServiceScope.me,
    this.canAdd = true,
  });

  final bool lawyer;
  final Widget fallback;
  final ServiceScope scope;

  /// "Xizmat qo'shish" va tahrirlash ko'rinadi. Egasi rejimida forma va katalog
  /// a'zo nomidan yozishni o'rganmaguncha (scope parametri) — false.
  final bool canAdd;

  @override
  ConsumerState<ManagedServicesView> createState() => _ManagedServicesViewState();
}

class _ManagedServicesViewState extends ConsumerState<ManagedServicesView> {
  /// Amal bajarilayotgan xizmatlar.
  final _busy = <String>{};

  /// Ochiq karta (bir vaqtda bitta; null — hammasi yopiq).
  String? _openId;

  /// Ochilgan kartalar ochilgan paytdagi guruhida turadi (holati o'zgarsa
  /// ham): hamma karta yopilgach bo'shatiladi — ro'yxat qayta taqsimlanadi.
  final _pins = <String, ServiceGroup>{};

  /// Sahifa birinchi marta chizildi: kartalar navbat bilan faqat shunda chiqadi.
  bool _entered = false;

  void _toggle(String id, ServiceGroup shown) => setState(() {
    if (_openId == id) {
      _openId = null;
    } else {
      _openId = id;
      _pins.putIfAbsent(id, () => shown);
    }
  });

  /// Karta yopilib bo'ldi: boshqa karta ochiq bo'lmasa — joylar bo'shatiladi.
  void _closed() {
    if (!mounted || _openId != null || _pins.isEmpty) return;
    setState(_pins.clear);
  }

  /// Qidiruv (2026-11-25, egasi: "filter va search input qo'shish kerak" — doim).
  final _search = TextEditingController();

  /// Tab: kirishda doim «Hammasi» (1-qoida).
  ServiceFilter _filter = ServiceFilter.all;

  // ── Tanishtiruv (2026-12-04, egasi: "Xizmatlarimga kirganda AI instruktor chiqsin… bosh sahifadagidek") ──

  final _tour = ServicesTourKeys();
  Timer? _tourTimer;
  bool _touring = false;

  /// Sahifa ekranda ko'rinadimi (tab faol va ustida boshqa ekran yo'q).
  ValueListenable<TickerModeData>? _shown;
  bool _wasShown = true;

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

  /// Ro'yxat chizilgach (bloklar paydo bo'lib bo'lgach) — tanishtiruv. Faqat o'z xizmatlarida.
  void _planTour({Duration delay = const Duration(milliseconds: 1200)}) {
    if (_touring || !mounted || _owner) return;
    if (!ref.read(sellerTourEnabledProvider) || ref.read(servicesTourSeenProvider)) return;
    _tourTimer?.cancel();
    _tourTimer = Timer(delay, _startTour);
  }

  Future<void> _startTour() async {
    if (!mounted || _touring || ref.read(servicesTourSeenProvider)) return;
    // Ro'yxat hali yo'q (yuklanmoqda, xato, bo'sh) — chizilganda qayta rejalashtiriladi.
    if (!_tour.present.contains(SellerTourSpot.servicesFilter)) return;
    // Sahifa boshqa tab ortida — u yana ko'ringanda.
    if (!(_shown?.value.enabled ?? true)) return;
    // Ekran o'quvchida xira qatlam va strelkalar foyda bermaydi.
    if (context.getInheritedWidgetOfExactType<MediaQuery>()?.data.accessibleNavigation ?? false) {
      ref.read(servicesTourSeenProvider.notifier).mark();
      return;
    }
    // Ustida oyna/sahifa, klaviatura yoki ilova qulfi — keyinroq.
    final typing =
        View.of(context).viewInsets.bottom > 0 || FocusManager.instance.primaryFocus?.context?.widget is EditableText;
    if (Navigator.of(context, rootNavigator: true).canPop() || typing || AppLockTrip.blocking) {
      _planTour(delay: const Duration(seconds: 3));
      return;
    }
    setState(() => _touring = true);
    var answered = true;
    try {
      answered = await runServicesTour(
        context,
        keys: _tour,
        onAnswer: () async => ref.read(servicesTourSeenProvider.notifier).mark(),
      );
    } finally {
      if (mounted) {
        setState(() => _touring = false);
      } else {
        _touring = false;
      }
    }
    if (!answered && mounted) _planTour(delay: const Duration(seconds: 3));
  }

  bool get _owner => !widget.scope.isMe;

  /// Qo'shish va tahrirlash (egasi rejimida — [ManagedServicesView.canAdd]).
  bool get _editable => widget.canAdd;

  AsyncNotifierProvider<ManagedServicesController, ManagedServices> get _provider => servicesProviderFor(widget.scope);

  ManagedServicesController get _notifier => ref.read(_provider.notifier);

  @override
  void dispose() {
    _tourTimer?.cancel();
    _shown?.removeListener(_onShownChanged);
    _search.dispose();
    super.dispose();
  }

  String _nameOf(ManagedService item) => catalogServiceName(AppLocalizations.of(context), item.service);

  void _setBusy(String id, bool on) {
    if (!mounted) return;
    setState(() => on ? _busy.add(id) : _busy.remove(id));
  }

  Future<void> _refresh() async {
    if (!_owner) unawaited(ref.read(rulesGateProvider.notifier).refresh());
    try {
      ref.invalidate(_provider);
      await ref.read(_provider.future);
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  // ── Qo'shish va tahrirlash ──────────────────────────────────────────────

  /// «Xizmat qo'shish» oqimi ochiq (tekshiruv yoki oyna) — ikkinchi bosish e'tiborsiz.
  bool _adding = false;

  /// Backend so'ralmoqda (taklif qila oladimi, limit) — tugmada aylana; oyna ochilgach — yo'q.
  bool _checking = false;

  /// Ochiq takliflar limiti to'lganmi (10 / 10): to'lgan bo'lsa konstruktor emas — takliflar sahifasi (sababi bilan),
  /// aks holda butun forma to'ldirilib, faqat saqlashda 429 chiqardi. O'qib bo'lmasa — to'lmagan deb.
  Future<bool> _proposalsFull() => ref.read(proposalsProvider.future).then((p) => p.atLimit, onError: (_) => false);

  Future<void> _add() async {
    if (_adding) return;
    _adding = true;
    try {
      await _addFlow();
    } finally {
      _adding = false;
      if (mounted && _checking) setState(() => _checking = false);
    }
  }

  /// [work] davomida tugmada aylana.
  Future<T> _checked<T>(Future<T> work) async {
    if (mounted) setState(() => _checking = true);
    try {
      return await work;
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _addFlow() async {
    // 2026-12-04, egasi: «o'z xizmatini yaratish». Backend takliflarni bilsa — ikki yo'l: katalogdan tanlash yoki
    // o'z xizmatini tuzish (taklif → Tezkor Himoya ko'rib chiqadi → katalogga chiqadi). Bilmasa — darhol katalog.
    if (!_owner) {
      final eligibility = await _checked(
        ref
            .read(proposalEligibilityProvider(ProposalKind.newService).future)
            .then<ProposalEligibility?>((v) => v, onError: (_) => null),
      );
      if (!mounted) return;
      if (eligibility != null) {
        final l = AppLocalizations.of(context);
        final own = await showSelectSheet<bool>(
          context,
          title: l.sellerProposalsAddTitle,
          options: [
            SelectOption(
              value: false,
              label: l.sellerProposalsAddCatalog,
              subtitle: l.sellerProposalsAddCatalogText,
              icon: AppIcons.store,
            ),
            SelectOption(
              value: true,
              label: l.sellerProposalsAddOwn,
              subtitle: l.sellerProposalsAddOwnText,
              icon: AppIcons.lightbulb,
            ),
          ],
        );
        if (own == null || !mounted) return;
        if (own) {
          // Taklif qila olmasa yoki limit to'lgan bo'lsa — takliflar sahifasi: qulf glifli sabab kartasi va tuzatish
          // havolasi (yoki "Ochiq takliflar: 10 / 10").
          final open = eligibility.eligible && !await _checked(_proposalsFull());
          if (!mounted) return;
          openRoute(context, open ? Routes.sellerProposalNew() : Routes.sellerProposals);
          return;
        }
      }
    }
    if (!mounted) return;
    // Katalog (kategoriyalar → xizmatlar → xizmat sahifasi): forma xizmat sahifasi ustida ochiladi; saqlansa katalog
    // yopiladi va natija shu yerga keladi (qoidalar kerak bo'lsa — oynasi).
    final added = await showCatalogPicker<(ServiceFormResult, String)>(
      context,
      lawyer: widget.lawyer,
      scope: widget.scope,
      onAdd: (ctx, picked) async {
        final name = catalogServiceName(AppLocalizations.of(ctx), picked.service);
        final result = await showServiceForm(
          ctx,
          service: picked.service,
          pricing: picked.pricing,
          scope: widget.scope,
        );
        return result == null ? null : (result, name);
      },
    );
    if (added == null || !mounted) return;
    await _afterForm(added.$1, added.$2);
  }

  /// [priceError] va [activate] — faollashtirishda narx rad etilgan: forma
  /// narx maydonida, sababi va oralig'i bilan, holat "Faol" tanlangan ochiladi.
  Future<void> _edit(
    ManagedService item, {
    bool focusPrice = false,
    ServiceError? priceError,
    bool activate = false,
  }) async {
    if (!item.service.isActive || !_editable) return;
    final result = await showServiceForm(
      context,
      service: item.service,
      item: item,
      focusPrice: focusPrice,
      scope: widget.scope,
      priceError: priceError,
      activate: activate,
    );
    await _afterForm(result, _nameOf(item));
  }

  /// Narx xatosi turlari (forma narx maydoni ostida ko'rsatadi).
  static const _priceKinds = {
    ServiceErrorKind.range,
    ServiceErrorKind.belowMin,
    ServiceErrorKind.aboveMax,
    ServiceErrorKind.noPrice,
  };

  /// Forma saqlandi, lekin qoidalar qabul qilinmagani uchun xizmat yoqilmadi —
  /// qoidalar oynasi; hammasi qabul qilinsa, yoqish qayta urinadi.
  Future<void> _afterForm(ServiceFormResult? result, String name) async {
    if (result == null || !result.rulesRequired || !mounted) return;
    await _openRules(
      result.serviceId,
      name,
      activate: true,
      notActivated: AppLocalizations.of(context).sellerServicesV3SavedRulesPending,
    );
  }

  // ── Holat ───────────────────────────────────────────────────────────────

  /// Holatni o'zgartiradi (zanjir — `ManagedServicesController.setStatus`).
  /// Yoqish qoidalar sababli rad etilsa — qoidalar oynasi ([afterRules] —
  /// qoidalardan keyingi qayta urinish: oyna ikkinchi marta ochilmaydi).
  /// Butun zanjir (oyna, forma) tugagach yakunlanadi — kartadagi tanlagich
  /// shungacha tanlangan holatni ko'rsatadi, keyin serverdagisini.
  Future<void> _setStatus(String id, String name, String status, {bool afterRules = false}) async {
    final l = AppLocalizations.of(context);
    final notifier = _notifier;
    // Darvoza yopiq (qabul qilinmagan qoida bor) — yoqishdan oldin shu xizmat
    // qoidalari ochiladi, to'sqinlik qilayotganlari birinchi (web
    // `changeStatus`: `gate.closed` → `openRulesDrawer`).
    if (!_owner && !afterRules && status == ServiceStatuses.active) {
      final gate = ref.read(rulesGateProvider).value;
      if (gate != null && gate.closed) {
        final item = ref.read(_provider).value?.items.where((x) => x.id == id).firstOrNull;
        await _openRules(
          id,
          name,
          focus: gate.focusFor(serviceId: id, categoryId: item?.service.categoryId ?? ''),
          activate: true,
        );
        return;
      }
    }
    _setBusy(id, true);
    ConfigSync? sync;
    Object? error;
    try {
      sync = await notifier.setStatus(id, status);
    } catch (e) {
      error = e;
    }
    _setBusy(id, false);
    if (!mounted) return;
    final activating = status == ServiceStatuses.active;
    if (error != null) {
      final se = ServiceError.of(error);
      if (se.kind == ServiceErrorKind.rulesRequired && _owner) {
        // Egasi a'zo nomidan qoidalarni qabul qila olmaydi.
        showSnack(context, l.sellerServicesCfgOwnerRulesNote);
        return;
      }
      if (se.kind == ServiceErrorKind.rulesRequired && activating && !afterRules) {
        await _openRules(id, name, focus: se.missingRuleIds, activate: true);
        return;
      }
      // Narx yangi chegaradan tashqarida (2026-11-21, MOBILE §9: `price_below_minimum`
      // / `price_above_maximum`): faqat xabar emas — forma narx maydonida ochiladi.
      // Chegaralar xato tanasidan yangilanadi (2026-11-23, SERVICE_PRICING §6).
      if (_priceKinds.contains(se.kind) && se.limits != null) notifier.applyLimits(id, se.limits!);
      if (activating && _editable && _priceKinds.contains(se.kind)) {
        final item = ref.read(_provider).value?.items.where((x) => x.id == id).firstOrNull;
        if (item != null && item.service.isActive) {
          await _edit(item, focusPrice: true, priceError: se, activate: true);
          return;
        }
      }
      showSnack(context, serviceErrorText(context, se));
      if (se.kind == ServiceErrorKind.notFound) ref.invalidate(_provider);
      return;
    }
    switch (sync!.status) {
      case ConfigSyncStatus.ok:
        showSnack(context, switch (status) {
          ServiceStatuses.active => l.sellerCabinetStatusSavedActive,
          ServiceStatuses.paused => l.sellerCabinetStatusSavedPaused,
          _ => l.sellerCabinetStatusSavedInactive,
        });
      case ConfigSyncStatus.rulesRequired:
        if (afterRules) {
          showSnack(context, l.sellerServicesV3ErrRules);
        } else {
          await _openRules(id, name, activate: true);
        }
      case ConfigSyncStatus.failed:
        // Holat saqlandi, lekin xizmat hali mijozlarga ko'rinib turishi mumkin.
        showSnack(context, l.sellerServicesV3ConfigOffFailed);
    }
  }

  // ── Qoidalar ────────────────────────────────────────────────────────────

  /// Qoidalar oynasi. [activate] — yoqish uchun ochilgan: hammasi qabul
  /// qilinsa yoqish qayta urinadi, hech narsa qabul qilinmasa — [notActivated]
  /// (yoki "Avval qoidalarni qabul qiling"). Qabuldan keyin ro'yxat qayta o'qiladi.
  Future<void> _openRules(
    String id,
    String name, {
    List<String> focus = const [],
    bool activate = false,
    String? notActivated,
  }) async {
    final notifier = _notifier;
    final outcome = await showServiceRulesSheet(context, serviceId: id, serviceName: name, focusIds: focus);
    if (!mounted) return;
    if (activate && outcome == RulesOutcome.done) {
      await _setStatus(id, name, ServiceStatuses.active, afterRules: true);
    } else if (activate) {
      showSnack(context, notActivated ?? AppLocalizations.of(context).sellerServicesV3ErrRules);
    } else if (outcome == RulesOutcome.done) {
      showSnack(context, AppLocalizations.of(context).sellerServicesV3RulesDone);
    }
    if (outcome != RulesOutcome.none) {
      unawaited(notifier.rulesAccepted());
      unawaited(ref.read(rulesGateProvider.notifier).refresh());
    }
  }

  /// Umumiy darvoza oynasi (tepadagi qatordan): qabul qilingan bo'lsa —
  /// ro'yxat qayta o'qiladi (backend avval faol bo'lgan xizmatlarni tiklaydi).
  Future<void> _reviewRules() async {
    final notifier = _notifier;
    final accepted = await showRulesReviewSheet(context);
    if (!mounted || !accepted) return;
    unawaited(notifier.rulesAccepted());
  }

  // ── Tuzatish, yopiq "Faol" va o'chirish ─────────────────────────────────

  void _fix(ServiceRow row, ServiceFix fix) {
    final item = row.item;
    switch (fix) {
      // Qoidalarni ko'rish: qabuldan keyin backend avval faol bo'lgan xizmatni
      // o'zi tiklaydi — sotuvchi pauzaga qo'ygan xizmat o'zicha yoqilmaydi.
      case ServiceFix.rules:
        if (_owner) {
          showSnack(context, AppLocalizations.of(context).sellerServicesCfgOwnerRulesNote);
        } else {
          unawaited(_openRules(item.id, _nameOf(item)));
        }
      case ServiceFix.price:
        unawaited(_edit(item, focusPrice: true));
      case ServiceFix.activate:
        unawaited(_setStatus(item.id, _nameOf(item), ServiceStatuses.active));
      case ServiceFix.support:
        openRoute(context, Routes.support);
    }
  }

  /// Yopiq "Faol" bosildi: yo'li ochiladi — qoidalar (hammasi qabul qilinsa,
  /// yoqish o'zi qayta urinadi) yoki narx formasi ("Faol" tanlangan holda).
  Future<void> _unlock(ServiceRow row, StatusLock lock) async {
    final item = row.item;
    switch (lock) {
      case StatusLock.rules:
        final gate = ref.read(rulesGateProvider).value;
        await _openRules(
          item.id,
          _nameOf(item),
          focus: gate == null ? const [] : gate.focusFor(serviceId: item.id, categoryId: item.service.categoryId),
          activate: true,
        );
      case StatusLock.price:
        await _edit(item, focusPrice: true, activate: true);
      case StatusLock.ownerRules || StatusLock.catalogPrice || StatusLock.catalog:
        break;
    }
  }

  /// O'chirish — avval pastki oynada so'raladi (qizil, ilova uslubi).
  /// «Yaxshilashni taklif qilish» (2026-12-03 MD §3.1): taklif qila olmasa — sababi va tuzatish yo'li, aks holda
  /// yaxshilash formasi (katalog xizmati bo'yicha).
  Future<void> _improve(ManagedService item) async {
    final eligibility = await ref
        .read(proposalEligibilityProvider(ProposalKind.improvement).future)
        .catchError((Object _) => null);
    if (!mounted) return;
    if (eligibility != null && !eligibility.eligible) {
      final advocate = ref.read(sessionProvider).user?.appRole == AppRole.advocate;
      await showProposalEligibilitySheet(context, eligibility, advocate: advocate);
      return;
    }
    if (await _proposalsFull()) {
      if (mounted) openRoute(context, Routes.sellerProposals);
      return;
    }
    if (!mounted) return;
    openRoute(context, Routes.sellerProposalNew(serviceId: item.service.id, serviceName: _nameOf(item)));
  }

  /// [leave] — xizmat sahifasini yopadi (tasdiqlangach, o'chirishdan oldin).
  Future<void> _remove(ManagedService item, {VoidCallback? leave}) async {
    final l = AppLocalizations.of(context);
    final name = _nameOf(item);
    final ok =
        await showActionSheet<bool>(
          context,
          builder: (sheet) => ActionSheet(
            icon: AppIcons.delete,
            title: l.sellerCabinetRemoveTitle,
            lead: [l.sellerCabinetRemoveText(name), if (item.promoted) l.sellerServicesV3RemovePromo].join('\n\n'),
            danger: true,
            confirmLabel: l.commonDelete,
            onConfirm: () => Navigator.of(sheet).pop(true),
            cancelLabel: l.commonBack,
            onCancel: () => Navigator.of(sheet).pop(false),
          ),
        ) ??
        false;
    if (!ok || !mounted) return;
    leave?.call();
    final notifier = _notifier;
    _setBusy(item.id, true);
    try {
      await notifier.remove(item.id);
      if (mounted) {
        setState(() {
          if (_openId == item.id) _openId = null;
          _pins.remove(item.id);
        });
      }
      if (mounted) showSnack(context, l.sellerCabinetServiceRemoved);
    } catch (e) {
      if (!mounted) return;
      final se = ServiceError.of(e);
      showSnack(context, serviceErrorText(context, se));
      if (se.kind == ServiceErrorKind.notFound) ref.invalidate(_provider);
    } finally {
      _setBusy(item.id, false);
    }
  }

  // ── Ko'rinish ───────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(_provider);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return async.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      // Yangilash xatosi — ro'yxat joyida qoladi, xato qisqa xabarda.
      skipError: true,
      loading: () => const ServicesListSkeleton(),
      error: (e, _) => ServiceError.of(e).kind == ServiceErrorKind.pendingAccount
          ? widget.fallback
          : Padding(
              padding: EdgeInsets.only(bottom: bottom),
              child: ErrorView(error: e, onRetry: () => ref.invalidate(_provider)),
            ),
      data: (data) => data.items.isEmpty ? _empty(context, data) : _list(context, data),
    );
  }

  Widget _empty(BuildContext context, ManagedServices data) {
    final l = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return RefreshIndicator.adaptive(
      onRefresh: _refresh,
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: bottom),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: (c.maxHeight - bottom).clamp(0, double.infinity)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!data.profile.verified)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: _VerifyNote(onVerify: _owner ? null : _verify),
                  ),
                EmptyView(
                  icon: AppIcons.store,
                  title: l.sellerServicesV3EmptyTitle,
                  message: _owner ? null : l.sellerServicesV3EmptyText,
                  action: _editable
                      ? WideButton(
                          label: l.sellerCabinetServicesAdd,
                          icon: AppIcons.add,
                          busy: _checking,
                          onPressed: _add,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _verify() => openRoute(context, Routes.onboarding);

  Widget _list(BuildContext context, ManagedServices data) {
    final l = AppLocalizations.of(context);
    final o = ServicesOverview.of(data);
    final stagger = !_entered;
    if (stagger) WidgetsBinding.instance.addPostFrameCallback((_) => _entered = true);
    final query = _search.text;
    final filter = _filter;
    // Ko'rsatiladigan tartib (backend tartibi guruhlar ichida saqlanadi): ko'rinmaydiganlar, ko'rinadiganlar,
    // pauzadagilar; ochilgan xizmat ochilgan paytdagi guruhida turadi.
    final shown = {for (final g in ServiceGroup.values) g: <ServiceRow>[]};
    for (final item in data.items) {
      final row = ServicesOverview.rowOf(data, item);
      shown[_pins[item.id] ?? row.group]!.add(row);
    }
    // Sahifasi ochiq xizmat tabdan chiqib ketsa ham (masalan, "Faol" tabida pauzaga qo'yildi) — sahifa yopilguncha
    // ro'yxatda qoladi: sahifa o'z ma'lumotini shu qatordan oladi.
    final rows = [
      for (final g in [ServiceGroup.hidden, ServiceGroup.visible, ServiceGroup.paused])
        ...filterRows(shown[g]!, query, _nameOf).where((r) => r.item.id == _openId || inServiceFilter(r, filter)),
    ];
    // Umumiy qoidalar qatori ko'rinadimi (RulesGateRow bilan bir shart); egasi rejimida darvoza yo'q.
    final gateClosed = !_owner && ref.watch(rulesGateProvider.select((g) => g.value?.closed ?? false));
    // Yaxshilash taklifi — faqat o'zimnikida va backend yo'lni bilsa (eski backendda — yo'q).
    final improvable = !_owner && ref.watch(proposalEligibilityProvider(ProposalKind.improvement)).value != null;
    final layout = rows.map((r) => r.item.id).join(',');
    // Hech narsa topilmadi: qidiruvda — "topilmadi", tabda — shu holatdagi xizmat yo'q.
    final emptyText = query.trim().isNotEmpty ? l.sellerServicesV3SearchEmpty : l.sellerServicesV3FilterEmpty;
    final accepting = !_owner;
    final canTour = !_owner && rows.isNotEmpty;
    _tour.present = {
      if (accepting && acceptingOrdersShown(ref)) SellerTourSpot.servicesAccept,
      SellerTourSpot.servicesFilter,
      if (canTour) SellerTourSpot.servicesRow,
      if (_editable) SellerTourSpot.servicesAdd,
    };
    // Har qurilishda vaqt qaytadan boshlanmasin — rejalashtirilgan bo'lsa tegilmaydi.
    if (!_owner && !_touring && _tourTimer?.isActive != true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_tourTimer?.isActive != true) _planTour();
      });
    }

    Widget tile(int i, ServiceRow row) {
      final child = ManagedServiceTile(
        row: row,
        first: i == 0,
        last: i == rows.length - 1,
        square: true,
        expanded: _openId == row.item.id,
        onToggle: () => _toggle(row.item.id, _pins[row.item.id] ?? row.group),
        onClosed: _closed,
        busy: _busy.contains(row.item.id),
        showNegotiation: !_owner,
        owner: _owner,
        // Tepadagi qoidalar qatori ko'rinsa — kartadagi qoida tugmasi och.
        quietRules: gateClosed,
        gateClosed: gateClosed,
        onEdit: row.item.service.isActive && _editable ? () => _edit(row.item) : null,
        onEditPrice: row.item.service.isActive && _editable && row.item.limits?.isZero != true
            ? () => _edit(row.item, focusPrice: true)
            : null,
        onRules: _owner ? null : () => _openRules(row.item.id, _nameOf(row.item)),
        onRemove: (leave) => _remove(row.item, leave: leave),
        onImprove: improvable ? () => _improve(row.item) : null,
        onStatus: (status) => _setStatus(row.item.id, _nameOf(row.item), status),
        onFix: (fix) => _fix(row, fix),
        onUnlock: (lock) => _unlock(row, lock),
      );
      return FadeSlideIn(
        key: ValueKey('svc-${row.item.id}'),
        delay: stagger ? staggerOf(i) : Duration.zero,
        child: child,
      );
    }

    final tabs = [
      FolderTab(value: ServiceFilter.all, label: l.commonAll),
      FolderTab(value: ServiceFilter.active, label: serviceStatusLabel(l, ServiceStatuses.active)),
      FolderTab(value: ServiceFilter.paused, label: serviceStatusLabel(l, ServiceStatuses.paused)),
      FolderTab(value: ServiceFilter.inactive, label: serviceStatusLabel(l, ServiceStatuses.inactive)),
      FolderTab(value: ServiceFilter.noPrice, label: l.sellerServicesV3NoPrice),
      FolderTab(value: ServiceFilter.rules, label: l.sellerServicesV3StateRules),
    ];

    final list = Column(
      children: [
        Expanded(
          child: RefreshIndicator.adaptive(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                // 2026-11-27 (egasi: "soddaroq, tushunarliroq"): avval butun hisobga tegishli kartalar — buyurtma
                // qabul qilish, qoidalar, tasdiq; keyin qidiruv va tablar — to'g'ridan-to'g'ri o'zi filtrlaydigan
                // ro'yxat ustida.
                if (accepting)
                  KeyedSubtree(
                    key: _tour.accept,
                    child: const AcceptingOrdersCard(padding: EdgeInsets.only(bottom: 12)),
                  ),
                if (!_owner) RulesGateRow(onReview: _reviewRules, padding: const EdgeInsets.only(bottom: 12)),
                if (!o.profileVerified) ...[_VerifyNote(onVerify: _owner ? null : _verify), const SizedBox(height: 12)],
                FadeSlideIn(
                  child: _SearchField(controller: _search, onChanged: () => setState(() {})),
                ),
                const SizedBox(height: 12),
                // 2026-12-04 (egasi namunasi): papka tablari — matn, belgisiz; tanlangan tab oq bo'lib ro'yxatga
                // qo'shiladi. Xizmatlar shu kartaning ichida, qatorlar orasida ingichka chiziq.
                FadeSlideIn(
                  child: FolderTabs<ServiceFilter>(
                    key: const ValueKey('svc-filter'),
                    bandKey: _tour.filter,
                    keyPrefix: 'svc-tab',
                    tabs: tabs,
                    value: filter,
                    semanticLabel: l.sellerServicesV3Title,
                    onChanged: (v) => setState(() => _filter = v),
                    child: KeyedSubtree(
                      key: _tour.row,
                      child: FilterSwitcher(
                        filterKey: '$layout#${filter.name}',
                        child: rows.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(vertical: 20),
                                child: EmptyView(icon: AppIcons.duoSearch, message: emptyText),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [for (final (i, row) in rows.indexed) tile(i, row)],
                              ),
                      ),
                    ),
                  ),
                ),
                if (!_owner && query.isEmpty && filter == ServiceFilter.all) const PackagesSection(),
                if (!_owner && query.isEmpty && filter == ServiceFilter.all)
                  const ProposalsEntryCard(padding: EdgeInsets.only(top: 12)),
              ],
            ),
          ),
        ),
        if (_editable)
          CabinetBottomBar(
            child: KeyedSubtree(
              key: _tour.add,
              child: WideButton(
                label: l.sellerCabinetServicesAdd,
                icon: AppIcons.add,
                busy: _checking,
                onPressed: _add,
              ),
            ),
          ),
      ],
    );
    // Tanishtiruv davomida sahifa bosilmaydi va surilmaydi (ko'rsatkichlar orasidagi lahzada ham).
    return IgnorePointer(ignoring: _touring, child: list);
  }
}

/// Xizmatlar ichidan qidiruv (8 tadan ko'p xizmatda): yo'riqnoma maydonga
/// to'liq sig'adigan eng uzuni ("Xizmatlarim ichidan qidirish" → "Qidirish"),
/// "…" bilan kesilmaydi; yozilganda — tozalash tugmasi (48 pt).
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Buyurtmalar tabidagi qidiruv bilan bir xil maydon (2026-11-27, A7: avval biri soyali, biri chegarali edi).
    return KeyedSubtree(
      key: const ValueKey('svc-search'),
      child: SearchFilterBar(
        controller: controller,
        hints: '${l.sellerServicesCfgSearchHint}\n${l.commonSearch}',
        onChanged: (_) => onChanged(),
      ),
    );
  }
}

/// Profil tasdiqlanmagan: bitta eslatma (ko'k holat qatori) va "Tasdiqdan
/// o'tish" ([onVerify] null — egasi rejimi: faqat eslatma).
class _VerifyNote extends StatelessWidget {
  const _VerifyNote({required this.onVerify});

  final VoidCallback? onVerify;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StateBar(icon: AppIcons.hourglass, title: l.sellerServicesV3VerifyTitle, text: l.sellerServicesV3VerifyText),
          if (onVerify != null) ...[
            const SizedBox(height: 10),
            InlineAction(
              label: l.sellerServicesV3VerifyAction,
              icon: AppIcons.shieldCheck,
              expand: true,
              onPressed: onVerify,
            ),
          ],
        ],
      ),
    );
  }
}

/// Yuklanish: holat qatori, guruh sarlavhasi va uchta xizmat kartasi shaklida.
class ServicesListSkeleton extends StatelessWidget {
  const ServicesListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      const Skeleton(width: 240),
      const SizedBox(height: 26),
      const Skeleton(width: 170, height: 18),
      for (var i = 0; i < 3; i++) ...[
        const SizedBox(height: 12),
        const AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton(width: 44, height: 36, radius: 10),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Skeleton(width: 190, height: 16), SizedBox(height: 10), Skeleton(width: 110)],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Skeleton(height: 56, radius: 14),
            ],
          ),
        ),
      ],
    ],
  );
}

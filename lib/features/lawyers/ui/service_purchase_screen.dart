import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/payments/click_pay_controller.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/payments/payment_info.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/contact_guard.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/app_select_field.dart';
import 'package:tezkor_himoya_app/core/widgets/async_view.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/models/market_service.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/purchase_input.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/category_tree_provider.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/lawyer_detail_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/price_quote_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/purchase_draft_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/purchase_submit_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/service_categories_provider.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/service_category_key.dart';
import 'package:tezkor_himoya_app/features/lawyers/logic/service_purchase_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_labels.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_style.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/channel_selector.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/notice_banner.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/price_options_section.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/price_summary_card.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/provider_option_tile.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/purchase_bottom_bar.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/purchase_result_view.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/purchase_step_card.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_summary_card.dart';

/// Tanlangan mutaxassis xizmatini sotib olish (qadamlar bilan). Xizmat
/// sahifasidan (`ServiceDetailScreen`, "Buyurtma berish") ochiladi; mutaxassis
/// tanlanmagan xaridda "Mutaxassisni o'zim tanlayman" — o'sha sahifada.
///
/// Ketma-ketlik: xizmat kartasi → 1. muammo matni → 2. bog'lanish (tezlik va
/// usul) → 3. narx opsiyalari (bo'lsa) → to'lov usuli (`GET /payments/providers`:
/// faqat yoqilgan Click va ATMOS; ro'yxat yo'q yoki bo'sh bo'lsa tanlov
/// ko'rsatilmaydi va provayderni backend tanlaydi) → to'lov tafsilotlari.
/// Pastda qotirilgan panel: jami summa va "Sotib olish" (birinchi hisob
/// kelguncha yopiq) → `POST .../purchase-request`. Javobdagi to'lov — Click
/// yoki ATMOS kartasi ([PurchaseResultView]): sahifani o'zi ochadi va holatni
/// backenddan kuzatadi; keyin buyurtma ochiladi ([Routes.order]). 2026-11-21
/// dan Telegram (operator tasdig'i) yo'li yo'q.
///
/// Izohdagi telefon, havola va boshqa kontaktlar yuborilmaydi (ApiClient ham to'xtatadi).
class ServicePurchaseScreen extends ConsumerStatefulWidget {
  const ServicePurchaseScreen({super.key, required this.lawyerId, required this.serviceId});

  final String lawyerId;
  final String serviceId;

  @override
  ConsumerState<ServicePurchaseScreen> createState() => _ServicePurchaseScreenState();
}

/// Formaning hisoblangan holati (forma va pastki panel uchun bitta).
class _FormState {
  const _FormState({
    required this.service,
    required this.quoteKey,
    required this.quote,
    required this.offered,
    required this.alternative,
    required this.provider,
    required this.blocked,
    required this.contactsFound,
    required this.fieldErrors,
    required this.total,
    required this.canSend,
    required this.errorLine,
    required this.optionsVisible,
    this.errorSupport = false,
  });

  final MarketService service;
  final QuoteKey quoteKey;
  final QuoteState quote;

  /// Taklif qilinadigan provayderlar (bo'sh — tanlov ko'rsatilmaydi).
  final List<String> offered;

  /// Ishlamay qolgan provayder o'rniga taklif qilinadigan boshqa yoqilgan
  /// provayder ('' — yo'q: faqat "Yordam").
  final String alternative;

  /// Yuboriladigan provayder ('' — yuborilmaydi, backend tanlaydi).
  final String provider;
  final String blocked;
  final bool contactsFound;
  final Map<String, String> fieldErrors;
  final num total;
  final bool canSend;
  final String? errorLine;
  final bool optionsVisible;

  /// Xato yordam talab qiladi (provayder sozlamasi, rad etilgan sahifa, fiskal).
  final bool errorSupport;
}

class _ServicePurchaseScreenState extends ConsumerState<ServicePurchaseScreen> {
  final _note = TextEditingController();
  String _speed = '';
  String _channel = 'chat';
  String _provider = '';

  /// Oxirgi yuborishda ishlatilgan provayder (natija ekrani uchun).
  String _lastVia = '';

  PurchaseKey get _key => (lawyerId: widget.lawyerId, serviceId: widget.serviceId);

  @override
  void initState() {
    super.initState();
    // Qoralama: xizmat sahifasiga qaytib, forma yana ochilganda yozilganlar joyida.
    final draft = ref.read(purchaseDraftProvider(_key));
    _note.text = draft.note;
    _speed = draft.speed;
    _channel = draft.channel;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  PurchaseDraftController get _draft => ref.read(purchaseDraftProvider(_key).notifier);

  /// Taklif qilinadigan provayderlar: yoqilgan Click va ATMOS
  /// ([PaymentProviders.hosted] tartibida). Ro'yxat hali kelmagan, o'qilmagan
  /// yoki bo'sh — hech narsa (tanlov ko'rsatilmaydi, provayderni backend
  /// tanlaydi). Mutaxassisni backend tanlaydigan xaridda (`POST /orders`) ATMOS
  /// yashirin: shartnomada faqat `purchase-request` uchun aytilgan (backend
  /// savoli — OCHIQ_SAVOLLAR 34).
  List<String> _offered(PaymentProviders? pv) => [
    for (final p in pv?.hosted ?? const <String>[])
      if (PurchaseInput.providers.contains(p) && (p != 'atmos' || widget.lawyerId.isNotEmpty)) p,
  ];

  Future<void> _submit({required String via, required List<String> optionIds}) async {
    final l = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    _lastVia = via;
    final input = PurchaseInput(
      paymentProvider: via,
      note: _note.text,
      preferredChannel: _channel,
      contactSpeed: _speed,
      preferredTime: _speed.isNotEmpty ? speedLabel(l, _speed) : '',
      urgency: PurchaseInput.urgencyOf(_speed),
      selectedOptionIds: optionIds,
    );
    final ctrl = ref.read(purchaseSubmitProvider(_key).notifier);
    await ctrl.submit(input);
    if (!mounted) return;
    final result = ref.read(purchaseSubmitProvider(_key)).result;
    if (result == null) return;
    _draft.clear();
    ref.invalidate(openOrdersByServiceProvider);
    // To'lov sahifasini (Click yoki ATMOS) natija ekranidagi to'lov kartasi
    // o'zi ochadi va holatni kuzatadi.
  }

  void _openOrder(String orderId) {
    if (orderId.isEmpty) {
      // Buyurtmalar — pastki menyu bo'limi (2026-11-18): tabga o'tiladi.
      context.go(Routes.orders);
    } else {
      context.pushReplacement(Routes.order(orderId));
    }
  }

  /// Forma holatini hisoblaydi (xizmat bor, natija va faol buyurtma yo'q bo'lsa).
  _FormState _formState(BuildContext context, PurchaseSetup s, PurchaseSubmitState submit) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final service = s.service!;
    final seller = s.seller;
    final user = ref.watch(sessionProvider).user;
    // Mutaxassis tanlanmagan xarid: hisob ham mutaxassissiz (web `PriceOptions`).
    final quoteKey = (serviceId: service.id, lawyerUserId: seller?.userId ?? '');
    final q = ref.watch(priceQuoteProvider(quoteKey));
    final providers = ref.watch(paymentProvidersProvider).value;
    final options = ref.watch(priceOptionsProvider(service.id));
    final offered = _offered(providers);
    // Standart — birinchi taklif (Click, u o'chiq bo'lsa ATMOS).
    final provider = offered.contains(_provider) ? _provider : (offered.isEmpty ? '' : offered.first);
    // Ishlamay qolgan provayder o'rniga — boshqa yoqilgan provayder (bo'lmasa '').
    final failed = submit.failedProvider;
    final alternative = failed.isEmpty ? '' : offered.firstWhere((p) => p != failed, orElse: () => '');

    final blocked = seller != null && user != null && user.id == seller.userId
        ? l.lawyersBlockedOwn
        : user != null && !user.isClient
        ? l.lawyersBlockedSeller
        : seller != null && !seller.verified
        ? l.lawyersBlockedUnverified
        : seller != null && !seller.available
        ? l.lawyersBlockedBusy
        : '';

    final contacts = findContacts(_note.text);
    final fieldErrors = fieldErrorsOf(submit.error, lang);
    final total = q.quote != null && q.quote!.totalPrice > 0 ? q.quote!.totalPrice : service.price;
    final canSend =
        blocked.isEmpty &&
        !submit.refused &&
        !submit.busy &&
        !q.pending &&
        !q.failed &&
        contacts.isEmpty &&
        _note.text.length <= PurchaseInput.noteMax &&
        total > 0;

    String? errorLine;
    if (submit.stale == StaleKind.service) {
      errorLine = l.lawyersBuyStaleService;
    } else if (submit.stale == StaleKind.seller) {
      errorLine = l.lawyersBuyStaleSeller;
    } else if (failed.isNotEmpty && !submit.refused) {
      // Provayder xatosi — o'z bannerida (boshqa provayder yoki "Yordam").
    } else if (submit.error != null &&
        !fieldErrors.keys.any(const {'note', 'contact_speed', 'preferred_channel'}.contains)) {
      // Formada ko'rsatilmagan maydon xatosi ham umumiy matn sifatida chiqadi.
      errorLine = errorText(context, submit.error, codes: marketErrorCodes(l));
    }

    return _FormState(
      service: service,
      quoteKey: quoteKey,
      quote: q,
      offered: offered,
      alternative: alternative,
      provider: provider,
      blocked: blocked,
      contactsFound: contacts.isNotEmpty,
      fieldErrors: fieldErrors,
      total: total,
      canSend: canSend,
      errorLine: errorLine,
      optionsVisible: PriceOptionsSection.visibleFor(options, options.value?.sections.isNotEmpty ?? false),
      // Provayder xatosi (provayder yuborilmagan bo'lsa ham) — yordam taklif qilinadi.
      errorSupport:
          errorLine != null &&
          switch (submit.error) {
            final ApiError e =>
              paymentSupportErrors.contains(e.errorCode) || paymentProviderErrors.contains(e.errorCode),
            _ => false,
          },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final setup = ref.watch(purchaseSetupProvider(_key));
    final submit = ref.watch(purchaseSubmitProvider(_key));
    // Qoralama forma ochiq turganda tirik (sahifasiz ochilganda ham).
    ref.listen(purchaseDraftProvider(_key), (_, _) {});
    final s = setup.hasError ? null : setup.value;
    final form = s != null && s.service != null && submit.result == null && submit.active == null
        ? _formState(context, s, submit)
        : null;
    final showBar = form != null && !submit.refused && form.blocked.isEmpty;
    // Kategoriya belgisi (sahifadagidek) — `build` da o'qiladi (kuzatuv shu vidjetda).
    final glyph = form == null ? '' : _categoryKey(form.service);

    return Scaffold(
      appBar: AppBar(actions: const [HelpAction()], title: Text(l.lawyersBuyTitle)),
      body: AsyncView<PurchaseSetup>(
        value: setup,
        onRetry: () => ref.invalidate(purchaseSetupProvider(_key)),
        loading: const _PurchaseSkeleton(),
        data: (s) {
          final service = s.service;
          final result = submit.result;
          if (result != null) {
            final p = result.payment;
            // Javobda (yoki qayta o'qilgan to'lovda) provayder bo'lmasa — yuborilgani;
            // u ham bo'lmasa (backend tanlagan) — Click (backend standarti).
            final via = p != null && p.provider.isNotEmpty ? p.provider : (_lastVia.isNotEmpty ? _lastVia : 'click');
            return PurchaseResultView(
              result: result,
              provider: via,
              fallbackAmount: service?.price ?? 0,
              busy: submit.busy,
              error: submit.error,
              onOpenOrder: () => _openOrder(result.orderId),
              onRecheck: () => ref.read(purchaseSubmitProvider(_key).notifier).recheck(),
              onSupport: () => context.push(Routes.support),
              click: p != null && hostedCheckoutProviders.contains(via) && p.id.isNotEmpty
                  ? ClickPayArgs(
                      // To'langani ma'lum bo'lsa (buyurtma qayta o'qildi) — karta qayta
                      // qurilganda ham "to'landi" (Click qayta ochilmaydi).
                      payment: result.paidSure
                          ? ClickPayment.fromInfo(p, provider: via).withStatus(PayStatus.paid)
                          : ClickPayment.fromInfo(p, provider: via),
                      domainType: clickDomainOrder,
                      domainId: result.orderId,
                    )
                  : null,
            );
          }
          final active = submit.active;
          if (active != null) {
            return EmptyView(
              icon: AppIcons.duoReceipt,
              message: l.lawyersBuyActive,
              action: AppButton(
                label: l.lawyersBuyActiveOpen,
                icon: AppIcons.arrowForward,
                expand: false,
                onPressed: () => _openOrder(active.orderId),
              ),
            );
          }
          if (service == null || form == null) {
            return EmptyView(
              icon: AppIcons.duoSearch,
              message: l.lawyersBuyStaleService,
              action: OutlinedButton(
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(widget.lawyerId.isEmpty ? Routes.lawyers : Routes.lawyer(widget.lawyerId)),
                child: Text(l.commonBack),
              ),
            );
          }
          return _form(context, s, submit, form, glyph);
        },
      ),
      bottomNavigationBar: !showBar
          ? null
          : PurchaseBottomBar(
              caption: l.lawyersBuyTotalFull,
              amount: form.quote.pending ? null : (form.total > 0 ? formatSom(form.total, lang) : l.lawyersPriceAsk),
              pendingText: l.lawyersBuyPricing,
              // Mutaxassis tanlanmagan xaridda ham qisqa yozuv (uzuni yarim
              // enli tugmaga sig'maydi); kim tanlashi kartada yozilgan.
              label: l.lawyersBuySubmit,
              loading: submit.busy,
              onPressed: form.canSend ? () => _submit(via: form.provider, optionIds: form.quote.quoteIds) : null,
            ),
    );
  }

  /// Xizmat sahifasi boshidagi kategoriya belgisi kaliti — faqat kategoriyalar
  /// allaqachon yuklangan bo'lsa (sahifa ostida); forma o'zi so'rov yubormaydi.
  String _categoryKey(MarketService service) {
    final cats = ref.read(serviceCategoriesProvider.exists) ? ref.watch(serviceCategoriesProvider).value : null;
    final rows = ref.read(categoryRowsProvider.exists) ? ref.watch(categoryRowsProvider).value : null;
    if (cats == null && rows == null) return '';
    return serviceCategoryKey(service.categoryId, cats: cats ?? const [], rows: rows ?? const []);
  }

  Widget _form(BuildContext context, PurchaseSetup s, PurchaseSubmitState submit, _FormState f, String glyph) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final errorStyle = theme.textTheme.bodySmall?.copyWith(color: cs.error);
    final label = theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600);
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: cs.outlineVariant),
    );
    var order = 0;
    // Kartalar ketma-ket yumshoq chiqadi (40 ms oraliq).
    Widget appear(Widget child) => FadeSlideIn(
      delay: Duration(milliseconds: 40 * order++),
      child: child,
    );

    // Forma — bitta Column: maydonlar ekrandan chiqsa ham yo'q qilinmaydi
    // (fokus va klaviatura yo'qolmaydi).
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Muddat va kategoriya — xizmat sahifasida; bu yerda buyurtma eslatmasi.
          appear(
            ServiceSummaryCard(
              service: f.service,
              seller: s.seller,
              showMeta: false,
              image: glyph.isEmpty ? '' : categoryImage(glyph),
              icon: categoryIcon(glyph),
            ),
          ),
          if (f.blocked.isNotEmpty) ...[
            const SizedBox(height: 12),
            NoticeBanner(tone: AppTone.neutral, icon: AppIcons.lock, text: f.blocked),
          ],
          const SizedBox(height: 16),
          appear(
            PurchaseStepCard(
              step: 1,
              title: l.lawyersBuyStepNote,
              child: TextField(
                controller: _note,
                minLines: 4,
                maxLines: 8,
                maxLength: PurchaseInput.noteMax,
                textCapitalization: TextCapitalization.sentences,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                onChanged: (v) {
                  ref.read(purchaseSubmitProvider(_key).notifier).dismissError();
                  _draft.update(note: v);
                  setState(() {});
                },
                decoration: InputDecoration(
                  hintText: l.lawyersBuyNoteHint,
                  hintMaxLines: 3,
                  filled: true,
                  fillColor: theme.brightness == Brightness.dark ? cs.surfaceContainer : cs.surfaceContainerLow,
                  contentPadding: const EdgeInsets.all(14),
                  border: fieldBorder,
                  enabledBorder: fieldBorder,
                  focusedBorder: fieldBorder.copyWith(borderSide: BorderSide(color: cs.primary, width: 1.5)),
                  errorText: f.contactsFound ? l.commonContactBlocked : f.fieldErrors['note'],
                  errorMaxLines: 3,
                  semanticCounterText: '',
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          appear(
            PurchaseStepCard(
              step: 2,
              title: l.lawyersBuyStepContact,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.lawyersBuySpeed, style: label),
                  const SizedBox(height: 10),
                  // 2026-12-02 (egasi): o'ralgan kapsulalar emas — tanlash maydoni, bosilsa ro'yxat ochiladi.
                  AppSelectField<String>(
                    key: const ValueKey('purchase-speed'),
                    value: _speed.isEmpty ? null : _speed,
                    hint: l.lawyersBuySpeedHint,
                    sheetTitle: l.lawyersBuySpeed,
                    fitValue: true,
                    errorText: f.fieldErrors['contact_speed'],
                    options: [
                      for (final sp in PurchaseInput.contactSpeeds) SelectOption(value: sp, label: speedLabel(l, sp)),
                    ],
                    onChanged: submit.busy
                        ? null
                        : (v) {
                            setState(() => _speed = v ?? '');
                            _draft.update(speed: _speed);
                          },
                  ),
                  const SizedBox(height: 20),
                  Text(l.lawyersBuyChannel, style: label),
                  const SizedBox(height: 2),
                  Text(l.lawyersBuyChannelHint, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 12),
                  ChannelSelector(
                    selected: _channel,
                    onChanged: (c) {
                      setState(() => _channel = c);
                      _draft.update(channel: c);
                    },
                  ),
                  if (f.fieldErrors['preferred_channel'] != null) ...[
                    const SizedBox(height: 6),
                    Text(f.fieldErrors['preferred_channel']!, style: errorStyle),
                  ],
                ],
              ),
            ),
          ),
          appear(
            PriceOptionsSection(
              quoteKey: f.quoteKey,
              enabled: !submit.busy,
              step: 3,
              padding: const EdgeInsets.only(top: 12),
            ),
          ),
          // To'lov usuli — faqat yoqilgan Click/ATMOS bo'lsa (ro'yxat yo'q yoki
          // bo'sh bo'lsa tanlov yo'q: provayderni backend tanlaydi).
          if (f.offered.isNotEmpty) ...[
            const SizedBox(height: 12),
            appear(
              PurchaseStepCard(
                step: f.optionsVisible ? 4 : 3,
                title: l.lawyersBuyProviderTitle,
                child: Column(
                  children: [
                    for (final pv in f.offered) ...[
                      if (pv != f.offered.first) const SizedBox(height: 8),
                      ProviderOptionTile(
                        title: providerName(l, pv),
                        hint: providerHint(l, pv),
                        icon: AppIcons.card,
                        selected: f.provider == pv,
                        onTap: () {
                          setState(() => _provider = pv);
                          ref.read(purchaseSubmitProvider(_key).notifier).dismissError();
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          appear(
            PriceSummaryCard(
              quote: f.quote.quote,
              basePrice: f.service.price,
              total: f.total,
              pending: f.quote.pending,
              note: s.auto ? l.lawyersBuyAutoNote : null,
            ),
          ),
          if (submit.failedProvider.isNotEmpty && !submit.refused) ...[
            const SizedBox(height: 12),
            // Provayder ishlamayapti: boshqa yoqilgan provayder (karta belgisi
            // bilan) yoki — u ham bo'lmasa — xato matni va faqat "Yordam".
            NoticeBanner(
              tone: AppTone.warning,
              icon: AppIcons.warning,
              title: l.lawyersBuyProviderOff(providerName(l, submit.failedProvider)),
              text: f.alternative.isNotEmpty ? l.lawyersBuyProviderOffText : l.lawyersBuyProviderOffSupport,
              child: f.alternative.isNotEmpty
                  ? AppButton(
                      label: l.lawyersBuyProviderUseFallback(providerName(l, f.alternative)),
                      icon: AppIcons.card,
                      loading: submit.busy,
                      // Asosiy tugma bilan bir xil shart: hisob kutilayotgan yoki
                      // xato bo'lsa eski opsiyalar va narx yuborilmaydi.
                      onPressed: f.canSend
                          ? () {
                              setState(() => _provider = f.alternative);
                              _submit(via: f.alternative, optionIds: f.quote.quoteIds);
                            }
                          : null,
                    )
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => context.push(Routes.support),
                        icon: const Icon(AppIcons.support, size: 18),
                        label: Text(l.commonSupport),
                      ),
                    ),
            ),
          ],
          if (f.errorLine != null) ...[
            const SizedBox(height: 12),
            NoticeBanner(
              tone: AppTone.danger,
              icon: AppIcons.warning,
              text: f.errorLine!,
              child: f.errorSupport
                  ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => context.push(Routes.support),
                        icon: const Icon(AppIcons.support, size: 18),
                        label: Text(AppLocalizations.of(context).commonSupport),
                      ),
                    )
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

/// Xarid sahifasi yuklanayotganda: xizmat kartasi va qadamlar shakli.
class _PurchaseSkeleton extends StatelessWidget {
  const _PurchaseSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
    children: const [
      AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Skeleton(width: 46, height: 46, radius: 13),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton(height: 16),
                  SizedBox(height: 8),
                  Skeleton(width: 160, height: 16),
                  SizedBox(height: 12),
                  Skeleton(width: 120, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: 16),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Skeleton(width: 180, height: 16), SizedBox(height: 14), Skeleton(height: 96, radius: 14)],
        ),
      ),
      SizedBox(height: 12),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Skeleton(width: 140, height: 16),
            SizedBox(height: 14),
            Skeleton(width: 240, height: 34, radius: 17),
            SizedBox(height: 18),
            Skeleton(height: 84, radius: 16),
          ],
        ),
      ),
    ],
  );
}

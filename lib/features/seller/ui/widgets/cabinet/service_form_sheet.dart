import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/contact_guard.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/filter_switcher.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_kit.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/tick_checkbox.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_pricing.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/catalog_service.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_service.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/managed_services.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/price_band.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_error.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_input.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/service_statuses.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/config_sync.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/managed_services_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/service_config_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_labels.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/cabinet_style.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/category_names.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_error_text.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_glyph.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_limits_card.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/service_status_glyph.dart';

/// Forma natijasi: saqlangan xizmat; [rulesRequired] — xizmat saqlandi, lekin
/// qoidalar qabul qilinmagani uchun yoqilmadi (chaqiruvchi qoidalar oynasini
/// ochadi).
class ServiceFormResult {
  const ServiceFormResult({required this.serviceId, this.rulesRequired = false});

  final String serviceId;
  final bool rulesRequired;
}

/// Xizmat qo'shish ([item] yo'q) yoki tahrirlash — to'liq sahifa (2026-12-02, egasi: "pastdan forma chiqmasin";
/// avval baland pastki oyna edi): `AppBar` (orqaga, sarlavha, «?»), tepada xizmat kartasi ([FormHeadCard]: glif,
/// nom, toifa), oq kartalar ([FormSection]), pastda yopishgan bitta "Saqlash" ([FormSaveBar]: kutish, ✓).
/// [focusPrice] — narx maydoni darhol ochiladi ("Narx qo'yish").
///
/// Saqlanmagan o'zgarish himoyasi: "orqaga" (tugma, tizim, iPhone'da chetdan surish) — o'zgarish bo'lsa avval
/// so'raydi (yagona "Saqlanmagan o'zgarishlar" oynasi — [showDiscardSheet]); saqlash paytida qaytilmaydi.
Future<ServiceFormResult?> showServiceForm(
  BuildContext context, {
  required CatalogService service,
  ManagedService? item,
  CatalogPricing? pricing,
  bool focusPrice = false,
  ServiceScope scope = ServiceScope.me,
  ServiceError? priceError,
  bool activate = false,
}) => openFormPage<ServiceFormResult>(
  context,
  builder: (_) => ServiceFormSheet(
    service: service,
    item: item,
    pricing: pricing,
    focusPrice: focusPrice,
    scope: scope,
    priceError: priceError,
    activate: activate,
    page: true,
  ),
);

/// Xizmat formasi: bosh (xizmat belgisi, sarlavha, xizmat nomi va toifasi),
/// "Narx" (narx maydoni, "Tizim narxi", "Eng past narx (50%)", tizim narxini
/// qo'yish, narx chegaralari va kelishuv), "Xizmat holati" (uchta glifli
/// karta), tajriba izohi, mijozga ko'rinish va (yangi xizmatda) narx
/// siyosatiga rozilik. Pastda — "Saqlash".
class ServiceFormSheet extends ConsumerStatefulWidget {
  const ServiceFormSheet({
    super.key,
    required this.service,
    this.item,
    this.pricing,
    this.focusPrice = false,
    this.scope = ServiceScope.me,
    this.priceError,
    this.activate = false,
    this.page = false,
  });

  /// To'liq sahifa ko'rinishi ([showServiceForm]): `AppBar`, kontekst kartasi, "×" yo'q. false — oyna ichidagi
  /// avvalgi ko'rinish (testlar va ko'rinishlar uchun).
  final bool page;

  /// Forma narx xatosi bilan ochiladi (2026-11-21, MOBILE §9): xizmatni
  /// faollashtirishda sozlama narxni rad etdi (`price_below_minimum` /
  /// `price_above_maximum`) — sabab va (kelsa) ruxsat etilgan oraliq narx
  /// maydoni ostida, darhol.
  final ServiceError? priceError;

  /// Forma faollashtirish uchun ochildi: holat "Faol" tanlangan turadi —
  /// narx tuzatilib saqlansa, xizmat yoqiladi (qoidalar kerak bo'lsa — oynasi).
  final bool activate;

  /// Kimning xizmati: o'zimniki yoki tashkilot egasi rejimida a'zoniki
  /// (sozlama, kelishuv va qoidalar faqat o'zimnikida).
  final ServiceScope scope;

  final CatalogService service;
  final ManagedService? item;

  /// Katalog narx qoidalari (yangi xizmat uchun).
  final CatalogPricing? pricing;
  final bool focusPrice;

  /// Holat kartalarining belgilari (ro'yxatdagi tanlagich bilan bir xil).
  static String statusGlyph(String status) => ServiceStatusMark.ofStatus(status).asset;

  @override
  ConsumerState<ServiceFormSheet> createState() => _ServiceFormSheetState();
}

class _ServiceFormSheetState extends ConsumerState<ServiceFormSheet> {
  /// Boshlang'ich narx: sotuvchining o'z narxi, bo'lmasa "Tizim narxi"
  /// (`max_allowed`; 2026-11-23, SERVICE_PRICING §5: maydon shu bilan
  /// to'ldiriladi va narx doim aniq yuboriladi — 0 katalog bazaviy narxini
  /// bildiradi, tizim narxini emas).
  late final String _initialPrice = _prefill();
  late final String _initialNote = widget.item?.experienceNote ?? '';
  late final String _initialStatus = widget.activate
      ? ServiceStatuses.active
      : (widget.item?.status ?? ServiceStatuses.active);
  late final _price = TextEditingController(text: groupDigits(_initialPrice));
  late final _note = TextEditingController(text: _initialNote);
  late String _status = _initialStatus;
  bool _agreed = false;
  bool _saving = false;
  bool _tried = false;
  bool _leaving = false;
  String? _priceError;
  String? _formError;
  PriceBand? _serverBand;

  /// Saqlandi: tugma ✓ ga aylanadi, so'ng oyna [_result] bilan yopiladi.
  ServiceFormResult? _result;
  String _doneSnack = '';

  /// Yangi xizmat shu formada allaqachon qo'shildi (sozlamadagi qoida yoki
  /// narx rad etilib, forma ochiq qoldi): forma tahrir rejimiga o'tadi —
  /// keyingi "Saqlash" `edit`, takror qo'shish emas.
  bool _added = false;

  bool get _editing => widget.item != null || _added;

  /// Ro'yxat surilgan: "×" ostida yumshoq so'nish chizig'i chiqadi.
  final _scroll = ScrollController();
  bool _scrolled = false;

  void _onScroll() {
    final on = _scroll.hasClients && _scroll.offset > 4;
    if (on != _scrolled) setState(() => _scrolled = on);
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  /// Narx maydoni ostida ko'rsatiladigan xato turlari.
  static const _priceKinds = {
    ServiceErrorKind.range,
    ServiceErrorKind.belowMin,
    ServiceErrorKind.aboveMax,
    ServiceErrorKind.noPrice,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final se = widget.priceError;
    if (se != null && !_initialErrorShown && _priceKinds.contains(se.kind)) {
      _initialErrorShown = true;
      _tried = true;
      _applyPriceError(se, serviceErrorText(context, se));
    }
  }

  bool _initialErrorShown = false;

  /// Narx xatosini formaga qo'yadi. Xatoda ikkala chegara kelsa (`pricing_limits`
  /// — `min_allowed`/`max_allowed`), "Ruxsat etilgan oraliq" ham yangilanadi;
  /// tavsiya — hisoblangan narx, ya'ni `max_allowed` (MOBILE §9).
  ///
  /// 2026-11-23 (SERVICE_PRICING §6): xatoda to'liq `pricing_limits` kelsa —
  /// u (koeffitsientlar bilan) ishlatiladi va ro'yxatdagi karta ham shu
  /// chegarani oladi (`applyLimits`).
  /// [syncList] — saqlashdagi xato (ochilishdagi xatoni ro'yxat o'zi qo'llagan).
  void _applyPriceError(ServiceError se, String text, {bool syncList = false}) {
    final bounds = se.min > 0 && se.max > 0;
    final full = se.limits;
    if (full != null && (se.kind == ServiceErrorKind.belowMin || se.kind == ServiceErrorKind.aboveMax)) {
      _serverBand = full;
      if (syncList && _editing) {
        ref.read(servicesProviderFor(widget.scope).notifier).applyLimits(widget.service.id, full);
      }
    } else if (se.kind == ServiceErrorKind.range ||
        se.kind == ServiceErrorKind.noPrice ||
        ((se.kind == ServiceErrorKind.belowMin || se.kind == ServiceErrorKind.aboveMax) && bounds)) {
      _serverBand = PriceBand(recommended: se.max, min: se.min, max: se.max, base: null, currency: 'UZS');
    }
    _priceError = text;
  }

  String _prefill() {
    final own = widget.item?.selectedPrice ?? 0;
    if (own > 0) return '$own';
    final band = widget.item?.limits;
    if (band != null && !band.isZero) return '${band.max}';
    final max = widget.pricing?.maximum ?? 0;
    return max > 0 ? '$max' : '';
  }

  /// Maydondagi narx (raqamlar; bo'sh — 0).
  int get _priceValue => int.tryParse(_price.text.replaceAll(_nonDigits, '')) ?? 0;

  static final _nonDigits = RegExp(r'\D');

  /// Kiritilgan narsa bor (chiqishda so'raladi).
  bool get _dirty =>
      _price.text.replaceAll(_nonDigits, '') != _initialPrice.trim() ||
      _note.text.trim() != _initialNote.trim() ||
      _status != _initialStatus;

  /// Narx chegarasi: server javobi, xizmatning o'z chegarasi yoki katalog qoidasi.
  ({int min, int max})? get _band {
    final b = _serverBand ?? widget.item?.limits;
    if (b != null && !b.isZero) return (min: b.min, max: b.max);
    final p = widget.pricing;
    if (p != null && (p.minimum > 0 || p.maximum > 0)) return (min: p.minimum, max: p.maximum);
    return null;
  }

  /// Katalogda narx yo'q — narx kiritilmaydi.
  bool get _noPrice {
    final b = _serverBand ?? widget.item?.limits;
    if (b != null) return b.isZero;
    final p = widget.pricing;
    return p != null && p.recommended == 0 && p.maximum == 0 && (widget.service.price ?? 0) == 0;
  }

  @override
  void dispose() {
    _scroll.dispose();
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _localPriceError(AppLocalizations l, String lang) {
    if (_noPrice) return null;
    final n = _priceValue;
    if (n <= 0) return l.sellerCabinetPriceRequired;
    // Oraliq `[min_allowed, max_allowed]` (2026-11-23, SERVICE_PRICING §6).
    final band = _band;
    if (band != null && band.min > 0 && n < band.min) {
      return l.sellerServicesCfgPriceBelowFloor(formatSom(band.min, lang));
    }
    if (band != null && band.max > 0 && n > band.max) {
      return l.sellerServicesCfgPriceAboveSystem(formatSom(band.max, lang));
    }
    // Sotuvchi sozlamasidagi chegara (`GET …/configuration`) — saqlashdan oldin.
    final cfg = widget.scope.isMe ? ref.read(serviceConfigProvider(widget.service.id)).value : null;
    return switch (priceVerdictOf(n, cfg)) {
      PriceVerdict.belowMin => l.sellerServicesCfgPriceBelowFloor(formatSom(cfg!.minimumListingPrice, lang)),
      PriceVerdict.aboveMax => l.sellerServicesCfgPriceAboveSystem(formatSom(cfg!.maximumPrice, lang)),
      PriceVerdict.ok => null,
    };
  }

  /// Saqlanmagan o'zgarish bilan chiqish — yagona pastki oynada so'raladi.
  Future<void> _confirmLeave() async {
    final leave = await showDiscardSheet(context);
    if (!leave || !mounted) return;
    setState(() => _leaving = true);
    Navigator.of(context).pop();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    FocusScope.of(context).unfocus();
    setState(() {
      _tried = true;
      _formError = null;
      _priceError = _localPriceError(l, lang);
    });
    if (!_editing && !_agreed) {
      setState(() => _formError = l.sellerCabinetPolicyRequired);
      return;
    }
    if (_priceError != null || findContacts(_note.text).isNotEmpty) return;
    final input = ServiceInput(
      serviceId: widget.service.id,
      selectedPrice: _noPrice ? 0 : _priceValue,
      experienceNote: _note.text,
      status: _status,
    );
    setState(() => _saving = true);
    final isNew = widget.item == null;
    try {
      final ctrl = ref.read(servicesProviderFor(widget.scope).notifier);
      final sync = _editing ? await ctrl.edit(input) : await ctrl.add(input);
      if (isNew) _added = true;
      if (!mounted) return;
      // Xizmat saqlandi; sozlama yozilmagan bo'lsa ham forma yopiladi (qayta
      // "qo'shish" takror xizmat yaratmasin) va sababi aytiladi. Qoidalar
      // qabul qilinmagan bo'lsa — chaqiruvchi qoidalar oynasini ochadi.
      // Tanlangan qoida bu xizmatga qo'shilmaydi yoki narx chegaradan
      // tashqarida (`price_below_minimum` / `price_above_maximum`): xizmat
      // saqlandi, forma ochiq qoladi (tahrir rejimida) — xabar qoidalar
      // ostida yoki narx maydoni ostida, oralig'i bilan.
      final rejected = sync.status == ConfigSyncStatus.failed ? ServiceError.of(sync.error) : null;
      if (rejected?.kind == ServiceErrorKind.ruleNotSelectable) {
        setState(() => _formError = l.sellerServicesCfgRulesNotSelectable);
        return;
      }
      if (rejected != null && _priceKinds.contains(rejected.kind)) {
        setState(() => _applyPriceError(rejected, serviceErrorText(context, rejected), syncList: true));
        return;
      }
      final snack = switch (sync.status) {
        ConfigSyncStatus.ok => isNew ? l.sellerCabinetServiceAdded : l.sellerCabinetServiceSaved,
        ConfigSyncStatus.failed => [
          l.sellerServicesV3ConfigSaveFailed,
          serviceErrorText(context, ServiceError.of(sync.error)),
        ].where((s) => s.isNotEmpty).join(' '),
        ConfigSyncStatus.rulesRequired => '',
      };
      // Tugma ✓ ga aylanadi, so'ng oyna yopiladi ([_finish]).
      setState(() {
        _leaving = true;
        _doneSnack = snack;
        _result = ServiceFormResult(
          serviceId: input.serviceId,
          rulesRequired: sync.status == ConfigSyncStatus.rulesRequired,
        );
      });
    } catch (e) {
      if (!mounted) return;
      final se = ServiceError.of(e);
      final text = serviceErrorText(context, se);
      setState(() {
        final priceKind = _priceKinds.contains(se.kind);
        if (priceKind) {
          _applyPriceError(se, text, syncList: true);
        } else {
          _priceError = null;
        }
        _formError = priceKind ? null : text;
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// ✓ ko'rsatildi: xabar va yopilish.
  void _finish() {
    final result = _result;
    if (!mounted || result == null) return;
    if (_doneSnack.isNotEmpty) showSnack(context, _doneSnack);
    Navigator.of(context).pop(result);
  }

  void _useSystemPrice(int price) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    setState(() {
      _price.text = groupDigits('$price');
      if (_tried) _priceError = _localPriceError(l, lang);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final band = _band;
    final noteHits = findContacts(_note.text);
    // "Tizim narxini qo'yish" — shift (`max_allowed`): server bergan yangi
    // chegara, xizmatning o'z chegarasi yoki katalog qoidasi.
    final recommended = band != null && band.max > 0 ? band.max : (widget.pricing?.recommended ?? 0);
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    // Narx maydoni ostidagi gap: "Tizim narxi 480 000 so'm. Uni 240 000 so'mgacha pasaytirishingiz mumkin."
    final hasBand = !_noPrice && band != null && band.max > 0;
    final priceHint = !hasBand
        ? null
        : band.min > 0 && band.min < band.max
        ? l.sellerServicesV3PriceRange(somNb(band.max, lang), somNb(band.min, lang))
        : l.sellerServicesV3PriceMax(somNb(band.max, lang));
    // Havola — narx tizim narxidan farq qilsa. Gapda tizim narxi aytilgan bo'lsa — qisqa nom, aks holda summa bilan.
    final useMax = _noPrice || recommended <= 0 || _priceValue == recommended
        ? null
        : hasBand
        ? l.sellerServicesV3PriceUseMax
        : l.sellerServicesCfgUseSystemPrice(formatSom(recommended, lang));
    final category = widget.service.categoryTitle.isEmpty
        ? ''
        : categoryLabel(l, lang, title: widget.service.categoryTitle);
    final price = _noPrice ? 0 : _priceValue;
    final state = _result != null ? FormSaveState.done : (_saving ? FormSaveState.busy : FormSaveState.idle);
    final locked = _saving || _result != null;

    final formTitle = _editing ? l.sellerCabinetServiceEditTitle : l.sellerCabinetServiceAddTitle;
    final sections = <Widget>[
      if (widget.page)
        FormHeadCard(
          leading: ServiceGlyph(service: widget.service, width: 48),
          title: catalogServiceName(l, widget.service),
          subtitle: category,
        )
      else
        _FormHead(
          service: widget.service,
          title: formTitle,
          name: catalogServiceName(l, widget.service),
          category: category,
        ),
      // ── Narx ──
      // 2026-12-04 (egasi, rasm 54: "pastdagi 2 ta qatorni ham bosiladigan maydon deb o'ylab qolishi mumkin"):
      // kartada faqat narx maydoni; tizim narxi va eng past narx — karta ostida bitta oddiy gap, uning ostida
      // ko'k havola «Tizim narxini qo'yish» (narx tizim narxidan farq qilsa).
      FormSection(
        title: l.sellerServicesV3PriceTitle,
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (priceHint != null || useMax != null)
              _PriceHint(text: priceHint, action: useMax, onAction: locked ? null : () => _useSystemPrice(recommended)),
            // Narx chegaralari, narx izohi va kelishuv (sozlama — faqat o'zimnikida).
            ServiceConfigSection(
              service: widget.service,
              price: price,
              note: _note.text,
              status: _status,
              initialNegotiation: widget.item?.negotiationAllowed,
              self: widget.scope.isMe,
              part: ServiceConfigPart.pricing,
              padding: EdgeInsets.only(top: priceHint != null || useMax != null ? 14 : 0),
            ),
          ],
        ),
        children: [
          if (_noPrice)
            _InfoRow(icon: AppIcons.info, text: l.sellerCabinetNoCatalogPrice)
          else
            FormTextRow(
              image: 'assets/images/glyphs/coins.png',
              label: l.sellerServicesV3PriceOwn,
              controller: _price,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [DigitGroupsFormatter()],
              autofocus: widget.focusPrice,
              enabled: !locked,
              error: _priceError,
              trailing: Text(_unitOf(lang), style: theme.textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant)),
              onChanged: (_) => setState(() {
                if (_tried) _priceError = _localPriceError(l, lang);
              }),
            ),
        ],
      ),
      // ── Holat ──
      FormSection(
        title: l.sellerCabinetServiceStatusLabel,
        framed: false,
        gap: 10,
        children: [
          FormChoiceCards<String>(
            choices: [
              for (final s in ServiceStatuses.all)
                FormChoice(value: s, label: serviceStatusLabel(l, s), image: ServiceFormSheet.statusGlyph(s)),
            ],
            value: _status,
            onChanged: locked ? null : (s) => setState(() => _status = s),
          ),
          _StatusMeaning(status: _status),
        ],
      ),
      // ── Tajriba izohi ──
      FormSection(
        footer: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(l.sellerCabinetServiceNoteHelp, style: muted),
        ),
        children: [
          FormTextRow(
            image: 'assets/images/glyphs/briefcase.png',
            label: l.sellerCabinetServiceNote,
            controller: _note,
            maxLines: 6,
            minLines: 3,
            maxLength: ServiceInput.noteMax,
            keyboardType: TextInputType.multiline,
            enabled: !locked,
            error: noteHits.isNotEmpty ? l.commonContactBlocked : null,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      // ── Mijozga: qo'shimcha qoidalar, va'da va karta ko'rinishi ──
      ServiceConfigSection(
        service: widget.service,
        price: price,
        note: _note.text,
        status: _status,
        initialNegotiation: widget.item?.negotiationAllowed,
        self: widget.scope.isMe,
        part: ServiceConfigPart.client,
      ),
      if (!_editing)
        FormSection(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: TickCheckbox(
                value: _agreed,
                error: _tried && !_agreed,
                onChanged: locked
                    ? null
                    : (v) => setState(() {
                        _agreed = v;
                        if (v && _formError == l.sellerCabinetPolicyRequired) _formError = null;
                      }),
                label: Text(l.sellerCabinetServicePolicy, style: theme.textTheme.bodySmall?.copyWith(height: 1.4)),
              ),
            ),
          ],
        ),
      if (_formError != null) StateBar(icon: AppIcons.warning, title: '', text: _formError!, tone: StateBarTone.danger),
    ];

    if (widget.page) {
      return PopScope<Object?>(
        canPop: _leaving || (!_dirty && !_saving),
        onPopInvokedWithResult: (didPop, _) {
          if (didPop || _saving || _leaving) return;
          _confirmLeave();
        },
        child: Scaffold(
          appBar: AppBar(title: FormBarTitle(formTitle), actions: const [HelpAction()]),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scroll,
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  children: [
                    for (final (i, w) in sections.indexed) ...[
                      if (i > 0) const SizedBox(height: 16),
                      FadeSlideIn(delay: staggerOf(i), child: w),
                    ],
                  ],
                ),
              ),
              FormSaveBar(label: l.commonSave, state: state, onPressed: _save, onDone: _finish),
            ],
          ),
        ),
      );
    }

    return SheetBusy(
      busy: _saving,
      child: PopScope<Object?>(
        canPop: _leaving || (!_dirty && !_saving),
        onPopInvokedWithResult: (didPop, _) {
          if (didPop || _saving || _leaving) return;
          _confirmLeave();
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: Stack(
                children: [
                  ListView(
                    controller: _scroll,
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      for (final (i, w) in sections.indexed) ...[
                        if (i > 0) SizedBox(height: i == 1 ? 24 : 22),
                        FadeSlideIn(delay: staggerOf(i), child: w),
                      ],
                    ],
                  ),
                  // Surilgan mazmun "×" ostida yumshoq so'nadi.
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: _scrolled ? 1 : 0,
                        duration: motionDurationOf(context, const Duration(milliseconds: 180)),
                        child: Container(
                          height: 28,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                theme.scaffoldBackgroundColor,
                                theme.scaffoldBackgroundColor.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 0,
                    end: 8,
                    child: _CloseButton(
                      tooltip: l.sellerServicesV3Close,
                      onPressed: locked ? null : () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ],
              ),
            ),
            FormSaveBar(label: l.commonSave, state: state, onPressed: _save, onDone: _finish),
          ],
        ),
      ),
    );
  }

  /// Valyuta birligi ilova tilida ("so'm", "сум", "UZS").
  static String _unitOf(String lang) => formatSom(0, lang).replaceFirst(RegExp(r'^[\d\s]+'), '').trim();
}

/// Forma boshi: xizmat belgisi (kategoriya glifi, fonsiz), sarlavha (Onest),
/// xizmat nomi va toifasi — hammasi o'rtada; nom kesilmaydi.
class _FormHead extends StatelessWidget {
  const _FormHead({required this.service, required this.title, required this.name, required this.category});

  final CatalogService service;
  final String title;
  final String name;
  final String category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      // "×" bilan ustma-ust tushmasin.
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: ServiceGlyph(service: service, width: 76)),
          const SizedBox(height: 14),
          Semantics(
            header: true,
            child: FitText(
              title,
              textAlign: TextAlign.center,
              style: FormHero.titleStyleOf(theme).copyWith(fontSize: 22),
            ),
          ),
          const SizedBox(height: 6),
          LineFitText(
            name,
            maxLines: 4,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600, height: 1.3),
          ),
          if (category.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              category,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35),
            ),
          ],
        ],
      ),
    );
  }
}

/// "×" — kulrang doiradagi yopish tugmasi (bosish joyi 48 pt).
class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      // Ko'rinishi 36 pt doira, bosish joyi 48 pt.
      style: IconButton.styleFrom(
        backgroundColor: cs.surfaceContainerHighest.withValues(alpha: 0.85),
        disabledBackgroundColor: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        minimumSize: const Size(36, 36),
        fixedSize: const Size(36, 36),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: EdgeInsets.zero,
      ),
      icon: Icon(AppIcons.close, size: 17, color: cs.onSurfaceVariant),
    );
  }
}

/// Narx kartasi ostidagi izoh: tizim narxi va eng past narx — oddiy kulrang gap (bosiladigan maydonga o'xshamaydi),
/// ostida ko'k havola «Tizim narxini qo'yish» (bosish joyi ≥ 48 pt).
class _PriceHint extends StatelessWidget {
  const _PriceHint({required this.text, required this.action, required this.onAction});

  final String? text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final fg = onAction == null ? cs.onSurfaceVariant : blue;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (text case final t?)
            Text(
              t,
              key: const ValueKey('svc-price-hint'),
              style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
            ),
          if (action case final a?)
            Semantics(
              button: true,
              enabled: onAction != null,
              child: InkWell(
                key: const ValueKey('svc-price-use-max'),
                onTap: onAction,
                borderRadius: BorderRadius.circular(10),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TintedGlyph(icon: AppIcons.sync, size: 20, color: fg),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            a,
                            style: theme.textTheme.titleSmall?.copyWith(color: fg, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Kartadagi izoh qatori (belgi va kulrang matn).
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TintedGlyph(icon: icon, size: 24, color: cs.onSurfaceVariant),
          const SizedBox(width: FormRowLabel.glyphGap),
          Expanded(
            child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

/// Tanlangan holat nimani anglatadi — kartalar ostida bitta qator, almashganda
/// silliq so'nib almashadi.
class _StatusMeaning extends StatelessWidget {
  const _StatusMeaning({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = switch (status) {
      ServiceStatuses.active => l.sellerServicesV3StatusActiveHint,
      ServiceStatuses.paused => l.sellerServicesV3StatusPausedHint,
      _ => l.sellerServicesV3StatusInactiveHint,
    };
    return FilterSwitcher(
      filterKey: status,
      rise: 6,
      duration: const Duration(milliseconds: 240),
      alignment: AlignmentDirectional.topStart,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: SizedBox(
          width: double.infinity,
          child: FitText(
            text,
            minScale: 0.7,
            style: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.35),
          ),
        ),
      ),
    );
  }
}

/// Raqamlarni uch xonadan bo'shliq bilan guruhlaydi ("480000" → "480 000").
String groupDigits(String digits) {
  final d = digits.replaceAll(RegExp(r'\D'), '');
  final b = StringBuffer();
  for (var i = 0; i < d.length; i++) {
    if (i > 0 && (d.length - i) % 3 == 0) b.write(' ');
    b.write(d[i]);
  }
  return b.toString();
}

/// Narx maydoni: faqat raqamlar (ko'pi bilan 12 ta), uch xonadan bo'shliq
/// bilan; kursor o'sha raqamdan keyin qoladi.
class DigitGroupsFormatter extends TextInputFormatter {
  static const maxDigits = 12;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > maxDigits) return oldValue;
    final grouped = groupDigits(digits);
    final end = newValue.selection.end.clamp(0, newValue.text.length);
    final before = newValue.text.substring(0, end).replaceAll(RegExp(r'\D'), '').length;
    var pos = 0;
    var seen = 0;
    while (pos < grouped.length && seen < before) {
      if (grouped[pos] != ' ') seen++;
      pos++;
    }
    return TextEditingValue(
      text: grouped,
      selection: TextSelection.collapsed(offset: pos),
    );
  }
}

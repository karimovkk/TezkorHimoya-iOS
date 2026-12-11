import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/calls/active_call.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/empty_view.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/even_actions.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_catalog.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_created.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_direction_tree.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_draft.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_kinds.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_service.dart';
import 'package:tezkor_himoya_app/features/urgent/logic/urgent_catalog_controller.dart';
import 'package:tezkor_himoya_app/features/urgent/logic/urgent_form_controller.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/urgent_areas.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/urgent_labels.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_area_grid.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_channel_card.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_connect_capsule.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_count_row.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_gate_sheet.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_glyphs.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_send_bar.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_service_head.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_terms_capsule.dart';

/// Xizmat sahifasi = so'rov formasi (`/c/urgent/new?kind=`; 2026-11-21 v3,
/// egasi tasdiqlagan `service_*.png`): "Tezkor navbatchi advokat" sahifasidagi
/// va Xizmatlar tabidagi navbatchi advokat kartasidan ochiladi —
/// `POST /urgent-advokat/requests`.
///
/// Tepadan pastga (xizmat sahifasi uslubida, shoshilgan mijoz uchun):
/// 1. katta glif, qalin nom va bitta gap ([UrgentServiceHead]); guruhda — qulf
///    izohi (avvalgi xizmat sharti);
/// 2. ochiladigan "Narx va shartlar" ([UrgentTermsCapsule] — katalogdan: narx,
///    uchrashuv, bepul uzaytirish, keyingi daqiqa; guruhda bir advokat × soni)
///    va "Qanday bog'lanadi" ([UrgentConnectCapsule]);
/// 3. ikkinchi fikrda — aloqa turi kartalari ([UrgentChannelCards]: glif, nom,
///    shart, narx); guruhda — advokatlar soni ([UrgentCountRow], 2–7);
/// 4. "Muammo qaysi sohaga tegishli?" — yo'nalishlar daraxti (MD 2026-12-06): soha kartalari ([UrgentAreaGrid],
///    bittasi) va "Aniqroq nima haqida?" tanlash qatori; YTH da — faqat "Nima bo'ldi?" qatori (bo'lim `ytx`);
/// 5. "Vaziyatni qisqacha yozing" (kamida 10 belgi; fayllar chatda);
/// 6. pastda yopishgan panel ([UrgentSendBar]): darhol xizmatda (shoshilinch,
///    YTH; 2026-12-04, egasi) ikki tugma — "Audio qo'ng'iroq" va "Video
///    qo'ng'iroq" (katalog chatni bersa — "Chat orqali yozish" ham), qolganida
///    BITTA "So'rov yuborish".
///
/// Yuborish qoidalari o'zgarmagan ([UrgentFormController]): soha (YTH dan
/// boshqasida) va kamida 10 belgi — yetishmasa, o'sha joyga suriladi;
/// `immediate_call` + `call_session` — darhol LiveKit qo'ng'iroq (mijoz
/// chaqiruvchi; backend sessiyasi ovozli, "Video" tanlangan bo'lsa advokat javob
/// berishi bilan kamera yoqiladi — [CallSession.cameraOnAnswer]), tugagach so'rov
/// sahifasi; navbatga qo'yilgan yoki oddiy so'rov —
/// so'rov sahifasi va qisqa "So'rov yuborildi" (dialog yo'q; sahifa holatni
/// o'zi ko'rsatadi); 402 `previous_lexgo_advokat_service_required` — tarif emas,
/// qulf oynasi ([UrgentGateSheet]; yakka fikr — yozilganlar saqlanadi);
/// boshqa xato — maydon ostida yoki qisqa xabar.
///
/// Guruh kaliti (`second_opinion`) kelsa — guruhning katalogdagi birinchi
/// turi; noma'lum tur — "topilmadi" va xizmatlarga qaytish.
class UrgentFormScreen extends ConsumerStatefulWidget {
  const UrgentFormScreen({super.key, required this.serviceKind});

  final String serviceKind;

  @override
  ConsumerState<UrgentFormScreen> createState() => _UrgentFormScreenState();
}

class _UrgentFormScreenState extends ConsumerState<UrgentFormScreen> {
  final _need = TextEditingController();
  final _scroll = ScrollController();
  final _headKey = GlobalKey();
  final _areasKey = GlobalKey();
  final _needKey = GlobalKey();

  /// Sahifa boshi surilib ketgan — nom AppBar'da. Alohida bildirgich: chegaradan
  /// o'tilganda faqat nom qayta quriladi (avval butun forma surish o'rtasida
  /// qayta qurilardi — 2026-11-21, iPhone 11 Pro).
  final _titled = ValueNotifier<bool>(false);

  /// Pastki panelda bosilgan tugma (so'rov ketayotganda o'sha tugmada aylana).
  UrgentSendAction? _pending;

  NotifierProvider<UrgentFormController, UrgentFormState> get _formProvider => urgentFormProvider(widget.serviceKind);

  String get _lang => Localizations.localeOf(context).languageCode;

  @override
  void dispose() {
    _need.dispose();
    _scroll.dispose();
    _titled.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    final box = _headKey.currentContext?.findRenderObject();
    final h = box is RenderBox && box.hasSize ? box.size.height : 0.0;
    final titled = h > 0 && n.metrics.pixels > h;
    if (titled == _titled.value) return false;
    // Joylashuv paytida (surish o'lchami o'zgardi) — keyingi kadrda.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _titled.value = titled;
      });
    } else {
      _titled.value = titled;
    }
    return false;
  }

  // ── Yuborish ────────────────────────────────────────────────────────────

  Future<void> _submit(UrgentCatalog cat, UrgentService s, UrgentSendAction action) async {
    if (_pending != null) return;
    FocusScope.of(context).unfocus();
    final channel = switch (action) {
      UrgentSendAction.audio => UrgentChannels.audio,
      UrgentSendAction.video => UrgentChannels.video,
      UrgentSendAction.chat => UrgentChannels.chat,
      UrgentSendAction.send => null,
    };
    // Aylana — so'rov va qo'ng'iroqqa ulanish davomida; 402 oynasi yoki xato paytida emas.
    setState(() => _pending = action);
    final tree = ref.read(urgentDirectionTreeProvider).value;
    final result = await ref
        .read(_formProvider.notifier)
        .submit(s, _need.text, channel: channel, tree: tree, required: cat.directionRequired || tree != null);
    if (!mounted) return;
    if (result is UrgentSubmitCreated) {
      _need.clear();
      await _afterCreate(result.created, s, video: action == UrgentSendAction.video);
      if (mounted) setState(() => _pending = null);
      return;
    }
    setState(() => _pending = null);
    switch (result) {
      case null:
        // To'ldirilmagan maydonni ko'rinadigan joyga olib keladi.
        final target = switch (ref.read(_formProvider).miss) {
          UrgentMiss.directions || UrgentMiss.subDirection || UrgentMiss.staleDirections => _areasKey.currentContext,
          UrgentMiss.need => _needKey.currentContext,
          UrgentMiss.none => null,
        };
        if (target != null && target.mounted) {
          await Scrollable.ensureVisible(
            target,
            alignment: 0.1,
            duration: motionDurationOf(context, const Duration(milliseconds: 250)),
            curve: Curves.easeOutCubic,
          );
        }
      case UrgentSubmitCreated():
        break;
      case UrgentSubmitGate(:final message):
        await _showGate(cat, s, message);
      case UrgentSubmitFailed(:final error):
        // Ko'rinib turgan maydon xatosi maydon ostida; qolgani — qisqa xabar.
        if (_noDutyLawyer(error)) {
          showSnack(context, AppLocalizations.of(context).urgentNoDutyLawyer);
          return;
        }
        final visible = {'need', if (s.isGroup) 'lawyer_count', if (_picksChannel(s)) 'channel'};
        final underField = fieldErrorsOf(error, _lang).keys.any(visible.contains);
        if (!underField && !_contactBlocked(error)) showErrorSnack(context, error);
    }
  }

  /// Aloqa turi kartalari: bir nechta kanalli oddiy xizmatda (ikkinchi fikr). Darhol xizmatda tanlov — pastki
  /// paneldagi tugmalar (kartalar takrorlamaydi).
  static bool _picksChannel(UrgentService s) => s.channels.length > 1 && !s.immediateCall;

  bool _contactBlocked(Object? e) => e is ApiError && e.errorCode == 'platform_contact_blocked';

  /// 404 `on_duty_lawyer_not_found`: tanlangan yo'nalish (YTH) bo'yicha navbatchi advokat hozir yo'q.
  static bool _noDutyLawyer(Object? e) => e is ApiError && e.errorCode == 'on_duty_lawyer_not_found';

  Future<void> _afterCreate(UrgentCreated created, UrgentService s, {bool video = false}) async {
    final l = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final r = created.request;
    final next = r.id.isNotEmpty ? Routes.urgentRequest(r.id) : Routes.urgentRequests;

    if (created.opensChat) {
      // YTH chat: so'rov sahifasi, uning ustida navbatchi advokat bilan chat ("orqaga" — so'rov sahifasi).
      router.pushReplacement(next);
      await SchedulerBinding.instance.endOfFrame;
      unawaited(router.push(Routes.clientChat(created.chatRoomId)));
      return;
    }
    if (created.opensCall) {
      // Darhol qo'ng'iroq: tur, navbatchi advokat va ish raqami sarlavhada.
      final title = [
        UrgentLabels.kind(l, r.serviceKind.isNotEmpty ? r.serviceKind : s.key, s.title),
        r.assignedLawyerName,
        r.workId,
      ].where((x) => x.isNotEmpty).join(' · ');
      final session = await ref.read(_formProvider.notifier).callFor(created, title: title);
      if (!mounted) return;
      if (session != null && session.canJoin) {
        // Avval forma so'rov sahifasiga almashadi, keyin qo'ng'iroq uning ustida
        // ochiladi: "Kichraytirish" yoki "Orqaga" — so'rov sahifasi (yuborilgan,
        // tozalangan forma emas — qayta pullik so'rov yuborilmasin). Navbatchi
        // advokat javob bermasa yoki rad etsa — mijoz telefoni qo'ng'iroqni
        // yopmaydi (`autoEnd: false`, backend boshqa advokatga o'tkazishi mumkin).
        // "Video qo'ng'iroq" — sessiya ovozli bo'lsa, advokat javob berishi bilan kamera yoqiladi.
        final calls = ref.read(activeCallProvider.notifier);
        router.pushReplacement(next);
        await SchedulerBinding.instance.endOfFrame;
        unawaited(calls.open(session.copyWith(autoEnd: false, cameraOnAnswer: video && !session.isVideo)));
        return;
      }
      // Qo'ng'iroq ochilgan, lekin ulanib bo'lmadi — bu "navbatda" emas.
      // So'rov yaratilgan: so'rov sahifasida uchrashuvga qayta qo'shilish mumkin.
      showSnack(context, l.urgentCallFailed);
      router.pushReplacement(next);
      return;
    }
    // Navbatga qo'yilgan darhol xizmat (bo'sh navbatchi advokat yo'q) yoki oddiy
    // so'rov: so'rov sahifasi holatni o'zi ko'rsatadi (qidirayotgan lupa va
    // "advokat o'zi qo'ng'iroq qiladi") — dialog yo'q, faqat qisqa xabar.
    showSnack(context, l.urgentSent);
    router.pushReplacement(next);
  }

  /// 402: qulf oynasi ([message] — backend matni). Yakka fikr tanlansa — sahifa
  /// shu xizmatga o'tadi (yozilgan matn va sohalar saqlanadi) va boshiga qaytadi
  /// (yangi nom va narx ko'rinsin). Yakka fikr o'zi talab qilsa yoki 402 aynan
  /// uning sahifasida kelsa — taklif qilinmaydi (aylanib qolmasin).
  Future<void> _showGate(UrgentCatalog cat, UrgentService current, String message) async {
    final single = cat.service(UrgentKinds.secondSingle);
    final video = cat.service(UrgentKinds.video);
    final chat = cat.service(UrgentKinds.chat);
    final hasSingle = single != null && !single.requiresPriorPurchase && single.key != current.key;
    final choice = await UrgentGateSheet.show(context, hasSingle: hasSingle, message: message);
    if (!mounted || choice == null) return;
    switch (choice) {
      case UrgentGateChoice.single:
        if (single != null) _switchTo(single);
      case UrgentGateChoice.video:
        if (video != null) _switchTo(video);
      case UrgentGateChoice.chat:
        if (chat != null) _switchTo(chat);
      case UrgentGateChoice.document:
        await context.push(Routes.documents);
      case UrgentGateChoice.services:
        // "Xizmatlarni ko'rish" — Xizmatlar tabining kartalari (tab qaysi holatda qolgan bo'lsa ham).
        context.go(Routes.lawyersFiltered(view: 'areas'));
    }
  }

  void _switchTo(UrgentService s) {
    ref.read(_formProvider.notifier).selectService(s);
    if (!_scroll.hasClients) return;
    if (reduceMotionOf(context)) {
      _scroll.jumpTo(0);
    } else {
      unawaited(_scroll.animateTo(0, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic));
    }
  }

  // ── Sahifa ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final catalog = ref.watch(urgentCatalogProvider);
    final form = ref.watch(_formProvider);
    final tree = ref.watch(urgentDirectionTreeProvider);
    final cat = catalog.value;
    final s = cat == null ? null : form.serviceIn(cat);

    final Widget body;
    Widget? bar;
    if (cat != null && s != null) {
      body = _page(context, cat, s, form, tree);
      bar = UrgentSendBar.of(
        s,
        busy: _pending ?? (form.busy ? UrgentSendAction.send : null),
        onAction: (a) => unawaited(_submit(cat, s, a)),
      );
    } else if (cat != null) {
      body = EmptyView(
        icon: AppIcons.duoSearch,
        message: widget.serviceKind.isEmpty ? l.urgentMissPick : l.commonNotFound,
        action: OutlinedButton(
          onPressed: () => context.canPop() ? context.pop() : context.go(Routes.urgent),
          child: Text(l.urgentServicesTitle),
        ),
      );
    } else if (catalog.hasError) {
      body = ErrorView(error: catalog.error, onRetry: () => ref.invalidate(urgentCatalogProvider));
    } else {
      body = const _PageSkeleton();
    }

    return Scaffold(
      appBar: AppBar(
        actions: const [HelpAction()],
        title: ValueListenableBuilder<bool>(
          valueListenable: _titled,
          builder: (context, titled, _) => AnimatedSwitcher(
            duration: motionDurationOf(context, const Duration(milliseconds: 220)),
            // Kalitsiz o'tish: tez surib-qaytarilganda ikkita bo'sh nom bir vaqtda so'nib
            // turadi — standart (bola kaliti bilan) o'tish kalitlari takrorlanardi.
            transitionBuilder: _fade,
            child: titled && s != null
                ? _BarTitle(key: ValueKey('urgent-service-bar-${s.key}'), text: UrgentLabels.kind(l, s.key, s.title))
                : const SizedBox.shrink(),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(child: body),
          ?bar,
        ],
      ),
    );
  }

  /// Yo'nalish so'raladimi: katalog talab qilsa yoki daraxt bor bo'lsa (eski backendda daraxt yo'li yo'q — 404/405 —
  /// so'ralmaydi).
  static bool _asksDirections(UrgentService s, UrgentCatalog cat, AsyncValue<UrgentDirectionTree> tree) {
    final t = tree.value;
    // YTH: bo'limning ichki ro'yxati bo'lmasa — so'raladigan narsa yo'q (backend `ytx` ni o'zi qo'yadi).
    if (t != null && s.fixedDirection.isNotEmpty && (t.node(s.fixedDirection)?.isLeaf ?? true)) return false;
    return cat.directionRequired || (t?.isEmpty == false) || (tree.isLoading && !tree.hasValue);
  }

  Widget _page(
    BuildContext context,
    UrgentCatalog cat,
    UrgentService s,
    UrgentFormState form,
    AsyncValue<UrgentDirectionTree> tree,
  ) {
    final l = AppLocalizations.of(context);
    final ctrl = ref.read(_formProvider.notifier);
    final lang = _lang;
    final fields = fieldErrorsOf(form.error, lang);
    final channel = s.channelFor(form.channelPref);
    final lawyers = s.isGroup ? ctrl.lawyersFor(s) : 1;

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: SingleChildScrollView(
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        // Dangasa ro'yxat emas: hamma bo'lim quriladi — to'ldirilmagan maydonga
        // (GlobalKey) har doim surish mumkin.
        child: FadeSlideIn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeyedSubtree(
                key: _headKey,
                child: UrgentServiceHead(
                  glyph: UrgentGlyphs.kind(s.key),
                  title: UrgentLabels.kind(l, s.key, s.title),
                  lead: _leadOf(l, s),
                  note: s.requiresPriorPurchase ? l.urgentKindGroupLock : '',
                ),
              ),
              const SizedBox(height: 22),
              UrgentTermsCapsule(service: s, catalog: cat, channel: channel, lawyers: lawyers),
              const SizedBox(height: 10),
              UrgentConnectCapsule(key: ValueKey('urgent-connect-${s.key}'), service: s, catalog: cat),
              if (_picksChannel(s)) ...[
                const SizedBox(height: 28),
                _SectionTitle(l.urgentChannel),
                UrgentChannelCards(
                  options: [for (final ch in s.channels) _optionOf(l, lang, s, ch, lawyers)],
                  selected: channel,
                  onSelect: ctrl.setChannel,
                ),
                ?_fieldError(context, fields['channel']),
              ],
              if (s.isGroup) ...[
                SizedBox(height: _picksChannel(s) ? 12 : 28),
                UrgentCountRow(
                  value: lawyers,
                  min: s.minLawyers,
                  max: s.maxLawyers,
                  onChange: (d) => ctrl.changeLawyers(s, d),
                ),
                ?_fieldError(context, fields['lawyer_count']),
              ],
              if (_asksDirections(s, cat, tree)) ...[const SizedBox(height: 28), _areas(context, s, form, tree)],
              const SizedBox(height: 28),
              _SectionTitle(l.urgentServiceDescribe),
              _needField(context, form, fields),
            ],
          ),
        ),
      ),
    );
  }

  /// Nom ostidagi bitta gap — nima olasiz.
  String _leadOf(AppLocalizations l, UrgentService s) => switch (s.key) {
    UrgentKinds.express => l.urgentServiceLeadExpress,
    UrgentKinds.traffic => l.urgentServiceLeadTraffic,
    UrgentKinds.video => l.urgentServiceLeadVideo,
    UrgentKinds.chat => l.urgentServiceLeadChat,
    UrgentKinds.secondSingle => l.urgentServiceLeadSingle,
    UrgentKinds.secondGroup => l.urgentServiceLeadGroup,
    _ => l.urgentFormLead,
  };

  /// Aloqa turi kartasi: glif, nom, shart ("30 daqiqa" / "Yozma muloqot") va
  /// shu tanlov bilan jami narx.
  UrgentChannelOption _optionOf(AppLocalizations l, String lang, UrgentService s, String ch, int lawyers) {
    final minutes = s.minutesFor(ch);
    final price = s.priceFor(ch, lawyerCount: lawyers);
    return UrgentChannelOption(
      value: ch,
      glyph: UrgentGlyphs.channel(ch),
      title: UrgentLabels.channel(l, ch),
      detail: minutes > 0 ? l.urgentMinutesN(minutes) : l.urgentChatWritten,
      price: price > 0 ? formatSom(price, lang).replaceAll(' ', '\u00A0') : '',
    );
  }

  /// "Muammo qaysi sohaga tegishli?" (2026-12-06, yo'nalishlar daraxti): yuqori bo'limlar — glifli kartalar (bittasi),
  /// tanlangan bo'limning ichki ro'yxati — tanlash qatori "Aniqroq nima haqida?" (pastdan ro'yxat, oxirida
  /// «Bilmayman»; chuqurroq daraxtda — keyingi qator). YTH da bo'lim qat'iy (`ytx`) — faqat "Nima bo'ldi?" qatori.
  /// Daraxt o'qilmasa — qisqa xato va «Qayta urinish».
  Widget _areas(BuildContext context, UrgentService s, UrgentFormState form, AsyncValue<UrgentDirectionTree> tree) {
    final l = AppLocalizations.of(context);
    final fixed = s.fixedDirection;
    final title = _SectionTitle(
      fixed.isEmpty ? l.urgentAreaTitle : l.urgentTrafficTopic,
      hint: fixed.isEmpty ? l.urgentAreaHint : l.urgentTrafficTopicHint,
    );
    final t = tree.value;
    final Widget body;
    if (t == null) {
      body = tree.hasError
          ? _TreeFailed(onRetry: () => ref.invalidate(urgentDirectionTreeProvider))
          : const _AreasSkeleton();
    } else {
      body = _picker(context, s, form, t);
    }
    final error = switch (form.miss) {
      UrgentMiss.directions when t != null => fixed.isEmpty ? l.urgentAreaMiss : l.urgentAreaSubMiss,
      UrgentMiss.staleDirections => l.urgentAreaStale,
      _ => null,
    };
    return KeyedSubtree(
      key: _areasKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [title, body, ?_fieldError(context, error)],
      ),
    );
  }

  Widget _picker(BuildContext context, UrgentService s, UrgentFormState form, UrgentDirectionTree tree) {
    final l = AppLocalizations.of(context);
    final ctrl = ref.read(_formProvider.notifier);
    final fixed = s.fixedDirection;
    final path = tree.trim(UrgentFormController.pathFor(s, form.directionPath));
    final missing = form.miss == UrgentMiss.directions || form.miss == UrgentMiss.subDirection;
    final children = <Widget>[];
    // 0-daraja — kartalar (qat'iy bo'limda yo'q).
    if (fixed.isEmpty) {
      children.add(
        UrgentAreaGrid(
          items: [
            for (final n in tree.nodes)
              (key: n.key, label: UrgentAreas.label(l, n.key, n.title), glyph: UrgentAreas.glyph(n.key)),
          ],
          selected: path.isEmpty ? '' : path.first,
          error: form.miss == UrgentMiss.directions && path.isEmpty,
          onSelect: (k) => ctrl.chooseDirection(s, 0, k),
        ),
      );
    }
    // Keyingi darajalar — tanlash qatorlari: tanlangan tugunning bolalari bo'lsa.
    final maxDepth = tree.maxDepth < 1 ? 5 : tree.maxDepth;
    for (var d = 1; d < maxDepth; d++) {
      if (path.length < d) break;
      final options = tree.optionsAt(path, d);
      if (options.isEmpty) break;
      final value = path.length > d ? path[d] : null;
      final first = d == 1;
      if (children.isNotEmpty) children.add(const SizedBox(height: 16));
      children.add(
        FormSelect<String>(
          key: ValueKey('urgent-area-sub-$d'),
          // YTH: sarlavha bo'lim nomida ("Nima bo'ldi?") — qator yorliqsiz.
          label: fixed.isNotEmpty && first ? '' : l.urgentAreaSub,
          sheetTitle: fixed.isNotEmpty && first ? l.urgentTrafficTopic : l.urgentAreaSub,
          placeholder: l.urgentAreaSubPick,
          value: value,
          required: true,
          error: missing && value == null && form.miss == UrgentMiss.subDirection ? l.urgentAreaSubMiss : null,
          options: [for (final n in options) SelectOption(value: n.key, label: UrgentAreas.childLabel(l, n))],
          onChanged: (k) => ctrl.chooseDirection(s, d, k),
        ),
      );
      if (value == null) break;
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }

  Widget _needField(BuildContext context, UrgentFormState form, Map<String, String> fields) {
    final l = AppLocalizations.of(context);
    final String? error;
    if (form.miss == UrgentMiss.need) {
      error = l.urgentMissNeed(urgentNeedMinLength);
    } else if (_contactBlocked(form.error)) {
      error = l.commonContactBlocked;
    } else {
      error = fields['need'];
    }
    return KeyedSubtree(
      key: _needKey,
      child: Semantics(
        label: l.urgentServiceDescribe,
        child: TextField(
          controller: _need,
          minLines: 4,
          maxLines: 8,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          onChanged: ref.read(_formProvider.notifier).needChanged,
          decoration: InputDecoration(
            hintText: l.urgentNeedPh,
            hintMaxLines: 4,
            helperText: l.urgentSituationHelper(urgentNeedMinLength),
            helperMaxLines: 4,
            errorText: error,
            // Uzun xato (masalan, kontakt taqiqi) to'liq ko'rinsin.
            errorMaxLines: 5,
          ),
        ),
      ),
    );
  }

  /// Bo'lim ostidagi xato (422 maydon xatosi yoki to'ldirilmagan soha).
  Widget? _fieldError(BuildContext context, String? text) {
    if (text == null || text.isEmpty) return null;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
    );
  }
}

/// Forma bo'limi sarlavhasi (SOS'dagi "Vaziyat turi" kabi) va ixtiyoriy izoh.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.hint = ''});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: FitText(title, style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700)),
          ),
          if (hint.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(hint, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}

/// AppBar'dagi nom (sahifa boshi surilib ketgach): kesilmaydi — sig'guncha
/// shrift kichrayadi (matn ×1,3 gacha). Ekran o'quvchiga takrorlanmaydi.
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

/// Yuklanish: sahifa shaklidagi skelet (bosh, ikki kapsula, soha kartalari,
/// matn maydoni).
class _PageSkeleton extends StatelessWidget {
  const _PageSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget tiles() => const Row(
      children: [
        Expanded(child: Skeleton(height: 96, radius: 18)),
        SizedBox(width: 10),
        Expanded(child: Skeleton(height: 96, radius: 18)),
        SizedBox(width: 10),
        Expanded(child: Skeleton(height: 96, radius: 18)),
      ],
    );
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Skeleton(width: 60, height: 48, radius: 12),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton(width: 200, height: 22),
                  SizedBox(height: 10),
                  Skeleton(height: 14),
                  SizedBox(height: 6),
                  Skeleton(width: 150, height: 14),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const Skeleton(height: 64, radius: 20),
        const SizedBox(height: 10),
        const Skeleton(height: 64, radius: 20),
        const SizedBox(height: 28),
        const Skeleton(width: 220, height: 18),
        const SizedBox(height: 12),
        tiles(),
        const SizedBox(height: 10),
        tiles(),
        const SizedBox(height: 28),
        const Skeleton(width: 190, height: 18),
        const SizedBox(height: 12),
        const Skeleton(height: 120, radius: 14),
      ],
    );
  }
}

/// Yo'nalishlar o'qilmadi: qisqa gap va «Qayta urinish» (sig'masa — ostida).
class _TreeFailed extends StatelessWidget {
  const _TreeFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return RowOrStack(
      key: const ValueKey('urgent-areas-failed'),
      lead: Text(l.urgentAreaLoadFailed, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error)),
      trail: TextButton(onPressed: onRetry, child: Text(l.commonRetry)),
    );
  }
}

/// Yo'nalishlar yuklanmoqda: kartalar shaklida.
class _AreasSkeleton extends StatelessWidget {
  const _AreasSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget row() => const Row(
      children: [
        Expanded(child: Skeleton(height: 96, radius: 18)),
        SizedBox(width: 10),
        Expanded(child: Skeleton(height: 96, radius: 18)),
        SizedBox(width: 10),
        Expanded(child: Skeleton(height: 96, radius: 18)),
      ],
    );
    return Column(children: [row(), const SizedBox(height: 10), row()]);
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/widgets/error_view.dart';
import 'package:tezkor_himoya_app/core/widgets/loading_view.dart';
import 'package:tezkor_himoya_app/features/sos/data/models/sos_plan_access.dart';
import 'package:tezkor_himoya_app/features/sos/logic/sos_controller.dart';
import 'package:tezkor_himoya_app/features/sos/logic/sos_history_controller.dart';
import 'package:tezkor_himoya_app/features/sos/logic/sos_plan_controller.dart';
import 'package:tezkor_himoya_app/features/sos/logic/sos_state.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_connected_view.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_connecting_view.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_failed_view.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_form_view.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_history_button.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_history_sheet.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_limit_view.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_locked_view.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_plan_sheet.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_sent_view.dart';

/// Shoshilinch yuridik yordam (`/c/sos`, `POST /sos`) — mijoz uchun.
///
/// Faqat **"Shaxsiy advokat"** tarifi bilan (2026-11-18, foydalanuvchi
/// qarori): ekran ochilganda tarif tekshiriladi (yuklanmoqda / xato — "Qayta
/// urinish"). Tarif yo'q bo'lsa — qulfli tarif taklifi ([SosLockedView],
/// "Tarifni tanlash" → tariflar sahifasining "Shaxsiy advokatim" bo'limi;
/// qaytganda va ilova qayta ochilganda yana tekshiriladi), `POST /sos`
/// yuborilmaydi. Backend tarif so'rasa (402/403) — o'sha taklif.
///
/// Tarif bor, lekin SOS daqiqalari tugagan (2026-11-21: kirishda
/// `sos_usage` yoki `POST /sos` 402 `feature_limit_exhausted`) — "daqiqalar
/// tugadi" ([SosLimitView]): yangilanish sanasi va ishonch telefoni; tarif
/// taklifi va tarif oynasi YO'Q.
///
/// Tarif bor: forma (tepada "tarifingizga kiradi") → "Ulanmoqda…" → advokat
/// topildi (chatni ochish) yoki so'rov qabul qilindi (advokat o'zi
/// bog'lanadi). Xato bo'lsa "qabul qilindi" DEYILMAYDI: sababi, ishonch
/// telefoni va "Qayta urinish". Rozilik darvozasi bu sahifani to'smaydi.
/// Bosqichlar yumshoq almashadi ("Harakatni kamaytirish"da darhol).
///
/// "Murojaatlarim" (2026-11-23, `GET /sos/me`): sarlavhadagi tugma (faqat
/// murojaat bo'lsa; nishonda — yakunlanmaganlar soni) pastdan ro'yxat oynasini
/// ochadi — holat, tur, vaqt, chat va bekor qilish ([showSosHistorySheet]).
/// Yangi so'rov qabul qilinganda ro'yxat yangilanadi.
class SosScreen extends ConsumerStatefulWidget {
  const SosScreen({super.key});

  @override
  ConsumerState<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends ConsumerState<SosScreen> {
  final _description = TextEditingController();
  late final AppLifecycleListener _lifecycle;

  /// Kirishdagi tarif tekshiruvi tugadi (natija keldi): tarif oynasi faqat shu
  /// birinchi natijada chiqishi mumkin — qayta tekshiruv, ilovaga qaytish va
  /// `POST /sos` 402/403 dan keyin chiqmaydi.
  bool _planSheetShown = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    ref.listenManual(sosPlanProvider, (_, next) => _maybeShowPlanSheet(next), fireImmediately: true);
    // Yangi so'rov qabul qilindi — "Murojaatlarim" yangilanadi.
    ref.listenManual(sosProvider.select((s) => s.stage), (prev, next) {
      if (prev != next && (next == SosStage.connected || next == SosStage.sent)) {
        unawaited(ref.read(sosHistoryProvider.notifier).reload());
      }
    });
  }

  /// "Murojaatlarim" oynasi; chat — oyna yopilgach shu sahifadan ochiladi.
  void _openHistory() => unawaited(
    showSosHistorySheet(
      context,
      onOpenChat: (roomId) {
        if (mounted) unawaited(context.push(Routes.clientChat(roomId)));
      },
    ),
  );

  /// Sahifaga tarifsiz kirildi — pastdan robotli oyna: "Bu xizmat «Shaxsiy
  /// advokat» tarifini sotib olganlar uchun ishlaydi" va "Tarifni sotib olish"
  /// (tariflar sahifasi, qaytganda tarif qayta tekshiriladi). Yopilsa — qulfli
  /// taklif ([SosLockedView]) qoladi. Faqat kirishda: `POST /sos` 402/403
  /// bergandagi taklifda chiqmaydi.
  void _maybeShowPlanSheet(AsyncValue<SosPlanAccess> plan) {
    final value = plan.value;
    if (_planSheetShown || value == null) return;
    // Kirishdagi birinchi natija: tarif bo'lsa (daqiqalar tugagan bo'lsa ham) — oyna hech qachon chiqmaydi.
    _planSheetShown = true;
    if (value.hasPlan || !ref.read(sosPlanSheetEnabledProvider)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
      final buy = await SosPlanSheet.show(context);
      if (buy == true && mounted) await _choosePlan();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _description.dispose();
    super.dispose();
  }

  /// Ilovaga qaytildi (masalan, to'lov Click yoki ATMOS sahifasida
  /// yakunlandi): tarif taklifi yoki "daqiqalar tugadi" ko'rinib turgan bo'lsa
  /// — tarif qayta tekshiriladi (faollashgan yoki daqiqalar yangilangan bo'lsa
  /// — forma ochiladi). Ustida tariflar sahifasi bo'lsa — u yopilganda
  /// tekshiriladi ([_choosePlan]).
  void _onResume() {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final plan = ref.read(sosPlanProvider).value;
    final stage = ref.read(sosProvider).stage;
    // Tarif yo'q yoki daqiqalar tugagan: qaytganda qayta o'qiladi (tarif olingan
    // yoki daqiqalar yangilangan bo'lishi mumkin).
    final locked =
        plan?.hasPlan == false ||
        (plan?.exhausted ?? false) ||
        stage == SosStage.planRequired ||
        stage == SosStage.limitReached;
    if (locked) _recheckPlan();
  }

  void _recheckPlan() {
    ref.read(sosProvider.notifier).backToForm();
    ref.read(sosPlanProvider.notifier).recheck();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    unawaited(ref.read(sosProvider.notifier).submit(_description.text));
  }

  /// Tariflar sahifasi — "Shaxsiy advokatim" bo'limi birinchi va ko'rinishda
  /// ([Routes.plansPersonal]); qaytganda tarif qayta tekshiriladi (sotib
  /// olingan bo'lsa — forma ochiladi).
  Future<void> _choosePlan() async {
    await context.push(Routes.plansPersonal);
    if (mounted) _recheckPlan();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final plan = ref.watch(sosPlanProvider);
    final st = ref.watch(sosProvider);
    final ctrl = ref.read(sosProvider.notifier);
    final request = st.request;
    final room = request?.roomId;
    // Klaviatura shu yerda (Scaffold'dan yuqorida) aniqlanadi: Scaffold tanani
    // o'zi qisqartiradi va tana MediaQuery'sidan pastki viewInsets'ni olib
    // tashlaydi — forma ichida u doim 0.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final locked = SosLockedView(key: const ValueKey('sos-locked'), onChoose: () => unawaited(_choosePlan()));
    final Widget body = switch (plan) {
      // Qayta tekshirilayotganda oldingi holat qoladi (sakramasin).
      AsyncValue(:final value?) when !value.hasPlan => locked,
      // Tarif bor, daqiqalar tugagan (kirishda `sos_usage`).
      AsyncValue(:final value?) when value.exhausted && st.stage != SosStage.limitReached => SosLimitView(
        key: const ValueKey(SosStage.limitReached),
        resetAt: value.usage?.resetAt,
      ),
      AsyncValue(hasValue: true) => switch (st.stage) {
        SosStage.planRequired => locked,
        SosStage.limitReached => SosLimitView(
          key: const ValueKey(SosStage.limitReached),
          resetAt: st.limit?.resetAt ?? plan.value?.usage?.resetAt,
        ),
        SosStage.sending => const SosConnectingView(key: ValueKey(SosStage.sending)),
        SosStage.connected when room != null => SosConnectedView(
          key: const ValueKey(SosStage.connected),
          roomId: room,
          dutyName: request?.dutyName,
        ),
        SosStage.sent => SosSentView(key: const ValueKey(SosStage.sent), onAgain: ctrl.backToForm),
        SosStage.failed => SosFailedView(
          key: const ValueKey(SosStage.failed),
          error: st.error,
          onRetry: () => unawaited(ctrl.retry()),
          onEdit: ctrl.backToForm,
        ),
        _ => SosFormView(
          key: const ValueKey(SosStage.idle),
          description: _description,
          keyboardOpen: keyboardOpen,
          onSubmit: _submit,
        ),
      },
      AsyncValue(:final error?) => ErrorView(
        key: const ValueKey('sos-plan-error'),
        error: error,
        onRetry: ref.read(sosPlanProvider.notifier).recheck,
      ),
      _ => const LoadingView(key: ValueKey('sos-plan-loading')),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l.sosTitle),
        actions: [
          SosHistoryButton(onTap: _openHistory),
          const SizedBox(width: 4),
        ],
      ),
      body: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(animation),
            child: child,
          ),
        ),
        child: body,
      ),
    );
  }
}

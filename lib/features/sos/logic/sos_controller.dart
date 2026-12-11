import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/payments/sos_usage.dart';

import '../data/models/sos_category.dart';
import '../data/sos_repository.dart';
import 'sos_live_activity.dart';
import 'sos_plan_controller.dart';
import 'sos_state.dart';

/// Izoh matnining yuqori chegarasi (maydon hisoblagichi).
const sosDescriptionMax = 1000;

/// Shoshilinch yuridik yordam (`POST /sos`).
///
/// Web (`SosApp.trigger`): tur tanlanmasa `other`, matn trim qilinadi;
/// javobda chat xonasi bo'lsa — "advokat topildi", bo'lmasa — "so'rov qabul
/// qilindi". Web xatoda ham "qabul qilindi" deydi; ilova ATAYLAB bunday
/// demaydi ([SosStage.failed]): so'rov yetib bormagan bo'lishi mumkin.
/// Backend tarif so'rasa (402 `active_subscription_required`, kodsiz 402 yoki
/// rol siyosati bo'lmagan 403) — [SosStage.planRequired]; daqiqalar tugagan
/// bo'lsa (402 `feature_limit_exhausted`, 2026-11-21) — [SosStage.limitReached]
/// (tarif taklifi emas); boshqa 402 — [SosStage.failed] (sababi bilan).
final sosProvider = NotifierProvider.autoDispose<SosController, SosState>(SosController.new);

class SosController extends Notifier<SosState> {
  @override
  SosState build() => const SosState();

  /// Vaziyat turini tanlash (yuborish paytida o'zgarmaydi).
  void pick(String category) {
    if (state.sending || !SosCategory.all.contains(category)) return;
    state = state.copyWith(category: category);
  }

  /// So'rovni yuboradi. Ikkinchi bosish (so'rov ketayotganda) e'tiborsiz.
  /// Natija: true — backend qabul qildi.
  Future<bool> submit(String description) async {
    if (state.sending) return false;
    final text = description.trim();
    state = state.copyWith(
      stage: SosStage.sending,
      description: text,
      clearRequest: true,
      clearError: true,
      clearLimit: true,
    );
    try {
      final request = await ref.read(sosRepositoryProvider).create(category: state.category, description: text);
      // Dynamic Island / ekran qulfi: "Advokat qidirilmoqda" → "Advokat topildi" (2026-11-30).
      unawaited(ref.read(sosLiveActivityProvider.notifier).track(request).catchError((Object _) {}));
      if (ref.mounted) {
        state = state.copyWith(stage: request.connected ? SosStage.connected : SosStage.sent, request: request);
      }
      return true;
    } catch (e) {
      if (!ref.mounted) return false;
      // Daqiqalar tugadi (402 `feature_limit_exhausted`): yangilanish sanasi, tarif taklifi emas.
      final limit = SosUsage.fromLimitError(e);
      if (limit != null) {
        state = state.copyWith(stage: SosStage.limitReached, error: e, limit: limit);
        return false;
      }
      if (_planRequired(e)) {
        // Tarif yo'q — "Shaxsiy advokat" tarifi taklifi (2026-11-18).
        state = state.copyWith(stage: SosStage.planRequired, error: e);
        ref.read(sosPlanProvider.notifier).denied();
        return false;
      }
      // Qolgan xatolar (boshqa 402 ham) — sababi va "Qayta urinish".
      state = state.copyWith(stage: SosStage.failed, error: e);
      return false;
    }
  }

  /// Tarif kerak: 402 `active_subscription_required`, kodsiz 402 (eski
  /// javob) yoki rol siyosati bo'lmagan 403.
  static bool _planRequired(Object e) {
    if (e is! ApiError) return false;
    if (e.isPaymentRequired) {
      final code = e.errorCode;
      return code.isEmpty || code == 'active_subscription_required';
    }
    return e.isForbidden && !e.isRoleDenied;
  }

  /// Xatodan keyin — o'sha tur va matn bilan qayta yuborish.
  Future<bool> retry() => submit(state.description);

  /// Formaga qaytish ("Qaytadan yuborish", "Ma'lumotni o'zgartirish"): tanlangan
  /// tur saqlanadi (matn ekranda saqlanadi).
  void backToForm() {
    if (state.sending) return;
    state = state.copyWith(stage: SosStage.idle, clearRequest: true, clearError: true, clearLimit: true);
  }
}

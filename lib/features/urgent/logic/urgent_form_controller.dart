import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/calls/call_session.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_catalog.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_created.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_direction_tree.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_draft.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_kinds.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_request.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_service.dart';
import 'package:tezkor_himoya_app/features/urgent/data/urgent_repository.dart';
import 'package:tezkor_himoya_app/features/urgent/logic/my_urgent_requests_controller.dart';
import 'package:tezkor_himoya_app/features/urgent/logic/urgent_catalog_controller.dart';
import 'package:tezkor_himoya_app/features/urgent/logic/urgent_cards.dart';
import 'package:tezkor_himoya_app/features/urgent/logic/urgent_live_activity.dart';

/// Yuborishni to'xtatgan to'ldirilmagan maydon.
enum UrgentMiss {
  none,

  /// Soha tanlanmagan (yoki daraxt o'qilmagan).
  directions,

  /// Soha tanlangan, ichki tanlov ("Aniqroq nima haqida?") yo'q — backend `direction_incomplete` ham.
  subDirection,

  /// Backend daraxti o'zgargan (`direction_invalid`): tanlov tozalandi, qaytadan tanlanadi.
  staleDirections,

  need,
}

/// Xizmat sahifasining xizmati ([UrgentFormState.serviceKey] bo'yicha,
/// `/c/urgent/new?kind=` — 2026-11-21 v3: har xizmat o'z sahifasida):
/// katalogdagi xizmat; guruh kaliti (`second_opinion`,
/// `video_consultation_kind` — eski havolalar) — guruhning katalogdagi birinchi
/// turi; bo'sh yoki noma'lum kalit — null (sahifada "topilmadi").
UrgentService? urgentServiceOf(UrgentCatalog catalog, String key) {
  if (key.isEmpty) return null;
  final direct = catalog.service(key);
  if (direct != null) return direct;
  for (final g in urgentGroupsOf(catalog)) {
    if (g.key != key) continue;
    for (final k in g.items) {
      final s = catalog.service(k);
      if (s != null) return s;
    }
  }
  return null;
}

class UrgentFormState {
  const UrgentFormState({
    required this.serviceKey,
    this.channelPref = UrgentChannels.video,
    this.lawyers = 3,
    this.directionPath = const [],
    this.miss = UrgentMiss.none,
    this.busy = false,
    this.error,
  });

  /// Sahifaning xizmati (`?kind=`; 402 oynasida yakka fikr tanlansa
  /// o'zgaradi).
  final String serviceKey;

  /// Xohlangan kanal; xizmatda bo'lmasa birinchisi olinadi.
  final String channelPref;

  /// Guruh uchun advokatlar soni (xizmat chegarasiga moslanadi).
  final int lawyers;

  /// Tanlangan yo'nalish — daraxt kalitlari ildizdan ([UrgentDirectionTree]); YTH da `ytx` bilan boshlanadi.
  final List<String> directionPath;
  final UrgentMiss miss;
  final bool busy;

  /// Oxirgi yuborish xatosi (422 maydon xatolari uchun).
  final Object? error;

  /// Katalogdagi xizmat ([urgentServiceOf]); null — topilmadi.
  UrgentService? serviceIn(UrgentCatalog catalog) => urgentServiceOf(catalog, serviceKey);

  UrgentFormState copyWith({
    String? serviceKey,
    String? channelPref,
    int? lawyers,
    List<String>? directionPath,
    UrgentMiss? miss,
    bool? busy,
    Object? error,
    bool clearError = false,
  }) => UrgentFormState(
    serviceKey: serviceKey ?? this.serviceKey,
    channelPref: channelPref ?? this.channelPref,
    lawyers: lawyers ?? this.lawyers,
    directionPath: directionPath ?? this.directionPath,
    miss: miss ?? this.miss,
    busy: busy ?? this.busy,
    error: clearError ? null : (error ?? this.error),
  );
}

/// Yuborish natijasi.
sealed class UrgentSubmitResult {
  const UrgentSubmitResult();
}

/// So'rov yaratildi (qo'ng'iroq ochilgan, navbatda yoki oddiy).
final class UrgentSubmitCreated extends UrgentSubmitResult {
  const UrgentSubmitCreated(this.created);
  final UrgentCreated created;
}

/// 402 `previous_lexgo_advokat_service_required`: guruh ikkinchi fikr uchun
/// avvalgi xizmat kerak. Forma holati saqlanadi.
final class UrgentSubmitGate extends UrgentSubmitResult {
  const UrgentSubmitGate(this.message);

  /// Backend matni (faqat o'zbekcha keladi; qulf oynasi o'zbekcha interfeysda
  /// shuni ko'rsatadi, bo'lmasa — ilova matni).
  final String message;
}

final class UrgentSubmitFailed extends UrgentSubmitResult {
  const UrgentSubmitFailed(this.error);
  final Object error;
}

/// Xizmat sahifasi (so'rov formasi) holati. Argument — `?kind=`.
final urgentFormProvider = NotifierProvider.autoDispose.family<UrgentFormController, UrgentFormState, String>(
  UrgentFormController.new,
);

class UrgentFormController extends Notifier<UrgentFormState> {
  UrgentFormController(this.initialKind);

  final String initialKind;

  @override
  UrgentFormState build() => UrgentFormState(serviceKey: initialKind);

  /// Xizmatni almashtiradi (402 oynasida yakka fikr tanlanganda). Yozilgan
  /// matn, sohalar, aloqa turi va advokatlar soni saqlanadi — son xizmat
  /// chegarasiga [lawyersFor] da moslanadi.
  void selectService(UrgentService s) {
    state = state.copyWith(serviceKey: s.key, miss: UrgentMiss.none, clearError: true);
  }

  void setChannel(String channel) => state = state.copyWith(channelPref: channel, clearError: true);

  /// Guruh hajmi `[min, max]` oralig'ida.
  int lawyersFor(UrgentService s) => s.clampLawyers(state.lawyers);

  void changeLawyers(UrgentService s, int delta) =>
      state = state.copyWith(lawyers: s.clampLawyers(lawyersFor(s) + delta), clearError: true);

  /// [s] uchun amaldagi yo'l: qat'iy boshli xizmatda (YTH — `ytx`) u bilan boshlanadi.
  static List<String> pathFor(UrgentService s, List<String> path) {
    final fixed = s.fixedDirection;
    if (fixed.isEmpty) return path;
    return path.isNotEmpty && path.first == fixed ? path : [fixed];
  }

  /// [depth]-darajada [key] tanlandi: undan keyingi tanlovlar tashlanadi (boshqa soha — boshqa ichki ro'yxat).
  void chooseDirection(UrgentService s, int depth, String key) {
    final path = pathFor(s, state.directionPath);
    final next = [...path.take(depth), key];
    final clears =
        state.miss == UrgentMiss.directions ||
        state.miss == UrgentMiss.subDirection ||
        state.miss == UrgentMiss.staleDirections;
    state = state.copyWith(directionPath: next, miss: clears ? UrgentMiss.none : null, clearError: true);
  }

  /// Yo'nalish backend xatosimi (422 `direction_*`).
  static bool isDirectionError(Object e) =>
      e is ApiError &&
      (e.errorCode == 'direction_required' ||
          e.errorCode == 'direction_incomplete' ||
          e.errorCode == 'direction_invalid');

  /// Matn qoidaga mos kelganda ogohlantirish olib tashlanadi.
  void needChanged(String text) {
    if (state.miss == UrgentMiss.need && text.trim().length >= urgentNeedMinLength) {
      state = state.copyWith(miss: UrgentMiss.none);
    }
  }

  /// Darhol qo'ng'iroq uchun sessiya (mijoz — chaqiruvchi). `call_session`
  /// da LiveKit tokeni bo'lmasa, web `CallRoom` kabi join-token so'raladi.
  /// Ulanib bo'lmasa null (so'rov baribir yaratilgan).
  Future<CallSession?> callFor(UrgentCreated created, {required String title}) async {
    final session = created.callWith(title: title);
    if (session == null || session.canJoin) return session;
    final room = session.roomId ?? '';
    if (room.isEmpty || session.sessionId.isEmpty) return null;
    state = state.copyWith(busy: true);
    try {
      return await ref
          .read(urgentRepositoryProvider)
          .joinCall(roomId: room, callId: session.sessionId, callType: session.callType, title: title, isCaller: true);
    } on ApiError {
      return null;
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }

  /// Tekshiradi va yuboradi. Maydon to'ldirilmagan bo'lsa null ([UrgentFormState.miss]).
  /// [channel] — pastki paneldagi tugma tanlagan kanal (darhol xizmatda: audio / video / chat); berilmasa — kartalarda
  /// tanlangani. Xizmatda bo'lmagan kanal yuborilmaydi ([UrgentService.channelFor] — birinchisi).
  ///
  /// Yo'nalish ([tree] — `GET /urgent-advokat/directions`; null — o'qilmagan): daraxt bo'lsa yo'l bargacha bo'lishi
  /// shart; daraxt yo'q bo'lsa — katalog talab qilsa ([required]) yuborilmaydi (sahifada "qayta urinish"), talab
  /// qilmasa (eski backend) — yo'nalishsiz.
  Future<UrgentSubmitResult?> submit(
    UrgentService s,
    String need, {
    String? channel,
    UrgentDirectionTree? tree,
    bool required = true,
  }) async {
    if (state.busy) return null;
    var path = pathFor(s, state.directionPath);
    if (tree != null && !tree.isEmpty) {
      path = tree.trim(path);
      final fixed = s.fixedDirection;
      // Qat'iy bo'lim daraxtda yo'q yoki bargi — backend o'zi qo'yadi (`ytx`).
      final fixedLeaf = fixed.isNotEmpty && (tree.node(fixed)?.isLeaf ?? true);
      if (fixedLeaf) {
        path = [fixed];
      } else if (!tree.isComplete(path)) {
        final picked = path.length > (fixed.isEmpty ? 0 : 1);
        state = state.copyWith(miss: picked ? UrgentMiss.subDirection : UrgentMiss.directions);
        return null;
      }
    } else if (required) {
      state = state.copyWith(miss: UrgentMiss.directions);
      return null;
    } else {
      path = const [];
    }
    if (need.trim().length < urgentNeedMinLength) {
      state = state.copyWith(miss: UrgentMiss.need);
      return null;
    }
    state = state.copyWith(miss: UrgentMiss.none, busy: true, clearError: true);
    final ch = channel ?? state.channelPref;
    final draft = UrgentDraft(
      // YTH: tugma kanali o'z turini yuboradi (audio — 140 000, video — 180 000, chat — 90 000).
      serviceKind: s.kindFor(ch),
      channel: s.channelFor(ch),
      need: need.trim(),
      directionPath: path,
      lawyerCount: s.isGroup ? lawyersFor(s) : null,
    );
    // Kuzatuvchi ilova bo'yi tirik: forma yopilib qolsa ham so'rov kuzatiladi.
    final live = ref.read(urgentLiveActivityProvider.notifier);
    try {
      final created = await ref.read(urgentRepositoryProvider).create(draft);
      // iOS: so'rov holati ekran qulfida va Dynamic Island'da (Live Activity).
      unawaited(
        live.track(
          created.request,
          onDuty: created.immediateCall || created.assignmentMode == UrgentRequest.directOnDutyCall,
        ),
      );
      if (ref.mounted) {
        // Keyingi buyurtma oldingisining yo'nalishini meros olmasin.
        state = UrgentFormState(serviceKey: state.serviceKey, channelPref: state.channelPref);
        ref.invalidate(myUrgentRequestsProvider);
      }
      return UrgentSubmitCreated(created);
    } catch (e) {
      if (UrgentRepository.isPriorServiceRequired(e)) {
        if (ref.mounted) state = state.copyWith(busy: false);
        return UrgentSubmitGate(UrgentRepository.priorServiceMessage(e));
      }
      if (isDirectionError(e)) {
        if (!ref.mounted) return null;
        if ((e as ApiError).errorCode == 'direction_invalid') {
          // Daraxt o'zgargan: yangisi o'qiladi, tanlov qaytadan (qat'iy bo'lim qoladi).
          ref.invalidate(urgentDirectionTreeProvider);
          state = state.copyWith(busy: false, directionPath: const [], miss: UrgentMiss.staleDirections);
        } else {
          final picked = pathFor(s, state.directionPath).length > (s.fixedDirection.isEmpty ? 0 : 1);
          state = state.copyWith(busy: false, miss: picked ? UrgentMiss.subDirection : UrgentMiss.directions);
        }
        return null;
      }
      if (ref.mounted) state = state.copyWith(busy: false, error: e);
      return UrgentSubmitFailed(e);
    }
  }
}

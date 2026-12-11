import 'package:tezkor_himoya_app/core/payments/sos_usage.dart';

import '../data/models/sos_request.dart';

/// Shoshilinch so'rov bosqichi.
enum SosStage {
  /// Forma (tur, matn).
  idle,

  /// `POST /sos` ketyapti.
  sending,

  /// Advokat ulandi — chat xonasi bor.
  connected,

  /// So'rov qabul qilindi, advokat keyin bog'lanadi (xona hali yo'q).
  sent,

  /// So'rov yuborilmadi (xato). Web "yuborildi" deb ko'rsatadi — ilova
  /// ataylab bunday demaydi: ishonch telefoni va "Qayta urinish".
  failed,

  /// Backend (`POST /sos` 402/403) "Shaxsiy advokat" tarifi kerakligini
  /// aytdi — ilovaning o'z tekshiruvidan qat'i nazar tarif taklifi ko'rsatiladi.
  planRequired,

  /// Backend (`POST /sos` 402 `feature_limit_exhausted`) SOS daqiqalari
  /// tugaganini aytdi: yangilanish sanasi va ishonch telefoni; tarif taklifi
  /// YO'Q (tarif bor).
  limitReached,
}

/// Shoshilinch so'rov ekrani holati. Matnning o'zi ekranda
/// (`TextEditingController`), bu yerda — oxirgi yuborilgani.
class SosState {
  const SosState({
    this.stage = SosStage.idle,
    this.category = '',
    this.description = '',
    this.request,
    this.error,
    this.limit,
  });

  final SosStage stage;

  /// Tanlangan vaziyat turi ('' — tanlanmagan; yuborishda `other`).
  final String category;

  /// Oxirgi yuborilgan matn (trim qilingan) — "Qayta urinish" shu bilan yuboradi.
  final String description;

  /// Qabul qilingan so'rov ([SosStage.connected] / [SosStage.sent]).
  final SosRequest? request;

  /// Oxirgi xato ([SosStage.failed]).
  final Object? error;

  /// Daqiqalar tugagani haqidagi 402 dan ([SosStage.limitReached]):
  /// yangilanish sanasi (`reset_at`).
  final SosUsage? limit;

  bool get sending => stage == SosStage.sending;

  SosState copyWith({
    SosStage? stage,
    String? category,
    String? description,
    SosRequest? request,
    Object? error,
    SosUsage? limit,
    bool clearRequest = false,
    bool clearError = false,
    bool clearLimit = false,
  }) => SosState(
    stage: stage ?? this.stage,
    category: category ?? this.category,
    description: description ?? this.description,
    request: clearRequest ? null : (request ?? this.request),
    error: clearError ? null : (error ?? this.error),
    limit: clearLimit ? null : (limit ?? this.limit),
  );
}

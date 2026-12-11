import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_client.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/providers.dart';

/// Hisobni yopish (backend 2026-11-27 va 2026-11-28 `ACCOUNT_SETTINGS_FRONTEND_MOBILE` §5 — OTP, rozilik, 72 soat;
/// 9-band):
///
/// - `POST /users/me/deletion-request/otp` — 202 `{verification_id, expires_in_seconds, delivery_method}`; 409 — to'siqlar
///   (kod yuborish o'chirishni rejalashtirmaydi);
/// - `POST /users/me/deletion-request {verification_id, code, consent: true, reason?}` — 201 (yangi) yoki 200 (o'sha
///   so'rov, muddat qayta boshlanmaydi); qabul qilinsa backend tokenlarni bekor qiladi — ilova tokenlar va lokal
///   holatni tozalaydi. Xatolar: 400 `otp_invalid` / `otp_expired_or_blocked` / `account_deletion_verification_invalid`,
///   422 `account_deletion_consent_required`;
/// - 409 `account_deletion_blocked` — [ClosureBlocked]: hamma to'siq ko'rsatiladi (nomi — faqat izoh);
/// - `POST /users/me/deletion-request/auto-renew` — obunaning avtomatik yangilanishini o'chiradi (faqat aniq
///   tasdiqdan keyin; joriy davr tugamaguncha obuna baribir to'siq);
/// - `GET /users/me/deletion-request` — oxirgi so'rov (404 `account_deletion_request_not_found` — yo'q);
/// - `DELETE /users/me/deletion-request` — bekor qilish (204; 409 `account_deletion_cancellation_expired` /
///   `account_deletion_cannot_cancel` — muddat o'tgan), keyin tokenlar tozalanadi va qayta kirish kerak.
///
/// Yakuniy sana — faqat backendning `scheduled_for` i (qurilmada hisoblanmaydi).
class AccountClosure {
  const AccountClosure._();

  /// Egasi qarori (2026-11-28): "ma'lumotlaringiz 3 kun ichida to'liq o'chiriladi"; backend ham 72 soat (2026-11-28
  /// MD §5). Haqiqiy sana — tasdiqdan keyin `scheduled_for`.
  static const graceDays = 3;

  /// Ixtiyoriy izoh chegarasi (backend: 500 belgi).
  static const reasonMax = 500;
}

/// To'siq turi (`kind`): ilova o'z nomini beradi, backend `title` i — faqat izoh.
enum ClosureBlockerKind {
  activeOrder,
  activeCase,
  activeDocumentRequest,
  activeCall,
  activeSubscription,
  openPayment,
  financialObligation,
  other;

  static ClosureBlockerKind of(String raw) => switch (raw.trim().toLowerCase()) {
    'active_order' => activeOrder,
    'active_case' => activeCase,
    'active_document_request' => activeDocumentRequest,
    'active_call' => activeCall,
    'active_subscription' => activeSubscription,
    'open_payment' => openPayment,
    'financial_obligation' => financialObligation,
    _ => other,
  };
}

class ClosureBlocker {
  const ClosureBlocker({required this.kind, required this.id, required this.title, this.endsAt, this.autoRenew});

  factory ClosureBlocker.fromJson(Map<String, dynamic> j) => ClosureBlocker(
    kind: ClosureBlockerKind.of(str(j['kind'])),
    id: str(j['id']),
    title: str(j['title']),
    endsAt: dateOf(j['ends_at']),
    autoRenew: j['auto_renew'] is bool ? j['auto_renew'] as bool : null,
  );

  final ClosureBlockerKind kind;
  final String id;

  /// Backend izohi (masalan, xizmat nomi) — qaror uchun ishlatilmaydi.
  final String title;
  final DateTime? endsAt;

  /// Faqat obunada: avtomatik yangilanish yoqilganmi (null — noma'lum).
  final bool? autoRenew;

  ClosureBlocker withAutoRenew(bool value) =>
      ClosureBlocker(kind: kind, id: id, title: title, endsAt: endsAt, autoRenew: value);

  static List<ClosureBlocker> listOf(Object? raw) => [
    for (final b in raw is List ? raw : const [])
      if (b is Map) ClosureBlocker.fromJson(dict(b)),
  ];
}

/// So'rov holati.
enum ClosureStatus {
  pending,
  processing,
  cancelled,
  completed,
  unknown;

  static ClosureStatus of(String raw) => switch (raw.trim().toLowerCase()) {
    'pending' => pending,
    'processing' => processing,
    'cancelled' || 'canceled' => cancelled,
    'completed' => completed,
    _ => unknown,
  };
}

class ClosureRequest {
  const ClosureRequest({
    required this.id,
    required this.status,
    required this.scheduledFor,
    required this.requestedAt,
    this.blockers = const [],
  });

  factory ClosureRequest.fromJson(Map<String, dynamic> body) {
    final j = body['request'] is Map ? dict(body['request']) : body;
    return ClosureRequest(
      id: str(j['id']),
      status: ClosureStatus.of(str(j['status'])),
      scheduledFor: dateOf(j['scheduled_for']),
      requestedAt: dateOf(pick(j, const ['requested_at', 'created_at'])),
      blockers: ClosureBlocker.listOf(j['blockers']),
    );
  }

  final String id;
  final ClosureStatus status;
  final DateTime? scheduledFor;
  final DateTime? requestedAt;
  final List<ClosureBlocker> blockers;

  /// Bekor qilish mumkin (backend: pending/processing).
  bool get cancellable => status == ClosureStatus.pending || status == ClosureStatus.processing;
}

/// `POST /users/me/deletion-request/otp` javobi. `verification_id` bir martalik — ishlatilgach tashlanadi.
class ClosureOtp {
  const ClosureOtp({required this.verificationId, required this.expiresIn, required this.deliveryMethod});

  factory ClosureOtp.fromJson(Map<String, dynamic> j) => ClosureOtp(
    verificationId: str(pick(j, const ['verification_id', 'id'])),
    expiresIn: Duration(seconds: intOf(j['expires_in_seconds'], 120)),
    deliveryMethod: str(j['delivery_method']).trim().toLowerCase(),
  );

  final String verificationId;
  final Duration expiresIn;

  /// `telegram_bot` | `sms` | `telegram_gateway` | '' — backend hisobning o'z usulini tanlaydi.
  final String deliveryMethod;
}

/// 409 `account_deletion_blocked`: avval yakunlanishi kerak bo'lganlar.
class ClosureBlocked implements Exception {
  const ClosureBlocked(this.blockers);

  final List<ClosureBlocker> blockers;

  static ClosureBlocked? from(Object e) {
    if (e is! ApiError || e.status != 409 || e.errorCode != 'account_deletion_blocked') return null;
    final detail = dict(e.data['detail']);
    return ClosureBlocked(ClosureBlocker.listOf(detail['blockers'] ?? e.data['blockers']));
  }
}

class AccountClosureRepository {
  const AccountClosureRepository(this._api);

  final ApiClient _api;

  static const _path = '/users/me/deletion-request';

  /// Tasdiqlash kodini yuboradi. 409 to'siqlar — [ClosureBlocked].
  Future<ClosureOtp> sendOtp() async {
    try {
      return ClosureOtp.fromJson(dict(await _api.post('$_path/otp')));
    } on ApiError catch (e) {
      final blocked = ClosureBlocked.from(e);
      if (blocked != null) throw blocked;
      rethrow;
    }
  }

  /// Kod va aniq rozilik bilan so'rov yuboradi. 409 to'siqlar — [ClosureBlocked].
  Future<ClosureRequest> request({required String verificationId, required String code, String reason = ''}) async {
    final text = reason.trim();
    try {
      final body = await _api.post(
        _path,
        body: {
          'verification_id': verificationId,
          'code': code.trim(),
          'consent': true,
          if (text.isNotEmpty)
            'reason': text.length > AccountClosure.reasonMax ? text.substring(0, AccountClosure.reasonMax) : text,
        },
      );
      return ClosureRequest.fromJson(dict(body));
    } on ApiError catch (e) {
      final blocked = ClosureBlocked.from(e);
      if (blocked != null) throw blocked;
      rethrow;
    }
  }

  /// Oxirgi so'rov (null — yo'q).
  Future<ClosureRequest?> current() async {
    try {
      return ClosureRequest.fromJson(dict(await _api.get(_path)));
    } on ApiError catch (e) {
      if (e.isNotFound) return null;
      rethrow;
    }
  }

  /// Bekor qilish (204).
  Future<void> cancel() => _api.delete(_path);

  /// Obunaning avtomatik yangilanishini o'chiradi: `auto_renew` — backend javobi (false kutiladi).
  Future<bool> disableAutoRenew() async {
    final body = dict(await _api.post('$_path/auto-renew'));
    return body['auto_renew'] == true;
  }
}

final accountClosureRepositoryProvider = Provider<AccountClosureRepository>(
  (ref) => AccountClosureRepository(ref.read(apiClientProvider)),
);

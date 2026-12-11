import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/features/auth/data/auth_repository.dart';
import 'package:tezkor_himoya_app/features/auth/data/models/referral_check.dart';

/// Taklif kodi tekshiruvi holati.
enum ReferralCheckStatus {
  /// Maydon bo'sh (kod ixtiyoriy).
  idle,

  /// Kod ko'rinishi noto'g'ri (3–32 ta lotin harfi, raqam, `_`, `-`) —
  /// backendga yuborilmaydi.
  badFormat,

  /// Tekshirilmoqda (yozish to'xtashini kutish yoki so'rov).
  checking,

  /// Kod bor: [ReferralCheckState.referrerName] — taklif qilgan odam.
  valid,

  /// Bunday kod yo'q.
  invalid,

  /// Tekshirib bo'lmadi (internet, eski backend): neytral — `register/start`
  /// kodni baribir o'zi tekshiradi.
  unknown,
}

/// Taklif kodi maydonining holati.
@immutable
class ReferralCheckState {
  const ReferralCheckState({this.status = ReferralCheckStatus.idle, this.code = '', this.referrerName = ''});

  final ReferralCheckStatus status;

  /// Holat tegishli kod (chetidagi bo'shliqsiz, katta harfda).
  final String code;

  /// Taklif qilgan odamning ismi (faqat [ReferralCheckStatus.valid]).
  final String referrerName;

  bool get checking => status == ReferralCheckStatus.checking;

  /// Kod aniq yaroqsiz: ro'yxatdan o'tish formasi "Davom etish"ni to'xtatadi.
  bool get blocksSubmit => status == ReferralCheckStatus.invalid || status == ReferralCheckStatus.badFormat;

  @override
  bool operator ==(Object other) =>
      other is ReferralCheckState && other.status == status && other.code == code && other.referrerName == referrerName;

  @override
  int get hashCode => Object.hash(status, code, referrerName);

  /// Ism log'ga tushmaydi.
  @override
  String toString() => 'ReferralCheckState(${status.name})';
}

/// Ro'yxatdan o'tishdagi taklif kodi tekshiruvi (`GET /referrals/{code}/validate`).
/// Maydon yopilganda holat va kesh tashlanadi.
final referralCheckProvider = NotifierProvider.autoDispose<ReferralCheckController, ReferralCheckState>(
  ReferralCheckController.new,
);

/// Yozish to'xtagach ([debounce]) tekshiradi; eski so'rov bekor qilinadi
/// (kechikib kelgan javob yangi kodning ustiga yozilmaydi); aniq natija
/// (bor / yo'q) katta harfli kod bo'yicha keshda — qaytib yozilgan kod qayta
/// so'ralmaydi. Kod log qilinmaydi.
class ReferralCheckController extends Notifier<ReferralCheckState> {
  /// Yozish to'xtashini kutish.
  static const debounce = Duration(milliseconds: 450);

  Timer? _timer;
  CancelToken? _cancel;
  int _seq = 0;
  final _cache = <String, ReferralCheck>{};

  @override
  ReferralCheckState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _cancel?.cancel();
      _cache.clear();
    });
    return const ReferralCheckState();
  }

  /// Maydon matni o'zgardi. [immediate] — kutmasdan (havoladan kelgan kod).
  void check(String text, {bool immediate = false}) {
    final code = ReferralCheck.keyOf(text);
    _timer?.cancel();
    _abort();
    if (code.isEmpty) {
      state = const ReferralCheckState();
      return;
    }
    final hit = _cache[code];
    if (hit != null) {
      state = _stateOf(code, hit);
      return;
    }
    // Uzunligi yetarli kod — darhol "tekshirilmoqda"; qisqasi — yozish
    // to'xtaguncha jim (har harfda "noto'g'ri" deyilmaydi).
    state = ReferralCheckState(
      status: code.length >= 3 ? ReferralCheckStatus.checking : ReferralCheckStatus.idle,
      code: code,
    );
    if (immediate) {
      _run(code);
    } else {
      _timer = Timer(debounce, () => _run(code));
    }
  }

  void _run(String code) {
    if (!ReferralCheck.isWellFormed(code)) {
      state = ReferralCheckState(status: ReferralCheckStatus.badFormat, code: code);
      return;
    }
    state = ReferralCheckState(status: ReferralCheckStatus.checking, code: code);
    unawaited(_request(code));
  }

  Future<void> _request(String code) async {
    final seq = ++_seq;
    final cancel = _cancel = CancelToken();
    try {
      final r = await ref.read(authRepositoryProvider).validateReferral(code, cancelToken: cancel);
      if (!ref.mounted || seq != _seq) return;
      _cache[code] = r;
      state = _stateOf(code, r);
    } on ApiError catch (e) {
      if (!ref.mounted || seq != _seq || e.isAborted) return;
      state = ReferralCheckState(status: ReferralCheckStatus.unknown, code: code);
    } catch (_) {
      if (!ref.mounted || seq != _seq) return;
      state = ReferralCheckState(status: ReferralCheckStatus.unknown, code: code);
    } finally {
      if (identical(_cancel, cancel)) _cancel = null;
    }
  }

  void _abort() {
    _seq++;
    _cancel?.cancel();
    _cancel = null;
  }

  static ReferralCheckState _stateOf(String code, ReferralCheck r) => r.valid
      ? ReferralCheckState(status: ReferralCheckStatus.valid, code: code, referrerName: r.referrerName)
      : ReferralCheckState(status: ReferralCheckStatus.invalid, code: code);
}

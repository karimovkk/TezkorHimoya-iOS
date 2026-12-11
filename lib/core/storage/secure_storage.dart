import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'prefs.dart';

/// Tokenlar va keshlangan sessiya FAQAT shu yerda (Keychain / Keystore).
/// `shared_preferences`, fayl yoki logga yozilmaydi.
///
/// Ilova qulfi kalitlari ([appLockKey], [appLockAttemptsKey]) alohida
/// nusxada: Android'da standart `resetOnError: true` shifrini ochib
/// bo'lmagan kalitni jimgina o'chirib, "yo'q" qaytaradi — qulf uchun bu
/// "qulf o'chiq" yoki "urinishlar nolga qaytdi" degani bo'lardi. Alohida nomlar
/// fazosida `resetOnError: false`: xato — [SecureStoreException], qulf yopiq
/// holda xato bosqichiga o'tadi. ([storage] berilsa (testlar) — ikkalasi uchun.)
class SecureStore {
  SecureStore([FlutterSecureStorage? storage, FlutterSecureStorage? lockStorage])
    : _s = storage ?? const FlutterSecureStorage(),
      _lock = lockStorage ?? storage ?? const FlutterSecureStorage(aOptions: _lockAndroid);

  final FlutterSecureStorage _s;

  /// Ilova qulfi kalitlari uchun (Android: alohida nomlar fazosi, xatoda o'chirmaydi).
  final FlutterSecureStorage _lock;

  static const _lockAndroid = AndroidOptions(storageNamespace: 'app_lock', resetOnError: false);

  static const _access = 'access_token';
  static const _refresh = 'refresh_token';
  static const _user = 'session_user';

  /// Click sahifasi ochilgan, hali yakunlanmagan to'lov: faqat ID'lar
  /// (`payment_id`, `order_id`/domen, vaqt) — havola EMAS (2026-11-17 Click
  /// shartnomasi §8: tiklash uchun minimal holat himoyalangan xotirada).
  static const _pendingPayment = 'pending_payment';
  static const _guestAiToken = 'guest_ai_token';

  /// Shu o'rnatishning tasodifiy qurilma identifikatori (2026-12-01, MD §2: `device_id`) — hisobdan
  /// chiqishda O'CHIRILMAYDI ([clear]): qayta kirilganda o'sha qurilma bitta qator bo'lib qolsin.
  static const _deviceId = 'device_id';
  static const _installSeen = 'install_seen';

  /// Ilova qulfi yozuvi (sozlamalar va PIN-kod xeshi — `core/security/`).
  static const appLockKey = 'app_lock';

  /// Ilova qulfi: noto'g'ri urinishlar soni va kutish vaqti.
  static const appLockAttemptsKey = 'app_lock_attempts';

  /// Ishdagi "AI vositalari"ning tasdiqlangan natijalari (kalit —
  /// `case_ai.<foydalanuvchi>.<ish>.<vosita>`, advokat bo'limi yozadi) — yadro
  /// bo'limni import qila olmaydi, shuning uchun chiqishda prefiks bo'yicha
  /// o'chiriladi.
  static const caseAiPrefix = 'case_ai.';

  /// Qat'iy o'qish (ilova qulfi kalitlari): faqat kalit yo'q bo'lsa null;
  /// platforma xatosi — [SecureStoreException] (matnsiz). Ilova qulfi "yo'q"
  /// va "o'qib bo'lmadi" ni ajratishi shart (xatoda qulf ochilib ketmasin).
  Future<String?> readStrict(String key) async {
    try {
      return await _lock.read(key: key);
    } catch (_) {
      throw const SecureStoreException();
    }
  }

  /// Qat'iy yozish (ilova qulfi kalitlari): null — o'chirish. Xato — [SecureStoreException].
  Future<void> writeStrict(String key, String? value) async {
    try {
      if (value == null) {
        await _lock.delete(key: key);
      } else {
        await _lock.write(key: key, value: value);
      }
    } catch (_) {
      throw const SecureStoreException();
    }
  }

  Future<String?> readAccess() => _read(_access);
  Future<String?> readRefresh() => _read(_refresh);

  Future<void> saveTokens(String access, String refresh) async {
    await _s.write(key: _access, value: access);
    await _s.write(key: _refresh, value: refresh);
  }

  /// `/auth/me` javobi: ilova oflayn ochilganda rol va holatni bilish uchun.
  Future<Map<String, dynamic>?> readUser() async {
    final raw = await _read(_user);
    if (raw == null) return null;
    try {
      final v = jsonDecode(raw);
      return v is Map<String, dynamic> ? v : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(Map<String, dynamic> user) => _s.write(key: _user, value: jsonEncode(user));

  Future<String?> readPendingPayment() => _read(_pendingPayment);

  /// Mehmon AI suhbati tokeni (`X-Guest-Token` — `POST /clients/{id}/chats`
  /// javob sarlavhasi, 2026-11-23). Hisobga bog'liq emas (chiqishda o'chmaydi):
  /// kirgandan keyin `claim-guest` bilan suhbatlar hisobga o'tadi va u tashlanadi.
  Future<String?> readGuestAiToken() => _read(_guestAiToken);

  Future<String?> readDeviceId() => _read(_deviceId);

  /// Himoyalangan xotira avval ochilgan o'rnatishni ko'rganmi ([guardReinstall]).
  Future<bool> readInstallSeen() async => await _read(_installSeen) == '1';

  Future<void> markInstallSeen() async {
    try {
      await _s.write(key: _installSeen, value: '1');
    } catch (_) {}
  }

  /// Xotira ishlamasa — jim (keyingi ishga tushishda yangisi yasaladi).
  Future<void> saveDeviceId(String id) async {
    try {
      await _s.write(key: _deviceId, value: id);
    } catch (_) {}
  }

  /// null yoki bo'sh — o'chirish. Xotira ishlamasa — jim (mehmon suhbati
  /// shunchaki hisobga o'tmaydi).
  Future<void> saveGuestAiToken(String? token) async {
    try {
      if (token == null || token.trim().isEmpty) {
        await _s.delete(key: _guestAiToken);
      } else {
        await _s.write(key: _guestAiToken, value: token.trim());
      }
    } catch (_) {}
  }

  /// null — o'chirish.
  Future<void> savePendingPayment(String? json) async {
    try {
      if (json == null) {
        await _s.delete(key: _pendingPayment);
      } else {
        await _s.write(key: _pendingPayment, value: json);
      }
    } catch (_) {
      // Xotira ishlamasa — tiklash bo'lmaydi, to'lov baribir ekranda kuzatiladi.
    }
  }

  /// Chiqishda hammasi: tokenlar, foydalanuvchi, kutilayotgan to'lov
  /// (shartnoma: chiqishda kuzatuv to'xtaydi), ilova qulfi (qulf hisobga
  /// bog'liq — sessiya tugashida ham o'chadi) va ishdagi tasdiqlangan AI
  /// natijalari ([caseAiPrefix]). Qulf va AI kalitlarini o'chirib bo'lmasa ham
  /// chiqish to'xtamaydi (yozuv boshqa hisobniki bo'lib qoladi — qulf ham, AI
  /// xotirasi ham uni tan olmaydi va o'chiradi).
  Future<void> clear() async {
    await _s.delete(key: _access);
    await _s.delete(key: _refresh);
    await _s.delete(key: _user);
    await _s.delete(key: _pendingPayment);
    try {
      await _lock.delete(key: appLockKey);
    } catch (_) {}
    try {
      await _lock.delete(key: appLockAttemptsKey);
    } catch (_) {}
    try {
      final keys = (await _s.readAll()).keys.where((k) => k.startsWith(caseAiPrefix)).toList();
      for (final k in keys) {
        await _s.delete(key: k);
      }
    } catch (_) {}
  }

  Future<String?> _read(String key) async {
    try {
      final v = await _s.read(key: key);
      return (v == null || v.isEmpty) ? null : v;
    } catch (_) {
      // Keystore buzilgan bo'lsa (masalan, ilova qayta o'rnatilgan) — yo'q deb hisoblaymiz.
      return null;
    }
  }
}

/// Himoyalangan xotirani o'qib/yozib bo'lmadi (Keychain / Keystore xatosi).
/// Matnida kalit va qiymat yo'q.
class SecureStoreException implements Exception {
  const SecureStoreException();

  @override
  String toString() => 'SecureStoreException';
}

/// Qayta o'rnatishdan himoya (xavfsizlik tekshiruvi, 2026-12-07): iPhone Keychain ilova o'chirilganda ham qoladi —
/// ilovani o'chirib "chiqdim" degan odam (sotilgan, boshqaga berilgan telefon) qayta o'rnatganda eski hisob ochilib
/// qolardi. Oddiy sozlamalar ([Prefs]) esa o'chiriladi. Shuning uchun: sozlamalarda belgi yo'q, himoyalangan xotirada
/// esa bor — bu qayta o'rnatish, sessiya tozalanadi ([SecureStore.clear]: tokenlar, foydalanuvchi, ilova qulfi;
/// qurilma id'si qoladi). Ikkalasida ham yo'q — birinchi o'rnatish yoki shu himoyasiz versiyadan yangilanish:
/// hech narsa o'chirilmaydi (yangilangan foydalanuvchi chiqib ketmaydi), faqat belgilar qo'yiladi.
Future<void> guardReinstall(Prefs prefs, SecureStore store) async {
  if (prefs.installSeen) return;
  try {
    if (await store.readInstallSeen()) await store.clear();
  } catch (_) {
    // Xotira ishlamasa — ilova odatdagidek ochiladi.
  }
  await store.markInstallSeen();
  await prefs.setInstallSeen();
}

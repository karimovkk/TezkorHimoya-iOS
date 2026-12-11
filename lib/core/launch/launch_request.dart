import 'package:flutter/foundation.dart';

import 'package:tezkor_himoya_app/core/launch/launch_key.dart';

/// Ochish so'rovi qayerdan keldi.
enum LaunchSource {
  /// Live Activity (Dynamic Island, ekran qulfi): `tezkorhimoya://live`.
  liveActivity,

  /// Bosh ekran yoki ekran qulfi vidjeti: `tezkorhimoya://open`.
  widget,

  /// Ilova belgisini bosib turganda chiqadigan tezkor menyu (`qa_<kalit>`).
  quickAction,

  /// iOS App Intent: Siri, Shortcuts, Spotlight, Action tugmasi.
  intent,

  /// Android: Google Assistant (`shortcuts.xml`) va boshqa aniq Intent'lar.
  shortcut,

  /// Ilova havolasi (brauzer, messenjer): `tezkorhimoya://register?ref=KOD` —
  /// taklif kodi bilan ro'yxatdan o'tish (2026-11-21).
  link,
}

/// Ilovani tashqaridan ochish so'rovi — hamma manba uchun bitta ko'rinish.
///
/// Uch xil bo'ladi:
/// - [LaunchRequest.live] — Live Activity sahifasi ([route], ruxsat etilgan
///   prefikslar — `liveRoutePrefixes`);
/// - [LaunchRequest.open] — qat'iy manzil ([key]); sahifani rol hal qiladi;
/// - [LaunchRequest.referral] — taklif kodi bilan ro'yxatdan o'tish
///   ([referralCode]); faqat tizimga kirilmagan ilovada ochiladi (`app.dart`).
///
/// Xavfsizlik: [question] (AI'ga savol — sahifa uni o'zi yuboradi) faqat
/// iOS App Intent'dan (ilova ichidagi chaqiruv, foydalanuvchining o'zi
/// aytgan yoki yozgan) qabul qilinadi. Havola (`tezkorhimoya://...`) va
/// Android Intent'ini istalgan ilova yoki sayt ochishi mumkin — ular faqat
/// sahifa tanlaydi, hech narsa yubormaydi. Savol log qilinmaydi ([toString]).
///
/// Taklif kodi — "faqat manzil" qoidasining ONGLI kengaytmasi (2026-11-21,
/// MOBILE §5): havoladan bitta qiymat olinadi, lekin u faqat ro'yxatdan o'tish
/// formasidagi ko'rinadigan va tahrirlanadigan maydonni to'ldiradi — hech
/// narsa avtomatik yuborilmaydi, kirgan foydalanuvchida e'tiborsiz qoladi.
/// Kod qat'iy ko'rinishda ([referralFormat]); log qilinmaydi.
@immutable
class LaunchRequest {
  const LaunchRequest.live(String this.route)
    : key = null,
      source = LaunchSource.liveActivity,
      question = null,
      referralCode = null;

  const LaunchRequest.open(LaunchKey this.key, {this.source = LaunchSource.widget, this.question})
    : route = null,
      referralCode = null;

  /// Taklif kodi bilan ro'yxatdan o'tish ([code] — [referralFormat] ga mos;
  /// tekshiruv [referralFrom] da).
  const LaunchRequest.referral(String code)
    : referralCode = code,
      route = null,
      key = null,
      question = null,
      source = LaunchSource.link;

  /// Live Activity sahifasi (faqat [LaunchRequest.live]).
  final String? route;

  /// Manzil (faqat [LaunchRequest.open]).
  final LaunchKey? key;
  final LaunchSource source;

  /// AI'ga beriladigan savol (faqat [LaunchKey.ai] va [LaunchSource.intent]).
  final String? question;

  /// Taklif kodi (faqat [LaunchRequest.referral]).
  final String? referralCode;

  /// Savolning eng ko'p uzunligi (native tomonda ham shunday kesiladi).
  static const maxQuestion = 2000;

  /// Taklif kodi ko'rinishi (web `law/lib/referral.ts`; native tomonda ham shu).
  static final referralFormat = RegExp(r'^[A-Za-z0-9_-]{3,32}$');

  bool get isLive => route != null;

  bool get isReferral => referralCode != null;

  /// Havoladagi kod → so'rov; noto'g'ri yoki bo'sh kod — null (ilova
  /// shunchaki ochiladi).
  static LaunchRequest? referralFrom(Object? raw) {
    if (raw is! String) return null;
    final code = raw.trim();
    return referralFormat.hasMatch(code) ? LaunchRequest.referral(code) : null;
  }

  /// Native kanal (`tezkor/launch` → `take`) javobidan:
  /// `{to, source: widget|intent|shortcut, q?}`. Noma'lum manzil — bosh
  /// sahifa; savol faqat `intent` dan va faqat AI uchun (bo'sh — yo'q).
  static LaunchRequest? fromNative(Object? raw) {
    if (raw is! Map) return null;
    final to = raw['to'];
    // Taklif havolasi: `{to: register, ref}` (`LaunchBridge.swift`, `LaunchPlugin.kt`).
    if (to == 'register') return referralFrom(raw['ref']);
    final key = LaunchKey.parse(to is String ? to : null);
    final source = switch (raw['source']) {
      'intent' => LaunchSource.intent,
      'shortcut' => LaunchSource.shortcut,
      _ => LaunchSource.widget,
    };
    final q = raw['q'];
    final question = source == LaunchSource.intent && key == LaunchKey.ai && q is String ? cleanQuestion(q) : null;
    return LaunchRequest.open(key, source: source, question: question);
  }

  /// Tezkor menyu bandi turidan (`qa_<kalit>`); boshqa tur — null.
  static LaunchRequest? fromQuickAction(String type) {
    const prefix = 'qa_';
    if (!type.startsWith(prefix)) return null;
    return LaunchRequest.open(LaunchKey.parse(type.substring(prefix.length)), source: LaunchSource.quickAction);
  }

  /// Ilova havolasidan: `tezkorhimoya://open?to=<kalit>` (savol hech qachon
  /// olinmaydi), `tezkorhimoya://live?route=<yo'l>` yoki
  /// `tezkorhimoya://register?ref=<kod>`. Boshqasi — null.
  ///
  /// `https://tezkorhimoya.uz/{uz,ru,en}/register?ref=` (Android App Link,
  /// iOS Universal Link) — faqat [httpsReferralLinks] yoqilganda (hozir
  /// o'chiq: saytda `assetlinks.json` va `apple-app-site-association` yo'q,
  /// iOS uchun pullik Apple hisobi kerak — egasi qarori 12).
  static LaunchRequest? fromUri(Uri uri, {LaunchSource source = LaunchSource.widget}) {
    if (httpsReferralLinks && uri.scheme == 'https') return _httpsReferral(uri);
    if (uri.scheme != 'tezkorhimoya') return null;
    switch (uri.host) {
      case 'register':
        return referralFrom(uri.queryParameters['ref']);
      case 'open':
        final safe = source == LaunchSource.liveActivity || source == LaunchSource.intent
            ? LaunchSource.widget
            : source;
        return LaunchRequest.open(LaunchKey.parse(uri.queryParameters['to']), source: safe);
      case 'live':
        final route = uri.queryParameters['route'] ?? '';
        return route.isEmpty ? null : LaunchRequest.live(route);
    }
    return null;
  }

  /// Sayt havolasi ilovani ochadimi (yagona kalit; native tomonda — Android
  /// `AndroidManifest.xml` dagi o'chiq `.ReferralAppLinks` va iOS
  /// `LaunchBridge.universalReferralLinks`). Yoqishdan oldin: sayt ikkala
  /// hostda (`tezkorhimoya.uz`, `www.tezkorhimoya.uz`) yo'naltirishsiz
  /// `/.well-known/assetlinks.json` va `apple-app-site-association` beradi.
  static const httpsReferralLinks = false;

  /// Sayt hostlari va yo'li: `/{uz,ru,en}/register`.
  static const referralHosts = {'tezkorhimoya.uz', 'www.tezkorhimoya.uz'};
  static final _referralPath = RegExp(r'^/(uz|ru|en)/register/?$');

  /// `https://tezkorhimoya.uz/uz/register?ref=KOD` → so'rov (kalit holatidan qat'i nazar
  /// tekshiriladi — testlar uchun ochiq).
  @visibleForTesting
  static LaunchRequest? httpsReferral(Uri uri) => _httpsReferral(uri);

  static LaunchRequest? _httpsReferral(Uri uri) {
    if (uri.scheme != 'https' || !referralHosts.contains(uri.host.toLowerCase())) return null;
    if (!_referralPath.hasMatch(uri.path)) return null;
    return referralFrom(uri.queryParameters['ref']);
  }

  /// Savol: chetidagi bo'shliqlarsiz, [maxQuestion] belgigacha; bo'sh — null.
  static String? cleanQuestion(String raw) {
    var q = raw.trim();
    if (q.runes.length > maxQuestion) q = String.fromCharCodes(q.runes.take(maxQuestion)).trimRight();
    return q.isEmpty ? null : q;
  }

  /// Shu so'rov, savolsiz (sahifa ochiladi, hech narsa yuborilmaydi).
  LaunchRequest withoutQuestion() => question == null ? this : LaunchRequest.open(key!, source: source);

  @override
  bool operator ==(Object other) =>
      other is LaunchRequest &&
      other.route == route &&
      other.key == key &&
      other.source == source &&
      other.question == question &&
      other.referralCode == referralCode;

  @override
  int get hashCode => Object.hash(route, key, source, question, referralCode);

  /// Savol va taklif kodi chiqarilmaydi (log'ga tushmasin).
  @override
  String toString() => isLive
      ? 'LaunchRequest.live($route)'
      : isReferral
      ? 'LaunchRequest.referral'
      : 'LaunchRequest.open(${key!.name}, ${source.name}${question == null ? '' : ', savol bor'})';
}

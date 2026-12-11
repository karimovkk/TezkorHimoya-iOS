import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

import 'package:tezkor_himoya_app/core/security/app_lock_trip.dart';

/// Tashqi havolalarni xavfsiz ochish. Faqat ruxsat etilgan sxemalar:
/// to'lov va boshqa havolalar — `https://`; Telegram — `https://` yoki `tg://`;
/// TOTP — `otpauth://`.
abstract final class Links {
  static bool isHttps(String url) => Uri.tryParse(url.trim())?.scheme.toLowerCase() == 'https';

  static bool isTelegram(String url) {
    final s = Uri.tryParse(url.trim())?.scheme.toLowerCase();
    return s == 'https' || s == 'tg';
  }

  /// To'lov sahifasi, hujjat va boshqa veb-havolalar (faqat https).
  static Future<bool> openHttps(String url) async {
    if (!isHttps(url)) return false;
    return _open(url);
  }

  /// Click to'lov sahifasi — tizimning xavfsiz brauzer oynasida (iOS:
  /// SFSafariViewController, Android: Chrome Custom Tabs), bo'lmasa tizim
  /// brauzerida. Havola **aynan berilganidek** ochiladi (parse/qayta yasash yo'q),
  /// faqat https. Sahifaga JavaScript qo'shilmaydi, u o'qilmaydi.
  ///
  /// Bir martalik havola ikki marta ochilmaydi: oyna ko'rsatilgan bo'lsa
  /// (foydalanuvchi yuklanmasdan yopsa — `false`, iOS'da sahifa yuklanmasa —
  /// `Error`) tizim brauzeri ochilmaydi, natija "ochildi". Tizim brauzeri faqat
  /// oyna umuman ko'rsatilmaganda: rejim yo'q, iOS `no_ui_available`, Android
  /// `ACTIVITY_NOT_FOUND`. Xato matni (unda havola bor) hech qayerga yozilmaydi.
  ///
  /// Ilova qulfi turganda ochilmaydi (`false`) — brauzer oynasi qulf ustida chiqardi.
  static Future<bool> openPayment(String url) async {
    if (AppLockTrip.blocking) return false;
    // Ilova o'zi chiqaradi — qaytganda qulflanmaydi (ilova qulfi, safar).
    AppLockTrip.expectReturn();
    // Tekshiruv uchun parse qilinadi (buzilgan havola ochilmaydi), ochilishi — asl satr.
    if (!RegExp(r'^https://\S+$', caseSensitive: false).hasMatch(url) || Uri.tryParse(url) == null) return false;
    var inApp = false;
    try {
      inApp = await supportsLaunchMode(LaunchMode.inAppBrowserView);
    } catch (_) {
      inApp = false;
    }
    if (inApp) {
      try {
        // Satr platformaga aynan o'zi beriladi (`Uri.parse` havolani
        // normallashtirardi: %2f → %2F, :443 tushib qoladi).
        await launchUrlString(url, mode: LaunchMode.inAppBrowserView);
        return true;
      } on PlatformException catch (e) {
        // iOS: Safari oynasi ko'rsatildi, sahifa yuklanmadi — xato o'sha oynada.
        if (e.code == 'Error') return true;
      } catch (_) {
        // Oyna ko'rsatilmadi — pastda tizim brauzeri.
      }
    }
    try {
      return await launchUrlString(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// To'lov sahifasi oynasini yopadi — provayder ilovaga qaytarganda
  /// (`return_url`, 2026-11-23). iOS: Safari oynasi ([openPayment] ochgani);
  /// Android Custom Tab'ni ilova yopa olmaydi (uni tizim o'zi yopadi).
  static Future<void> closePaymentBrowser() async {
    try {
      if (await supportsCloseForLaunchMode(LaunchMode.inAppBrowserView)) await closeInAppWebView();
    } catch (_) {
      // Oyna yo'q yoki plagin yo'q (test) — hech narsa.
    }
  }

  /// Telegram bot havolasi (`https://t.me/...` yoki `tg://...`).
  static Future<bool> openTelegram(String url) async {
    if (!isTelegram(url)) return false;
    return _open(url);
  }

  /// Authenticator ilovasi uchun `otpauth://` havola.
  static Future<bool> openOtpAuth(String url) async {
    if (Uri.tryParse(url.trim())?.scheme.toLowerCase() != 'otpauth') return false;
    return _open(url);
  }

  /// Telefon raqamiga qo'ng'iroq (`tel:`), masalan qo'llab-quvvatlash.
  static Future<bool> call(String phone) => _open('tel:${phone.replaceAll(RegExp(r'[^\d+]'), '')}');

  /// Ilova qulfi turganda hech narsa ochilmaydi (`false`).
  static Future<bool> _open(String url) async {
    if (AppLockTrip.blocking) return false;
    AppLockTrip.expectReturn();
    try {
      return await launchUrl(Uri.parse(url.trim()), mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

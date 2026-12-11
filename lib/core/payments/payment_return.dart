import 'dart:async';

/// To'lov sahifasidan ilovaga qaytish (2026-11-23): Click/ATMOS checkout
/// yangilanganda (`POST /payments/{id}/{click|atmos}/checkout`) backendga
/// `return_url` sifatida beriladi (ruxsat etilgan prefiks — `tezkorhimoya://`).
/// To'lovdan keyin provayder shu havolani ochadi — ilova old fonga chiqadi.
///
/// Havola faqat SIGNAL: undagi hech narsa o'qilmaydi va ishonilmaydi (uni
/// istalgan sayt ochishi mumkin). Signal kelganda ilova ichidagi brauzer
/// oynasi yopiladi (iOS) va ochiq to'lov kartasi holatni backenddan qayta
/// o'qiydi — "to'landi" faqat backend `paid` desa.
///
/// Native tomon (`LaunchBridge.swift`, `LaunchPlugin.kt`) uni kanal
/// `tezkor/launch` orqali `{to: payment_return}` qilib beradi.
const paymentReturnUrl = 'tezkorhimoya://pay/return';

/// `tezkor/launch` dagi kalit (`{to: payment_return, source: link}`).
const paymentReturnKey = 'payment_return';

/// Qaytish signallari — bitta umumiy oqim (to'lov kartalari tinglaydi).
abstract final class PaymentReturns {
  static final _ctrl = StreamController<void>.broadcast();

  static Stream<void> get stream => _ctrl.stream;

  /// Provayder ilovaga qaytardi.
  static void signal() => _ctrl.add(null);
}

import 'package:tezkor_himoya_app/core/config/env.dart';

/// Mutaxassis xizmatining ommaviy havolasi (ulashish uchun): web'dagi
/// mutaxassis sahifasi, `?buy=` — kirgandan keyin shu xizmatning xarid oynasi
/// ochiladi. Web: `app/[locale]/lawyers/[id]` (`localePrefix: "always"`),
/// `SellerProfile.tsx` (`buy`).
///
/// [lang] — `uz` | `ru` | `en` (boshqasi — `uz`). Mutaxassis tanlanmagan
/// xizmatning ommaviy sahifasi yo'q — u ulashilmaydi.
String serviceShareUrl({required String lang, required String sellerUserId, required String serviceId}) {
  final locale = const {'uz', 'ru', 'en'}.contains(lang) ? lang : 'uz';
  return '${Env.webBase}/$locale/lawyers/${Uri.encodeComponent(sellerUserId)}'
      '?buy=${Uri.encodeQueryComponent(serviceId)}';
}

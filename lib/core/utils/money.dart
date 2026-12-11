import 'package:intl/intl.dart';

import 'package:tezkor_himoya_app/core/utils/uz_script.dart';

/// Pul — UZS, butun son (so'm, tiyin emas).
///
/// `formatSom(150000, 'uz')` → `150 000 so'm` (kirill tanlangan bo'lsa —
/// `150 000 сўм`, yangi lotinda — `150 000 söm`; [uzScriptTag]).
String formatSom(num amount, String lang) {
  final n = NumberFormat('#,##0', 'en_US').format(amount.round()).replaceAll(',', ' ');
  switch (lang) {
    case 'ru':
      return '$n сум';
    case 'en':
      return '$n UZS';
    default:
      return "$n ${inUzScript("so'm", lang)}";
  }
}

/// Faqat raqam: `150 000`.
String formatAmount(num amount) =>
    NumberFormat('#,##0', 'en_US').format(amount.round()).replaceAll(',', ' ');

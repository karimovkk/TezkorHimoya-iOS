/// Pul maydonlari — butun so'm (UZS), tiyin emas (`law/lib/money.ts`).
///
/// Berilgan tartibda birinchi mavjud (son yoki bo'sh bo'lmagan matn) eski
/// so'm kaliti olinadi. `*_tiyin` maydonlari HECH QACHON o'qilmaydi.
library;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// null — summa yo'q.
int? uzsOrNull(Map<String, dynamic> j, List<String> keys) {
  for (final k in keys) {
    final v = j[k];
    if (v is num || (v is String && v.trim().isNotEmpty)) return numOf(v).round();
  }
  return null;
}

/// Summa yoki 0.
int uzsOf(Map<String, dynamic> j, List<String> keys) => uzsOrNull(j, keys) ?? 0;

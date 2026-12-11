/// Profil modellari uchun kichik JSON yordamchilari (web `asStr`/`uzs`/
/// `personName` ning nusxasi).
library;

import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Kalitlardan birinchi bo'sh bo'lmagan MATN (yoki son) qiymati, bo'lmasa ''.
/// Ichma-ich obyekt (masalan `lawyer: {...}`) matn deb olinmaydi.
String textOf(Map<String, dynamic> j, List<String> keys) {
  for (final k in keys) {
    final v = j[k];
    if (v is String && v.trim().isNotEmpty) return v.trim();
    if (v is num && v.isFinite) return '$v';
  }
  return '';
}

/// Birinchi bo'sh bo'lmagan matn (web `a ?? b ?? c` zanjiri), bo'lmasa ''.
String firstText(Iterable<String> values) => values.firstWhere((s) => s.isNotEmpty, orElse: () => '');

/// So'm summasi (web `uzs(d, ...keys)`): birinchi mavjud kalit — son yoki
/// bo'sh bo'lmagan matn. Obyekt yoki bool hisobga olinmaydi. Yo'q bo'lsa 0.
num somOf(Map<String, dynamic> j, List<String> keys) {
  for (final k in keys) {
    final v = j[k];
    if (v is num || (v is String && v.trim().isNotEmpty)) return numOf(v);
  }
  return 0;
}

final _idTail = RegExp(r'\s+(?=[0-9a-f]*[0-9])(?=[0-9a-f]*[a-f])[0-9a-f]{6,}$', caseSensitive: false);

/// Ism oxiridagi texnik ID bo'lagini olib tashlaydi ("Ali Valiyev 3fa9c2e1"
/// → "Ali Valiyev"). Faqat shu bo'lakdan iborat ism o'zgarmaydi (web `personName`).
String personName(String? value) {
  final s = (value ?? '').trim();
  final out = s.replaceFirst(_idTail, '').trim();
  return out.isEmpty ? s : out;
}

/// Bosh harflar: "Ali Valiyev" → "AV" (web `initials`).
String initialsOf(String name) {
  final firsts = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).map((w) => w.runes.first);
  return String.fromCharCodes(firsts.take(2)).toUpperCase();
}

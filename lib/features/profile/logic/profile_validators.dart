/// Profil formalari tekshiruvlari (web `law/app/[locale]/portal/client/profile/page.tsx`).
///
/// Natija — xato TURI (matnni UI tanlaydi) yoki null.
library;

/// Ism / F.I.Sh. uzunligi.
const nameMaxLength = 80;

/// Email uzunligi.
const emailMaxLength = 120;

/// Oila a'zosining aloqadorligi.
const relationMaxLength = 60;

/// Karta turlari (standart `uzcard`).
const cardBrands = ['uzcard', 'humo', 'visa', 'mastercard'];

enum NameProblem { required, tooShort }

enum EmailProblem { invalid }

enum PhoneProblem { required, invalid }

enum ExpiresProblem { format, past }

final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
final _expires = RegExp(r'^(0[1-9]|1[0-2])/(\d{2})$');

/// Ism majburiy, trim qilinganda kamida 2 belgi.
NameProblem? nameProblem(String raw) {
  final n = raw.trim();
  if (n.isEmpty) return NameProblem.required;
  if (n.length < 2) return NameProblem.tooShort;
  return null;
}

/// Email ixtiyoriy, lekin berilsa to'g'ri bo'lishi kerak.
EmailProblem? emailProblem(String raw) {
  final m = raw.trim();
  if (m.isEmpty) return null;
  return _email.hasMatch(m) ? null : EmailProblem.invalid;
}

/// Oila a'zosi telefoni: 9 ta raqam yoki 998 + 9 ta raqam → `+998XXXXXXXXX`.
/// Noto'g'ri bo'lsa null.
String? familyPhone(String raw) {
  final d = raw.replaceAll(RegExp(r'\D'), '');
  if (d.length == 9) return '+998$d';
  if (d.length == 12 && d.startsWith('998')) return '+$d';
  return null;
}

PhoneProblem? familyPhoneProblem(String raw) {
  if (raw.trim().isEmpty) return PhoneProblem.required;
  return familyPhone(raw) == null ? PhoneProblem.invalid : null;
}

/// Kartaning oxirgi 4 raqami (raqam bo'lmaganlari tashlanadi), aniq 4 ta
/// bo'lmasa null.
String? cardLast4(String raw) {
  final d = raw.replaceAll(RegExp(r'\D'), '');
  final l4 = d.length > 4 ? d.substring(d.length - 4) : d;
  return l4.length == 4 ? l4 : null;
}

/// Amal muddati `MM/YY` (ixtiyoriy) va o'tib ketmagan bo'lishi kerak.
ExpiresProblem? expiresProblem(String raw, {DateTime? now}) {
  final v = raw.trim();
  if (v.isEmpty) return null;
  final m = _expires.firstMatch(v);
  if (m == null) return ExpiresProblem.format;
  final month = int.parse(m.group(1)!);
  final year = 2000 + int.parse(m.group(2)!);
  // Oyning oxirgi kuni 23:59:59 gacha amal qiladi.
  final end = DateTime(year, month + 1, 0, 23, 59, 59);
  return end.isBefore(now ?? DateTime.now()) ? ExpiresProblem.past : null;
}

/// Kiritilayotgan muddatni `MM/YY` ko'rinishiga keltiradi (faqat raqamlar, ko'pi bilan 4 ta).
String formatExpiresInput(String raw) {
  final d = raw.replaceAll(RegExp(r'\D'), '');
  final four = d.length > 4 ? d.substring(0, 4) : d;
  return four.length > 2 ? '${four.substring(0, 2)}/${four.substring(2)}' : four;
}

import 'package:tezkor_himoya_app/features/documents/data/models/doc_question.dart';

/// Maydon turi: qaysi kiritish vidjeti va qanday normallashtirish.
///
/// Web: `fieldKind`, `normalizeAnswer`, `normalizeAnswers`,
/// `missingRequired` (`law/lib/docTemplate.ts`).
enum DocFieldKind { text, multiline, number, money, date, phone, email, pinfl, inn, select }

/// Raqamli maydonlarning uzunligi.
const docMaxDigits = {DocFieldKind.pinfl: 14, DocFieldKind.inn: 9};

const _moneyWords = ['amount', 'sum', 'summa', 'price', 'narx', 'salary', 'debt', 'haq', 'miqdor', 'miqdori'];
const _longWords = [
  'description', 'details', 'reason', 'facts', 'demand', 'note', 'content', 'body', 'text', 'evidence',
  'request', 'requests', 'tavsif', 'holatlari', 'asos', 'talab', 'talablar',
];

List<String> _words(String s) => s.toLowerCase().split(RegExp('[^a-z0-9]+')).where((w) => w.isNotEmpty).toList();
bool _hasWord(String name, List<String> set) => _words(name).any(set.contains);

/// Server `type` har doim ustun; bo'lmasa maydon nomidan (butun so'z) taxmin.
DocFieldKind fieldKind(DocQuestion f) {
  final t = (f.type ?? '').toLowerCase();
  final money = _hasWord(f.name, _moneyWords);
  if (const ['multiline', 'textarea', 'long'].contains(t)) return DocFieldKind.multiline;
  if (const ['number', 'int', 'integer'].contains(t)) return money ? DocFieldKind.money : DocFieldKind.number;
  if (const ['money', 'amount', 'sum', 'currency'].contains(t)) return DocFieldKind.money;
  if (t == 'date') return DocFieldKind.date;
  if (t == 'phone' || t == 'tel') return DocFieldKind.phone;
  if (t == 'email') return DocFieldKind.email;
  if (t == 'pinfl' || t == 'jshshir') return DocFieldKind.pinfl;
  if (t == 'inn' || t == 'stir') return DocFieldKind.inn;
  if (t == 'select') return f.options.isNotEmpty ? DocFieldKind.select : DocFieldKind.text;
  if (t == 'text' || t == 'string' || t == 'checkbox') return DocFieldKind.text;
  final n = f.name.toLowerCase();
  if (_hasWord(n, const ['date', 'sana', 'dob', 'birth']) || n.endsWith('_at')) return DocFieldKind.date;
  if (_hasWord(n, const ['phone', 'tel', 'telefon'])) return DocFieldKind.phone;
  if (_hasWord(n, const ['email', 'mail'])) return DocFieldKind.email;
  if (_hasWord(n, const ['pinfl', 'jshshir'])) return DocFieldKind.pinfl;
  if (_hasWord(n, const ['inn', 'stir'])) return DocFieldKind.inn;
  if (money) return DocFieldKind.money;
  if (_hasWord(n, _longWords)) return DocFieldKind.multiline;
  return DocFieldKind.text;
}

/// Yozish paytidagi filtr: hech qachon yozilayotgan ajratgichni o'chirmaydi.
String sanitizeInput(DocFieldKind kind, String raw) {
  if (kind == DocFieldKind.pinfl || kind == DocFieldKind.inn) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final max = docMaxDigits[kind]!;
    return digits.length > max ? digits.substring(0, max) : digits;
  }
  if (kind == DocFieldKind.money || kind == DocFieldKind.number) {
    return raw.replaceAll(RegExp(r'[^\d.,\s-]'), '');
  }
  if ((kind == DocFieldKind.text || kind == DocFieldKind.multiline) && raw.isNotEmpty) {
    return raw[0].toUpperCase() + raw.substring(1);
  }
  return raw;
}

({bool neg, String int, String frac})? _parseNum(String raw) {
  var s = raw.replaceAll(RegExp(r'[\s ]'), '');
  if (s.isEmpty) return null;
  final neg = s.startsWith('-');
  if (neg) s = s.substring(1);
  if (RegExp(r'^\d+,\d{1,2}$').hasMatch(s)) {
    s = s.replaceFirst(',', '.');
  } else {
    s = s.replaceAll(',', '');
  }
  final m = RegExp(r'^(\d*)(?:\.(\d*))?$').firstMatch(s);
  if (m == null) return null;
  final i = m.group(1) ?? '';
  final f = m.group(2) ?? '';
  if (i.isEmpty && f.isEmpty) return null;
  return (neg: neg, int: i.isEmpty ? '0' : i, frac: RegExp(r'^0*$').hasMatch(f) ? '' : f);
}

String _group(String digits) => digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ');

/// `2026-09-21` → `21.09.2026` (sud hujjatlari formati).
String docDate(String iso) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(iso.trim());
  return m != null ? '${m.group(3)}.${m.group(2)}.${m.group(1)}' : iso.trim();
}

/// `21.09.2026` → DateTime (sana tanlagich uchun). O'qib bo'lmasa null.
DateTime? parseDocDate(String v) {
  final s = v.trim();
  final iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s);
  if (iso != null) return DateTime.tryParse(s);
  final m = RegExp(r'^(\d{2})[.\-/](\d{2})[.\-/](\d{4})$').firstMatch(s);
  if (m == null) return null;
  return DateTime.tryParse('${m.group(3)}-${m.group(2)}-${m.group(1)}');
}

/// Kanonik qiymat: shu qiymat `…/answers` ga yuboriladi va hujjatga tushadi.
String normalizeAnswer(DocFieldKind kind, String? raw) {
  final v = raw ?? '';
  if (kind == DocFieldKind.money || kind == DocFieldKind.number) {
    final n = _parseNum(v);
    if (n == null) return v.trim();
    final whole = kind == DocFieldKind.money ? _group(n.int) : n.int;
    return '${n.neg ? '-' : ''}$whole${n.frac.isNotEmpty ? '.${n.frac}' : ''}';
  }
  if (kind == DocFieldKind.date) return docDate(v);
  if (kind == DocFieldKind.multiline) return v.replaceAll(RegExp(r'[ \t]+$', multiLine: true), '').trim();
  return v.trim();
}

/// Javoblar maydon nomi bo'yicha; shablonda yo'q kalitlar ham saqlanadi.
Map<String, String> normalizeAnswers(List<DocQuestion> fields, Map<String, String> answers) {
  final kinds = {for (final f in fields) f.name: fieldKind(f)};
  return answers.map((k, v) {
    final kind = kinds[k];
    return MapEntry(k, kind != null ? normalizeAnswer(kind, v) : v.trim());
  });
}

bool isFilled(DocFieldKind kind, String? raw) => normalizeAnswer(kind, raw).isNotEmpty;

/// Bo'sh majburiy maydonlar — "Hujjatni yaratish" ning mahalliy shartidir
/// (server `can_generate` faqat qo'shimcha tekshiruv).
List<DocQuestion> missingRequired(List<DocQuestion> fields, Map<String, String> answers) =>
    fields.where((f) => f.required && !isFilled(fieldKind(f), answers[f.name])).toList();

int filledCount(List<DocQuestion> fields, Map<String, String> answers) =>
    fields.where((f) => isFilled(fieldKind(f), answers[f.name])).length;

/// Maydonlar `step` bo'yicha bo'limlarga ajraladi (bittadan ko'p bo'lsa).
/// Natija: bo'limlar ro'yxati; bitta bo'lim bo'lsa — sarlavhasiz.
List<List<DocQuestion>> fieldGroups(List<DocQuestion> fields) {
  if (!fields.any((f) => f.step != null)) return [fields];
  final byStep = <int, List<DocQuestion>>{};
  for (final f in fields) {
    byStep.putIfAbsent(f.step ?? 1, () => []).add(f);
  }
  final keys = byStep.keys.toList()..sort();
  return [for (final k in keys) byStep[k]!];
}

/// Advokat ushlab turgan so'rovni konstruktorda ochish: javoblar
/// (`answers.answers` ichida bo'lishi ham mumkin) faqat anketadagi
/// maydonlar bilan cheklanadi.
///
/// Web: `constructorView` (`law/components/portal/ServiceDocumentRequest.tsx`).
Map<String, String> constructorAnswers(Map<String, dynamic> env, List<DocQuestion> fields) {
  final inner = env['answers'];
  final src = inner is Map ? inner.map((k, v) => MapEntry('$k', v)) : env;
  final names = {for (final f in fields) f.name};
  final out = <String, String>{};
  src.forEach((k, v) {
    if (!names.contains(k) || v == null || v is Map || v is List) return;
    final s = '$v';
    if (s.isNotEmpty) out[k] = s;
  });
  return out;
}

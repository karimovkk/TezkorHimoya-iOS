import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_direction_tree.dart';
import 'package:tezkor_himoya_app/features/urgent/logic/urgent_names.dart';
import 'package:tezkor_himoya_app/core/l10n/urgent_direction_names.dart';

/// Sohalar ("Muammo qaysi sohaga tegishli?"): yo'nalishlar daraxtining yuqori bo'limlari
/// (`GET /urgent-advokat/directions`, MD 2026-12-06) — kalit → ilova tilidagi nom va bir rangli glif (Xizmatlar
/// tabidagi yo'nalish va kategoriya belgilari, ChatGPT'da "Xizmatlar" uslubida). Ichki tanlovlar — backend nomi
/// (`serverText`): admin daraxtni o'zgartira oladi.
///
/// Forma kartalari va so'rov tafsilotlaridagi "Soha" qatori — bitta nom: bir narsa ikki joyda ikki xil atalmaydi.
abstract final class UrgentAreas {
  static const _services = 'assets/images/services';
  static const _categories = 'assets/images/categories';
  static const _glyphs = 'assets/images/glyphs';

  /// Ilova o'z nomini biladigan bo'limlar (seed daraxti; testlar: hammasining glifi bor).
  static const known = [
    'jinoiy',
    'mamuriy',
    'fuqarolik',
    'ytx',
    'oila',
    'mehnat',
    'tadbirkorlik',
    'soliq_bojxona',
    'kochmas_mulk',
    'bilmayman',
  ];

  /// Hamma glif (testlar: hammasi mavjud).
  static List<String> get images => {for (final s in known) glyph(s), glyph('')}.toList();

  /// `mamuriy` va `ma'muriy` ikkalasi ham uchraydi.
  static String _key(String slug) => slug.trim().toLowerCase().replaceAll(RegExp("['`‘’ʻʼ]"), '');

  /// Ilovaning nomi; noma'lum kalit — null.
  static String? ownLabel(AppLocalizations l, String key) => urgentDirectionTopName(l, key);

  /// Bo'lim nomi: ilovaniki, bo'lmasa backend nomi ([title], yozuvda), bo'lmasa kalit o'qiladigan ko'rinishda.
  static String label(AppLocalizations l, String key, [String title = '']) =>
      ownLabel(l, key) ?? (title.isNotEmpty ? serverTextIn(l, title) : UrgentNames.humanize(key));

  /// Ichki tanlov nomi: "Bilmayman" — ilovaniki; o'zbekchada (lotin, kirill, yangi lotin) — backend nomi (admin
  /// o'zgartira oladi), ru/en da — ilovaning nomi ([urgentDirectionName]; backend nomi faqat o'zbekcha keladi),
  /// noma'lum kalit — backend nomi.
  static String childLabel(AppLocalizations l, UrgentDirectionNode n) =>
      n.key == UrgentDirectionTree.defaultUnknownKey ? l.urgentAreaUnknown : _child(l, n.key, n.title);

  static String _child(AppLocalizations l, String key, String title) {
    final own = l.localeName.startsWith('uz') && title.isNotEmpty ? null : urgentDirectionName(l, key);
    if (own != null) return own;
    return title.isNotEmpty ? serverTextIn(l, title) : label(l, key);
  }

  /// So'rovdagi yo'l: "Jinoyat ishlari › Surishtiruv va tergov" ("Bilmayman" bo'lagi tashlanadi, faqat u bo'lsa —
  /// "Bilmayman").
  static String pathLabel(AppLocalizations l, List<UrgentDirectionStep> path) =>
      urgentDirectionPath(l, [for (final p in path) (key: p.key, title: p.title)], (t) => serverTextIn(l, t));

  /// Glif: jinoyat — qalqon va tarozi; fuqarolik — qo'l siqish; YTH — avtomobil; oila; mehnat; ma'muriy — davlat
  /// organi va jarima; tadbirkorlik — biznes; soliq va bojxona; ko'chmas mulk — uy; "Bilmayman" — savol belgisi.
  static String glyph(String key) => switch (_key(key)) {
    'jinoiy' => '$_categories/jinoyat_ishlari.png',
    'fuqarolik' => '$_glyphs/handshake.png',
    'oila' => '$_services/family.png',
    'mehnat' => '$_services/labor.png',
    'mamuriy' => '$_categories/davlat_organlari_va_jarimalar.png',
    'iqtisodiy' || 'tadbirkorlik' => '$_services/business.png',
    'soliq' || 'soliq_bojxona' => '$_categories/soliq_masalalari.png',
    'ytx' => '$_services/traffic.png',
    'kochmas_mulk' => '$_services/property.png',
    'bilmayman' => '$_glyphs/help.png',
    _ => '$_categories/yuridik_maslahat.png',
  };

  /// Ekran o'quvchi va testlar uchun: karta kaliti.
  static Key tileKey(String key) => ValueKey('urgent-area-$key');
}

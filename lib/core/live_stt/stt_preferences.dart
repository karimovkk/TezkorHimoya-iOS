import 'package:tezkor_himoya_app/core/l10n/app_language.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';

/// Gapirib yozishda matnning tili va yozuvi (backend `variant`: `GET/PUT /me/stt-preferences`, socket `start`).
/// Tartib — ilovaning til tanlagichidagidek.
enum SttVariant {
  uzLatnOld('uz_latn_old', AppLanguage.uz),
  uzLatnNew('uz_latn_new', AppLanguage.uzLatn),
  uzCyrl('uz_cyrl', AppLanguage.uzCyrl),
  ru('ru', AppLanguage.ru);

  const SttVariant(this.key, this.script);

  /// Backend kaliti.
  final String key;

  /// Matn shu yozuvda chiqadi (nomi va izohi ilovaning til tanlagichidagi bilan bir xil).
  final AppLanguage script;

  static SttVariant? of(String? key) {
    final k = (key ?? '').trim().toLowerCase();
    for (final v in values) {
      if (v.key == k) return v;
    }
    return null;
  }

  /// `language` + `script` juftidan (eski javob shakli).
  static SttVariant? ofPair(String? language, String? script) =>
      switch (((language ?? '').trim().toLowerCase(), (script ?? '').trim().toLowerCase())) {
        ('uz', 'latn_old') => uzLatnOld,
        ('uz', 'latn_new') => uzLatnNew,
        ('uz', 'cyrl') => uzCyrl,
        ('ru', _) => ru,
        _ => null,
      };

  /// Ilova yozuvidan: o'zbekcha — o'sha yozuv, ruscha — rus tili; inglizcha — null (backend tanlovi qoladi).
  static SttVariant? forApp(AppLanguage lang) => switch (lang) {
    AppLanguage.uz => uzLatnOld,
    AppLanguage.uzLatn => uzLatnNew,
    AppLanguage.uzCyrl => uzCyrl,
    AppLanguage.ru => ru,
    AppLanguage.en => null,
  };

  /// O'z yozuvidagi nomi ("O'zbekcha", "Özbekça", "Ўзбекча", "Русский").
  String name(AppLocalizations l) => script.nativeName(l);

  /// "eski" / "yangi" (lotin yozuvlari uchun).
  String? badge(AppLocalizations l) => script.badge(l);

  /// Ilova tilidagi izoh ("Hozirgi lotin yozuvi" …).
  String? hint(AppLocalizations l) => script.hint(l);

  /// Bir qatorli nomi: "O'zbekcha · eski".
  String label(AppLocalizations l) => [name(l), ?badge(l)].join(' · ');
}

/// Foydalanuvchining gapirib yozish sozlamasi (`GET /me/stt-preferences`).
class SttPreferences {
  const SttPreferences({required this.variant, this.isDefault = false, this.supported = SttVariant.values});

  /// Saqlangan (yoki backend standarti) variant.
  final SttVariant variant;

  /// Foydalanuvchi hali tanlamagan — backend standarti.
  final bool isDefault;

  /// Backend qo'llaydigan variantlar (ilova tartibida).
  final List<SttVariant> supported;

  factory SttPreferences.fromJson(Map<String, dynamic> j) {
    final known = <SttVariant>{for (final s in listOf(j['supported'])) ?SttVariant.of(str(dict(s)['variant']))};
    final supported = known.isEmpty
        ? SttVariant.values
        : [
            for (final v in SttVariant.values)
              if (known.contains(v)) v,
          ];
    final variant =
        SttVariant.of(str(j['variant'])) ??
        SttVariant.ofPair(str(j['language']), str(j['script'])) ??
        (supported.contains(SttVariant.uzLatnNew) ? SttVariant.uzLatnNew : supported.first);
    return SttPreferences(variant: variant, isDefault: j['is_default'] == true, supported: supported);
  }

  /// Seansda ishlatiladigani: foydalanuvchi tanlamagan bo'lsa — ilova yozuvi (o'zbekcha interfeysda backend standarti
  /// — yangi alifbo — chiqmasin), tanlagan bo'lsa — o'sha.
  SttVariant effective(AppLanguage lang) {
    if (!isDefault) return variant;
    final mine = SttVariant.forApp(lang);
    return mine != null && supported.contains(mine) ? mine : variant;
  }

  SttPreferences copyWith({SttVariant? variant, bool? isDefault}) =>
      SttPreferences(variant: variant ?? this.variant, isDefault: isDefault ?? this.isDefault, supported: supported);
}

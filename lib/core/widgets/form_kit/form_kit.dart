/// Forma to'plami (2026-11-24, egasi: "shablon g'alati bo'lib qolgan" —
/// kulrang KATTA HARF sarlavhali oddiy ro'yxat-formalar o'rniga). Bitta
/// import:
///
/// ```dart
/// import 'package:tezkor_himoya_app/core/widgets/form_kit/form_kit.dart';
/// ```
///
/// - `FormScaffold` — sahifa: `AppBar` (sarlavha bosh surilgach chiqadi),
///   `FormHero`, bo'limlar (navbat bilan paydo bo'ladi), pastda `FormSaveBar`;
/// - `FormHero` — katta fonsiz glif, sarlavha (Onest 24 w700), bir gap;
/// - `FormSection` — oq karta va oddiy yozuvli sarlavha (16 w600), qatorlar
///   orasida ichkaridan chiziq; `framed: false` — kartasiz;
/// - `FormFieldRow` — tanlanadigan qiymat (glif, yorliq, qiymat, "›", xato);
/// - `FormTextRow` — o'sha ko'rinishda qator ichidagi matn maydoni;
/// - `FormChoiceCards` / `FormChoice` — tur va holat uchun glifli kartalar;
/// - `FormSaveBar` / `FormSaveState` — bitta asosiy tugma: kutish, ✓.
///
/// Qo'lda to'ldiriladigan formalar — to'liq sahifa (2026-12-02, egasi: "pastdan forma chiqmasin",
/// `design/references/2026-12-02/12.png`): `openFormPage` + `FormPage` (qadamlar chizig'i `FormStepBar`, kontekst
/// kartasi `FormHeadCard`, `FormCard`, yorliqli maydonlar `FormInput` / `FormSelect` / `FormLabeled`, xato
/// `FormErrorNote`).
///
/// Tanlov formada — doim tanlash qatori ([FormFieldRow] yoki `FormSelect`): bosilsa pastdan ro'yxat
/// (`showSelectSheet`). Kapsula tanlovlar (o'ralgan yoki bir qatorli) formada ishlatilmaydi (2026-12-02, egasi).
library;

export 'form_choice_cards.dart';
export 'form_field_row.dart';
export 'form_hero.dart';
export 'form_page.dart';
export 'form_save_bar.dart';
export 'form_scaffold.dart';
export 'form_section.dart';
export 'form_text_row.dart';

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_family.dart';

/// Tariflar vitrinasining slaydi (2026-11-20): tarif oilasi ochadigan bitta
/// imkoniyat — telefonda ilovaning haqiqiy ekrani ([shot] rasmi), ostida
/// sarlavha va bir-ikki qator izoh.
///
/// Matnlar faqat oila haqiqatan beradigan narsa (backend `features`):
/// navbatchi advokat videosi tarifga kirmaydi — aytilmaydi; hujjat tahlili va
/// sud amaliyoti uchun ilovada ekran yo'q — ko'rsatilmaydi.
///
/// Rasmlar: `assets/images/plans/<shot>_<til>.jpg` — generator
/// `test_preview/plans_showcase_shots_test.dart` (buyrug'i o'sha faylning
/// boshida) haqiqiy ekranlarni soxta ma'lumot bilan chizib, yuqori qismini
/// ([shotFraction]) 600 px JPEG qiladi.
enum PlanCapability {
  sos('sos'),
  consult('consult'),
  review('review'),
  templates('templates'),
  family('family'),
  aiHome('ai_home', darkScreen: true),
  aiAnswer('ai_answer'),
  aiTemplates('templates');

  const PlanCapability(this.shot, {this.darkScreen = false});

  /// Ekran rasmi nomi (bir xil ekran ikki oilada bo'lishi mumkin).
  final String shot;

  /// Ekran qorong'i — telefon status bari yozuvlari oq.
  final bool darkScreen;

  /// Rasmlar yasaladigan yozuvlar (ilova tillari).
  static const languages = ['uz', 'uz_Latn', 'uz_Cyrl', 'ru', 'en'];

  /// Rasmi bor ekranlar.
  static const shots = ['sos', 'consult', 'review', 'templates', 'family', 'ai_home', 'ai_answer'];

  /// Rasm ekranning shu (yuqori) qismi: telefonda ko'rinadigani — qolgani
  /// fonga singib ketadi (asset hajmi kichik bo'lsin).
  static const shotFraction = 0.62;

  /// Rasm eni (px).
  static const shotWidth = 600;

  /// Oila slaydlari ("Boshqa tariflar"da vitrina yo'q).
  static List<PlanCapability> of(PlanFamily family) => switch (family) {
    PlanFamily.personal => const [sos, consult, review, templates, PlanCapability.family],
    PlanFamily.ai => const [aiHome, aiAnswer, aiTemplates],
    PlanFamily.other => const [],
  };

  /// Ilova tili → rasm yozuvi (`uz`, `uz_Latn`, `uz_Cyrl`, `ru`, `en`);
  /// boshqasi — `uz`.
  static String languageOf(Locale locale) {
    if (locale.languageCode == 'uz') {
      return switch (locale.scriptCode) {
        'Cyrl' => 'uz_Cyrl',
        'Latn' => 'uz_Latn',
        _ => 'uz',
      };
    }
    return languages.contains(locale.languageCode) ? locale.languageCode : 'uz';
  }

  /// Rasm yo'li ([lang] — [languageOf] natijasi).
  String asset(String lang) => 'assets/images/plans/${shot}_$lang.jpg';

  String title(AppLocalizations l) => switch (this) {
    sos => l.paymentsCapSosTitle,
    consult => l.paymentsCapConsultTitle,
    review => l.paymentsCapReviewTitle,
    templates => l.paymentsCapTemplatesTitle,
    family => l.paymentsCapFamilyTitle,
    aiHome => l.paymentsCapAiTitle,
    aiAnswer => l.paymentsCapAiAnswerTitle,
    aiTemplates => l.paymentsCapAiTemplatesTitle,
  };

  String text(AppLocalizations l) => switch (this) {
    sos => l.paymentsCapSosText,
    consult => l.paymentsCapConsultText,
    review => l.paymentsCapReviewText,
    templates => l.paymentsCapTemplatesText,
    family => l.paymentsCapFamilyText,
    aiHome => l.paymentsCapAiText,
    aiAnswer => l.paymentsCapAiAnswerText,
    aiTemplates => l.paymentsCapAiTemplatesText,
  };
}

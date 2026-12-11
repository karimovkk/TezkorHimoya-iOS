// Avtomatik yasalgan (2026-12-06, production daraxti asosida): yo'nalish kaliti → ilova nomi.
// ignore_for_file: lines_longer_than_80_chars

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';

/// Daraxtning yuqori bo'limlari (va 2026-12-06 gacha bo'lgan sluglar): ilova nomi; noma'lum — null.
String? urgentDirectionTopName(AppLocalizations l, String key) =>
    switch (key.trim().toLowerCase().replaceAll(RegExp("['`‘’ʻʼ]"), '')) {
      'jinoiy' => l.urgentAreaCriminal,
      'fuqarolik' => l.urgentAreaCivil,
      'oila' => l.urgentAreaFamily,
      'mehnat' => l.urgentAreaLabor,
      'mamuriy' => l.urgentAreaAdministrative,
      'iqtisodiy' => l.urgentAreaEconomic,
      'soliq' => l.urgentAreaTax,
      'tadbirkorlik' => l.urgentAreaBusiness,
      'soliq_bojxona' => l.urgentAreaTaxCustoms,
      'ytx' => l.urgentAreaTraffic,
      'kochmas_mulk' => l.urgentAreaProperty,
      'bilmayman' => l.urgentAreaUnknown,
      _ => null,
    };

/// Yo'l nomi ("Jinoyat ishlari › Surishtiruv va tergov"): yuqori bo'lim — ilova nomi; ichkisi — o'zbekchada backend
/// nomi ([serverText] — chaqiruvchi beradi: [localize]), ru/en da ilova nomi; oxiridagi «Bilmayman» tashlanadi.
String urgentDirectionPath(
  AppLocalizations l,
  List<({String key, String title})> path,
  String Function(String) localize,
) {
  final parts = <String>[];
  for (final (i, p) in path.indexed) {
    if (p.key == 'bilmayman' && path.length > 1) continue;
    final top = i == 0 ? urgentDirectionTopName(l, p.key) : null;
    final own = l.localeName.startsWith('uz') && p.title.isNotEmpty ? null : urgentDirectionName(l, p.key);
    final text = top ?? own ?? (p.title.isNotEmpty ? localize(p.title) : p.key.replaceAll('_', ' '));
    if (text.isNotEmpty) parts.add(text);
  }
  return parts.join(' › ');
}

/// Tezkor yo'nalishlar daraxtining ichki tanlovlari: backend nomi faqat o'zbekcha keladi — ru/en uchun ilova
/// nomi (`parts/urgent_directions`). Noma'lum kalit (admin qo'shgani) — null.
String? urgentDirectionName(AppLocalizations l, String key) => switch (key) {
  'jinoiy_hibsga_olish' => l.urgentDirectionsJinoiyHibsgaOlish,
  'jinoiy_surishtiruv_tergov' => l.urgentDirectionsJinoiySurishtiruvTergov,
  'jinoiy_ehtiyot_chorasi' => l.urgentDirectionsJinoiyEhtiyotChorasi,
  'jinoiy_sud_jarayoni' => l.urgentDirectionsJinoiySudJarayoni,
  'jinoiy_jabrlanuvchi' => l.urgentDirectionsJinoiyJabrlanuvchi,
  'jinoiy_shaxsga_qarshi' => l.urgentDirectionsJinoiyShaxsgaQarshi,
  'jinoiy_ogirlik_firibgarlik' => l.urgentDirectionsJinoiyOgirlikFiribgarlik,
  'jinoiy_iqtisodiy_mansab' => l.urgentDirectionsJinoiyIqtisodiyMansab,
  'jinoiy_giyohvandlik' => l.urgentDirectionsJinoiyGiyohvandlik,
  'jinoiy_kiberjinoyat' => l.urgentDirectionsJinoiyKiberjinoyat,
  'jinoiy_voyaga_yetmaganlar' => l.urgentDirectionsJinoiyVoyagaYetmaganlar,
  'jinoiy_apellyatsiya_jazo' => l.urgentDirectionsJinoiyApellyatsiyaJazo,
  'mamuriy_qamoq_jarima' => l.urgentDirectionsMamuriyQamoqJarima,
  'mamuriy_protokol_shikoyat' => l.urgentDirectionsMamuriyProtokolShikoyat,
  'mamuriy_jamoat_tartibi' => l.urgentDirectionsMamuriyJamoatTartibi,
  'mamuriy_xodim_harakati' => l.urgentDirectionsMamuriyXodimHarakati,
  'mamuriy_davlat_organi_sud' => l.urgentDirectionsMamuriyDavlatOrganiSud,
  'mamuriy_ruxsatnoma_litsenziya' => l.urgentDirectionsMamuriyRuxsatnomaLitsenziya,
  'mamuriy_migratsiya' => l.urgentDirectionsMamuriyMigratsiya,
  'mamuriy_majburiy_ijro' => l.urgentDirectionsMamuriyMajburiyIjro,
  'mamuriy_qurilish_obodonlashtirish' => l.urgentDirectionsMamuriyQurilishObodonlashtirish,
  'fuqarolik_shartnoma' => l.urgentDirectionsFuqarolikShartnoma,
  'fuqarolik_qarz' => l.urgentDirectionsFuqarolikQarz,
  'fuqarolik_meros' => l.urgentDirectionsFuqarolikMeros,
  'fuqarolik_zarar_tovon' => l.urgentDirectionsFuqarolikZararTovon,
  'fuqarolik_istemolchi' => l.urgentDirectionsFuqarolikIstemolchi,
  'fuqarolik_bank_kredit' => l.urgentDirectionsFuqarolikBankKredit,
  'fuqarolik_sugurta' => l.urgentDirectionsFuqarolikSugurta,
  'fuqarolik_shaan_obro' => l.urgentDirectionsFuqarolikShaanObro,
  'fuqarolik_vasiylik_layoqat' => l.urgentDirectionsFuqarolikVasiylikLayoqat,
  'fuqarolik_davo_sud' => l.urgentDirectionsFuqarolikDavoSud,
  'fuqarolik_sud_qarori_ijro' => l.urgentDirectionsFuqarolikSudQaroriIjro,
  'ytx_avariya_joyida' => l.urgentDirectionsYtxAvariyaJoyida,
  'ytx_aybdorni_aniqlash' => l.urgentDirectionsYtxAybdorniAniqlash,
  'ytx_jabrlanuvchi_halok' => l.urgentDirectionsYtxJabrlanuvchiHalok,
  'ytx_tovon_puli' => l.urgentDirectionsYtxTovonPuli,
  'ytx_sugurta_osgo_kasko' => l.urgentDirectionsYtxSugurtaOsgoKasko,
  'ytx_mast_holda' => l.urgentDirectionsYtxMastHolda,
  'ytx_guvohnoma_mahrum' => l.urgentDirectionsYtxGuvohnomaMahrum,
  'ytx_jarima_shikoyat' => l.urgentDirectionsYtxJarimaShikoyat,
  'ytx_jarimaxona' => l.urgentDirectionsYtxJarimaxona,
  'oila_ajralish' => l.urgentDirectionsOilaAjralish,
  'oila_aliment' => l.urgentDirectionsOilaAliment,
  'oila_bola_yashash_joyi' => l.urgentDirectionsOilaBolaYashashJoyi,
  'oila_mulk_bolish' => l.urgentDirectionsOilaMulkBolish,
  'oila_otalik_onalik' => l.urgentDirectionsOilaOtalikOnalik,
  'oila_asrab_olish' => l.urgentDirectionsOilaAsrabOlish,
  'oila_vasiylik_homiylik' => l.urgentDirectionsOilaVasiylikHomiylik,
  'oila_zorovonlik' => l.urgentDirectionsOilaZorovonlik,
  'oila_ota_ona_huquqi' => l.urgentDirectionsOilaOtaOnaHuquqi,
  'oila_nikoh_shartnomasi' => l.urgentDirectionsOilaNikohShartnomasi,
  'oila_xorijiy_oila' => l.urgentDirectionsOilaXorijiyOila,
  'mehnat_noqonuniy_bosatish' => l.urgentDirectionsMehnatNoqonuniyBosatish,
  'mehnat_ish_haqi' => l.urgentDirectionsMehnatIshHaqi,
  'mehnat_mehnat_shartnomasi' => l.urgentDirectionsMehnatMehnatShartnomasi,
  'mehnat_tatil_ish_vaqti' => l.urgentDirectionsMehnatTatilIshVaqti,
  'mehnat_intizomiy_jazo' => l.urgentDirectionsMehnatIntizomiyJazo,
  'mehnat_qisqartirish' => l.urgentDirectionsMehnatQisqartirish,
  'mehnat_mehnat_jarohati' => l.urgentDirectionsMehnatMehnatJarohati,
  'mehnat_kamsitish_taqib' => l.urgentDirectionsMehnatKamsitishTaqib,
  'mehnat_mehnat_nizosi_sud' => l.urgentDirectionsMehnatMehnatNizosiSud,
  'mehnat_xorijda_ish' => l.urgentDirectionsMehnatXorijdaIsh,
  'mehnat_pensiya_nafaqa' => l.urgentDirectionsMehnatPensiyaNafaqa,
  'tadbirkorlik_royxatdan_otish' => l.urgentDirectionsTadbirkorlikRoyxatdanOtish,
  'tadbirkorlik_hamkor_nizosi' => l.urgentDirectionsTadbirkorlikHamkorNizosi,
  'tadbirkorlik_qarz_undirish' => l.urgentDirectionsTadbirkorlikQarzUndirish,
  'tadbirkorlik_tekshiruv_bosim' => l.urgentDirectionsTadbirkorlikTekshiruvBosim,
  'tadbirkorlik_bankrotlik' => l.urgentDirectionsTadbirkorlikBankrotlik,
  'tadbirkorlik_litsenziya_ruxsat' => l.urgentDirectionsTadbirkorlikLitsenziyaRuxsat,
  'tadbirkorlik_davlat_xaridlari' => l.urgentDirectionsTadbirkorlikDavlatXaridlari,
  'tadbirkorlik_ta_sischilar' => l.urgentDirectionsTadbirkorlikTaSischilar,
  'tadbirkorlik_intellektual_mulk' => l.urgentDirectionsTadbirkorlikIntellektualMulk,
  'tadbirkorlik_investitsiya_xorijiy' => l.urgentDirectionsTadbirkorlikInvestitsiyaXorijiy,
  'soliq_bojxona_soliq_tekshiruvi' => l.urgentDirectionsSoliqBojxonaSoliqTekshiruvi,
  'soliq_bojxona_soliq_qarori_shikoyat' => l.urgentDirectionsSoliqBojxonaSoliqQaroriShikoyat,
  'soliq_bojxona_soliq_qarzi_jarima' => l.urgentDirectionsSoliqBojxonaSoliqQarziJarima,
  'soliq_bojxona_hisob_raqam_bloklash' => l.urgentDirectionsSoliqBojxonaHisobRaqamBloklash,
  'soliq_bojxona_qqs_qaytarish' => l.urgentDirectionsSoliqBojxonaQqsQaytarish,
  'soliq_bojxona_jismoniy_deklaratsiya' => l.urgentDirectionsSoliqBojxonaJismoniyDeklaratsiya,
  'soliq_bojxona_imtiyoz_rejim' => l.urgentDirectionsSoliqBojxonaImtiyozRejim,
  'soliq_bojxona_bojxona_rasmiylashtirish' => l.urgentDirectionsSoliqBojxonaBojxonaRasmiylashtirish,
  'soliq_bojxona_bojxona_tovar_musodara' => l.urgentDirectionsSoliqBojxonaBojxonaTovarMusodara,
  'soliq_bojxona_soliq_jinoyati' => l.urgentDirectionsSoliqBojxonaSoliqJinoyati,
  'kochmas_mulk_oldi_sotdi' => l.urgentDirectionsKochmasMulkOldiSotdi,
  'kochmas_mulk_huquq_royxat' => l.urgentDirectionsKochmasMulkHuquqRoyxat,
  'kochmas_mulk_yer_nizosi' => l.urgentDirectionsKochmasMulkYerNizosi,
  'kochmas_mulk_buzish_kompensatsiya' => l.urgentDirectionsKochmasMulkBuzishKompensatsiya,
  'kochmas_mulk_ijara' => l.urgentDirectionsKochmasMulkIjara,
  'kochmas_mulk_ulushli_qurilish' => l.urgentDirectionsKochmasMulkUlushliQurilish,
  'kochmas_mulk_ipoteka' => l.urgentDirectionsKochmasMulkIpoteka,
  'kochmas_mulk_uydan_chiqarish' => l.urgentDirectionsKochmasMulkUydanChiqarish,
  'kochmas_mulk_ozboshimcha_qurilish' => l.urgentDirectionsKochmasMulkOzboshimchaQurilish,
  'kochmas_mulk_kopkvartirali_qoshni' => l.urgentDirectionsKochmasMulkKopkvartiraliQoshni,
  _ => null,
};

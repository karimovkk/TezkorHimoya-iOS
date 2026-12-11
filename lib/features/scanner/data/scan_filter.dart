/// Sahifa filtri (CamScanner'dagidek, 2026-11-24; 2026-12-02 — CamScanner tartibi va to'plami): rasmning o'zi
/// o'zgarmaydi — filtr har safar asl skandan qayta hisoblanadi, shuning uchun istalgan paytda boshqasiga yoki
/// «Asl» ga qaytish mumkin. Tartib — tahrir ekranidagi kartochkalar tartibi.
///
/// - [original] — skaner bergan rasm, hech narsa qilinmaydi;
/// - [lighten] — «Ochroq»: qog'oz bir tekis oq, ranglar va yozuv tabiiy (kontrast oshirilmaydi);
/// - [auto] — «Yaxshilash» (CamScanner «Улучшить», yangi skanlarda standart): qog'oz to'liq oq, yozuv to'q va
///   keskin, ranglar jonli;
/// - [bright] — «Sehrli rang»: qog'oz oq, soya ketadi, ranglar (muhr, ko'k siyoh) eng yorqin;
/// - [eco] — «Eko» (siyoh tejash): qog'oz oq, yozuv qora emas — to'q kulrang, fon dog'lari yo'q;
/// - [gray] — kulrang, kontrasti tekislangan;
/// - [bw] — hujjat uchun oq-qora: har joyning o'z foniga qarab (moslashuvchan chegara) — soya tushgan joyda
///   ham yozuv toza.
enum ScanFilter {
  original,
  lighten,
  auto,
  bright,
  eco,
  gray,
  bw;

  /// Yangi skan sahifalari uchun.
  static const standard = ScanFilter.auto;
}

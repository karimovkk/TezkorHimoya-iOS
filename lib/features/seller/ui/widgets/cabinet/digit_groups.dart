final _groupGap = RegExp(r'(\d) (?=\d)');

/// Pul summasidagi raqam guruhlari orasidagi bo'shliq bo'linmaydigan
/// (`1 000 000` qator oxirida "1" va "000 000" ga ajralmasin); valyuta va
/// boshqa so'zlar oldidan oddiy bo'shliq qoladi. Sig'magan summa uchun
/// `FitText` shriftni kichraytiradi.
String keepDigitGroups(String text) => text.replaceAllMapped(_groupGap, (m) => '${m[1]}\u00a0');

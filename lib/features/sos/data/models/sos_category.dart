/// Shoshilinch so'rovdagi vaziyat turi (`POST /sos` `category`).
///
/// Web: `law/components/portal/desk/apps/client/SosApp.tsx` (`CATS`) — hech
/// narsa tanlanmasa `other` yuboriladi.
abstract final class SosCategory {
  static const arrest = 'arrest';
  static const police = 'police';
  static const court = 'court';
  static const search = 'search';
  static const contract = 'contract';
  static const other = 'other';

  /// Ekrandagi tartib.
  static const all = [arrest, police, court, search, contract, other];

  /// Backendga yuboriladigan qiymat: noma'lum yoki bo'sh bo'lsa — [other].
  static String orOther(String key) => all.contains(key) ? key : other;
}

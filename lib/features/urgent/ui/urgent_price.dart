import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/features/urgent/data/models/urgent_service.dart';

/// Kartadagi narx matni (faqat ko'rsatish): xizmatlarning eng arzon kanali
/// (guruh — eng kam advokatlar soni bilan). Narx o'zgarishi mumkin bo'lsa
/// "… dan", narx yo'q bo'lsa ''.
String urgentPriceLabel(AppLocalizations l, String lang, Iterable<UrgentService> items) {
  final prices = <int>{
    for (final s in items)
      for (final ch in s.channels) s.priceFor(ch, lawyerCount: s.isGroup ? s.minLawyers : 1),
  }..removeWhere((p) => p <= 0);
  if (prices.isEmpty) return '';
  final min = prices.reduce((a, b) => a < b ? a : b);
  final text = formatSom(min, lang);
  final varies = prices.length > 1 || items.any((s) => s.isGroup && s.maxLawyers > s.minLawyers);
  return varies ? l.urgentPriceFrom(text) : text;
}

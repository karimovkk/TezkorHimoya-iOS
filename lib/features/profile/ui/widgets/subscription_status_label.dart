import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';

/// Obuna holati matni (noma'lum holat — o'qiladigan ko'rinishda).
String subscriptionStatusLabel(AppLocalizations l, String status) {
  switch (status) {
    case 'active':
      return l.commonStatusActive;
    case 'pending':
      return l.commonStatusPending;
    case 'cancelled':
    case 'canceled':
      return l.commonStatusCancelled;
    case 'completed':
      return l.commonStatusCompleted;
    case 'expired':
      return l.profileStatusExpired;
  }
  final s = status.replaceAll(RegExp(r'[_.]+'), ' ').trim();
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

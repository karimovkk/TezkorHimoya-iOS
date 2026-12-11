import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

import '../live_stt_providers.dart';
import '../stt_preferences.dart';

/// Gapirib yozish tili (`PUT /me/stt-preferences`): ilovaning til tanlagichidagi nomlar va izohlar bilan. Tanlangan
/// variant darhol qaytadi (gapirib yozish shu zahoti yangi tilda davom etadi). Saqlash fonda: tanlov darhol ko'rinadi,
/// o'tmasa — avvalgisiga qaytadi va qisqa xabar.
Future<SttVariant?> showSttVariantSheet(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final prefs = ref.read(liveSttAvailableProvider);
  if (prefs == null) return null;
  // Ekrandagi til (ilova sozlamasi bilan bir xil; testlar va ko'rinishlarda ham to'g'ri).
  final current = prefs.effective(AppLanguage.fromLocale(Localizations.localeOf(context)));
  final picked = await showSelectSheet<SttVariant>(
    context,
    title: l.liveSttLanguage,
    selected: current,
    options: [
      for (final v in prefs.supported)
        SelectOption(value: v, label: v.name(l), subtitle: v.hint(l), trailing: v.badge(l)),
    ],
  );
  if (picked == null || !context.mounted) return null;
  // Foydalanuvchi tanlovi saqlanadi (standart bo'lsa — o'sha variant ham, endi u aniq tanlov).
  if (!prefs.isDefault && picked == prefs.variant) return picked;
  unawaited(
    ref.read(liveSttPrefsProvider.notifier).save(picked).catchError((Object e) {
      if (!context.mounted) return;
      e is ApiError && e.status == 0 ? showErrorSnack(context, e) : showSnack(context, l.liveSttSaveFailed);
    }),
  );
  return picked;
}

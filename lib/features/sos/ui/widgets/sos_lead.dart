import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';

/// Sahifa boshi: qisqa va'da ("Bir tugma — va navbatchi advokat siz bilan
/// bog'lanadi"). Ishonch belgilari (24/7, maxfiy, tezkor) 2026-11-19 da
/// olib tashlangan — foydalanuvchi: "keraksiz narsalarni olib tashla".
class SosLead extends StatelessWidget {
  const SosLead({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(AppLocalizations.of(context).sosLead, style: theme.textTheme.titleMedium?.copyWith(height: 1.35));
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_hotline_card.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_status_layout.dart';

/// So'rov qabul qilindi, advokat hali ulanmagan: u tez orada bog'lanadi;
/// shoshilinch bo'lsa — ishonch telefoni; "Qaytadan yuborish" formaga
/// qaytaradi.
class SosSentView extends StatelessWidget {
  const SosSentView({super.key, required this.onAgain});

  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SosStatusLayout(
      badge: const IconBadge(icon: AppIcons.duoShieldCheck, size: 88),
      title: l.sosSentTitle,
      message: l.sosSentSub,
      children: [
        const SosHotlineCard(),
        const SizedBox(height: 16),
        AppButton(kind: AppButtonKind.secondary, label: l.sosAgain, icon: AppIcons.refresh, onPressed: onAgain),
      ],
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_duty_card.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_status_layout.dart';

/// Advokat ulandi: kim ekani va maxfiy chatni ochish.
class SosConnectedView extends StatelessWidget {
  const SosConnectedView({super.key, required this.roomId, this.dutyName});

  final String roomId;
  final String? dutyName;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SosStatusLayout(
      badge: const IconBadge(icon: AppIcons.duoSealCheck, size: 88),
      title: l.sosConnectedTitle,
      children: [
        SosDutyCard(name: dutyName),
        const SizedBox(height: 16),
        AppButton(
          label: l.sosOpenChat,
          icon: AppIcons.chatFill,
          onPressed: () => context.push(Routes.clientChat(roomId)),
        ),
      ],
    );
  }
}

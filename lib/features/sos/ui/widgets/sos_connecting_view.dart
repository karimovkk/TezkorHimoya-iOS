import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_hotline_card.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_status_layout.dart';

/// So'rov ketyapti: mayoq belgisi atrofida aylanuvchi halqa, "Ulanmoqda…"
/// va pastda — kutishni istamaganlar uchun ishonch telefoni.
class SosConnectingView extends StatelessWidget {
  const SosConnectingView({super.key});

  static const _badge = 88.0;
  static const _ring = 112.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    return SosStatusLayout(
      badge: SizedBox.square(
        dimension: _ring,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                strokeWidth: 3,
                strokeCap: StrokeCap.round,
                color: cs.primary,
                backgroundColor: cs.primary.withValues(alpha: 0.12),
                semanticsLabel: l.sosConnecting,
              ),
            ),
            const IconBadge(icon: AppIcons.duoSiren, size: _badge),
          ],
        ),
      ),
      title: l.sosConnecting,
      message: l.sosConnectingSub,
      children: const [SosHotlineCard()],
    );
  }
}

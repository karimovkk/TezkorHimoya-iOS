import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_hotline_card.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_plan_hero.dart';

/// SOS daqiqalari tugagan (2026-11-21, MOBILE §2: 30 daqiqa / 30 kun; `POST
/// /sos` 402 `feature_limit_exhausted` yoki kirishdagi `sos_usage`): tarif
/// bor, shuning uchun "Tarifni sotib olish" va tarif oynasi YO'Q.
///
/// Joylashuv — qulf ko'rinishidagidek (sahifa o'rtasida brend kartasi):
/// qum soat, "Shoshilinch yordam daqiqalari tugadi", yangilanish sanasi
/// ([resetAt]; noma'lum — "har 30 kunda") va ostida ishonch telefoni. Qolgan
/// daqiqalar soni ko'rsatilmaydi (egasi qarori). `POST /sos` yuborilmaydi.
class SosLimitView extends StatelessWidget {
  const SosLimitView({super.key, this.resetAt});

  /// Daqiqalar qachon yangilanadi (backend `reset_at`).
  final DateTime? resetAt;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final at = resetAt;
    return SafeArea(
      top: false,
      child: Center(
        // Katta matnda sig'masa suriladi.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: FadeSlideIn(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SosPlanHero(
                    icon: AppIcons.duoHourglass,
                    title: l.sosLimitTitle,
                    // Sana va soat bitta bo'lak (bo'linmas bo'shliq) — katta matnda ham qator orasida uzilmaydi.
                    text: at != null
                        ? l.sosLimitResetOn(formatDateTime(at).replaceAll(' ', '\u00A0'))
                        : l.sosLimitResetEvery,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l.sosLimitHotline,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  const SosHotlineCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

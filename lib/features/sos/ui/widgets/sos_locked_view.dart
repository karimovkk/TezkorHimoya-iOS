import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_bottom_bar.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_plan_hero.dart';

/// "Shaxsiy advokat" tarifi yo'q (2026-11-18, foydalanuvchi qarori: "tarifni
/// sotib olish shart"): forma o'rnida faqat qoida — qulfli brend kartasi
/// (sahifa o'rtasida) va pastga mahkamlangan "Tarifni sotib olish".
/// 2026-11-19 da soddalashtirilgan (foydalanuvchi: "keraksiz narsalarni olib
/// tashla, muhim narsalar qolsin"): va'da, vaziyatlar ro'yxati va "Qanday
/// ishlaydi" olib tashlangan. `POST /sos` yuborilmaydi.
class SosLockedView extends StatelessWidget {
  const SosLockedView({super.key, required this.onChoose});

  /// "Tarifni sotib olish" — tariflar sahifasining "Shaxsiy advokatim" bo'limi.
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        Expanded(
          // Karta o'rtada; katta matnda sig'masa suriladi.
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: const FadeSlideIn(child: SosPlanHero()),
            ),
          ),
        ),
        SosBottomBar(
          hint: l.sosPlanChooseHint,
          child: AppButton(label: l.sosPlanBuy, icon: AppIcons.premium, onPressed: onChoose, expand: true),
        ),
      ],
    );
  }
}

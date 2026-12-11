import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

/// Hisob o'chirishga yuborildi (2026-11-28, 9-band; backend: "then show a confirmation screen"): hisobdan
/// chiqilgan, qum soat, sarlavha, backend sanasi bilan izoh ("… kuni to'liq o'chiriladi. Shu kungacha kirib, bekor
/// qilishingiz mumkin") va «Tushunarli» — xabar o'chadi, router xush kelibsiz sahifasini ochadi.
class AccountClosureDoneScreen extends ConsumerWidget {
  const AccountClosureDoneScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final at = ref.watch(sessionProvider.select((s) => s.closureAt));
    final text = at != null ? l.accountClosureDoneText(formatDate(at)) : l.accountClosureDoneTextPlain;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: IconBadge(icon: AppIcons.duoHourglass, size: 88)),
                  SizedBox(height: IconBadge.gapBelow(88)),
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: FitText(
                      l.accountClosureDoneTitle,
                      minScale: 0.7,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 28),
                  WideButton(
                    key: const ValueKey('closure-done-ok'),
                    label: l.accountClosureDoneButton,
                    onPressed: () => ref.read(sessionProvider.notifier).consumeNotice(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

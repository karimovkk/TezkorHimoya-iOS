import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/menu_tile.dart';
import 'package:tezkor_himoya_app/features/home/logic/home_providers.dart';

/// Referal kartasi: do'stni taklif qilish va qo'shilganlar soni
/// (`GET /referrals/me`). Bosilganda referal sahifasi ochiladi; son
/// yuklanmasa karta sonsiz ko'rsatiladi.
///
/// Yopilishi mumkin (`Prefs.homeGiftClosed`): yopilgach o'rnida ixcham qator
/// qoladi.
class ReferralCard extends ConsumerStatefulWidget {
  const ReferralCard({super.key});

  @override
  ConsumerState<ReferralCard> createState() => _ReferralCardState();
}

class _ReferralCardState extends ConsumerState<ReferralCard> {
  late bool _closed = ref.read(prefsProvider).homeGiftClosed;

  void _close() {
    setState(() => _closed = true);
    unawaited(ref.read(prefsProvider).setHomeGiftClosed(true));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (_closed) {
      return MenuGroup(
        children: [
          MenuTile(icon: AppIcons.gift, title: l.homeReferralTitle, onTap: () => context.push(Routes.referrals)),
        ],
      );
    }
    final referral = ref.watch(homeReferralProvider).value;
    return AppCard(
      onTap: () => context.push(Routes.referrals),
      padding: const EdgeInsets.fromLTRB(16, 16, 6, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fonsiz, bir rangli belgi (foydalanuvchi talabi, 2026-11-16).
          const IconTile(icon: AppIcons.gift, size: 52),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.homeReferralTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(l.homeReferralText, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                if (referral != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // Bitta brend ko'ki (foydalanuvchi talabi: rang-barang bo'lmasin).
                      Icon(AppIcons.people, size: 16, color: cs.primary),
                      const SizedBox(width: 6),
                      // Uzun tarjima yoki katta matnda qatordan chiqib ketmasin.
                      Flexible(
                        child: Text(
                          l.homeReferralJoined(referral.joined),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(color: cs.primary),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: l.commonClose,
            icon: Icon(AppIcons.close, size: 18, color: cs.onSurfaceVariant),
            onPressed: _close,
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/phone_format.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/app_switch.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/family_member.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/avatar_view.dart';

/// Oila a'zosi kartasi: avatar, ism, yashirilgan telefon va aloqadorlik,
/// o'chirish; pastda — tarifdan foydalanish ruxsati (kalit).
class FamilyMemberTile extends StatelessWidget {
  const FamilyMemberTile({
    super.key,
    required this.member,
    required this.busy,
    required this.onShare,
    required this.onRemove,
  });

  final FamilyMember member;
  final bool busy;
  final ValueChanged<bool>? onShare;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final m = member;
    // Boshqa odamning raqami — yashirilgan ko'rinishda.
    final details = [maskUzPhone(m.phone), m.relation].where((x) => x.isNotEmpty).join(' · ');
    // Bitta brend ko'ki (foydalanuvchi talabi: statuslar rang-barang bo'lmasin).
    final shareColor = m.sharedAccess ? cs.primary : cs.onSurfaceVariant;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 6, 12),
            child: Row(
              children: [
                AvatarView(url: '', name: m.name, radius: 23),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.name.isEmpty ? '—' : m.name, style: theme.textTheme.titleSmall),
                      if (details.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(details, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l.commonDelete,
                  onPressed: onRemove,
                  icon: Icon(AppIcons.delete, size: 20, color: onRemove == null ? null : cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, indent: 16, endIndent: 16, color: cs.outlineVariant.withValues(alpha: 0.6)),
          InkWell(
            onTap: onShare == null ? null : () => onShare!(!m.sharedAccess),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
              child: Row(
                children: [
                  Icon(AppIcons.premium, size: 18, color: shareColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      m.sharedAccess ? l.profileFamilyShared : l.profileFamilyShare,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: m.sharedAccess ? cs.onSurface : cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (busy)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  else
                    AppSwitch(value: m.sharedAccess, shrinkWrap: true, onChanged: onShare),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

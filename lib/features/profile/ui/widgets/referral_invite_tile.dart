import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/utils/phone_format.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/status_chip.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/referral_invite.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/avatar_view.dart';

/// Taklif qilingan do'st qatori (karta ichida): avatar, ism, yashirilgan
/// telefon, sana va bonus, o'ngda holat. Telefon — boshqa odamniki.
class ReferralInviteTile extends StatelessWidget {
  const ReferralInviteTile({super.key, required this.invite, this.oneTone = false});

  final ReferralInvite invite;

  /// Faqat ko'k va kulrang (advokat/yurist: yashil holat yo'q).
  final bool oneTone;

  static String statusLabel(AppLocalizations l, String status) => switch (status) {
    'invited' => l.profileReferralsStatusInvited,
    'joined' => l.profileReferralsStatusJoined,
    'rewarded' => l.profileReferralsStatusRewarded,
    _ => status.replaceAll(RegExp(r'[_.]+'), ' '),
  };

  static AppTone statusTone(String status, {bool oneTone = false}) => switch (status) {
    'rewarded' => oneTone ? AppTone.info : AppTone.success,
    'joined' => AppTone.info,
    _ => AppTone.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final it = invite;
    final phone = maskUzPhone(it.phone);
    final title = it.name.isNotEmpty ? it.name : (phone.isNotEmpty ? phone : '—');
    // Telefon, sana va bonus — alohida bo'laklar (sig'masa keyingi qatorga; yolg'iz "·" yo'q).
    final details = [
      if (it.name.isNotEmpty) phone,
      formatDate(it.joinedAt),
      if (it.reward > 0)
        '+${formatSom(it.reward, lang)}'.replaceAllMapped(RegExp(r'(\d) (?=\d)'), (m) => '${m[1]}\u00A0'),
    ].where((x) => x.isNotEmpty).toList();
    final chip = StatusChip(
      label: statusLabel(l, it.status),
      tone: statusTone(it.status, oneTone: oneTone),
      wrap: true,
    );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        if (details.isNotEmpty) ...[
          const SizedBox(height: 2),
          Wrap(
            spacing: 10,
            runSpacing: 2,
            children: [
              for (final d in details)
                Text(d, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (it.name.isNotEmpty)
            AvatarView(url: '', name: it.name, radius: 20)
          else
            IconTile(icon: AppIcons.personAdd, size: 40, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            // Holat nom yoniga sig'masa (tor ekran, katta matn) — nom ostida; hech narsa "…" bilan kesilmaydi.
            child: LayoutBuilder(
              builder: (context, box) {
                final painter = TextPainter(
                  text: TextSpan(text: title, style: theme.textTheme.titleSmall),
                  textDirection: Directionality.of(context),
                  textScaler: MediaQuery.textScalerOf(context),
                  maxLines: 1,
                )..layout();
                final titleWidth = painter.width;
                painter.dispose();
                final chipWidth = StatusChip.widthOf(context, statusLabel(l, it.status));
                if (titleWidth + 8 + chipWidth <= box.maxWidth) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: texts),
                      const SizedBox(width: 8),
                      chip,
                    ],
                  );
                }
                // Kapsula o'zi ham sig'masa (juda tor joy) — holat oddiy matn (shrift kichrayadi).
                final status = chipWidth <= box.maxWidth
                    ? chip
                    : FitText(
                        statusLabel(l, it.status),
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: statusTone(it.status, oneTone: oneTone).colors(theme.colorScheme).$2,
                          fontWeight: FontWeight.w700,
                        ),
                      );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [texts, const SizedBox(height: 6), status],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

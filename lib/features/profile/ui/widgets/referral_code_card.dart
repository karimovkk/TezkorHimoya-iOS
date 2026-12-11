import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/security/app_lock_trip.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/duo_icon.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/referral_info.dart';
import 'package:tezkor_himoya_app/features/profile/logic/referral_controller.dart';

/// Taklif kartasi (ko'k gradient): sarlavha, taklif kodi (nusxa olish),
/// havola (nusxa olish) va "Ulashish". Ulashish — tizimning ulashish oynasi
/// (web `navigator.share`); u ochilmasa, taklif matni va havola nusxalanadi.
class ReferralCodeCard extends StatelessWidget {
  const ReferralCodeCard({super.key, required this.info, this.title, this.subtitle, this.shareText});

  final ReferralInfo info;

  /// Sarlavha, izoh va ulashish matni (berilmasa — mijoz matnlari; advokat/
  /// yurist uchun — hamkasblarni taklif qilish matnlari).
  final String? title;
  final String? subtitle;
  final String? shareText;

  Future<void> _copy(BuildContext context, String text, String done) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showSnack(context, done);
  }

  /// [anchor] — tugmaning konteksti (iPad'da oyna shu tugmadan ochiladi).
  Future<void> _share(BuildContext anchor, String link) async {
    final l = AppLocalizations.of(anchor);
    final text = '${shareText ?? l.profileReferralsShareText} $link';
    final box = anchor.findRenderObject();
    final origin = box is RenderBox && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
    if (AppLockTrip.blocking) return;
    AppLockTrip.expectReturn();
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, subject: l.commonAppName, title: l.commonAppName, sharePositionOrigin: origin),
      );
    } catch (_) {
      if (anchor.mounted) await _copy(anchor, text, l.profileReferralsShareCopied);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final on = cs.onPrimary;
    final code = info.code;
    final link = referralShareLink(info);
    final roomy = MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(10) <= 13;
    const radius = BorderRadius.all(Radius.circular(24));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.heroGradient(cs),
        ),
        boxShadow: [BoxShadow(color: cs.primary.withValues(alpha: 0.26), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Uzun so'z ("Hamkasblaringizni") tor ekran va katta matnda bo'linmasin — shrift kichrayadi.
                      FitText(
                        title ?? l.profileReferralsBanner,
                        minScale: 0.4,
                        style: theme.textTheme.titleLarge!.copyWith(color: on, height: 1.2),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle ?? l.profileReferralsSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(color: on.withValues(alpha: 0.86), height: 1.4),
                      ),
                    ],
                  ),
                ),
                // Tor ekran yoki katta matnda sovg'a belgisi yo'q — sarlavhaga joy.
                if (roomy) ...[
                  const SizedBox(width: 12),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: on.withValues(alpha: 0.18)),
                    child: Center(child: DuoIcon(AppIcons.duoGift, size: 30, color: on, layerOpacity: 0.4)),
                  ),
                ],
              ],
            ),
            if (code.isNotEmpty || link.isNotEmpty) ...[
              const SizedBox(height: 16),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: on.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: on.withValues(alpha: 0.22)),
                ),
                child: Column(
                  children: [
                    if (code.isNotEmpty)
                      _CopyRow(
                        label: l.profileReferralsCode,
                        value: code,
                        big: true,
                        tooltip: l.commonCopy,
                        icon: AppIcons.copy,
                        onCopy: () => _copy(context, code, l.commonCopied),
                      ),
                    if (code.isNotEmpty && link.isNotEmpty)
                      Divider(height: 1, thickness: 1, color: on.withValues(alpha: 0.18)),
                    if (link.isNotEmpty)
                      _CopyRow(
                        label: l.profileReferralsLink,
                        value: link,
                        tooltip: l.commonCopy,
                        icon: AppIcons.link,
                        onCopy: () => _copy(context, link, l.commonCopied),
                      ),
                  ],
                ),
              ),
            ],
            if (link.isNotEmpty) ...[
              const SizedBox(height: 14),
              Builder(
                builder: (anchor) => FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: on, foregroundColor: cs.primary),
                  onPressed: () => _share(anchor, link),
                  icon: const Icon(AppIcons.share, size: 20),
                  label: Text(l.profileReferralsShare),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kod yoki havola qatori: kichik yorliq, qiymat va nusxa olish tugmasi.
class _CopyRow extends StatelessWidget {
  const _CopyRow({
    required this.label,
    required this.value,
    required this.tooltip,
    required this.icon,
    required this.onCopy,
    this.big = false,
  });

  final String label;
  final String value;
  final String tooltip;
  final IconData icon;
  final VoidCallback onCopy;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final on = theme.colorScheme.onPrimary;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onCopy,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelSmall?.copyWith(color: on.withValues(alpha: 0.75))),
                  const SizedBox(height: 2),
                  // Kod va havola bitta bo'lak: "…" bilan kesilmaydi va bo'linmaydi — sig'masa shrift kichrayadi.
                  FitText(
                    value,
                    minScale: 0.35,
                    style: big
                        ? theme.textTheme.titleLarge!.copyWith(color: on, letterSpacing: 2)
                        : theme.textTheme.bodySmall!.copyWith(color: on),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: tooltip,
              onPressed: onCopy,
              icon: Icon(icon, size: 20, color: on),
            ),
          ],
        ),
      ),
    );
  }
}

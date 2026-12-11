import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/motion_size.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/activity_entry.dart';
import 'package:tezkor_himoya_app/features/profile/logic/account_log_controller.dart';

/// Hodisa nomi ilova tilida: ma'lum turlar — tarjima, bo'lmasa nomning
/// o'zi (`new_ip_login` → "New ip login"; web `label`).
String activityLabel(AppLocalizations l, String action) {
  final known = switch (action) {
    'login' => l.profileLogLogin,
    'logout' => l.profileLogLogout,
    'payment' => l.profileLogPayment,
    'subscription' => l.profileLogSubscription,
    'gift' => l.profileLogGift,
    'document' => l.profileLogDocument,
    'chat' => l.profileLogChat,
    'suspicious_login' => l.profileLogSuspiciousLogin,
    'password_changed' => l.profileLogPasswordChanged,
    'two_factor_enabled' => l.profileLogTwoFactorEnabled,
    'two_factor_disabled' => l.profileLogTwoFactorDisabled,
    'new_device_login' => l.profileLogNewDeviceLogin,
    'new_ip_login' => l.profileLogNewIpLogin,
    'failed_login' || 'login_failed' => l.profileLogFailedLogin,
    'otp_failed' => l.profileLogOtpFailed,
    'session_revoked' => l.profileLogSessionRevoked,
    'password_reset' => l.profileLogPasswordReset,
    'telegram_linked' => l.profileLogTelegramLinked,
    'otp_delivery_changed' => l.profileLogOtpDeliveryChanged,
    _ => null,
  };
  if (known != null) return known;
  final raw = action.replaceAll(RegExp(r'[_.]+'), ' ').trim();
  if (raw.isEmpty) return '—';
  return raw[0].toUpperCase() + raw.substring(1);
}

/// Ekrandagi sarlavha: o'zbekcha interfeysda backendning o'z sarlavhasi (`title_uz`, bo'lmasa `title` —
/// tanlangan yozuvda); boshqa tillarda — ma'lum turning tarjimasi, bo'lmasa backend sarlavhasi, u ham
/// bo'lmasa [activityLabel] (xom nom).
String activityTitle(AppLocalizations l, ActivityEntry a) {
  final uz = localeOfName(l.localeName).languageCode == 'uz';
  final server = a.titleUz.isNotEmpty ? a.titleUz : a.title;
  if (uz && server.isNotEmpty) return serverTextIn(l, server);
  if (_knownActions.contains(a.action) || server.isEmpty) return activityLabel(l, a.action);
  return server;
}

const _knownActions = {
  'login', 'logout', 'payment', 'subscription', 'gift', 'document', 'chat', 'suspicious_login', //
  'password_changed', 'two_factor_enabled', 'two_factor_disabled', 'new_device_login', 'new_ip_login', //
  'failed_login', 'login_failed', 'otp_failed', 'session_revoked', 'password_reset', 'telegram_linked', //
  'otp_delivery_changed',
};

/// Kirish usuli (`authentication_method`) ilova tilida; noma'lumi — ko'rsatilmaydi.
String activityMethod(AppLocalizations l, String method) => switch (method.trim().toLowerCase()) {
  'password' => l.profileLogMethodPassword,
  'otp' || 'sms' || 'code' => l.profileLogMethodCode,
  'two_factor' || '2fa' || 'totp' || 'authenticator' => l.profileLogMethodTwoFactor,
  'telegram' || 'telegram_gateway' || 'telegram_bot' => l.profileLogMethodTelegram,
  _ => '',
};

/// Izoh: o'zbekcha interfeysda `description_uz` (bo'lmasa `detail`), boshqa
/// tillarda — `detail` (backend matni o'zbekcha keladi, o'girilmaydi).
String activityDetail(AppLocalizations l, ActivityEntry a) {
  final uz = localeOfName(l.localeName).languageCode == 'uz';
  final text = uz && a.descriptionUz.isNotEmpty ? a.descriptionUz : a.detail;
  return uz ? serverTextIn(l, text) : text;
}

/// Guruh belgisi (web `GROUP_ICON`).
IconData activityGroupIcon(ActivityGroup g) => switch (g) {
  ActivityGroup.auth => AppIcons.lock,
  ActivityGroup.orders => AppIcons.card,
  ActivityGroup.documents => AppIcons.document,
  ActivityGroup.profile => AppIcons.person,
  _ => AppIcons.history,
};

/// Jurnal qatori: fonsiz belgi, nom, izoh, ostida sana, bo'lim, qurilma, kirish usuli va IP (bo'laklar
/// alohida — sig'masa keyingi qatorga o'tadi, "·" yolg'iz qolmaydi). Muvaffaqiyatsiz kirish — qizil belgi
/// va nom. O'zgargan maydonlar (2026-12-01 MD §4) — "O'zgarishlar · N" bosilsa ochiladi: har biri
/// "Avval" va "Keyin" oddiy matnda. IP va qurilma — foydalanuvchining o'z yozuvi.
class ActivityEntryTile extends StatefulWidget {
  const ActivityEntryTile({super.key, required this.entry, this.icon});

  final ActivityEntry entry;

  /// Belgi (standart — guruh belgisi).
  final IconData? icon;

  @override
  State<ActivityEntryTile> createState() => _ActivityEntryTileState();
}

class _ActivityEntryTileState extends State<ActivityEntryTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final entry = widget.entry;
    final detail = activityDetail(l, entry);
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    // Sana va soat — bitta bo'lak; juda tor joyda (320 pt × ×2) vergul keyin bo'linadi, so'z o'rtasidan emas.
    final when = formatDateTime(entry.createdAt);
    final method = activityMethod(l, entry.authMethod);
    final meta = [
      if (when.isNotEmpty) when,
      if (entry.section.isNotEmpty) serverTextIn(l, entry.section),
      if (entry.device.isNotEmpty) entry.device,
      if (method.isNotEmpty) method,
      if (entry.ip.isNotEmpty) 'IP\u00A0${entry.ip}',
    ];
    final failed = entry.failed;
    final changes = entry.changes;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(
            // Muvaffaqiyatsiz — qizil, ogohlantirish (2026-12-03 MD §2, masalan shubhali urinish) — ko'k undov belgisi.
            icon: failed || entry.warning
                ? AppIcons.warning
                : (widget.icon ?? activityGroupIcon(activityGroupOf(entry.action))),
            size: 36,
            color: failed ? cs.error : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activityTitle(l, entry),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: failed ? cs.error : null,
                  ),
                ),
                if (detail.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(detail, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurface, height: 1.35)),
                ],
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(spacing: 12, runSpacing: 2, children: [for (final m in meta) Text(m, style: muted)]),
                ],
                if (changes.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  TextButton.icon(
                    key: ValueKey('activity-changes-${entry.id}'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 40),
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.padded,
                      alignment: AlignmentDirectional.centerStart,
                    ),
                    onPressed: () => setState(() => _open = !_open),
                    icon: Icon(_open ? AppIcons.collapseUp : AppIcons.expand, size: 18),
                    label: Text(l.profileLogChanges(changes.length)),
                  ),
                  MotionSize(
                    child: _open
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [for (final c in changes) _ChangeRow(change: c)],
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bitta o'zgarish: maydon nomi, "Avval" va "Keyin" (oddiy matn).
class _ChangeRow extends StatelessWidget {
  const _ChangeRow({required this.change});

  final ActivityChange change;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    String text(Object? v) =>
        ActivityChange.plain(v, empty: l.profileLogEmptyValue, yes: l.profileLogYes, no: l.profileLogNo);
    final label = change.label.isNotEmpty ? serverTextIn(l, change.label) : change.field;
    final small = theme.textTheme.bodySmall?.copyWith(height: 1.35);
    final muted = small?.copyWith(color: cs.onSurfaceVariant);
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${l.profileLogBefore}: ', style: muted),
                TextSpan(text: text(change.before), style: small),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${l.profileLogAfter}: ', style: muted),
                TextSpan(
                  text: text(change.after),
                  style: small?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

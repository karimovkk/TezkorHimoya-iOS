import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/status_chip.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/user_device.dart';

/// Bitta qurilma qatori (karta ichida): tur belgisi, nom, "Telefon · iOS 18.1 · Ilova 2.4.0", oxirgi faollik va
/// "Shu qurilma" (ko'k). Bosilsa — qurilma amallari ([onTap]). IP ko'rsatilmaydi (2026-12-03 MD §1.2).
class DeviceTile extends StatelessWidget {
  const DeviceTile({super.key, required this.device, required this.busy, required this.onTap});

  final UserDevice device;
  final bool busy;
  final VoidCallback? onTap;

  static IconData iconFor(String type) => switch (type) {
    'phone' => AppIcons.smartphone,
    'tablet' => AppIcons.tablet,
    'desktop' => AppIcons.computer,
    _ => AppIcons.devices,
  };

  /// Backend matnlari (`device_type_label`, `last_activity_label`) faqat o'zbekcha keladi — ru/en ilovada o'zimiznikini
  /// beramiz (2026-12-04).
  static bool _uz(AppLocalizations l) => l.localeName.toLowerCase().startsWith('uz');

  /// Tur nomi: ma'lum tur — ilova tilida, noma'lumi — backend matni (faqat o'zbekcha ilovada, ilova yozuvida).
  static String typeOf(AppLocalizations l, UserDevice d) => switch (d.type) {
    'phone' => l.devicesTypePhone,
    'tablet' => l.devicesTypeTablet,
    'desktop' => l.devicesTypeDesktop,
    _ => _uz(l) ? serverTextIn(l, d.typeLabel) : '',
  };

  /// Bo'laklar: "Telefon", "iOS 18.1", "Ilova 2.4.0" (bo'shlari tashlanadi).
  static List<String> detailPartsOf(AppLocalizations l, UserDevice d) => [
    typeOf(l, d),
    d.os,
    if (d.appVersion.isNotEmpty) l.devicesAppVersion(d.appVersion),
  ].where((s) => s.isNotEmpty).toList();

  /// "Telefon · iOS 18.1 · Ilova 2.4.0".
  static String detailsOf(AppLocalizations l, UserDevice d) => detailPartsOf(l, d).join(' · ');

  /// O'zbekchada — backend matni ("Hozir faol", "2 soat oldin"). Boshqa tilda yoki matn bo'lmasa: oxirgi 5 daqiqada —
  /// "Hozir faol", aks holda sana. [now] — testlar uchun.
  static String lastSeenOf(AppLocalizations l, UserDevice d, {DateTime? now}) {
    if (_uz(l) && d.lastActivityLabel.isNotEmpty) return serverTextIn(l, d.lastActivityLabel);
    final seen = d.lastSeenAt;
    if (seen == null) return '';
    if ((now ?? DateTime.now()).difference(seen).inMinutes < 5) return l.devicesActiveNow;
    return l.profileSessionLastActive(formatDateTime(seen));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final d = device;
    final title = d.name.isNotEmpty ? d.name : l.profileSessionDevice;
    final details = detailsOf(l, d);
    final seen = lastSeenOf(l, d);
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconTile(icon: iconFor(d.type), size: 42),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      if (details.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        _Details(parts: detailPartsOf(l, d), style: muted),
                      ],
                      if (seen.isNotEmpty) ...[const SizedBox(height: 2), Text(seen, style: muted)],
                      if (d.current) ...[
                        const SizedBox(height: 8),
                        // Bir qatorda; sig'masa (tor ekran, katta matn) kichrayadi — so'z bo'linmaydi.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: StatusChip(
                            label: l.profileSessionThisDevice,
                            tone: AppTone.info,
                            icon: AppIcons.check,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  width: 28,
                  height: 42,
                  child: Center(
                    child: busy
                        ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Meta qatori: bitta qatorga sig'sa — "Telefon · iOS 18.1 · Ilova 2.4.0"; sig'masa (tor ekran, katta matn) — har
/// bo'lak o'z qatorida, bo'lak ichida bo'linmas bo'shliq ("iOS 18.1" bo'linmaydi), qator oxirida yolg'iz «·» qolmaydi.
/// Bo'lakning o'zi ham sig'masa — u oddiy so'zlardek o'raladi (so'z o'rtasidan bo'linmaydi).
class _Details extends StatelessWidget {
  const _Details({required this.parts, required this.style});

  final List<String> parts;
  final TextStyle? style;

  double _width(BuildContext context, String text) {
    final p = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = p.width;
    p.dispose();
    return w;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final line = parts.join(' · ');
      if (_width(context, line) <= c.maxWidth) return Text(line, style: style);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final part in parts)
            Text(_width(context, part) <= c.maxWidth ? part.replaceAll(' ', '\u00A0') : part, style: style),
        ],
      );
    },
  );
}

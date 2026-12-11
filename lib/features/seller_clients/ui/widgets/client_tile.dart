import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/client_avatar.dart';
import 'package:tezkor_himoya_app/core/widgets/line_fit_text.dart';

import 'package:tezkor_himoya_app/features/seller_clients/data/models/seller_client.dart';
import 'package:tezkor_himoya_app/features/seller_clients/ui/widgets/client_labels.dart';

/// Mijozlar ro'yxatidagi qator — Telegram chatlar ro'yxatidek (2026-12-02, egasi namunasi
/// `design/references/2026-12-02/7.png`): chapda katta standart avatar ([ClientAvatar] — ko'k doirada oq odam,
/// namuna `8.png`), o'ngida qalin ism (ziddiyat bo'lsa — ism yonida qalqoncha, Telegram'dagi belgi kabi) va
/// o'ng chetda so'nggi faollik ("21-noy"); ostida kulrang "N ta ish · N ta buyurtma" va o'ngda faol ishlar soni —
/// ko'k yumaloq nishonda (Telegram'dagi o'qilmaganlar soni o'rnida); oxirgi qatorda telefon (doim yashirilgan;
/// ochilmagan bo'lsa — qulf va sababi). Ajratuvchi chiziq matn boshidan boshlanadi (avatar ostida chiziq yo'q).
/// Plitka va rangli chip yo'q; hech narsa "…" bilan kesilmaydi.
class ClientTile extends StatelessWidget {
  const ClientTile({super.key, required this.client, required this.onTap, this.divider = true});

  final SellerClient client;
  final VoidCallback onTap;

  /// Pastdagi ingichka chiziq (ro'yxatdagi oxirgi qatorda — yo'q).
  final bool divider;

  static const avatar = 56.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final c = client;
    final name = c.name.isEmpty ? l.sellerClientsNoName : c.name;
    final counts = ClientLabels.join([
      if (c.casesCount > 0) l.sellerClientsCases(c.casesCount),
      if (c.ordersCount > 0) l.sellerClientsOrders(c.ordersCount),
      if (c.manual) l.sellerClientsManualTag,
    ]);
    final platform = !c.manual && c.ordersCount > 0;
    final phone = ClientLabels.phoneLine(l, phone: c.phone, gate: c.gate, platform: platform);
    final locked = ClientLabels.phoneLocked(phone: c.phone, gate: c.gate, platform: platform);
    final date = formatDate(c.lastActiveAt);
    final muted = theme.textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant, height: 1.3);
    final active = c.active ? c.activeCaseIds.length : 0;
    final semantics = [
      name,
      counts,
      if (phone.isNotEmpty) phone,
      if (date.isNotEmpty) l.sellerClientsLastActive(date),
      if (c.active) l.sellerClientsActive(active),
    ].join(', ');
    final short = ClientLabels.dayShort(c.lastActiveAt, Localizations.localeOf(context).toString());
    final nameStyle = theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w600, height: 1.25);
    // Ism (sig'masa shrift biroz kichrayadi, so'z bo'linmaydi).
    final title = LineFitText(name, maxLines: 2, style: nameStyle);
    return Semantics(
      button: true,
      label: semantics,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: ClientAvatar(size: avatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(minHeight: avatar + 20),
                  padding: const EdgeInsetsDirectional.fromSTEB(0, 11, 16, 11),
                  decoration: BoxDecoration(
                    border: divider
                        ? Border(bottom: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.8), width: 0.6))
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: title),
                          if (short.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                short,
                                style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (counts.isNotEmpty || active > 0) ...[
                        const SizedBox(height: 3),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                counts,
                                style: muted.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                              ),
                            ),
                            if (active > 0) ...[const SizedBox(width: 8), _ActiveBadge(count: active)],
                          ],
                        ),
                      ],
                      if (phone.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        _PhoneLine(text: phone, locked: locked, style: muted),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Faol ishlar soni — ko'k yumaloq nishon (Telegram'dagi o'qilmaganlar soni kabi), raqamlar teng enli.
class _ActiveBadge extends StatelessWidget {
  const _ActiveBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return Container(
      key: const ValueKey('client-tile-active'),
      constraints: const BoxConstraints(minWidth: 22),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: dark ? AppColors.brandBlue : cs.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        textAlign: TextAlign.center,
        style: theme.textTheme.labelMedium!.copyWith(
          color: cs.onPrimary,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
          height: 1.25,
        ),
      ),
    );
  }
}

/// Telefon qatori: raqam (teng enli raqamlar) yoki qulf va sabab.
class _PhoneLine extends StatelessWidget {
  const _PhoneLine({required this.text, required this.locked, required this.style});

  final String text;
  final bool locked;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    if (!locked) return Text(text, style: style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(AppIcons.lock, size: 14, color: style.color),
        ),
        const SizedBox(width: 4),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

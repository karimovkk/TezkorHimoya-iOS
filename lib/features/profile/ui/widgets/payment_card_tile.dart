import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';

import 'package:tezkor_himoya_app/features/profile/data/models/payment_method.dart';

/// "UZCARD · •••• 1234" ko'rinishidagi karta nomi.
String paymentCardLabel(AppLocalizations l, PaymentMethod c) =>
    '${c.brand.isEmpty ? l.profileCardFallback : c.brand.toUpperCase()} · •••• ${c.last4}';

/// Saqlangan karta — kichik "bank kartasi" ko'rinishida: tur, oxirgi 4
/// raqam, muddat va "Asosiy" belgisi. Asosiy karta — brend ko'k gradienti,
/// qolganlari — to'q kulrang. Faqat metama'lumot (to'lov vositasi emas).
class PaymentCardTile extends StatelessWidget {
  const PaymentCardTile({super.key, required this.card, required this.busy, required this.onRemove});

  final PaymentMethod card;
  final bool busy;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final c = card;
    final on = cs.onPrimary;
    // Asosiy bo'lmagan karta: yorug' temada to'q, qorong'ida biroz ochroq.
    final ink = dark ? cs.surfaceContainerHighest : cs.inverseSurface;
    final colors = c.isDefault ? AppColors.heroGradient(cs) : [Color.lerp(ink, cs.primary, 0.28)!, ink];
    final shadow = c.isDefault
        ? cs.primary.withValues(alpha: dark ? 0.14 : 0.26)
        : cs.shadow.withValues(alpha: dark ? 0 : 0.14);
    const radius = BorderRadius.all(Radius.circular(20));
    return Container(
      height: 138,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        boxShadow: [BoxShadow(color: shadow, blurRadius: 18, offset: const Offset(0, 8))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Bezak: o'ng tepada ikki shaffof doira.
          Positioned(right: -36, top: -48, child: _Ring(size: 150, color: on.withValues(alpha: 0.08))),
          Positioned(right: 40, top: -70, child: _Ring(size: 130, color: on.withValues(alpha: 0.06))),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 6, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.brand.isEmpty ? l.profileCardFallback : c.brand.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: on,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                    if (c.isDefault)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: on.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          child: Text(
                            l.profileCardDefault,
                            style: theme.textTheme.labelMedium?.copyWith(color: on, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    if (busy)
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: on),
                        ),
                      )
                    else
                      IconButton(
                        tooltip: l.commonDelete,
                        onPressed: onRemove,
                        icon: Icon(AppIcons.delete, size: 20, color: on.withValues(alpha: 0.85)),
                      ),
                  ],
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        '•••• ${c.last4}',
                        style: theme.textTheme.titleLarge?.copyWith(color: on, letterSpacing: 2),
                      ),
                    ),
                    if (c.expires.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              l.profileCardExpires,
                              style: theme.textTheme.labelSmall?.copyWith(color: on.withValues(alpha: 0.7)),
                            ),
                            Text(c.expires, style: theme.textTheme.titleSmall?.copyWith(color: on)),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bezak uchun shaffof doira.
class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

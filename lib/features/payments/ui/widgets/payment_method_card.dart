import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/features/payments/logic/checkout_provider.dart';

/// To'lov usuli (2026-11-21 dan faqat Click va ATMOS — MOBILE §1.1;
/// `GET /payments/providers` dagi yoqilganlari):
/// - ikkalasi yoqilgan — tanlov: xizmat xaridi sahifasidagi provayder
///   kartalari uslubida (fonsiz belgi, tanlangani ko'k chegara va belgi;
///   egasi qarori 1);
/// - bittasi — ma'lumot qatori;
/// - ro'yxat o'qilmoqda — skelet;
/// - o'qib bo'lmadi yoki yoqilgani yo'q — "Click" (provayder yuborilmaydi,
///   backend o'zi tanlaydi: Click, u o'chiq bo'lsa ATMOS).
///
/// [selected] — foydalanuvchi tanlagani (null — ro'yxatdagi birinchisi);
/// [onSelect] — tanlov ([enabled] false bo'lsa — yopiq, masalan to'lov ketayotganda).
class PaymentMethodCard extends ConsumerWidget {
  const PaymentMethodCard({super.key, this.selected, this.onSelect, this.enabled = true});

  final String? selected;
  final ValueChanged<String>? onSelect;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final async = ref.watch(paymentProvidersProvider);
    final list = async.value;
    final loading = list == null && !async.hasError;
    final hosted = list?.hosted ?? const <String>[];
    final current = checkoutProviderFor(list, selected);

    if (!loading && hosted.length > 1) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l.paymentsMethodTitle,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 12),
            for (final p in hosted) ...[
              if (p != hosted.first) const SizedBox(height: 8),
              _ProviderOption(
                title: methodTitle(l, p),
                selected: p == current,
                onTap: enabled && onSelect != null ? () => onSelect!(p) : null,
              ),
            ],
            const SizedBox(height: 10),
            Text(l.paymentsMethodOnline, style: muted),
          ],
        ),
      );
    }

    // Bitta provayder, ro'yxat yo'q yoki yuklanmoqda: ma'lumot qatori (tanlov yo'q).
    final shown = current.isNotEmpty ? current : 'click';
    return AppCard(
      child: Row(
        children: [
          const IconTile(icon: AppIcons.card, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.paymentsMethodTitle, style: muted),
                const SizedBox(height: 2),
                if (loading)
                  const Padding(padding: EdgeInsets.symmetric(vertical: 3), child: Skeleton(width: 140, height: 14))
                else
                  Text(methodTitle(l, shown), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(l.paymentsMethodOnline, style: muted),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(AppIcons.radioOn, size: 22, color: cs.primary),
        ],
      ),
    );
  }
}

/// To'lov usuli nomi: "Click orqali to'lov" / "ATMOS orqali to'lov".
String methodTitle(AppLocalizations l, String provider) =>
    provider.trim().toLowerCase() == 'atmos' ? l.commonAtmosTitle : l.commonClickTitle;

/// Tanlov kartasi (xizmat xaridi sahifasidagi provayder kartalari uslubida):
/// fonsiz karta belgisi, nom va o'ngda tanlov doirasi; tanlanganda ko'k
/// chegara va och ko'k fon (silliq). Bosiladigan joy kamida 48 pt.
class _ProviderOption extends StatelessWidget {
  const _ProviderOption({required this.title, required this.selected, required this.onTap});

  final String title;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(16);
    final idle = dark ? cs.surfaceContainer : cs.surfaceContainerLow;
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? cs.primary.withValues(alpha: dark ? 0.16 : 0.06) : idle,
          borderRadius: radius,
          border: Border.all(color: selected ? cs.primary : cs.outlineVariant, width: 1.5),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
                child: Row(
                  children: [
                    IconTile(icon: AppIcons.card, size: 40, selected: selected),
                    const SizedBox(width: 12),
                    Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
                    const SizedBox(width: 8),
                    AnimatedSwitcher(
                      duration: duration,
                      child: Icon(
                        selected ? AppIcons.radioOn : AppIcons.radioOff,
                        key: ValueKey(selected),
                        size: 22,
                        color: selected ? cs.primary : cs.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

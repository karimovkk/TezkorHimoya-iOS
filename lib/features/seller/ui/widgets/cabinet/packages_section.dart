import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/inline_action.dart';
import 'package:tezkor_himoya_app/core/widgets/section_header.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/features/seller/data/cabinet/models/seller_package.dart';
import 'package:tezkor_himoya_app/features/seller/logic/cabinet/seller_packages_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/cabinet/package_tile.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/motion_size.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';

/// "Xizmatlarim" pastidagi "Xizmat paketlari" bo'limi (web
/// `SellerPackagesSection`): Studio yaratgan paketlar — har paket bitta
/// karta, ichida tariflari (Basic → Standard → Premium) va har tarifda bitta
/// amal. Narx va tarkibni Tezkor Himoya belgilaydi.
///
/// Holatlar: yuklanmoqda — ixcham skelet; paket yo'q — bo'lim chizilmaydi;
/// 403 — "faqat tasdiqlangan advokat va yuristlar yoqa oladi"; boshqa xato —
/// izoh va "Qayta urinish". Statistika plitkalari yo'q.
class PackagesSection extends ConsumerStatefulWidget {
  const PackagesSection({super.key});

  @override
  ConsumerState<PackagesSection> createState() => _PackagesSectionState();
}

class _PackagesSectionState extends ConsumerState<PackagesSection> {
  /// Ochiq paketlar (2026-11-24: paket — ixcham karta, bosilsa joyida ochiladi).
  final _open = <String>{};

  Future<void> _act(BuildContext context, WidgetRef ref, SellerPackage p, PackageAction action) async {
    final l = AppLocalizations.of(context);
    final (outcome, error) = await ref.read(sellerPackagesProvider.notifier).act(p, action);
    if (!context.mounted) return;
    final text = switch (outcome) {
      PackageOutcome.done => switch (action) {
        PackageAction.enable => l.sellerPackagesToastEnable,
        PackageAction.activate => l.sellerPackagesToastActive,
        PackageAction.disable => l.sellerPackagesToastDisabled,
      },
      PackageOutcome.tier => l.sellerPackagesTierToast,
      PackageOutcome.denied => l.sellerPackagesLocked,
      PackageOutcome.failed =>
        error is ApiError && error.message != null ? errorText(context, error) : l.sellerPackagesActionFailed,
    };
    showSnack(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final async = ref.watch(sellerPackagesProvider);
    final header = SectionHeader(
      title: async.value == null ? l.sellerPackagesTitle : '${l.sellerPackagesTitle} · ${async.value!.items.length}',
      padding: const EdgeInsets.only(top: 22, bottom: 8),
    );
    final value = async.value;
    if (value == null) {
      final e = async.error;
      if (e == null) {
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 26),
            Skeleton(width: 170, height: 18),
            SizedBox(height: 12),
            Skeleton(height: 120, radius: 18),
          ],
        );
      }
      final locked = e is ApiError && (e.isForbidden || e.isUnauthorized);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StateBar(
                  icon: locked ? AppIcons.lock : AppIcons.layers,
                  title: '',
                  text: locked ? l.sellerPackagesLocked : l.sellerPackagesLoadFailed,
                  tone: StateBarTone.neutral,
                ),
                if (!locked) ...[
                  const SizedBox(height: 10),
                  InlineAction(
                    label: l.commonRetry,
                    icon: AppIcons.refresh,
                    chevron: false,
                    expand: true,
                    onPressed: () => ref.read(sellerPackagesProvider.notifier).refresh(),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }
    if (value.items.isEmpty) return const SizedBox.shrink();
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(l.sellerPackagesLead, style: muted),
        ),
        for (final group in value.groups) ...[
          const SizedBox(height: 12),
          Builder(
            builder: (context) {
              final key = group.first.groupTitle.isNotEmpty ? group.first.groupTitle : group.first.id;
              final open = _open.contains(key);
              final active = group.where((p) => p.state == PackageState.active).length;
              final blue = theme.brightness == Brightness.dark
                  ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)!
                  : cs.primary;
              final reduce = reduceMotionOf(context);
              return AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InkWell(
                      key: ValueKey('pkg-group-$key'),
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => setState(() => open ? _open.remove(key) : _open.add(key)),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 64),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                          child: Row(
                            children: [
                              const IconTile(icon: AppIcons.layers, size: 32),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      serverText(
                                        context,
                                        group.first.groupTitle.isNotEmpty ? group.first.groupTitle : group.first.title,
                                      ),
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        height: 1.25,
                                      ),
                                    ),
                                    if (group.first.categoryTitle.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(serverText(context, group.first.categoryTitle), style: muted),
                                    ],
                                    const SizedBox(height: 4),
                                    Text(
                                      active == 0
                                          ? l.sellerPackagesNoneActive
                                          : l.sellerPackagesSummary(active, group.length),
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        color: active == 0 ? cs.onSurfaceVariant : blue,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              AnimatedRotation(
                                turns: open ? 0.5 : 0,
                                duration: reduce ? Duration.zero : const Duration(milliseconds: 220),
                                child: Icon(AppIcons.arrowDown, size: 20, color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    MotionSize(
                      child: !open
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final p in group) ...[
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.6)),
                                    ),
                                    PackageTile(
                                      key: ValueKey('pkg-${p.id}'),
                                      package: p,
                                      busy: value.busy.contains(p.id),
                                      denied: value.denied,
                                      failure: value.failures[p.id],
                                      onDismissFailure: () =>
                                          ref.read(sellerPackagesProvider.notifier).dismissFailure(p.id),
                                      onAction: (a) => _act(context, ref, p, a),
                                    ),
                                    const SizedBox(height: 6),
                                  ],
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

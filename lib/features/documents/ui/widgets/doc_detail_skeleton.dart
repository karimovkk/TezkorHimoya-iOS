import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_theme.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';

/// Shablon va so'rov sahifasi yuklanayotganda: bosh karta va [rows] ta
/// qator shaklidagi skelet. [DocDetailSkeleton.template] — shablon sahifasi
/// shaklida (2026-11-20): bosh qism, "stol"dagi varaq va tugma, uch kapsula.
class DocDetailSkeleton extends StatelessWidget {
  const DocDetailSkeleton({super.key, this.rows = 3}) : _template = false;

  /// Shablon sahifasining skeleti.
  const DocDetailSkeleton.template({super.key}) : rows = 3, _template = true;

  final int rows;
  final bool _template;

  @override
  Widget build(BuildContext context) => _template ? _templateShape(context) : _requestShape();

  Widget _requestShape() {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const AppCard(
          padding: EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton(width: 48, height: 48, radius: 14),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Skeleton(width: 90, height: 12),
                        SizedBox(height: 10),
                        Skeleton(height: 16),
                        SizedBox(height: 8),
                        Skeleton(width: 180, height: 16),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18),
              Row(
                children: [
                  Skeleton(width: 96, height: 26, radius: 999),
                  SizedBox(width: 8),
                  Skeleton(width: 72, height: 26, radius: 999),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Skeleton(width: 170, height: 16),
        const SizedBox(height: 12),
        for (var i = 0; i < rows; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          const AppCard(
            child: Row(
              children: [
                Skeleton(width: 44, height: 44, radius: 12),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Skeleton(width: 170, height: 14), SizedBox(height: 8), Skeleton(height: 12)],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _templateShape(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppTheme.radiusLg);
    Widget capsule() => DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? cs.surfaceContainerLow : cs.surface,
        borderRadius: radius,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: const Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            Skeleton(width: 40, height: 40, radius: 12),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Skeleton(width: 160, height: 14), SizedBox(height: 8), Skeleton(height: 12)],
              ),
            ),
          ],
        ),
      ),
    );
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Skeleton(width: 52, height: 52, radius: 14),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton(height: 18),
                  SizedBox(height: 8),
                  Skeleton(width: 200, height: 18),
                  SizedBox(height: 10),
                  Skeleton(width: 150, height: 12),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Row(
          children: [
            Skeleton(width: 112, height: 26, radius: 999),
            SizedBox(width: 6),
            Skeleton(width: 86, height: 26, radius: 999),
          ],
        ),
        const SizedBox(height: 20),
        DecoratedBox(
          decoration: BoxDecoration(
            color: dark ? cs.surfaceContainerLow : cs.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg + 4),
          ),
          child: const Padding(
            padding: EdgeInsets.fromLTRB(16, 22, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Skeleton(width: 150, height: 212, radius: 2)),
                SizedBox(height: 20),
                Skeleton(height: 52, radius: 14),
                SizedBox(height: 12),
                Center(child: Skeleton(width: 200, height: 12)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        const Skeleton(width: 210, height: 18),
        const SizedBox(height: 14),
        for (var i = 0; i < rows; i++) ...[if (i > 0) const SizedBox(height: 10), capsule()],
      ],
    );
  }
}

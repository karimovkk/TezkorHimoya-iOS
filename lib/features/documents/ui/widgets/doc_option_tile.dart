import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_theme.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';

/// Shablon sahifasidagi bosiladigan kapsula qator (2026-11-20, xizmat
/// sahifasidagi `ServiceInfoRow` uslubi): ingichka chegarali yumaloq qator,
/// chapda fonsiz bir rangli belgi, nomi va ostida izohi, o'ngda "›".
///
/// - [primary] — tavsiya etilgan yo'l: ko'k chegara va ko'k "›"; [tag] — nom
///   yonidagi ko'k yorliq ("Tavsiya"; sig'masa — nom ostida).
/// - [locked] — tarif kerak: belgi kulrang, "›" o'rnida qulf ([lockedLabel] —
///   ekran o'quvchi uchun).
/// - [actionLabel] — o'ngda ko'k matn va "›" ("Davom ettirish"); joy yetmasa
///   (tor ekran, katta matn) izoh ostiga o'tadi.
/// - [loading] — "›" o'rnida aylana; [onTap] null (boshqa amal bajarilmoqda)
///   — qator xiralashadi.
///
/// Hech narsa "…" bilan kesilmaydi: eng uzun so'z sig'masa shrift biroz
/// kichrayadi (so'z o'rtasidan bo'linmaydi). Bosiladigan joy ≥ 56 pt.
class DocOptionTile extends StatelessWidget {
  const DocOptionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.loading = false,
    this.primary = false,
    this.tag,
    this.locked = false,
    this.lockedLabel,
    this.actionLabel,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool loading;
  final bool primary;
  final String? tag;
  final bool locked;
  final String? lockedLabel;
  final String? actionLabel;

  static const _iconSize = 40.0;
  static const _gap = 12.0;
  static const _trailGap = 8.0;
  static const _chevron = 18.0;
  static const _tagGap = 8.0;

  /// O'ngdagi amal matni shu ulushdan ko'p joy olsa — izoh ostiga o'tadi.
  static const _actionShare = 0.42;

  /// Bir qatordagi matn eni (tizim matni kattaligi bilan).
  static double _lineWidth(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppTheme.radiusLg);
    final active = onTap != null || loading;
    return AnimatedOpacity(
      opacity: active ? 1 : 0.5,
      duration: motionDurationOf(context, const Duration(milliseconds: 200)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? cs.surfaceContainerLow : cs.surface,
          borderRadius: radius,
          border: Border.all(
            color: primary ? cs.primary.withValues(alpha: dark ? 0.7 : 0.55) : cs.outlineVariant,
            width: primary ? 1.4 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: MergeSemantics(
            child: InkWell(
              onTap: loading ? null : onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                  child: LayoutBuilder(builder: (context, c) => _row(context, c.maxWidth)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, double width) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final base = DefaultTextStyle.of(context).style;
    // Och ko'k fondagi va kichik ko'k matn: qorong'i temada kontrasti yetarli och ko'k.
    final accent = dark ? AppTone.info.colors(cs).$2 : cs.primary;
    final titleStyle = base.merge(theme.textTheme.titleSmall).copyWith(fontWeight: FontWeight.w600);
    final subStyle = base.merge(theme.textTheme.bodySmall).copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final actionStyle = base.merge(theme.textTheme.labelLarge).copyWith(color: accent, fontWeight: FontWeight.w600);

    final action = actionLabel;
    final actionWidth = action == null ? 0.0 : _lineWidth(context, action, actionStyle) + 2 + _chevron;
    final room = width - _iconSize - _gap - _trailGap;
    final actionRight = action != null && actionWidth <= room * _actionShare;
    final Widget trailing;
    final double trailingWidth;
    if (loading) {
      trailing = const SizedBox.square(
        key: ValueKey('loading'),
        dimension: 20,
        child: CircularProgressIndicator(strokeWidth: 2.2, strokeCap: StrokeCap.round),
      );
      trailingWidth = 20;
    } else if (locked) {
      trailing = Icon(
        AppIcons.lock,
        key: const ValueKey('lock'),
        size: 20,
        color: cs.onSurfaceVariant,
        semanticLabel: lockedLabel,
      );
      trailingWidth = 20;
    } else if (action != null && actionRight) {
      trailing = Row(
        key: const ValueKey('action'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(action, style: actionStyle),
          const SizedBox(width: 2),
          Icon(AppIcons.chevronRight, size: _chevron, color: accent),
        ],
      );
      trailingWidth = actionWidth;
    } else if (action != null) {
      // Amal matni izoh ostida (o'zining "›" i bilan).
      trailing = const SizedBox.shrink(key: ValueKey('none'));
      trailingWidth = 0;
    } else {
      trailing = Icon(
        AppIcons.chevronRight,
        key: const ValueKey('chevron'),
        size: _chevron,
        color: primary ? cs.primary : cs.onSurfaceVariant,
      );
      trailingWidth = _chevron;
    }
    final textWidth = room - trailingWidth;

    return Row(
      children: [
        IconTile(icon: icon, size: _iconSize, color: locked ? cs.onSurfaceVariant : null),
        const SizedBox(width: _gap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _title(context, titleStyle, textWidth),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 3),
                FitText(subtitle, style: subStyle, minScale: 0.7),
              ],
              if (action != null && !actionRight) ...[
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: FitText(action, style: actionStyle, minScale: 0.7)),
                    const SizedBox(width: 2),
                    Icon(AppIcons.chevronRight, size: _chevron, color: accent),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: _trailGap),
        AnimatedSwitcher(duration: motionDurationOf(context, const Duration(milliseconds: 200)), child: trailing),
      ],
    );
  }

  /// Nom va (bo'lsa) yorliq: bir qatorga sig'sa — yonma-yon, sig'masa yorliq nom ostida.
  Widget _title(BuildContext context, TextStyle style, double width) {
    final label = tag;
    if (label == null) return FitText(title, style: style, minScale: 0.7);
    final tagWidth = _lineWidth(context, label, _Tag.styleOf(context)) + _Tag.padding.horizontal;
    if (_lineWidth(context, title, style) + _tagGap + tagWidth <= width) {
      return Row(
        children: [
          Flexible(child: Text(title, style: style)),
          const SizedBox(width: _tagGap),
          // Yorliq o'z enida (ichidagi matn kichrayadigan — cheksiz enda joylashmaydi).
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: tagWidth + 2),
            child: _Tag(label),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FitText(title, style: style, minScale: 0.7),
        const SizedBox(height: 4),
        _Tag(label),
      ],
    );
  }
}

/// Nom yonidagi ko'k yorliq ("Tavsiya"): so'z bo'linmaydi — sig'masa shrift kichrayadi.
class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  static const padding = EdgeInsets.symmetric(horizontal: 10, vertical: 4);

  static TextStyle styleOf(BuildContext context) {
    final theme = Theme.of(context);
    return DefaultTextStyle.of(context).style
        .merge(theme.textTheme.labelMedium)
        .copyWith(color: AppTone.info.colors(theme.colorScheme).$2, fontWeight: FontWeight.w700);
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppTone.info.colors(Theme.of(context).colorScheme).$1,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Padding(
      padding: padding,
      child: FitText(label, style: styleOf(context)),
    ),
  );
}

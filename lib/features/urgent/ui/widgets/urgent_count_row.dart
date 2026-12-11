import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/widgets/urgent_area_tile.dart';

/// "Advokatlar soni" — toza qator (guruh ikkinchi fikri, 2–7): chapda glif,
/// nom va chegara ("2 dan 7 tagacha"), o'ngda "−  3  +" (har tugma 48 pt).
/// Chegarada tugma nofaol. Yonma-yon sig'masa (tor ekran, katta matn) —
/// tugmalar nom ostida, o'ng chetda.
///
/// Karta — aloqa turi va soha kartalari bilan bir xil (oq, yengil soya).
class UrgentCountRow extends StatelessWidget {
  const UrgentCountRow({super.key, required this.value, required this.min, required this.max, required this.onChange});

  final int value;
  final int min;
  final int max;

  /// +1 yoki −1.
  final ValueChanged<int> onChange;

  static const _button = 48.0;
  static const _glyph = 34.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final scaler = MediaQuery.textScalerOf(context);
    final titleStyle = theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600);
    final hintStyle = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant);
    final valueStyle = theme.textTheme.titleLarge!.copyWith(
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final title = l.urgentLawyerCount;
    final hint = l.urgentLawyerRange(min, max);
    final numberWidth = math.max(32.0, scaler.scale(28));

    Widget round(IconData icon, String tooltip, int delta, bool enabled) => IconButton(
      tooltip: tooltip,
      onPressed: enabled
          ? () {
              HapticFeedback.selectionClick();
              onChange(delta);
            }
          : null,
      style: IconButton.styleFrom(
        foregroundColor: cs.primary,
        disabledForegroundColor: cs.onSurfaceVariant.withValues(alpha: 0.45),
        side: BorderSide(color: cs.outlineVariant),
        fixedSize: const Size.square(40),
        minimumSize: const Size.square(40),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: EdgeInsets.zero,
      ),
      icon: Icon(icon, size: 20),
    );

    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        round(AppIcons.remove, l.urgentLess, -1, value > min),
        SizedBox(
          width: numberWidth,
          child: Semantics(
            liveRegion: true,
            label: '$title: $value',
            child: ExcludeSemantics(
              child: Text('$value', textAlign: TextAlign.center, style: valueStyle),
            ),
          ),
        ),
        round(AppIcons.add, l.urgentMore, 1, value < max),
      ],
    );
    final label = Row(
      children: [
        const ExcludeSemantics(
          child: IconTile(icon: AppIcons.group, size: _glyph),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: titleStyle),
              Text(hint, style: hintStyle),
            ],
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
      decoration: BoxDecoration(
        color: dark ? cs.surfaceContainerLow : cs.surface,
        borderRadius: BorderRadius.circular(UrgentAreaTile.radius),
        border: dark ? Border.all(color: cs.outlineVariant, width: UrgentAreaTile.border) : null,
        boxShadow: dark
            ? null
            : [
                BoxShadow(color: cs.shadow.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 6)),
                BoxShadow(color: cs.shadow.withValues(alpha: 0.03), blurRadius: 3, offset: const Offset(0, 1)),
              ],
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final painter = TextPainter(textDirection: Directionality.of(context), textScaler: scaler, maxLines: 1);
          double width(String s, TextStyle style) {
            painter
              ..text = TextSpan(text: s, style: style)
              ..layout();
            return painter.width;
          }

          final text = math.max(width(title, titleStyle), width(hint, hintStyle));
          painter.dispose();
          final inline = _glyph + 10 + text + 12 + _button * 2 + numberWidth <= c.maxWidth;
          if (inline) {
            return Row(
              children: [
                Expanded(child: label),
                const SizedBox(width: 12),
                controls,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(padding: const EdgeInsetsDirectional.only(top: 6, end: 6), child: label),
              const SizedBox(height: 4),
              Align(alignment: AlignmentDirectional.centerEnd, child: controls),
            ],
          );
        },
      ),
    );
  }
}

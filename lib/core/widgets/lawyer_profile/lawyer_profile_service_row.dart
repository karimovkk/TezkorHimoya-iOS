import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/balanced_text.dart';

/// Mutaxassis profilidagi xizmat qatori (bitta oq karta ichida, qatorlar
/// orasida chiziq). Hamma qatorda bir xil tuzilma:
///
/// - belgi, nom (qatorlari teng, oxirgi qatorda bitta so'z qolmaydi, "…" yo'q),
///   ostida kategoriya;
/// - muddat — kategoriya ostida soat belgisi bilan ("◷ 1 kun ichida"; so'zlari
///   ajralmaydi — qatorda yolg'iz "ichida" qolmaydi);
/// - pastda narx va amal ([actionLabel] — "Sotib olish", yoki [doneLabel] —
///   "Sotib olingan") bitta qatorda; sig'masa — narx ostida to'liq enli tugma.
class LawyerProfileServiceRow extends StatelessWidget {
  const LawyerProfileServiceRow({
    super.key,
    required this.title,
    required this.price,
    this.category = '',
    this.duration = '',
    this.note = '',
    this.badge = '',
    this.priceMuted = false,
    this.priceHint = '',
    this.actionLabel = '',
    this.onAction,
    this.doneLabel = '',
    this.onTap,
    this.chevron = false,
  });

  final String title;

  /// Tayyor narx ("350 000 so'm") yoki "Narx kelishiladi".
  final String price;
  final String category;

  /// "1 kun ichida" ('' — yo'q).
  final String duration;

  /// Mutaxassisning shu xizmat bo'yicha izohi (qiya, kulrang).
  final String note;

  /// Kategoriya ostidagi ko'k belgi ("Top").
  final String badge;

  /// Narx kulrang (narx kelishiladi).
  final bool priceMuted;

  /// Narx yonidagi "i" belgisi izohi ('' — yo'q).
  final String priceHint;

  /// Amal tugmasi ('' — yo'q). [onAction] null — tugma nofaol.
  final String actionLabel;
  final VoidCallback? onAction;

  /// Bajarilgan holat yozuvi ("Sotib olingan") — tugma o'rnida.
  final String doneLabel;

  final VoidCallback? onTap;

  /// O'ngda "›" — qator sahifa ochadi.
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final blue = theme.brightness == Brightness.dark ? cs.onPrimaryContainer : cs.primary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(16, 14, chevron ? 10 : 16, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const IconTile(icon: AppIcons.document, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BalancedText(
                    title,
                    textAlign: TextAlign.start,
                    minScale: 0.6,
                    style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600, height: 1.3),
                  ),
                  if (category.isNotEmpty) ...[const SizedBox(height: 2), Text(category, style: muted)],
                  if (duration.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text.rich(
                      TextSpan(
                        children: [
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(end: 4),
                              child: Icon(AppIcons.schedule, size: 14, color: cs.onSurfaceVariant),
                            ),
                          ),
                          // So'zlar orasi bo'linmas — muddat butunligicha ko'chadi.
                          TextSpan(text: duration.replaceAll(' ', '\u00A0')),
                        ],
                      ),
                      style: muted?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                  if (badge.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        children: [
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(end: 4),
                              child: Icon(AppIcons.premium, size: 13, color: blue),
                            ),
                          ),
                          TextSpan(text: badge),
                        ],
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(color: blue, fontWeight: FontWeight.w700),
                    ),
                  ],
                  if (note.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(note, style: muted?.copyWith(fontStyle: FontStyle.italic)),
                  ],
                  SizedBox(height: actionLabel.isEmpty && doneLabel.isEmpty ? 8 : 4),
                  _PriceLine(
                    price: price,
                    muted: priceMuted,
                    hint: priceHint,
                    actionLabel: actionLabel,
                    onAction: onAction,
                    doneLabel: doneLabel,
                  ),
                ],
              ),
            ),
            if (chevron) ...[
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({
    required this.price,
    required this.muted,
    required this.hint,
    required this.actionLabel,
    required this.onAction,
    required this.doneLabel,
  });

  final String price;
  final bool muted;
  final String hint;
  final String actionLabel;
  final VoidCallback? onAction;
  final String doneLabel;

  static const _gap = 12.0;
  static const _buttonPad = 28.0;
  static const _doneExtra = 38.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final scaler = MediaQuery.textScalerOf(context);
    final priceStyle = theme.textTheme.titleSmall!.copyWith(
      fontWeight: FontWeight.w700,
      color: muted ? cs.onSurfaceVariant : cs.onSurface,
    );
    final labelStyle = theme.textTheme.labelLarge!;

    final info = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: price, style: priceStyle),
          if (hint.isNotEmpty)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Tooltip(
                message: hint,
                triggerMode: TooltipTriggerMode.tap,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4),
                  child: Icon(AppIcons.info, size: 15, color: cs.onSurfaceVariant),
                ),
              ),
            ),
        ],
      ),
    );

    final hasAction = actionLabel.isNotEmpty || doneLabel.isNotEmpty;
    if (!hasAction) return info;

    final Widget action = doneLabel.isNotEmpty
        ? _Done(label: doneLabel)
        : FilledButton(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              backgroundColor: cs.primary.withValues(alpha: dark ? 0.18 : 0.1),
              foregroundColor: dark ? cs.onPrimaryContainer : cs.primary,
              textStyle: labelStyle,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(actionLabel, textAlign: TextAlign.center),
          );

    return LayoutBuilder(
      builder: (context, box) {
        final direction = Directionality.of(context);
        double measure(String text, TextStyle style) {
          final p = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: direction,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final w = p.width;
          p.dispose();
          return w;
        }

        final infoWidth = measure(price, priceStyle) + (hint.isEmpty ? 0 : 19);
        final actionWidth = doneLabel.isNotEmpty
            ? measure(doneLabel, theme.textTheme.labelMedium!.copyWith(fontWeight: FontWeight.w600)) + _doneExtra
            : measure(actionLabel, labelStyle) + _buttonPad;
        if (infoWidth + _gap + actionWidth <= box.maxWidth) {
          return Row(
            children: [
              Expanded(child: info),
              const SizedBox(width: _gap),
              action,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            info,
            const SizedBox(height: 10),
            if (doneLabel.isNotEmpty) Align(alignment: AlignmentDirectional.centerStart, child: action) else action,
          ],
        );
      },
    );
  }
}

/// "Sotib olingan" — ko'k belgili yozuv (tugma emas).
class _Done extends StatelessWidget {
  const _Done({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? cs.onPrimaryContainer : cs.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: dark ? cs.primaryContainer : cs.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.check, size: 14, color: blue),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(color: blue, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

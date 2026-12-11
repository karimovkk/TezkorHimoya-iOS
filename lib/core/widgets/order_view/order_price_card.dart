import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

/// Narx kartasi (2026-11-28, egasi namunasi — "Fare Split"; 2026-12-02, egasi maketi): och ko'k gradientli karta,
/// chapda hamyon glifi (fonsiz), yonida kulrang nom ("Xizmat narxi") va katta summa (bir qatorda — sig'masa shrift
/// kichrayadi); kapsula ("Tezkor Himoya kafolatida") — kartaning o'ng yuqori burchagida: nom bilan bir qatorga
/// sig'sa — o'sha qatorda, sig'masa (tor ekran, katta matn) — o'z qatorida, o'ngda.
class OrderPriceCard extends StatelessWidget {
  const OrderPriceCard({super.key, required this.label, required this.amount, this.chip = '', this.chipIcon});

  final String label;
  final String amount;
  final String chip;
  final IconData? chipIcon;

  static const _glyph = 34.0;
  static const _glyphGap = 12.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final labelStyle = theme.textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant);
    final chipStyle = theme.textTheme.labelMedium!.copyWith(color: cs.onSurfaceVariant);
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              cs.primary.withValues(alpha: dark ? 0.22 : 0.1),
              cs.primary.withValues(alpha: dark ? 0.1 : 0.04),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 14, 16),
          child: LayoutBuilder(
            builder: (context, c) {
              final scaler = MediaQuery.textScalerOf(context);
              final direction = Directionality.of(context);
              double widthOf(String text, TextStyle style) {
                final painter = TextPainter(
                  text: TextSpan(text: text, style: style),
                  textScaler: scaler,
                  textDirection: direction,
                  maxLines: 1,
                )..layout();
                final w = painter.width;
                painter.dispose();
                return w;
              }

              final chipWidth = chip.isEmpty ? 0.0 : 10 + scaler.scale(15) + 6 + widthOf(chip, chipStyle) + 12 + 1;
              final inline =
                  chip.isEmpty || _glyph + _glyphGap + widthOf(label, labelStyle) + 12 + chipWidth <= c.maxWidth;
              final badge = chip.isEmpty
                  ? null
                  : _GuaranteeChip(text: chip, icon: chipIcon ?? AppIcons.shieldCheck, style: chipStyle);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!inline && badge != null) ...[
                    Align(alignment: AlignmentDirectional.topEnd, child: badge),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      TintedGlyph(icon: AppIcons.wallet, size: _glyph, color: cs.primary),
                      const SizedBox(width: _glyphGap),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(top: inline && badge != null ? 4 : 0),
                                    child: Text(label, style: labelStyle),
                                  ),
                                ),
                                if (inline && badge != null) ...[const SizedBox(width: 12), badge],
                              ],
                            ),
                            const SizedBox(height: 2),
                            FitText(
                              amount,
                              minScale: 0.6,
                              style: theme.textTheme.headlineMedium!.copyWith(
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// "Tezkor Himoya kafolatida": oq kapsula, ko'k qalqon, kulrang yozuv (sig'masa o'raladi).
class _GuaranteeChip extends StatelessWidget {
  const _GuaranteeChip({required this.text, required this.icon, required this.style});

  final String text;
  final IconData icon;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: dark ? 0.3 : 0.85),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 5, 12, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: cs.primary),
            const SizedBox(width: 6),
            Flexible(child: Text(text, style: style)),
          ],
        ),
      ),
    );
  }
}

/// Pastki panel (2026-11-28, egasi namunasi): chapda dumaloq qo'ng'iroq tugmasi ([leading], bo'lmasa — yo'q), o'ngda
/// asosiy amal. Panel oq/sahifa rangida, tepada ingichka chiziq, iPhone pastki chetidan yuqorida.
class OrderBottomBar extends StatelessWidget {
  const OrderBottomBar({super.key, required this.main, this.leading, this.note = ''});

  final Widget main;
  final Widget? leading;

  /// Tugma ustidagi qisqa izoh ('' — yo'q).
  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lead = leading;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (note.isNotEmpty) ...[
                Text(
                  note,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  if (lead != null) ...[lead, const SizedBox(width: 12)],
                  Expanded(child: main),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dumaloq qo'ng'iroq tugmasi (56 pt, och kulrang doira, telefon belgisi): kutishda — aylana.
class RoundCallButton extends StatelessWidget {
  const RoundCallButton({super.key, required this.tooltip, this.onPressed, this.busy = false});

  final String tooltip;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null && !busy,
        label: tooltip,
        excludeSemantics: true,
        child: Material(
          color: cs.surfaceContainerHighest,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: busy ? null : onPressed,
            child: SizedBox.square(
              dimension: 56,
              child: Center(
                child: busy
                    ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.2))
                    : Icon(AppIcons.call, size: 24, color: cs.onSurface),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

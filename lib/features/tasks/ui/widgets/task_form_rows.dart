/// Vazifa formasi va tafsilotining kichik qismlari (asosiy ko'rinish —
/// `core/widgets/form_kit`): karta ichidagi amal qatori, ramkasiz maydon
/// bezagi va sahifa sarlavhasi. Hech narsa "…" bilan kesilmaydi.
library;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_kit.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

/// Karta ichidagi amal qatori ([FormSection] ichida, `FormFieldRow` bilan
/// bir o'lchamda): chapda fonsiz glif ([image] yoki [icon]), ko'k qalin nom,
/// o'ngda "›" ([chevron]) yoki kutish aylanasi ([busy]). Butun qator
/// bosiladi (≥ 56 pt); [onTap] null — nofaol (kulrang).
class TaskActionRow extends StatelessWidget {
  const TaskActionRow({
    super.key,
    required this.label,
    this.icon,
    this.image,
    this.onTap,
    this.chevron = false,
    this.busy = false,
    this.inset = 16,
  }) : assert(icon != null || image != null, 'TaskActionRow: icon yoki image kerak');

  final String label;
  final IconData? icon;
  final String? image;
  final VoidCallback? onTap;
  final bool chevron;
  final bool busy;

  /// Chap chekinish: [FormSection] qatorlarida 16, forma kartasining ichida (maydon ostida) — 0.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)! : cs.primary;
    final enabled = onTap != null && !busy;
    final fg = enabled || busy ? blue : cs.onSurfaceVariant;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(inset, 10, inset > 0 ? 12 : 4, 10),
              child: Row(
                children: [
                  TintedGlyph(icon: icon, image: image, size: 24, color: fg),
                  const SizedBox(width: FormRowLabel.glyphGap),
                  Expanded(
                    child: FitText(
                      label,
                      minScale: 0.6,
                      style: theme.textTheme.titleSmall!.copyWith(color: fg, fontWeight: FontWeight.w600, height: 1.3),
                    ),
                  ),
                  if (busy)
                    const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.2, strokeCap: StrokeCap.round),
                    )
                  else if (chevron)
                    Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Forma sahifasidagi tanlash maydoni — `FormSelect` ko'rinishida (ustida yorliq, ostida to'ldirilgan quti, "⌄"),
/// lekin bosilganda nima ochilishini sahifa o'zi hal qiladi ([onTap]: ro'yxat, keyin sana oynasi yoki mijozning
/// ishlari). [prefix] — qutining chapidagi belgi (masalan, muhimlik belgisi); [onClear] berilsa "⌄" o'rnida "×"
/// ([clearTooltip]). Qiymat "…" bilan kesilmaydi — o'raladi; eng uzun so'z sig'masa shrift kichrayadi.
class TaskSelectBox extends StatelessWidget {
  const TaskSelectBox({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.placeholder = '',
    this.prefix,
    this.onClear,
    this.clearTooltip,
    this.error,
    this.helper,
    this.enabled,
  });

  final String label;

  /// Ko'rsatiladigan qiymat; null yoki bo'sh — kulrang [placeholder].
  final String? value;
  final String placeholder;

  /// null — maydon nofaol.
  final VoidCallback? onTap;
  final Widget? prefix;
  final VoidCallback? onClear;
  final String? clearTooltip;
  final String? error;
  final String? helper;

  /// Maydon faolmi; null — [onTap] bo'lsa (bog'langan ish ro'yxati yuklanmagan bo'lsa ham qiymati to'q ko'rinadi).
  final bool? enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final enabled = this.enabled ?? onTap != null;
    final shown = value;
    final empty = shown == null || shown.isEmpty;
    final failed = error != null && error!.isNotEmpty;
    final clear = onClear;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label.isNotEmpty) ...[FormLabel(label, error: failed), const SizedBox(height: 8)],
        Semantics(
          button: true,
          enabled: enabled,
          label: label,
          value: empty ? placeholder : shown,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: InputDecorator(
              isEmpty: false,
              decoration:
                  formInputDecoration(
                    context,
                    helper: helper,
                    error: error,
                    prefix: prefix == null ? null : Center(widthFactor: 1, child: prefix),
                    suffix: clear == null
                        ? Icon(AppIcons.expand, size: 20, color: cs.onSurfaceVariant)
                        : IconButton(
                            tooltip: clearTooltip,
                            onPressed: enabled ? clear : null,
                            icon: Icon(AppIcons.close, size: 20, color: cs.onSurfaceVariant),
                          ),
                  ).copyWith(
                    enabled: enabled,
                    prefixIconConstraints: prefix == null ? null : const BoxConstraints(minWidth: 52, minHeight: 48),
                  ),
              child: ExcludeSemantics(
                child: FitText(
                  empty ? placeholder : shown,
                  minScale: 0.6,
                  style: theme.textTheme.bodyLarge!.copyWith(
                    color: empty || !enabled ? cs.onSurfaceVariant : cs.onSurface,
                    height: 1.3,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Ramkasiz maydon bezagi (karta ichidagi qatorlar uchun).
InputDecoration taskBareDecoration({String? hint}) => InputDecoration(
  isDense: true,
  filled: false,
  contentPadding: EdgeInsets.zero,
  border: InputBorder.none,
  enabledBorder: InputBorder.none,
  focusedBorder: InputBorder.none,
  errorBorder: InputBorder.none,
  focusedErrorBorder: InputBorder.none,
  disabledBorder: InputBorder.none,
  hintText: hint,
  // Namuna matni ham "…" bilan kesilmaydi (tor ekran, katta matn).
  hintMaxLines: 8,
  counterText: '',
);

/// Sahifa sarlavhasi (`AppBar.title`) — "…" bilan kesilmaydi: kerak bo'lsa
/// ikki qatorga o'raladi, panelga sig'masa shrift kichrayadi.
class TaskPageTitle extends StatelessWidget {
  const TaskPageTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: kToolbarHeight - 8),
      child: DefaultTextStyle.merge(
        softWrap: true,
        overflow: TextOverflow.clip,
        child: FitText(text, minScale: 0.5, fitHeight: true, style: const TextStyle(height: 1.15)),
      ),
    ),
  );
}

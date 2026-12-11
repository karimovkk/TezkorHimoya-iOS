import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/phone_format.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_kit.dart';
import 'package:tezkor_himoya_app/core/widgets/motion_size.dart';

import 'package:tezkor_himoya_app/features/seller_clients/data/models/client_input.dart';

/// Bir qatorli maydonning yo'riqnomasi: [variants] dan (uzunidan qisqasiga) maydonga BIR QATORDA sig'adigan
/// birinchisi; hech biri sig'masa — yo'riqnomasiz (tor ekran va katta matnda maydon 3–4 qatorga o'smasin, yorliq
/// baribir ustida). [width] — maydon eni; [reserved] — ichki chekinishlar (16 + 16) va chegara oralig'i (8), belgi
/// bo'lsa — uning joyi ham.
String? clientHintThatFits(BuildContext context, double width, List<String> variants, {double reserved = 42}) {
  if (!width.isFinite) return variants.isEmpty ? null : variants.first;
  final theme = Theme.of(context);
  final style = DefaultTextStyle.of(context).style.merge(theme.textTheme.bodyLarge);
  for (final v in variants) {
    if (v.isEmpty) continue;
    final painter = TextPainter(
      text: TextSpan(text: v, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    if (w + 1 <= width - reserved) return v;
  }
  return null;
}

/// Bir qatorli forma maydoni, yo'riqnomasi joyiga qarab ([clientHintThatFits]): [builder] tanlangan yo'riqnomani
/// oladi.
class ClientFitHint extends StatelessWidget {
  const ClientFitHint({super.key, required this.variants, required this.builder});

  final List<String> variants;
  final Widget Function(String? hint) builder;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, c) => builder(clientHintThatFits(context, c.maxWidth, variants)));
}

/// Mijoz telefoni — forma sahifasi maydoni ([FormPage], namuna `design/references/2026-12-02/12.png`): ustida
/// yorliq, ostida forma maydonlaridek quti ([formInputDecoration]) — chapda "+998 │", ichida faqat 9 ta raqam
/// (`90 123 45 67`). Backendga `normUzPhone` bilan E.164 yuboriladi.
///
/// Bu — boshqa odamning raqami: telefon egasining raqami taklif qilinmaydi (avtomatik to'ldirish va SIM taklifi
/// yo'q). Namuna faqat bir qatorga sig'sa ko'rinadi (tor ekran va katta matnda — yo'q).
class ClientPhoneField extends StatelessWidget {
  const ClientPhoneField({
    super.key,
    required this.label,
    required this.controller,
    this.error,
    this.onChanged,
    this.enabled = true,
    this.fieldKey,
  });

  final String label;
  final TextEditingController controller;
  final String? error;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  /// `TextField` kaliti (testlar va ko'rinishlar uchun).
  final Key? fieldKey;

  /// Namuna — maydon bo'shligida.
  static const sample = '90 123 45 67';

  /// Raqamlar bir xil enda (yozilganda qator sakramaydi); namuna ham shu shriftda o'lchanadi.
  static const _digits = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bad = error != null && error!.isNotEmpty;
    final codeStyle = theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600);
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormLabel(label, error: bad),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, c) {
              final fieldStyle = DefaultTextStyle.of(context).style.merge(theme.textTheme.bodyLarge);
              // "+998 │" va ichki chekinishlar: 16 + kod + 12 + 1 + 12 (chapda), 16 + 8 (o'ngda); 2 — zaxira.
              final room = c.maxWidth - 16 - _width(context, '+998', fieldStyle.merge(codeStyle)) - 25 - 24 - 2;
              final sampleFits = _width(context, sample, fieldStyle.merge(_digits)) <= room;
              return TextField(
                key: fieldKey,
                controller: controller,
                enabled: enabled,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                // Boshqa odamning raqami — telefon egasining raqami taklif qilinmasin.
                autofillHints: null,
                enableSuggestions: false,
                autocorrect: false,
                inputFormatters: [_SubscriberFormatter()],
                onChanged: onChanged,
                style: theme.textTheme.bodyLarge?.merge(_digits),
                decoration: formInputDecoration(
                  context,
                  hint: sampleFits ? sample : null,
                  error: error,
                  prefix: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 16, end: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('+998', style: codeStyle?.copyWith(color: enabled ? null : cs.onSurfaceVariant)),
                        const SizedBox(width: 12),
                        SizedBox(height: 22, child: VerticalDivider(width: 1, thickness: 1, color: cs.outline)),
                      ],
                    ),
                  ),
                ).copyWith(prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0)),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Bir qatordagi matn eni (tizim matn kattaligi bilan).
  static double _width(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w + 1;
  }
}

/// Yozilganini `90 123 45 67` ko'rinishiga keltiradi (joylashtirilgan `+998 90 ...` ham tushuniladi).
class _SubscriberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = formatUzSubscriber(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Bir nechta qiymatli maydon (qarshi tomonlar, vakillar) — forma sahifasi uslubida: ustida yorliq, qo'shilganlar
/// bitta yumaloq ro'yxatda (har biri o'z qatorida, to'liq nom — "…" yo'q, oxirida "×" — 48 pt), ostida forma
/// maydoni. Matn yozilganda maydon ichida o'ngda ko'k "+ Qo'shish". Kapsulalar buluti yo'q (yetim kapsula
/// qolmasin).
///
/// Qiymat "Qo'shish", klaviaturadagi "Tayyor" yoki vergul, nuqtali vergul, yangi qator bilan qo'shiladi (yozib
/// turgan bo'lagi maydonda qoladi). Takrorlanganlari bir marta.
class ClientValuesField extends StatefulWidget {
  const ClientValuesField({
    super.key,
    required this.label,
    required this.values,
    required this.draft,
    required this.onChanged,
    this.hint,
    this.error,
    this.helper,
    this.enabled = true,
    this.fieldKey,
    this.onDraftChanged,
    this.icon,
  });

  final String label;

  /// Maydon ichidagi belgi (null — belgisiz, forma maydonlaridek).
  final IconData? icon;
  final List<String> values;

  /// Yozilayotgan (hali qo'shilmagan) qiymat — saqlashda u ham olinadi.
  final TextEditingController draft;
  final ValueChanged<List<String>> onChanged;
  final String? hint;
  final String? error;

  /// Maydon ostidagi kulrang izoh.
  final String? helper;
  final bool enabled;
  final Key? fieldKey;

  /// Maydon matni o'zgardi (masalan, eski natijani tozalash uchun).
  final VoidCallback? onDraftChanged;

  static final _separators = RegExp(r'[,;\n]');

  @override
  State<ClientValuesField> createState() => _ClientValuesFieldState();
}

class _ClientValuesFieldState extends State<ClientValuesField> {
  final _focus = FocusNode(debugLabel: 'ClientValuesField');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// Ajratgich yozilsa — tugallangan bo'laklar qo'shiladi, oxirgisi maydonda qoladi.
  void _typed(String text) {
    widget.onDraftChanged?.call();
    if (!text.contains(ClientValuesField._separators)) {
      setState(() {});
      return;
    }
    final parts = text.split(ClientValuesField._separators);
    final rest = parts.removeLast().trimLeft();
    widget.draft.value = TextEditingValue(
      text: rest,
      selection: TextSelection.collapsed(offset: rest.length),
    );
    _add(parts);
  }

  /// Maydondagi matnni qo'shadi va maydonni tozalaydi (fokus qoladi — keyingisini yozish uchun).
  void _commit() {
    final text = widget.draft.text;
    widget.draft.clear();
    _add(text.split(ClientValuesField._separators));
    _focus.requestFocus();
  }

  void _add(Iterable<String> parts) {
    final next = ClientInput.mergeValues(widget.values, parts);
    if (next.length != widget.values.length) widget.onChanged(next);
    setState(() {});
  }

  void _remove(String value) {
    widget.onDraftChanged?.call();
    widget.onChanged([
      for (final v in widget.values)
        if (v != value) v,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final err = widget.error;
    final bad = err != null && err.isNotEmpty;
    final typing = widget.draft.text.trim().isNotEmpty;
    final values = widget.values;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormLabel(widget.label, error: bad),
        const SizedBox(height: 8),
        MotionSize(
          child: values.isEmpty
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _ValuesList(
                    values: values,
                    removeLabel: l.sellerClientsValueRemove,
                    onRemove: widget.enabled ? _remove : null,
                  ),
                ),
        ),
        LayoutBuilder(
          builder: (context, c) => _field(
            context,
            hint: typing
                ? null
                : clientHintThatFits(context, c.maxWidth, [?widget.hint], reserved: widget.icon == null ? 42 : 74),
          ),
        ),
      ],
    );
  }

  Widget _field(BuildContext context, {String? hint}) {
    final l = AppLocalizations.of(context);
    final err = widget.error;
    final typing = widget.draft.text.trim().isNotEmpty;
    return TextField(
      key: widget.fieldKey,
      controller: widget.draft,
      focusNode: _focus,
      enabled: widget.enabled,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      onChanged: _typed,
      onSubmitted: (_) => _commit(),
      // "Tayyor" qiymatni qo'shadi, klaviatura yopilmaydi (keyingisini yozish uchun).
      onEditingComplete: () {},
      decoration: formInputDecoration(
        context,
        // Yozilayotganda yo'riqnoma kerak emas.
        hint: hint,
        error: err,
        helper: widget.helper,
        prefix: widget.icon == null ? null : Icon(widget.icon, size: 20),
        suffix: typing && widget.enabled ? _AddButton(label: l.commonAdd, onTap: _commit) : null,
      ),
    );
  }
}

/// Qo'shilgan qiymatlar — bitta och yumaloq ro'yxat: har qiymat o'z qatorida, oxirida "×" (48 pt), qatorlar
/// orasida ingichka chiziq.
class _ValuesList extends StatelessWidget {
  const _ValuesList({required this.values, required this.removeLabel, required this.onRemove});

  final List<String> values;
  final String Function(String value) removeLabel;
  final ValueChanged<String>? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? cs.surfaceContainer : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        children: [
          for (final (i, v) in values.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: 16, color: cs.outlineVariant.withValues(alpha: 0.7)),
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 12),
                    child: Text(
                      v,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: onRemove == null ? cs.onSurfaceVariant : cs.onSurface,
                      ),
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: removeLabel(v),
                  excludeSemantics: true,
                  child: GestureDetector(
                    key: ValueKey('client-value-$v'),
                    behavior: HitTestBehavior.opaque,
                    onTap: onRemove == null ? null : () => onRemove!(v),
                    child: SizedBox.square(
                      dimension: 48,
                      child: Icon(
                        AppIcons.close,
                        size: 18,
                        color: onRemove == null ? cs.onSurfaceVariant.withValues(alpha: 0.4) : cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Maydon ichidagi ko'k "+ Qo'shish" (bosiladigan joy ≥ 48 pt).
class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final blue = dark ? cs.onPrimaryContainer : cs.primary;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 4),
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          key: const ValueKey('client-value-add'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Center(
              widthFactor: 1,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: dark ? cs.primaryContainer : cs.primary.withValues(alpha: 0.1),
                  shape: const StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 7, 13, 7),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(AppIcons.add, size: 16, color: blue),
                      const SizedBox(width: 4),
                      Text(
                        label,
                        style: theme.textTheme.labelLarge?.copyWith(color: blue, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Forma ichidagi bosiladigan quti ("Pasportdan to'ldirish", "Hujjat biriktirish"): forma maydonlaridek yumaloq
/// (14), chapda belgi, nomi va ostida qisqa izoh, o'ngda [trailing]. [accent] — och ko'k (amal), aks holda —
/// maydon rangida (qo'shilgan narsa). Butun quti bosiladi (≥ 56 pt). Matn "…" bilan kesilmaydi: eng uzun so'z
/// sig'masa shrift biroz kichrayadi; tor ekran va katta matnda o'ngdagi belgi chizilmaydi (nom torayib qolmasin).
class ClientActionBox extends StatelessWidget {
  const ClientActionBox({
    super.key,
    required this.leading,
    required this.title,
    this.note = '',
    this.trailing,
    this.onTap,
    this.accent = true,
    this.titleColor,
    this.noteColor,
    this.semanticButton = true,
    this.trailingAlways = false,
  });

  final Widget leading;
  final String title;
  final String note;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool accent;
  final Color? titleColor;
  final Color? noteColor;

  /// Ekran o'quvchida tugma (butun quti bosiladi). false — ichida o'z tugmasi bor (masalan, "×").
  final bool semanticButton;

  /// [trailing] — amal (masalan, "×"): tor qutida ham chiziladi.
  final bool trailingAlways;

  /// O'ngdagi belgi shu endan torroq qutida chizilmaydi.
  static const trailingMinWidth = 250.0;

  /// Chapdagi belgi o'lchami: katta matnda u ham o'sadi (×1,5 gacha) — yonidagi matn ichida mitti qolmasin.
  static double glyphSize(BuildContext context, double base) =>
      MediaQuery.textScalerOf(context).scale(base).clamp(base, base * 1.5);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final enabled = onTap != null || !semanticButton;
    final fill = accent
        ? cs.primary.withValues(alpha: dark ? 0.12 : 0.06)
        : (dark ? cs.surfaceContainer : cs.surfaceContainerLow);
    final border = accent ? cs.primary.withValues(alpha: dark ? 0.4 : 0.22) : cs.outlineVariant;
    final titleStyle = theme.textTheme.bodyLarge!.copyWith(
      fontWeight: FontWeight.w600,
      height: 1.3,
      color: titleColor ?? (!enabled ? cs.onSurfaceVariant : (accent ? cs.primary : cs.onSurface)),
    );
    final noteStyle = theme.textTheme.bodySmall!.copyWith(color: noteColor ?? cs.onSurfaceVariant, height: 1.35);
    final body = LayoutBuilder(
      builder: (context, c) {
        final end = trailing;
        // Tor qutida (katta matn) matn ko'p qatorga o'raladi — belgi o'rtada suzib qolmasin, nom bilan bir chiziqda.
        final tall = c.maxWidth < trailingMinWidth || MediaQuery.textScalerOf(context).scale(10) > 13;
        return Row(
          crossAxisAlignment: tall ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            if (tall) Padding(padding: const EdgeInsets.only(top: 2), child: leading) else leading,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FitText(title, minScale: 0.7, style: titleStyle),
                  if (note.isNotEmpty) ...[const SizedBox(height: 2), FitText(note, minScale: 0.7, style: noteStyle)],
                ],
              ),
            ),
            if (end != null && (trailingAlways || c.maxWidth >= trailingMinWidth)) ...[const SizedBox(width: 8), end],
          ],
        );
      },
    );
    final box = Material(
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(padding: EdgeInsetsDirectional.fromSTEB(14, 10, trailingAlways ? 2 : 12, 10), child: body),
        ),
      ),
    );
    if (!semanticButton) return box;
    return Semantics(button: true, enabled: onTap != null, child: box);
  }
}

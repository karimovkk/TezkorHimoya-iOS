import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_select_field.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';

import 'package:tezkor_himoya_app/features/documents/data/doc_text.dart';
import 'package:tezkor_himoya_app/features/documents/data/models/doc_question.dart';
import 'package:tezkor_himoya_app/features/documents/logic/doc_answers.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_date_sheet.dart';

/// Maydon yorlig'i: haqiqiy yorliq (bir necha so'z yoki lotin bo'lmagan),
/// bo'lmasa maydon kodining o'qiladigan ko'rinishi.
String docFieldLabel(DocQuestion f) {
  final key = (f.name.isNotEmpty ? f.name : f.label).toLowerCase();
  final label = f.label;
  if (label.isNotEmpty &&
      (RegExp(r'\s').hasMatch(label) || RegExp(r'[^\x20-\x7e]').hasMatch(label) || label.toLowerCase() != key)) {
    return label;
  }
  return humanizeSlug(label.isNotEmpty ? label : f.name);
}

/// Anketaning bitta maydoni: yorliq tepada (uzun yorliq ham to'liq
/// o'qiladi, majburiy bo'lsa qizil `*`), ichida namuna (placeholder), ostida
/// izoh yoki xato. Turiga qarab klaviatura, filtr, sana oynasi
/// ([showDocDateSheet] — kun · oy · yil g'ildiraklari) yoki ro'yxat
/// ([AppSelectField]).
class DocFieldInput extends StatelessWidget {
  const DocFieldInput({
    super.key,
    required this.field,
    required this.controller,
    required this.onChanged,
    this.errorText,
    this.enabled = true,
  });

  final DocQuestion field;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final label = Text.rich(
      TextSpan(
        text: serverText(context, docFieldLabel(field)),
        children: [
          if (field.required)
            TextSpan(
              text: ' *',
              style: TextStyle(color: cs.error),
            ),
        ],
      ),
      style: theme.textTheme.labelLarge?.copyWith(color: cs.onSurface, height: 1.3),
    );
    // Yorliq va maydon ekran o'quvchida bitta element bo'lib o'qiladi.
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [label, const SizedBox(height: 8), _input(context)],
      ),
    );
  }

  Widget _input(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kind = fieldKind(field);
    // Yorliq, namuna, izoh va variantlar — backend shabloni matni, ilova yozuvida
    // (variant qiymati — asl matn, u yuboriladi).
    final placeholder = serverText(context, (field.placeholder ?? '').trim());
    final hint = field.hint == null ? null : serverText(context, field.hint);
    final decoration = InputDecoration(
      hintText: placeholder.isNotEmpty ? placeholder : null,
      helperText: hint,
      // Izoh va xato to'liq o'qiladi (katta matnda ham "…" bilan kesilmaydi).
      helperMaxLines: 8,
      errorText: errorText,
      errorMaxLines: 6,
    );

    if (kind == DocFieldKind.select) {
      // Yorliq maydon tepasida turadi, shuning uchun maydonning o'z yorlig'i
      // yo'q; pastdan chiqadigan oyna sarlavhasi — shu yorliq.
      final current = field.options.contains(controller.text) ? controller.text : null;
      return AppSelectField<String>(
        value: current,
        options: [for (final o in field.options) SelectOption(value: o, label: serverText(context, o))],
        hint: l.documentsSelectHint,
        helperText: hint,
        errorText: errorText,
        sheetTitle: serverText(context, docFieldLabel(field)),
        onChanged: enabled
            ? (v) {
                controller.text = v ?? '';
                onChanged(controller.text);
              }
            : null,
      );
    }

    if (kind == DocFieldKind.date) {
      return TextField(
        controller: controller,
        readOnly: true,
        enabled: enabled,
        decoration: decoration.copyWith(
          hintText: placeholder.isNotEmpty ? placeholder : l.documentsDateHint,
          suffixIcon: const Icon(AppIcons.calendar, size: 20),
        ),
        // Ilova oynasi (kun · oy · yil g'ildiraklari), Material taqvim oynasi emas.
        onTap: () async {
          final picked = await showDocDateSheet(
            context,
            title: serverText(context, docFieldLabel(field)),
            initial: parseDocDate(controller.text),
          );
          if (picked == null) return;
          final iso =
              '${picked.year.toString().padLeft(4, '0')}-'
              '${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
          controller.text = docDate(iso);
          onChanged(controller.text);
        },
      );
    }

    final (keyboard, formatters, lines) = switch (kind) {
      DocFieldKind.multiline => (TextInputType.multiline, <TextInputFormatter>[_CapitalizeFirst()], 6),
      DocFieldKind.number || DocFieldKind.money => (
        const TextInputType.numberWithOptions(decimal: true, signed: true),
        <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp(r'[\d.,\s-]'))],
        1,
      ),
      DocFieldKind.phone => (TextInputType.phone, const <TextInputFormatter>[], 1),
      DocFieldKind.email => (TextInputType.emailAddress, const <TextInputFormatter>[], 1),
      DocFieldKind.pinfl || DocFieldKind.inn => (
        TextInputType.number,
        <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(docMaxDigits[kind]),
        ],
        1,
      ),
      _ => (TextInputType.text, <TextInputFormatter>[_CapitalizeFirst()], 1),
    };
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboard,
      inputFormatters: formatters,
      minLines: lines > 1 ? 3 : 1,
      maxLines: lines,
      textInputAction: lines > 1 ? TextInputAction.newline : TextInputAction.next,
      decoration: decoration,
      onChanged: onChanged,
    );
  }
}

/// Matnning birinchi harfini katta qiladi (sud hujjatida "bekov sardor"
/// emas, "Bekov sardor"). Faqat birinchi belgi, yozish paytida.
class _CapitalizeFirst extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final t = newValue.text;
    if (t.isEmpty) return newValue;
    final first = t[0].toUpperCase();
    if (first == t[0]) return newValue;
    return newValue.copyWith(text: first + t.substring(1));
  }
}

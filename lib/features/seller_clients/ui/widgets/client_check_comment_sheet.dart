import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_kit.dart';

import 'package:tezkor_himoya_app/features/seller_clients/data/models/client_checklist.dart';

/// Izohi majburiy bandni bajarildi deb belgilash sahifasi (2026-12-02 dan to'liq sahifa, [openFormPage]): tepada
/// band kartasi (glif, nomi, qisqa izoh), bitta maydon va bitta asosiy tugma. Natija — yozilgan izoh (null —
/// orqaga qaytildi; yozilgan matn bo'lsa — avval so'raladi).
Future<String?> showClientCheckCommentSheet(BuildContext context, {required ClientCheckItem item}) =>
    openFormPage<String>(context, builder: (_) => _CommentSheet(item: item));

class _CommentSheet extends StatefulWidget {
  const _CommentSheet({required this.item});

  final ClientCheckItem item;

  @override
  State<_CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<_CommentSheet> {
  late final _text = TextEditingController(text: widget.item.comment);
  var _tried = false;

  /// Izoh uzunligi chegarasi.
  static const maxLength = 1000;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _text.text.trim();
    if (value.isEmpty) {
      setState(() => _tried = true);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final empty = _tried && _text.text.trim().isEmpty;
    return FormPage(
      title: l.sellerClientsChecklistTitle,
      head: FormHeadCard(
        icon: AppIcons.duoCheckCircle,
        title: serverText(context, widget.item.title),
        subtitle: l.sellerClientsCheckCommentLead,
      ),
      dirty: _text.text.trim() != widget.item.comment.trim(),
      confirmLabel: l.sellerClientsCheckMarkDone,
      onConfirm: _submit,
      children: [
        FormInput(
          key: const ValueKey('client-check-comment'),
          label: l.sellerClientsNotes,
          required: true,
          hint: l.sellerClientsCheckCommentHint,
          controller: _text,
          maxLines: 8,
          minLines: 4,
          maxLength: maxLength,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          error: empty ? l.sellerClientsCheckCommentEmpty : null,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

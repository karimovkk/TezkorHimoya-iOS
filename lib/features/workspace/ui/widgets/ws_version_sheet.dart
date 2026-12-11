import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

/// "Versiyani saqlash" (2026-12-02 dan to'liq sahifa, [openFormPage]): ixtiyoriy izoh va "Saqlash". So'rov
/// sahifaning o'zida (ketayotganda orqaga qaytilmaydi, xato — sahifada, izoh saqlanadi). true — saqlandi.
Future<bool> showWsVersionSheet(BuildContext context, {required Future<void> Function(String note) onSave}) async =>
    await openFormPage<bool>(context, builder: (_) => WsVersionSheet(onSave: onSave)) ?? false;

/// [showWsVersionSheet] tarkibi (testlar uchun ochiq).
class WsVersionSheet extends StatefulWidget {
  const WsVersionSheet({super.key, required this.onSave});

  final Future<void> Function(String note) onSave;

  @override
  State<WsVersionSheet> createState() => _WsVersionSheetState();
}

class _WsVersionSheetState extends State<WsVersionSheet> {
  final _note = TextEditingController();
  bool _busy = false;
  bool _done = false;
  bool _dirty = false;
  String _error = '';

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || _done) return;
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      await widget.onSave(_note.text.trim());
      if (mounted) {
        setState(() {
          _busy = false;
          _done = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = errorText(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FormPage(
      icon: AppIcons.history,
      title: l.workspaceVersionAdd,
      lead: l.workspaceVersionAddLead,
      error: _error,
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(true),
      dirty: _dirty,
      confirmLabel: l.commonSave,
      onConfirm: _save,
      children: [
        FormInput(
          controller: _note,
          label: l.workspaceVersionNote,
          enabled: !_busy && !_done,
          minLines: 3,
          maxLines: 6,
          inputFormatters: [LengthLimitingTextInputFormatter(500)],
          textCapitalization: TextCapitalization.sentences,
          onChanged: (v) {
            final dirty = v.trim().isNotEmpty;
            if (dirty != _dirty) setState(() => _dirty = dirty);
          },
        ),
      ],
    );
  }
}

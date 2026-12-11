import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

import 'package:tezkor_himoya_app/features/workspace/logic/workspace_names.dart';

/// Nom so'raladigan forma sahifasi ("Yangi papka", "Nomini o'zgartirish"; 2026-12-02 dan pastki oyna emas —
/// to'liq sahifa, [openFormPage]): nom maydoni (darhol yozish mumkin; faylda kengaytmasiz qism belgilangan) va
/// pastda bitta tugma. So'rov sahifaning o'zida bajariladi — ketayotganda orqaga qaytilmaydi, xato sahifada
/// (yozilgan nom saqlanadi). true — bajarildi.
Future<bool> showWsNameSheet(
  BuildContext context, {
  required IconData icon,
  required String title,
  String lead = '',
  required String label,
  String initial = '',
  int? selectLength,
  required String confirmLabel,
  required Future<void> Function(String name) onSubmit,
}) async =>
    await openFormPage<bool>(
      context,
      builder: (_) => WsNameSheet(
        icon: icon,
        title: title,
        lead: lead,
        label: label,
        initial: initial,
        selectLength: selectLength,
        confirmLabel: confirmLabel,
        onSubmit: onSubmit,
      ),
    ) ??
    false;

/// [showWsNameSheet] tarkibi (testlar uchun ochiq).
class WsNameSheet extends StatefulWidget {
  const WsNameSheet({
    super.key,
    required this.icon,
    required this.title,
    this.lead = '',
    required this.label,
    this.initial = '',
    this.selectLength,
    required this.confirmLabel,
    required this.onSubmit,
  });

  final IconData icon;
  final String title;
  final String lead;
  final String label;
  final String initial;

  /// Belgilanadigan qism uzunligi (null — hammasi).
  final int? selectLength;
  final String confirmLabel;
  final Future<void> Function(String name) onSubmit;

  @override
  State<WsNameSheet> createState() => _WsNameSheetState();
}

class _WsNameSheetState extends State<WsNameSheet> {
  late final TextEditingController _name = TextEditingController(text: widget.initial)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: (widget.selectLength ?? widget.initial.length).clamp(0, widget.initial.length),
    );
  String _error = '';
  bool _busy = false;
  bool _done = false;
  bool _dirty = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _done) return;
    final l = AppLocalizations.of(context);
    final name = WorkspaceNames.clean(_name.text);
    if (name.isEmpty) {
      setState(() => _error = l.workspaceNameEmpty);
      return;
    }
    if (widget.initial.isNotEmpty && name == widget.initial.trim()) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      await widget.onSubmit(name);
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
        _error = e is ApiError && e.isAborted ? '' : errorText(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) => FormPage(
    icon: widget.icon,
    title: widget.title,
    lead: widget.lead,
    error: _error,
    busy: _busy,
    done: _done,
    onDone: () => Navigator.of(context).pop(true),
    dirty: _dirty,
    confirmLabel: widget.confirmLabel,
    onConfirm: _submit,
    children: [
      FormInput(
        controller: _name,
        label: widget.label,
        required: true,
        autofocus: true,
        enabled: !_busy && !_done,
        inputFormatters: [LengthLimitingTextInputFormatter(WorkspaceNames.maxLength)],
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (v) {
          final dirty = v.trim() != widget.initial.trim();
          if (_error.isNotEmpty || dirty != _dirty) {
            setState(() {
              _error = '';
              _dirty = dirty;
            });
          }
        },
        onSubmitted: (_) => _submit(),
      ),
    ],
  );
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/network/json_read.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

import '../lawyer_assist_providers.dart';
import 'assist_labels.dart';

/// Yozuv matnini tahrirlash (`PATCH …/transcript {text, expected_version}`). Matn boshqa joyda o'zgargan bo'lsa
/// (409 `version_conflict`) — oyna: «Menikini saqlash» (yangi versiya ustidan) yoki «Yangisini ko'rish» (sahifa
/// yopiladi, matn qayta o'qiladi). Saqlansa `true` qaytadi.
class RecordingTextPage extends ConsumerStatefulWidget {
  const RecordingTextPage({super.key, required this.id, required this.text, required this.version});

  final String id;
  final String text;
  final int version;

  @override
  ConsumerState<RecordingTextPage> createState() => _RecordingTextPageState();
}

class _RecordingTextPageState extends ConsumerState<RecordingTextPage> {
  late final _ctl = TextEditingController(text: widget.text);
  late int _version = widget.version;
  bool _busy = false;
  bool _done = false;
  String _error = '';

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _ctl.text;
    if (text.trim().isEmpty) {
      setState(() => _error = AppLocalizations.of(context).lawyerAssistRecTextEmpty);
      return;
    }
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      await ref.read(lawyerAssistApiProvider).saveText(widget.id, text, expectedVersion: _version);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _done = true;
      });
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      if (e.code != 'version_conflict') {
        setState(() => _error = assistErrorText(context, e));
        return;
      }
      final current = intOf(dict(e.data['detail'])['current_version'], _version + 1);
      final mine = await showRecordingConflict(context);
      if (!mounted) return;
      if (mine == true) {
        _version = current;
        unawaited(_save());
      } else if (mine == false) {
        Navigator.of(context).pop(false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = assistErrorText(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FormPage(
      title: l.lawyerAssistRecEditText,
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(true),
      error: _error,
      dirty: _ctl.text != widget.text,
      confirmKey: const ValueKey('recording-text-save'),
      confirmLabel: l.commonSave,
      onConfirm: _busy ? null : () => unawaited(_save()),
      children: [
        FormInput(
          key: const ValueKey('recording-text-field'),
          label: l.lawyerAssistRecText,
          controller: _ctl,
          minLines: 12,
          maxLines: 40,
          maxLength: 300000,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

/// «Matn boshqa joyda o'zgardi»: `true` — meniki saqlansin, `false` — yangisini ko'rish, null — yopildi.
Future<bool?> showRecordingConflict(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showActionSheet<bool>(
    context,
    builder: (sheet) => ActionSheet(
      icon: AppIcons.duoWarning,
      title: l.lawyerAssistRecConflictTitle,
      lead: l.lawyerAssistRecConflictText,
      confirmLabel: l.lawyerAssistRecConflictMine,
      onConfirm: () => Navigator.of(sheet).pop(true),
      cancelLabel: l.lawyerAssistRecConflictReload,
      onCancel: () => Navigator.of(sheet).pop(false),
    ),
  );
}

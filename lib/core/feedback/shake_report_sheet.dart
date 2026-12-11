import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/image_editor/image_editor_screen.dart';

/// Typedef — testlarda rasm muharriri o'rnida.
typedef ShakeShotEditor = Future<Uint8List?> Function(BuildContext context, Uint8List bytes);

/// "Xato topdingizmi?" (silkitilganda): ekran rasmi (bosilsa — muharrir: chizish, yashirish, kesish),
/// "Rasmda belgilash", asosiy — "Xato haqida yozish" (yakuniy rasm bilan qaytadi), "Yopish". Ostida —
/// Sozlamalarda o'chirish mumkinligi.
class ShakeReportSheet extends StatefulWidget {
  const ShakeReportSheet({super.key, required this.bytes, this.edit = editShakeShot});

  final Uint8List bytes;
  final ShakeShotEditor edit;

  @override
  State<ShakeReportSheet> createState() => _ShakeReportSheetState();
}

class _ShakeReportSheetState extends State<ShakeReportSheet> {
  late Uint8List _bytes = widget.bytes;
  bool _edited = false;
  bool _editing = false;

  Future<void> _edit() async {
    if (_editing) return;
    setState(() => _editing = true);
    try {
      final out = await widget.edit(context, _bytes);
      if (!mounted || out == null) return;
      setState(() {
        _bytes = out;
        _edited = true;
      });
    } finally {
      if (mounted) setState(() => _editing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final height = (MediaQuery.sizeOf(context).height * 0.36).clamp(180.0, 340.0);
    return ActionSheet(
      icon: AppIcons.duoBug,
      title: l.shakeReportTitle,
      lead: l.shakeReportLead,
      confirmLabel: l.shakeReportWrite,
      onConfirm: () => Navigator.of(context).pop(_bytes),
      cancelLabel: l.commonClose,
      onCancel: () => Navigator.of(context).pop(),
      children: [
        Center(
          child: Semantics(
            button: true,
            label: l.shakeReportMark,
            child: GestureDetector(
              key: const ValueKey('shake-shot'),
              onTap: _edit,
              child: Container(
                height: height,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(_bytes, fit: BoxFit.contain, gaplessPlayback: true),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton.icon(
            key: const ValueKey('shake-mark'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: _editing ? null : _edit,
            icon: Icon(_edited ? AppIcons.check : AppIcons.scribble, size: 20),
            label: Text(_edited ? l.shakeReportMarked : l.shakeReportMark),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l.shakeReportHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35),
        ),
      ],
    );
  }
}

/// Rasm muharririda belgilash: rasm vaqtinchalik faylga yoziladi, natija — JPEG baytlari (o'zgarmasa null).
Future<Uint8List?> editShakeShot(BuildContext context, Uint8List bytes) async {
  final dir = Directory('${(await getTemporaryDirectory()).path}${Platform.pathSeparator}shake');
  await dir.create(recursive: true);
  final src = File('${dir.path}${Platform.pathSeparator}shot-${DateTime.now().millisecondsSinceEpoch}.png');
  await src.writeAsBytes(bytes, flush: true);
  try {
    if (!context.mounted) return null;
    final out = await openImageEditor(context, src.path);
    if (out == null) return null;
    final edited = await out.readAsBytes();
    unawaited(out.delete().then((_) {}, onError: (Object _) {}));
    return edited;
  } finally {
    unawaited(src.delete().then((_) {}, onError: (Object _) {}));
  }
}

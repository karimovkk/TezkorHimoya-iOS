import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/security/app_lock_trip.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/even_actions.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

/// AI vositasi natijasi sahifasi (2026-11-23, web `CaseAiTools` — natija maydoni; 2026-12-02 dan pastki oyna
/// emas — to'liq sahifa, [openFormPage]): sarlavhada vosita nomi, "AI tayyorlagan" belgisi, tahrirlanadigan
/// matn, "Nusxa olish" va "Ulashish", ixtiyoriy "Yangidan tayyorlash", pastda "Tasdiqlash" (telefonda saqlanadi —
/// [onApprove]). Saqlash xatosi sahifaning o'zida; matn o'zgartirilgan bo'lsa — chiqishdan oldin so'raladi.
///
/// Natija: `true` — tasdiqlandi, null — orqaga qaytildi, [regenerate] — "Yangidan tayyorlash" bosildi.
Future<Object?> showCaseAiResultSheet(
  BuildContext context, {
  required String title,
  required String text,
  required Future<void> Function(String text) onApprove,
  bool canRegenerate = false,
}) => openFormPage<Object>(
  context,
  builder: (_) => _ResultSheet(title: title, text: text, onApprove: onApprove, canRegenerate: canRegenerate),
);

/// "Yangidan tayyorlash" bosildi ([showCaseAiResultSheet] natijasi).
const regenerate = #regenerate;

class _ResultSheet extends StatefulWidget {
  const _ResultSheet({required this.title, required this.text, required this.onApprove, required this.canRegenerate});

  final String title;
  final String text;
  final Future<void> Function(String text) onApprove;
  final bool canRegenerate;

  @override
  State<_ResultSheet> createState() => _ResultSheetState();
}

class _ResultSheetState extends State<_ResultSheet> {
  late final _text = TextEditingController(text: widget.text);
  bool _busy = false;
  bool _done = false;
  String _error = '';

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _approve() async {
    if (_busy || _done) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      await widget.onApprove(_text.text);
      if (mounted) {
        setState(() {
          _busy = false;
          _done = true;
        });
      }
    } catch (_) {
      // Himoyalangan xotira xatosi — xom matn ko'rsatilmaydi.
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l.aiWorkCaseSaveError;
      });
    }
  }

  Future<void> _copy() async {
    final l = AppLocalizations.of(context);
    await HapticFeedback.selectionClick();
    await Clipboard.setData(ClipboardData(text: _text.text));
    if (mounted) showSnack(context, l.commonCopied);
  }

  Future<void> _share(BuildContext anchor) async {
    final l = AppLocalizations.of(anchor);
    final box = anchor.findRenderObject();
    final origin = box is RenderBox && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
    if (AppLockTrip.blocking) return;
    AppLockTrip.expectReturn();
    try {
      await SharePlus.instance.share(ShareParams(text: _text.text, subject: widget.title, sharePositionOrigin: origin));
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: _text.text));
      if (anchor.mounted) showSnack(anchor, l.commonCopied);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final empty = widget.text.trim().isEmpty;
    final locked = _busy || _done;
    return FormPage(
      title: widget.title,
      icon: AppIcons.duoAi,
      lead: empty ? l.aiWorkCaseEmptyResult : l.aiWorkCaseEditHint,
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(true),
      dirty: _text.text != widget.text,
      error: _error,
      confirmLabel: l.aiWorkCaseApprove,
      onConfirm: empty ? null : _approve,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(AppIcons.aiFill, size: 14, color: cs.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.aiWorkAiMade,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FormInput(
              label: '',
              controller: _text,
              enabled: !locked,
              minLines: 10,
              maxLines: 20,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 4),
            // Teng kataklar (2026-12-03): uchinchisi bo'lsa — butun qator, yolg'iz chetda qolmaydi.
            EvenActions(
              gap: 4,
              children: [
                TextButton.icon(
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: locked ? null : _copy,
                  icon: const Icon(AppIcons.copy, size: 18),
                  label: Text(l.commonCopy),
                ),
                Builder(
                  builder: (anchor) => TextButton.icon(
                    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                    onPressed: locked ? null : () => _share(anchor),
                    icon: const Icon(AppIcons.share, size: 18),
                    label: Text(l.aiWorkShare),
                  ),
                ),
                if (widget.canRegenerate)
                  TextButton.icon(
                    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                    onPressed: locked ? null : () => Navigator.of(context).pop(regenerate),
                    icon: const Icon(AppIcons.refresh, size: 18),
                    label: Text(l.aiWorkCaseRegenerate),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// Natija matni ilova yozuvida (kirill / yangi lotin) — tahrirlash uchun.
String caseAiDisplayText(BuildContext context, String text) => serverText(context, text);

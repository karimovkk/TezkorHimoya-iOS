import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/doc_requests/doc_file_size.dart';
import 'package:tezkor_himoya_app/core/doc_requests/picked_doc_file.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

import 'package:tezkor_himoya_app/features/seller_clients/ui/widgets/client_form_fields.dart';

/// Holatga oid biriktirilgan hujjat (mijoz formasi, 2026-12-02 — forma maydonlaridek quti): fonsiz belgi (skan,
/// rasm yoki fayl), nomi (kesilmaydi — kerak bo'lsa keyingi qatorga o'tadi), ostida "PDF · 1.2 MB", o'ngda
/// «Olib tashlash» (48 pt, tor ekranda ham).
class SituationDocRow extends StatelessWidget {
  const SituationDocRow({super.key, required this.file, required this.onRemove, this.enabled = true});

  final PickedDocFile file;
  final VoidCallback onRemove;
  final bool enabled;

  String get _glyph => switch (file.source) {
    DocPickSource.scan => 'assets/images/glyphs/scanner.png',
    DocPickSource.gallery => 'assets/images/glyphs/gallery.png',
    DocPickSource.files => file.isImage ? 'assets/images/glyphs/gallery.png' : 'assets/images/glyphs/document.png',
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final meta = [file.kindLabel, formatDocFileSize(file.size)].where((s) => s.isNotEmpty).join(' · ');
    return ClientActionBox(
      accent: false,
      semanticButton: false,
      trailingAlways: true,
      leading: ExcludeSemantics(
        child: TintedGlyph(image: _glyph, size: ClientActionBox.glyphSize(context, 26)),
      ),
      title: file.name,
      note: meta,
      titleColor: enabled ? null : cs.onSurfaceVariant,
      trailing: IconButton(
        tooltip: l.sellerClientsDocRemove,
        onPressed: enabled ? onRemove : null,
        icon: Icon(AppIcons.close, size: 20, color: cs.onSurfaceVariant),
      ),
    );
  }
}

/// «Hujjat biriktirish»: och ko'k quti — glif, nom, ostida qisqa izoh, o'ngda "+"; butun quti bosiladi (≥ 56 pt).
class SituationAddDocRow extends StatelessWidget {
  const SituationAddDocRow({super.key, required this.title, required this.note, this.onTap, this.busy = false});

  final String title;
  final String note;
  final VoidCallback? onTap;

  /// Tanlagich ochilmoqda — "+" o'rnida aylana.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final enabled = onTap != null;
    return ClientActionBox(
      onTap: busy ? null : onTap,
      accent: enabled,
      leading: ExcludeSemantics(
        child: TintedGlyph(
          image: 'assets/images/glyphs/attach.png',
          size: ClientActionBox.glyphSize(context, 26),
          color: enabled ? null : cs.onSurfaceVariant.withValues(alpha: 0.6),
        ),
      ),
      title: title,
      note: note,
      titleColor: enabled || busy ? null : cs.onSurfaceVariant,
      trailing: busy
          ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: cs.primary))
          : Icon(AppIcons.add, size: 20, color: enabled ? cs.primary : cs.onSurfaceVariant),
    );
  }
}

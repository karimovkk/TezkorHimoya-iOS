import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/status_chip.dart';

import 'package:tezkor_himoya_app/features/documents/data/models/doc_template_card.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_icons.dart';
import 'package:tezkor_himoya_app/features/documents/ui/widgets/doc_labels.dart';

/// Shablon sahifasining boshi (2026-11-20, xizmat sahifasi uslubida — karta
/// yo'q): chapda yo'nalish belgisi (fonsiz, bir rangli), o'ngda qalin nom va
/// ostida "Iqtisodiy · O'zbekcha (lotin)", keyin qisqa tavsif va faktlar:
/// narx (bo'lsa), savollar soni, DOCX. "Ko'rish bepul" belgisi yo'q (u
/// bosilmaydigan tugmaga o'xshardi) — "bepul" "Hujjatni ko'rish" ostida aytiladi.
///
/// Nom hech qachon kesilmaydi: eng uzun so'z sig'masa shrift kichrayadi. Tor
/// ekranda (< [stackBelow]) yoki katta matnda belgi nom ustiga chiqadi — nom
/// butun enni oladi. Nom — sahifa nomi ham (ekran o'quvchi uchun).
class DocTemplateHeader extends StatelessWidget {
  const DocTemplateHeader({super.key, required this.card, this.questions = 0, this.titleKey});

  final DocTemplateCard card;

  /// Anketa savollari soni (0 — ko'rsatilmaydi).
  final int questions;

  /// Nom blokining kaliti (sahifa `AppBar` dagi nomni shu ekrandan chiqqanda ko'rsatadi).
  final Key? titleKey;

  /// Shu endan torroq joyda (yoki matn ×1,15 dan katta) — belgi nom ustida.
  static const stackBelow = 340.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final meta = [
      if (card.category.isNotEmpty) docCategoryLabel(l, card.category),
      if (card.language.isNotEmpty) docLanguageLabel(l, card.language),
    ].where((s) => s.isNotEmpty).join(' · ');
    final facts = [
      if (card.price > 0) StatusChip(label: formatSom(card.price, lang), icon: AppIcons.price, wrap: true),
      if (questions > 0) StatusChip(label: l.documentsQuestionsN(questions), icon: AppIcons.checklist, wrap: true),
      if (card.hasSourceFile) StatusChip(label: l.documentsDocxBadge, icon: AppIcons.fileDoc, wrap: true),
    ];
    final large = MediaQuery.textScalerOf(context).scale(16) > 16 * 1.15;
    final glyph = IconTile(icon: docCategoryIcon(card.category), size: 52);
    final name = Column(
      key: titleKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          namesRoute: true,
          child: FitText(
            serverText(context, card.title),
            minScale: 0.6,
            style: theme.textTheme.titleLarge!.copyWith(fontSize: 20, fontWeight: FontWeight.w700, height: 1.25),
          ),
        ),
        if (meta.isNotEmpty) ...[
          const SizedBox(height: 4),
          FitText(meta, minScale: 0.7, style: theme.textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant)),
        ],
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) => large || c.maxWidth < stackBelow
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [glyph, const SizedBox(height: 8), name])
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    glyph,
                    const SizedBox(width: 12),
                    Expanded(child: name),
                  ],
                ),
        ),
        if (card.description.isNotEmpty) ...[
          const SizedBox(height: 12),
          FitText(
            serverText(context, card.description),
            minScale: 0.7,
            style: theme.textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant, height: 1.45),
          ),
        ],
        if (facts.isNotEmpty) ...[const SizedBox(height: 14), Wrap(spacing: 6, runSpacing: 6, children: facts)],
      ],
    );
  }
}

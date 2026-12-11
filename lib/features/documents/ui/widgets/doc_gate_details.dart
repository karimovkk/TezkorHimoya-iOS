import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';

import 'package:tezkor_himoya_app/features/documents/data/models/doc_payment_gate.dart';

/// Darvoza summasi matni (so'mda yoki boshqa valyutada).
String docGateAmount(DocPaymentGate gate, String lang) => gate.currency.isEmpty || gate.currency == 'UZS'
    ? formatSom(gate.amount, lang)
    : '${formatAmount(gate.amount)} ${gate.currency}';

/// Advokat tekshiruvi to'lovi darvozasining tafsilotlari — "To'lov" kapsulasi
/// ichida: sahifalar (sokin qator) va ixtiyoriy izoh ([hint]). 2026-11-21 dan
/// Telegram so'rovi holati yo'q (to'lov Click yoki ATMOS kartasida —
/// [DocGatePayCard]).
class DocGateDetails extends StatelessWidget {
  const DocGateDetails({super.key, required this.gate, this.hint = ''});

  final DocPaymentGate gate;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4);
    final pages = [
      if (gate.pageCount > 0) l.documentsGatePages(gate.pageCount),
      if (gate.includedPages > 0) l.documentsGateIncluded(gate.includedPages),
      if (gate.extraPages > 0) l.documentsGateExtra(gate.extraPages),
    ];
    final parts = <Widget>[
      if (pages.isNotEmpty) Text(pages.join(' · '), style: muted),
      if (hint.isNotEmpty) Text(hint, style: muted),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < parts.length; i++) ...[if (i > 0) const SizedBox(height: 10), parts[i]],
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';

import '../lawyer_assist_models.dart';
import 'assist_labels.dart';

/// Har AI natijasi ostidagi kichik izoh: "AI qoralamasi, yuridik xulosa emas" (MD talabi).
class AssistNote extends StatelessWidget {
  const AssistNote({super.key, this.text});

  /// Boshqa matn (masalan, yozuv matnining izohi); null — umumiy.
  final String? text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    return Row(
      key: const ValueKey('assist-note'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(AppIcons.sparkle, size: 15, color: cs.onSurfaceVariant),
        ),
        const SizedBox(width: 6),
        Expanded(child: Text(text ?? AppLocalizations.of(context).lawyerAssistDisclaimer, style: style)),
      ],
    );
  }
}

/// Matn: `{client_name}` kabi to'ldirilmagan joylar ilova tilidagi nom bilan, ko'k fonda ajralib turadi.
class AssistRichText extends StatelessWidget {
  const AssistRichText(this.text, {super.key, this.style, this.maxLines});

  final String text;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final base = style ?? Theme.of(context).textTheme.bodyMedium!.copyWith(height: 1.45);
    final spans = <InlineSpan>[];
    var at = 0;
    for (final m in assistPlaceholder.allMatches(text)) {
      if (m.start > at) spans.add(TextSpan(text: text.substring(at, m.start)));
      spans.add(
        TextSpan(
          text: ' ${AssistLabels.variable(l, m.group(1)!)} ',
          style: TextStyle(
            color: cs.primary,
            fontWeight: FontWeight.w600,
            background: Paint()..color = cs.primary.withValues(alpha: 0.10),
          ),
        ),
      );
      at = m.end;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    return Text.rich(
      TextSpan(style: base, children: spans),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.fade,
    );
  }
}

/// "Tekshiring" qutisi: backendning xavf izohlari (kafolat, qonun moddasi, summa…) — har biri o'z qatorida.
class AssistRiskBox extends StatelessWidget {
  const AssistRiskBox({super.key, required this.notes});

  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final (bg, fg) = AppTone.warning.colors(theme.colorScheme);
    final style = theme.textTheme.bodySmall!.copyWith(color: fg, height: 1.35);
    return DecoratedBox(
      key: const ValueKey('assist-risks'),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < notes.length; i++) ...[
              if (i > 0) const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(AppIcons.warning, size: 15, color: fg),
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: Text(serverText(context, notes[i]), style: style)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kutish qatori: aylana va matn (AI javobi 5–40 s).
class AssistBusy extends StatelessWidget {
  const AssistBusy({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      key: const ValueKey('assist-busy'),
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(
        children: [
          SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: cs.primary)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}

/// Sarlavhali ro'yxat (faktlar, hujjatlar): nuqta bilan har biri o'z qatorida.
class AssistBullets extends StatelessWidget {
  const AssistBullets({super.key, required this.items, this.icon});

  final List<String> items;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.bodyMedium!.copyWith(height: 1.4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Icon(icon ?? AppIcons.dot, size: icon == null ? 14 : 16, color: cs.primary),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(serverText(context, items[i]), style: style)),
            ],
          ),
        ],
      ],
    );
  }
}

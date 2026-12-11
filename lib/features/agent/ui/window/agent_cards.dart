import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/ui/agent_ui.dart';
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/file_name_text.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';

/// Kartadagi matnlar (ilova tilida): holat, to'lov, muhimlik, sanalar.
abstract final class AgentCardText {
  static String orderStatus(AppLocalizations l, String status) {
    const fresh = {'new', 'pending', 'requested', 'pending_payment', 'sent_to_seller'};
    const done = {'completed', 'rated', 'closed'};
    const off = {'cancelled', 'rejected', 'refunded'};
    if (fresh.contains(status)) return l.agentCardOrderNew;
    if (done.contains(status)) return l.agentCardOrderDone;
    if (off.contains(status)) return l.agentCardOrderCancelled;
    return status.isEmpty ? '' : l.agentCardOrderActive;
  }

  static String payment(AppLocalizations l, String status) => switch (status) {
    'paid' || 'completed' || 'released' => l.agentCardPaid,
    'unpaid' || 'failed' => l.agentCardUnpaid,
    'pending' || 'processing' || 'held' => l.agentCardPayPending,
    _ => '',
  };

  static String priority(AppLocalizations l, String p) => switch (p) {
    'low' => l.agentCardPriorityLow,
    'normal' || 'medium' => l.agentCardPriorityNormal,
    'high' => l.agentCardPriorityHigh,
    'urgent' => l.agentCardPriorityUrgent,
    _ => '',
  };

  /// "1,9 MB" (til birliklari bilan; son va birlik bo'linmaydi).
  static String size(AppLocalizations l, int bytes) {
    if (bytes <= 0) return '';
    final units = l.workspaceSizeUnits.split('|');
    var v = bytes.toDouble();
    var i = 0;
    while (v >= 1024 && i < units.length - 1) {
      v /= 1024;
      i++;
    }
    final text = i == 0 || v >= 10 ? v.round().toString() : v.toStringAsFixed(1);
    final decimal = l.localeName.startsWith('en') ? '.' : ',';
    return '${text.replaceAll('.', decimal)}\u00A0${units[i]}';
  }

  static IconData iconOf(AgentCard c) => switch (c.kind) {
    AgentCardKind.file => fileIcon(c.title, c.mime),
    AgentCardKind.folder => AppIcons.folder,
    AgentCardKind.order => AppIcons.work,
    AgentCardKind.client => AppIcons.person,
    AgentCardKind.task => AppIcons.checklist,
    AgentCardKind.event => AppIcons.calendar,
    AgentCardKind.unknown => AppIcons.file,
  };

  static IconData fileIcon(String name, String mime) {
    final n = name.toLowerCase();
    bool ext(Iterable<String> e) => e.any(n.endsWith);
    if (mime.contains('pdf') || ext(const ['.pdf'])) return AppIcons.filePdf;
    if (mime.startsWith('image/') || ext(const ['.png', '.jpg', '.jpeg', '.heic', '.webp', '.gif'])) {
      return AppIcons.image;
    }
    if (mime.startsWith('audio/') || ext(const ['.mp3', '.m4a', '.wav', '.ogg', '.aac', '.opus'])) {
      return AppIcons.waveform;
    }
    if (mime.startsWith('video/') || ext(const ['.mp4', '.mov', '.avi', '.mkv', '.webm'])) return AppIcons.video;
    if (ext(const ['.doc', '.docx', '.odt', '.rtf'])) return AppIcons.fileWord;
    if (ext(const ['.zip', '.rar', '.7z', '.tar', '.gz'])) return AppIcons.archive;
    return AppIcons.fileDoc;
  }

  /// Karta ostidagi qisqa qatorlar (bo'sh bo'laklar tashlanadi).
  static List<String> metaOf(AppLocalizations l, AgentCard c) {
    final lang = l.localeName;
    String join(List<String> parts) => parts.where((e) => e.trim().isNotEmpty).join(' · ');
    final List<String> lines = switch (c.kind) {
      // Yo'l uzun va bo'shliqsiz bo'lishi mumkin — `/` va `_` dan keyin o'raladi (kartada [FileNameText]).
      AgentCardKind.file => [
        join([
          c.folderPath.isNotEmpty ? FileNameText.breakable(c.folderPath) : c.clientName,
          size(l, c.size),
          formatDate(c.modifiedAt),
        ]),
      ],
      AgentCardKind.folder => [
        join([c.folderPath.isNotEmpty ? FileNameText.breakable(c.folderPath) : c.clientName]),
      ],
      AgentCardKind.order => [
        join([orderStatus(l, c.status), payment(l, c.paymentStatus)]),
        join([if ((c.amount ?? 0) > 0) formatSom(c.amount!, lang), formatDate(c.createdAt)]),
      ],
      AgentCardKind.client => [
        join([
          c.activeOrders > 0 ? l.agentCardActiveOrders(c.activeOrders) : l.agentCardNoActive,
          formatDate(c.lastActivity),
        ]),
      ],
      AgentCardKind.task => [
        join([
          if (c.dueAt != null) l.agentCardDue(c.dueDayOnly ? formatDate(c.dueAt) : formatDateTime(c.dueAt)),
          priority(l, c.priority),
          if (c.status == 'done') l.agentCardTaskDone,
        ]),
      ],
      AgentCardKind.event => [
        join([formatDateTime(c.startsAt), c.location]),
      ],
      AgentCardKind.unknown => const <String>[],
    };
    return lines.where((e) => e.isNotEmpty).toList();
  }

  static String sectionTitle(AppLocalizations l, AgentCardKind k) => switch (k) {
    AgentCardKind.task => l.agentResultsTasks,
    AgentCardKind.event => l.agentResultsEvents,
    AgentCardKind.order => l.agentResultsOrders,
    AgentCardKind.file || AgentCardKind.folder => l.agentResultsFiles,
    AgentCardKind.client => l.agentResultsClients,
    AgentCardKind.unknown => l.agentResultsTitle,
  };
}

/// Chatdagi karta: belgi, nom (foydalanuvchi ma'lumoti — o'girilmaydi), qisqa qatorlar va o'ngda «Ochish» doirasi.
/// Butun karta bosiladi.
class AgentCardTile extends StatelessWidget {
  const AgentCardTile({super.key, required this.card, required this.onOpen});

  final AgentCard card;

  /// null — kartani ochib bo'lmaydi (sahifa hisobga yopiq): doira chizilmaydi.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final meta = AgentCardText.metaOf(l, card);
    final title = card.title.isEmpty ? AgentCardText.sectionTitle(l, card.kind) : card.title;
    // Fayl nomi bo'shliqsiz uzun bo'lishi mumkin ("ijara_shartnomasi_….pdf") — so'z o'rtasidan emas, `_ . -` dan o'raladi.
    final file = card.kind == AgentCardKind.file && card.title.isNotEmpty;
    final titleStyle = theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700);
    final metaStyle = theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant);
    return Semantics(
      button: onOpen != null,
      label: onOpen == null ? null : '${l.agentCardOpen}: $title',
      excludeSemantics: onOpen != null,
      child: Material(
        color: cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.55)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('agent-card-${card.kind.name}-${card.id}'),
          onTap: onOpen,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Row(
                children: [
                  Icon(AgentCardText.iconOf(card), size: 24, color: cs.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (file) FileNameText(card.title, style: titleStyle) else FitText(title, style: titleStyle),
                        for (final m in meta) ...[
                          const SizedBox(height: 2),
                          if (file) FileNameText(m, breaks: false, style: metaStyle) else FitText(m, style: metaStyle),
                        ],
                        if (card.snippet.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          FitText(
                            '«${card.snippet}»',
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: cs.onSurface.withValues(alpha: 0.85),
                              fontStyle: FontStyle.italic,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (onOpen != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: cs.primary.withValues(alpha: 0.22)),
                      child: Icon(AppIcons.arrowUpRight, size: 18, color: cs.onSurface),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartalar ustma-ust ([gap] oraliq bilan).
class AgentCardList extends StatelessWidget {
  const AgentCardList({super.key, required this.cards, required this.openOf});

  final List<AgentCard> cards;

  /// Karta uchun ochish amali (null — ochib bo'lmaydi).
  final VoidCallback? Function(AgentCard card) openOf;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < cards.length; i++) ...[
        if (i > 0) const SizedBox(height: 8),
        AgentCardTile(card: cards[i], onOpen: openOf(cards[i])),
      ],
    ],
  );
}

/// Ko'p natija (`show_results`, bugungi reja): bo'limlar bo'yicha, har qator — «Ochish».
class AgentResultsView extends StatelessWidget {
  const AgentResultsView({super.key, required this.results, required this.openOf});

  final AgentResults results;
  final VoidCallback? Function(AgentCard card) openOf;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final r = results;
    return Column(
      key: ValueKey('agent-results-${r.actionId}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < r.sections.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          Semantics(
            header: true,
            child: FitText(
              AgentCardText.sectionTitle(l, r.sections[i].kind),
              style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 8),
          AgentCardList(cards: r.sections[i].items, openOf: openOf),
        ],
        if (r.total > r.shown) ...[
          const SizedBox(height: 8),
          FitText(
            l.agentResultsShown(r.shown, r.total),
            style: theme.textTheme.bodySmall!.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

/// Taklif tugmalari ("Ekranda ochaymi?"): bosilsa matni yangi savol bo'lib ketadi. Bir nechta bo'lsa — teng enli,
/// sig'masa ustma-ust (yolg'iz tugma qolmaydi).
class AgentSuggestionChips extends StatelessWidget {
  const AgentSuggestionChips({super.key, required this.items, required this.onTap, this.enabled = true});

  final List<AgentSuggestion> items;
  final ValueChanged<AgentSuggestion> onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    Widget chip(AgentSuggestion s) => Material(
      color: cs.primary.withValues(alpha: 0.2),
      shape: StadiumBorder(side: BorderSide(color: cs.primary.withValues(alpha: 0.7))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('agent-suggestion-${s.label}'),
        onTap: enabled ? () => onTap(s) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(AppIcons.sparkle, size: 18, color: cs.onSurface),
                const SizedBox(width: 8),
                Flexible(
                  child: FitText(
                    s.label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w700, color: cs.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[if (i > 0) const SizedBox(height: 8), chip(items[i])],
      ],
    );
  }
}

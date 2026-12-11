import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/even_actions.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/core/widgets/inline_action.dart';
import 'package:tezkor_himoya_app/features/sos/data/models/sos_request.dart';
import 'package:tezkor_himoya_app/features/sos/ui/sos_labels.dart';

/// "Murojaatlarim" qatori (2026-11-23): chapda vaziyat turining fonsiz belgisi,
/// nomi, holati va vaqti, advokat ismi (bo'lsa); ostida amallar — "Chatni
/// ochish" (chat xonasi bo'lsa) va qizil "Bekor qilish" (murojaat yakunlanmagan
/// bo'lsa). Yakunlangan murojaat kulrang belgida. Hech narsa "…" bilan
/// kesilmaydi, tugmalar 48 pt.
class SosHistoryTile extends StatelessWidget {
  const SosHistoryTile({super.key, required this.request, this.onChat, this.onCancel, this.cancelling = false});

  final SosRequest request;

  /// null — chat tugmasi yo'q.
  final VoidCallback? onChat;

  /// null — bekor qilish tugmasi yo'q.
  final VoidCallback? onCancel;

  /// Shu murojaat bekor qilinmoqda.
  final bool cancelling;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final r = request;
    final finished = r.isFinished;
    final when = formatDateTime(r.createdAt);
    final status = sosStatusLabel(l, r.status);
    final duty = r.dutyName ?? '';
    final chat = onChat;
    final cancel = onCancel;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(icon: sosCategoryIcon(r.category), size: 40, color: finished ? cs.onSurfaceVariant : null),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sosCategoryLabel(l, r.category),
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
                    ),
                    const SizedBox(height: 3),
                    _StatusLine(
                      status: status,
                      when: when,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: finished ? cs.onSurfaceVariant : cs.primary,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                    if (duty.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        l.sosHistoryLawyer(duty),
                        style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (chat != null || cancel != null) ...[
            const SizedBox(height: 10),
            // Teng kataklar (2026-12-03): tor ekranda «Bekor qilish» yolg'iz pastga tushib qolmaydi.
            EvenActions(
              children: [
                if (chat != null)
                  InlineAction(label: l.sosOpenChat, icon: AppIcons.chat, chevron: false, onPressed: chat),
                if (cancel != null)
                  TextButton.icon(
                    onPressed: cancelling ? null : cancel,
                    style: TextButton.styleFrom(
                      foregroundColor: cs.error,
                      minimumSize: const Size(48, InlineAction.height),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: cancelling
                        ? SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: cs.error),
                          )
                        : const Icon(AppIcons.cancel, size: 18),
                    label: Text(l.sosHistoryCancel),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Holat va vaqt: bir qatorga sig'sa — "holat · vaqt", aks holda ustma-ust
/// (yolg'iz "·" qolmaydi, sana va soat bo'linmaydi).
class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.status, required this.when, required this.style});

  final String status;
  final String when;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (when.isEmpty) return Text(status, style: style);
    // Sana va soat orasida bo'linmas bo'shliq.
    final time = when.replaceAll(' ', '\u00A0');
    final line = '$status\u00A0· $time';
    return LayoutBuilder(
      builder: (context, box) {
        final painter = TextPainter(
          text: TextSpan(text: line, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout(maxWidth: box.maxWidth);
        final fits = !painter.didExceedMaxLines;
        painter.dispose();
        if (fits) return Text(line, style: style);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(status, style: style),
            Text(time, style: style),
          ],
        );
      },
    );
  }
}

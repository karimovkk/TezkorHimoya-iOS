import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/lawyer_profile/balanced_text.dart';

import '../agent_providers.dart';

/// «AI yordamchi» kirish kartasi (TH AI tabi, halqa ostida; 2026-12-07). Yagona kirish nuqtasi: biror agent
/// imkoniyati yoqilgan bo'lsagina chiziladi, kutilayotgan tasdiqlash bo'lsa — soni bilan.
class AgentEntryCard extends ConsumerWidget {
  const AgentEntryCard({super.key});

  static const cardKey = ValueKey('agent-entry');

  /// Izoh — faqat yoqilgan imkoniyatlar (backendda har biri o'z bayrog'i ortida; yo'q narsa aytilmaydi):
  /// "Matnli va ovozli suhbat, tasdiqlashlar va sozlamalar" (matnli suhbat yopiq — "Ovozli suhbat, …"), faqat
  /// sozlamalar bo'lsa — "Sozlamalar".
  static String leadOf(
    AppLocalizations l, {
    required bool voice,
    required bool approvals,
    required bool settings,
    bool chat = false,
  }) {
    final parts = [
      if (voice && chat)
        l.agentEntryTalk
      else if (voice)
        l.agentEntryVoice
      else if (chat)
        l.agentEntryChat,
      if (approvals) l.agentEntryApprovals,
      if (settings) l.agentEntrySettings,
    ];
    if (parts.isEmpty) return '';
    final text = parts.length == 1
        ? parts.single
        : l.agentEntryJoin(parts.sublist(0, parts.length - 1).join(', '), parts.last);
    return text[0].toUpperCase() + text.substring(1);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(agentHubVisibleProvider)) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final analytics = ref.watch(agentAnalyticsProvider).value;
    final pending = analytics?.pendingApprovals ?? 0;
    final lead = pending > 0
        ? l.agentEntryPending(pending)
        : leadOf(
            l,
            voice: ref.watch(agentVoiceInfoProvider).value != null,
            chat: ref.watch(agentChatAvailableProvider).value == true,
            approvals: analytics != null,
            settings:
                ref.watch(outreachSettingsProvider).value != null || ref.watch(trainingConsentProvider).value != null,
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Material(
        color: cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: cardKey,
          onTap: () => context.push(Routes.agent),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(AppIcons.robot, size: 28, color: cs.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l.agentTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                        if (lead.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          // Qatorlar teng, oxirida yolg'iz so'z yoki son qolmaydi ("Ждут подтверждения: 2").
                          BalancedText(
                            lead,
                            textAlign: TextAlign.start,
                            style: (theme.textTheme.bodySmall ?? const TextStyle()).copyWith(
                              color: pending > 0 ? cs.primary : cs.onSurfaceVariant,
                              fontWeight: pending > 0 ? FontWeight.w600 : null,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(AppIcons.chevronRight, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

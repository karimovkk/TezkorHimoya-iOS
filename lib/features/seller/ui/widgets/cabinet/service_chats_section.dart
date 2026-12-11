import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/seller_lock_sheet.dart' show sellerChatsLock;

import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_orders_controller.dart';

/// Xizmat sahifasidagi "Shu xizmat bo'yicha chatlar" (2026-11-26, egasi: "xizmat detail ichida chatga o'tish
/// chiqmayapti"): shu xizmatning chat xonasi bor eng yangi 3 ta buyurtmasi — mijoz ismi, ISH raqami va "›".
/// Bosilsa chat sahifa ustida ochiladi. Xabarlar hisobga yopiq bo'lsa yoki buyurtma yo'q bo'lsa — chizilmaydi.
/// Ma'lumot — "Buyurtmalar" bilan bitta ro'yxat ([sellerOrdersProvider]; yangi so'rov yo'q).
class ServiceChatsSection extends ConsumerWidget {
  const ServiceChatsSection({super.key, required this.serviceId, this.gap = 0});

  final String serviceId;

  /// Bo'lim ustidagi oraliq (bo'lim chizilmasa — u ham yo'q).
  final double gap;

  static const shown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (serviceId.isEmpty || sellerChatsLock(ref.watch(sessionProvider)) != null) return const SizedBox.shrink();
    final items = ref.watch(sellerOrdersProvider).value?.items ?? const <SellerOrder>[];
    final rows = [
      for (final o in items)
        if (o.serviceId == serviceId && o.roomId.isNotEmpty) o,
    ]..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
    if (rows.isEmpty) return const SizedBox.shrink();
    final shownRows = rows.take(shown).toList();
    return Padding(
      key: const ValueKey('svc-chats'),
      padding: EdgeInsets.only(top: gap),
      // Xizmat sahifasidagi bo'limlar kabi: qalin sarlavha va oq karta, qatorlar orasida ingichka chiziq
      // (2026-12-04, egasi shu bo'limni yoqtirgan — ko'rinishi o'zgarmagan, faqat kartaga olingan).
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Semantics(
              header: true,
              child: Text(
                l.sellerServicesV3Chats,
                style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, o) in shownRows.indexed) ...[
                  if (i > 0)
                    Divider(height: 1, thickness: 1, indent: 50, color: cs.outlineVariant.withValues(alpha: 0.6)),
                  InkWell(
                    key: ValueKey('svc-chat-${o.id}'),
                    // Chat xizmat sahifasi ustida ochiladi, "orqaga" — shu sahifaga.
                    onTap: () => openRoute(context, Routes.sellerChat(o.roomId)),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 60),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                        child: Row(
                          children: [
                            Icon(AppIcons.chatText, size: 22, color: cs.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  FitText(
                                    o.clientName.isNotEmpty ? o.clientName : l.sellerServicesV3ChatClient,
                                    minScale: 0.7,
                                    style: theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  if (o.workId.isNotEmpty)
                                    Text(
                                      o.workId,
                                      style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                                    ),
                                ],
                              ),
                            ),
                            Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

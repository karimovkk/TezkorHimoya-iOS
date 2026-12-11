import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/lawyers/logic/private_chat_controller.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/private_chat_panel.dart';

/// Profil pastidagi qotirilgan panel: chapda "Chat" (och tugma — maxfiy chat
/// oynasini ochadi), o'ngda asosiy amal ("Xizmat tanlash" yoki "Sotib olish").
///
/// Xususiy chat holatini shu panel kuzatadi: to'lov kutilayotgan bo'lsa,
/// tugmada sariq nuqta chiqadi va oyna qayta ochilganda holat saqlanadi.
class LawyerDetailBottomBar extends ConsumerWidget {
  const LawyerDetailBottomBar({
    super.key,
    required this.sellerUserId,
    required this.showChat,
    this.primaryLabel,
    this.onPrimary,
  });

  final String sellerUserId;
  final bool showChat;

  /// null — asosiy tugma yo'q.
  final String? primaryLabel;
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final payment = showChat ? ref.watch(privateChatProvider(sellerUserId)).payment : null;
    final waiting = payment != null && payment.isPending;
    final primary = primaryLabel;

    final chatStyle = FilledButton.styleFrom(
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      backgroundColor: cs.primary.withValues(alpha: dark ? 0.18 : 0.1),
      foregroundColor: cs.primary,
    );
    void openChat() => PrivateChatPanel.show(context, sellerUserId: sellerUserId);
    Widget badge(Widget child) =>
        Badge(isLabelVisible: waiting, smallSize: 10, backgroundColor: cs.primary, child: child);
    final chat = badge(
      FilledButton.icon(
        style: chatStyle,
        onPressed: openChat,
        icon: const Icon(AppIcons.chat, size: 20),
        // Qisqa nom ("Chat"): to'liq nomi va narxi oynada.
        label: Text(l.lawyersChannelChat, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
    // Tor ekran / katta matn: asosiy tugma nomining eng uzun so'zi sig'masa,
    // "Chat" — faqat belgili kvadrat tugma (nomi ekran o'quvchida).
    final chatCompact = badge(
      Semantics(
        button: true,
        label: l.lawyersChannelChat,
        excludeSemantics: true,
        child: FilledButton(
          style: chatStyle.copyWith(
            minimumSize: const WidgetStatePropertyAll(Size(56, 52)),
            padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          ),
          onPressed: openChat,
          child: const Icon(AppIcons.chat, size: 22),
        ),
      ),
    );

    bool roomy(double width) {
      if (!showChat || primary == null) return true;
      final scaler = MediaQuery.textScalerOf(context);
      final direction = Directionality.of(context);
      final style = theme.textTheme.labelLarge;
      double measure(String text, {bool word = false}) {
        final p = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: direction,
          textScaler: scaler,
        )..layout();
        final w = word ? p.minIntrinsicWidth : p.width;
        p.dispose();
        return w;
      }

      final chatWidth = 36 + scaler.scale(20) + 8 + measure(l.lawyersChannelChat);
      final primaryWord = measure(primary, word: true) + 40;
      return chatWidth + 10 + primaryWord <= width;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? cs.surfaceContainerLow : cs.surface,
        border: dark ? Border(top: BorderSide(color: cs.outlineVariant)) : null,
        boxShadow: dark
            ? null
            : [BoxShadow(color: cs.shadow.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                // Asosiy tugma bo'lsa — chat o'z kengligida, bo'lmasa butun qator.
                if (showChat) primary != null ? (roomy(box.maxWidth) ? chat : chatCompact) : Expanded(child: chat),
                if (showChat && primary != null) const SizedBox(width: 10),
                if (primary != null)
                  Expanded(
                    // Nomi kesilmaydi (tor ekran, katta matn — o'raladi).
                    child: WideButton(label: primary, onPressed: onPrimary),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

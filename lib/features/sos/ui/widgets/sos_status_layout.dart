import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/fade_slide_in.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';

/// Holat sahifalari (ulanmoqda, topildi, qabul qilindi, xato) uchun umumiy
/// joylashuv: o'rtada katta belgi, sarlavha, izoh va amallar. Joy yetmasa
/// suriladi (tor ekran, katta matn); keng ekranda 440 pt dan oshmaydi.
class SosStatusLayout extends StatelessWidget {
  const SosStatusLayout({super.key, required this.badge, required this.title, this.message, this.children = const []});

  final Widget badge;
  final String title;
  final String? message;
  final List<Widget> children;

  static const _padding = EdgeInsets.fromLTRB(20, 16, 20, 24);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = this.message;
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          padding: _padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: math.max(0, c.maxHeight - _padding.vertical)),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: badge),
                    // Holat belgisining shaffof hoshiyasi hisobga olinadi.
                    SizedBox(height: badge is IconBadge ? IconBadge.gapBelow((badge as IconBadge).size) : 20),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 60),
                      child: Semantics(
                        liveRegion: true,
                        header: true,
                        child: Text(title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
                      ),
                    ),
                    if (message != null && message.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 100),
                        child: Text(
                          message,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                    if (children.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 150),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_style.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/widgets/service_action_button.dart';

/// Xizmat sahifasining pastki qotirilgan paneli: tepadagi asosiy tugma
/// ekrandan chiqib ketganda pastdan sirpanib chiqadi (o'sha nom, o'sha amal),
/// tugma yana ko'ringanda yashiriladi. Yashirin panel bosilmaydi va ekran
/// o'quvchiga ko'rinmaydi. "Harakatni kamaytirish"da — darhol.
class ServiceDetailBottomBar extends StatelessWidget {
  const ServiceDetailBottomBar({super.key, required this.visible, required this.label, required this.onPressed});

  final bool visible;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final duration = motionOf(context);
    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: AnimatedSlide(
          offset: Offset(0, visible ? 0 : 1),
          duration: duration,
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: duration,
            curve: Curves.easeOutCubic,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: dark ? cs.surfaceContainerLow : cs.surface,
                border: dark ? Border(top: BorderSide(color: cs.outlineVariant)) : null,
                boxShadow: dark
                    ? null
                    : [
                        BoxShadow(
                          color: cs.shadow.withValues(alpha: 0.06),
                          blurRadius: 16,
                          offset: const Offset(0, -4),
                        ),
                      ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: ServiceActionButton(
                    key: const ValueKey('service-sticky-cta'),
                    label: label,
                    onPressed: onPressed,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

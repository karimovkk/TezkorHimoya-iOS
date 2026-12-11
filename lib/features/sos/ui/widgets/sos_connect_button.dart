import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';

/// Asosiy "Navbatchi advokatga ulanish" tugmasi. Shoshilinch amal nomi hech
/// qachon "…" bilan kesilmaydi: belgi bilan bir qatorga sig'sa — belgi va
/// nom; sig'masa — belgisiz; u ham sig'masa (tor ekran, katta matn) — nom
/// o'rtada bir necha qatorga o'raladi va tugma balandlashadi.
class SosConnectButton extends StatelessWidget {
  const SosConnectButton({super.key, required this.label, required this.onPressed});

  final String label;

  /// null — nofaol (so'rov ketyapti).
  final VoidCallback? onPressed;

  static const _iconSize = 20.0;
  static const _gap = 8.0;
  static const _padding = EdgeInsets.symmetric(horizontal: 20, vertical: 12);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style =
        theme.filledButtonTheme.style?.textStyle?.resolve(const <WidgetState>{}) ?? theme.textTheme.labelLarge;
    return LayoutBuilder(
      builder: (context, c) {
        final painter = TextPainter(
          text: TextSpan(text: label, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final width = painter.width;
        painter.dispose();
        final room = c.maxWidth - _padding.horizontal;
        final text = Text(label, textAlign: TextAlign.center);
        return SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(padding: _padding),
            onPressed: onPressed,
            child: width + _iconSize + _gap <= room
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(AppIcons.sos, size: _iconSize),
                      const SizedBox(width: _gap),
                      Flexible(child: text),
                    ],
                  )
                : text,
          ),
        );
      },
    );
  }
}

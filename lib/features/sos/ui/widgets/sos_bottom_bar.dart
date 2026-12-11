import 'package:material_ui/material_ui.dart';

/// Pastga mahkamlangan asosiy tugma paneli: ekran foni, ustida ingichka
/// chiziq, pastki xavfsiz hudud hisobga olinadi; klaviatura ochiq bo'lsa
/// u bilan birga ko'tariladi. [hint] — tugma ostidagi izoh.
///
/// Klaviatura ochiqligida joy tejash uchun izohni chaqiruvchi bermaydi
/// (`SosFormView.keyboardOpen`): panel Scaffold tanasida turadi, u yerda
/// pastki viewInsets doim 0 — klaviaturani o'zi aniqlay olmaydi.
class SosBottomBar extends StatelessWidget {
  const SosBottomBar({super.key, required this.child, this.hint});

  final Widget child;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = this.hint;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7))),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              child,
              if (hint != null) ...[
                const SizedBox(height: 8),
                Text(hint, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

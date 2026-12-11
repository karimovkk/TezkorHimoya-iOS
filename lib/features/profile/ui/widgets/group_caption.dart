import 'package:material_ui/material_ui.dart';

/// Guruh sarlavhasi (`MenuGroup` sarlavhasi uslubida: qalin oddiy yozuv — 2026-12-03, kulrang KATTA HARF emas) va
/// ixtiyoriy qisqa izoh. Karta ichida bo'lmagan ro'yxatlar uchun.
class GroupCaption extends StatelessWidget {
  const GroupCaption({super.key, required this.title, this.lead});

  final String title;
  final String? lead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          if (lead != null && lead!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(lead!, style: theme.textTheme.bodySmall?.copyWith(color: muted, height: 1.35)),
          ],
        ],
      ),
    );
  }
}

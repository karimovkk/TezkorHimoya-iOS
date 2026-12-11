import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/widgets/app_card.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/tinted_glyph.dart';

/// Ro'yxat ichidagi bo'sh holat — glifli oq karta (2026-11-24, egasi: "yetim
/// elementlar bo'lmasin" — yolg'iz suzib yurgan matn yoki tugma o'rniga):
/// tepada fonsiz glif ([image] — `assets/images/…png`, yoki [icon]), ixtiyoriy
/// qalin sarlavha ([title]), kulrang izoh ([text]) va bitta amal ([action]).
/// Hech narsa "…" bilan kesilmaydi, so'z o'rtasidan bo'linmaydi.
class WorkEmptyCard extends StatelessWidget {
  const WorkEmptyCard({super.key, required this.text, this.title, this.image, this.icon, this.action})
    : assert(image != null || icon != null, 'WorkEmptyCard: image yoki icon kerak');

  final String text;
  final String? title;
  final String? image;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final head = title;
    final act = action;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: TintedGlyph(image: image, icon: icon, size: 46),
          ),
          const SizedBox(height: 12),
          if (head != null && head.isNotEmpty) ...[
            Semantics(
              header: true,
              child: FitText(
                head,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 4),
          ],
          FitText(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant, height: 1.4),
          ),
          if (act != null) ...[const SizedBox(height: 16), act],
        ],
      ),
    );
  }
}

/// Ro'yxat ichidagi guruh sarlavhasi: fonsiz glif ([image]; null — glifsiz, kulrang kichik guruh) va nom.
///
/// 2026-12-02 (egasi: "bekor qilingan yoki shunga o'xshash sonlarni chiqarmasin; yoki sonini to'g'risiga qo'yish
/// kerak, oxiri bo'sh bo'lib qolmasin"): son nomga "· 9" bo'lib yopishmaydi. [count] berilsa (faqat javob
/// kutayotgan va faol guruhlarda) — qatorning o'ng chetida kichik och ko'k kapsula; yakunlangan va bekor
/// qilinganlarda son yo'q.
class WorkGroupHead extends StatelessWidget {
  const WorkGroupHead({super.key, required this.title, this.count, this.image, this.icon});

  final String title;

  /// O'ng chetdagi son; null — son yo'q.
  final int? count;

  /// Guruh glifi (rasm) yoki [icon] — ikkalasi null bo'lsa, sarlavha kulrang va glifsiz.
  final String? image;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final glyph = image;
    final mark = icon;
    final n = count;
    final style = glyph == null && mark == null
        ? theme.textTheme.titleSmall!.copyWith(color: cs.onSurfaceVariant)
        : theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700);
    return Semantics(
      header: true,
      label: n == null ? title : '$title, $n',
      excludeSemantics: true,
      child: Row(
        children: [
          if (glyph != null || mark != null) ...[
            TintedGlyph(image: glyph, icon: glyph == null ? mark : null, size: 20),
            const SizedBox(width: 8),
          ],
          Expanded(child: FitText(title, minScale: 0.6, style: style)),
          if (n != null) ...[
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(999)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 28),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  child: Text(
                    '$n',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium!.copyWith(
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

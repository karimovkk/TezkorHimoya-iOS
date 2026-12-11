import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';

/// Tariflar sahifasining tepasi (tungi): chapda "orqaga", o'rtada oila
/// tanlagichi ([switcher]; tor ekran yoki katta matnda sahifa uni kontent
/// boshiga qo'yadi), o'ngda to'lovlar tarixi ([onHistory]). Tugmalar — 40 pt
/// shisha doira, bosish maydoni 48 pt.
///
/// [title] — sahifa nomi ("Tariflar"): tanlagich yo'q bo'lsa o'rtada yoziladi,
/// bor bo'lsa — faqat ekran o'quvchi uchun (sahifa ochilganda shu nom aytiladi).
class PlansTopBar extends StatelessWidget {
  const PlansTopBar({
    super.key,
    required this.backTooltip,
    required this.title,
    this.switcher,
    this.history,
    this.onHistory,
    this.trailing,
  });

  final String backTooltip;
  final String title;
  final Widget? switcher;

  /// To'lovlar tarixi tugmasining nomi (ekran o'quvchi va maslahat).
  final String? history;
  final VoidCallback? onHistory;

  /// Tarix tugmasi yo'q bo'lsa o'ng tomonda (masalan, skelet doirasi).
  final Widget? trailing;

  /// Tugmalar va oraliqlar egallaydigan en (tanlagich uchun qolgani —
  /// sahifa en − shu).
  static const sideWidth = 4 + 48 + 2 + 2 + 48 + 4.0;

  /// Qator balandligi (tanlagich bitta qatorga sig'sa).
  static const height = 56.0;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final history = this.history;
    final switcher = this.switcher;
    final white = Theme.of(context).colorScheme.onPrimary;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: height),
      child: Row(
        children: [
          const SizedBox(width: 4),
          if (canPop)
            _RoundButton(icon: AppIcons.back, tooltip: backTooltip, onTap: () => Navigator.of(context).maybePop())
          else
            const SizedBox(width: 48),
          const SizedBox(width: 2),
          Expanded(
            child:
                switcher ??
                Semantics(
                  header: true,
                  namesRoute: true,
                  child: FitText(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppText.display,
                      fontSize: 17,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: white,
                    ),
                  ),
                ),
          ),
          const SizedBox(width: 2),
          if (history != null && onHistory != null)
            _RoundButton(icon: AppIcons.receipt, tooltip: history, onTap: onHistory!)
          else
            SizedBox.square(dimension: 48, child: trailing),
          const SizedBox(width: 4),
        ],
      ),
    );
    if (switcher == null) return row;
    // Nom ko'rinmaydi (o'rtada tanlagich) — sahifa nomi ekran o'quvchi uchun qatorning o'zida.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      header: true,
      namesRoute: true,
      label: title,
      child: row,
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final white = Theme.of(context).colorScheme.onPrimary;
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          label: tooltip,
          child: InkResponse(
            onTap: onTap,
            radius: 24,
            child: SizedBox.square(
              dimension: 48,
              child: Center(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                    border: Border.all(color: white.withValues(alpha: 0.1)),
                  ),
                  child: Icon(icon, size: 20, color: white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

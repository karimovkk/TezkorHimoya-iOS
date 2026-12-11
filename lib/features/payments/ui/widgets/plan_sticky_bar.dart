import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_text.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/billing_period.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/subscription_plan.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_pricing.dart';
import 'package:tezkor_himoya_app/features/payments/logic/plan_quote_controller.dart';
import 'package:tezkor_himoya_app/features/payments/ui/payments_text.dart';

/// Pastki panel (xizmat sahifasidagi naqsh): ko'rinib turgan kartaning
/// tugmasi ekrandan chiqsa — tarif nomi, oylik narxi va "Tarifni tanlash".
///
/// Panel ixcham qoladi (kichik ekran va katta matnda ham sahifa o'qiladi):
/// matn ichida ko'pi bilan ×[maxTextScale]; nom ko'pi bilan ikki qatorda
/// (sig'masa [_nameMinScale] gacha kichrayadi, undan ham sig'masa — yozilmaydi,
/// ekran o'quvchi baribir aytadi); narx — bitta bo'linmas qator, tugma yozuvi
/// ham bir qatorda (kerak bo'lsa kichrayadi). "…" yo'q.
class PlanStickyBar extends ConsumerWidget {
  const PlanStickyBar({
    super.key,
    required this.plan,
    required this.period,
    required this.quoted,
    required this.onChoose,
  });

  final SubscriptionPlan plan;
  final BillingPeriod period;
  final bool quoted;
  final VoidCallback onChoose;

  /// Panel ichidagi matn kattaligi chegarasi (tizim matni ×2 bo'lsa ham).
  static const maxTextScale = 1.3;

  /// Nom ikki qatorga sig'ishi uchun shrift shu ulushgacha kichrayadi.
  static const _nameMinScale = 0.8;

  /// Nom qatorlari chegarasi.
  static const _nameMaxLines = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(langCodeProvider);
    final quote = quoted && !plan.isFree ? ref.watch(planQuoteProvider((planId: plan.id, period: period))).value : null;
    final pricing = quoted ? PlanPricing.of(plan, period, quote) : PlanPricing.listed(plan, period);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxTextScale,
      child: Builder(builder: (context) => _bar(context, pricing, lang)),
    );
  }

  Widget _bar(BuildContext context, PlanPricing pricing, String lang) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final white = cs.onPrimary;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final name = planNameOf(l, plan);
    final price = keepDigitsTogether(l.paymentsPerMonth(formatSom(pricing.perMonth, lang)));
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottom),
      decoration: BoxDecoration(
        color: AppColors.nightBar(cs),
        border: Border(top: BorderSide(color: white.withValues(alpha: 0.1))),
      ),
      child: Row(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final nameStyle = DefaultTextStyle.of(context).style.merge(
                  TextStyle(fontFamily: AppText.display, fontSize: 15, fontWeight: FontWeight.w700, color: white),
                );
                final k = _nameScale(context, name, nameStyle, c.maxWidth);
                return Semantics(
                  // Nom ko'rinmasa ham ekran o'quvchi aytadi.
                  label: k == null ? name : null,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (k != null) Text(name, style: FitText.scaled(nameStyle, k)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          price,
                          maxLines: 1,
                          style: TextStyle(fontFamily: AppText.body, fontSize: 13, color: white.withValues(alpha: 0.7)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          // Tugma ekranning yarmidan oshmaydi; yozuvi bir qatorda (sig'masa kichrayadi).
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.5),
            child: FilledButton(
              onPressed: onChoose,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                backgroundColor: white,
                foregroundColor: AppColors.brandInk,
                shape: const StadiumBorder(),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l.paymentsChoose,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: AppText.display, fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Nom ko'pi bilan [_nameMaxLines] qatorga (so'z bo'linmay) sig'adigan shrift ulushi; [_nameMinScale] dan
  /// kichik kerak bo'lsa — null (nom yozilmaydi).
  static double? _nameScale(BuildContext context, String text, TextStyle style, double maxWidth) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    try {
      for (var k = 1.0; k >= _nameMinScale - 0.001; k -= 0.05) {
        painter
          ..text = TextSpan(text: text, style: FitText.scaled(style, k))
          ..layout(maxWidth: maxWidth);
        if (painter.computeLineMetrics().length <= _nameMaxLines && painter.minIntrinsicWidth <= maxWidth) return k;
      }
      return null;
    } finally {
      painter.dispose();
    }
  }
}

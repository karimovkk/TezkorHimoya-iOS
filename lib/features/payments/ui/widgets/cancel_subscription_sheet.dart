import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/state_motion.dart';

/// "Obuna bekor qilinsinmi?" — pastdan chiqadigan bitta tasdiq (umumiy
/// [ActionSheet]; Material dialog emas). [until] — tarif tugash sanasi ('' —
/// noma'lum). Natija: true — bekor qilish; oyna yopilsa yoki "Obunani
/// qoldirish" — false.
Future<bool> showCancelSubscriptionSheet(BuildContext context, {required String until}) async {
  final ok = await showActionSheet<bool>(context, builder: (_) => _CancelSheet(until: until));
  return ok ?? false;
}

class _CancelSheet extends StatelessWidget {
  const _CancelSheet({required this.until});

  final String until;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    return Padding(
      // Uy chizig'i ustida.
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Bekor qilish savoli: toj uchqunlar bilan "chaqnamaydi" (bu quvonch emas) — sokin suzadi.
          // Shuning uchun belgi [ActionSheet] ga berilmaydi (u ma'noga mos harakatni tanlay olmaydi).
          IconBadge(icon: AppIcons.duoCrown, size: 64, color: cs.error, motion: StateMotion.float),
          const SizedBox(height: 8),
          Flexible(
            child: ActionSheet(
              danger: true,
              title: l.paymentsCancelTitle,
              lead: until.isEmpty ? l.paymentsCancelText : l.paymentsCancelTextUntil(until),
              confirmLabel: l.paymentsCancelConfirm,
              onConfirm: () => Navigator.of(context).pop(true),
              cancelLabel: l.paymentsCancelKeep,
              onCancel: () => Navigator.of(context).pop(false),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/reason_sheet.dart';

import 'package:tezkor_himoya_app/features/support/logic/support_text.dart';

/// Yakunlangan suhbatni qayta ochish (2026-11-23 — ilovaning yagona sabab oynasi, [showReasonSheet]; 2026-12-02
/// dan to'liq sahifa): glif va izoh kartasi, ixtiyoriy izoh maydoni, pastda "Qayta ochish". [onReopen] sahifaning
/// o'zida bajariladi: so'rov paytida orqaga qaytilmaydi, xato — sahifada; muvaffaqiyatda `true`. Yozilgan izoh
/// tasodifan yo'qolmasin — chiqishdan oldin so'raladi.
Future<bool> showSupportReopenSheet(
  BuildContext context, {
  required Future<void> Function(String reason) onReopen,
}) async {
  final l = AppLocalizations.of(context);
  final ok = await showReasonSheet(
    context,
    icon: AppIcons.duoChatText,
    title: l.supportReopenDo,
    lead: l.sheetsReopenHelp,
    label: l.sheetsReopenLabel,
    hint: l.supportReopenHint,
    maxLength: supportReasonMax,
    confirmLabel: l.supportReopen,
    busyLabel: l.sheetsReopenBusy,
    keepLabel: l.commonBack,
    submit: (_, reason) => onReopen(reason),
  );
  return ok ?? false;
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_hotline_card.dart';
import 'package:tezkor_himoya_app/features/sos/ui/widgets/sos_status_layout.dart';

/// So'rov yuborilmadi. Web bu holatda ham "qabul qilindi" deydi — ilova
/// ATAYLAB aytmaydi: xato sababi, ishonch telefoni (eng ishonchli yo'l),
/// "Qayta urinish" (o'sha tur va matn bilan) va formaga qaytish.
class SosFailedView extends StatelessWidget {
  const SosFailedView({super.key, required this.error, required this.onRetry, required this.onEdit});

  final Object? error;
  final VoidCallback onRetry;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final e = error;
    final offline = e is ApiError && e.isNetwork;
    final reason = e is ApiError && e.isRouteMissing ? l.sosUnavailable : errorText(context, e);
    return SosStatusLayout(
      badge: IconBadge(
        icon: offline ? AppIcons.duoOffline : AppIcons.duoWarning,
        color: offline ? cs.onSurfaceVariant : cs.error,
        size: 88,
      ),
      title: l.sosFailedTitle,
      message: reason.isEmpty ? l.commonServerError : reason,
      children: [
        Text(
          l.sosFailedHotline,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, height: 1.4),
        ),
        const SizedBox(height: 12),
        const SosHotlineCard(),
        const SizedBox(height: 16),
        AppButton(label: l.commonRetry, icon: AppIcons.refresh, onPressed: onRetry),
        const SizedBox(height: 4),
        Center(
          child: TextButton(onPressed: onEdit, child: Text(l.sosEdit)),
        ),
      ],
    );
  }
}

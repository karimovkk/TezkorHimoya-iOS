import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_colors.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/features/lawyer_ai/logic/lawyer_ai_failure.dart';
import 'package:tezkor_himoya_app/core/widgets/ai_chat/ai_chat_reply_frame.dart';

/// Savolga javob olinmadi — sababi va bitta amal:
/// - to'xtatildi, internet yo'q, juda uzoq kutildi, so'rovlar ko'p — kulrang,
///   "Qayta urinish";
/// - TH AI javob bera olmadi va boshqa xato — qizil, "Qayta urinish";
/// - limit tugagan (402) — "Tarifni tanlash";
/// - sozlash xatosi — "Yordamga yozish".
///
/// "server" so'zi ishlatilmaydi.
class LawyerAiFailureView extends StatelessWidget {
  const LawyerAiFailureView({super.key, required this.failure, required this.onRetry});

  final LawyerAiFailure failure;

  /// null — boshqa savol kutilayotgan paytda (tugma nofaol).
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (failure.kind == LawyerAiFailureKind.quota) return _quota(context);
    final (tone, icon, title, text) = switch (failure.kind) {
      LawyerAiFailureKind.stopped => (AppTone.neutral, AppIcons.info, null, l.lawyerAiStopped),
      LawyerAiFailureKind.offline => (AppTone.neutral, AppIcons.offline, l.commonOfflineTitle, l.commonOffline),
      LawyerAiFailureKind.timeout => (AppTone.neutral, AppIcons.hourglass, l.lawyerAiNotSent, l.lawyerAiErrTimeout),
      LawyerAiFailureKind.rate => (AppTone.neutral, AppIcons.hourglass, l.lawyerAiNotSent, l.lawyerAiErrRate),
      LawyerAiFailureKind.role => (
        AppTone.neutral,
        AppIcons.lock,
        l.lawyerAiUnavailableTitle,
        l.lawyerAiUnavailableText,
      ),
      LawyerAiFailureKind.mode => (AppTone.danger, AppIcons.warning, l.lawyerAiNotSent, l.lawyerAiErrMode),
      LawyerAiFailureKind.notFound => (AppTone.neutral, AppIcons.searchOff, l.lawyerAiNotSent, l.lawyerAiErrNotFound),
      LawyerAiFailureKind.content => (AppTone.neutral, AppIcons.info, l.lawyerAiNotSent, l.lawyerAiErrContent),
      LawyerAiFailureKind.failed => (AppTone.danger, AppIcons.warning, l.lawyerAiNotSent, l.lawyerAiErrFailed),
      _ => (AppTone.danger, AppIcons.warning, l.lawyerAiNotSent, l.lawyerAiErrOther),
    };
    final fg = tone.colors(cs).$2;
    final Widget? action = switch (failure.kind) {
      LawyerAiFailureKind.mode => _action(context, fg, AppIcons.support, l.lawyerAiWriteSupport, () {
        context.push(Routes.support);
      }),
      LawyerAiFailureKind.role || LawyerAiFailureKind.content => null,
      _ => _action(context, fg, AppIcons.refresh, l.commonRetry, onRetry),
    };
    return AiChatReplyFrame(
      name: l.lawyerAiTitle,
      tone: tone,
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 20, color: fg),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(title, style: theme.textTheme.titleSmall?.copyWith(color: fg)),
                  const SizedBox(height: 2),
                ],
                Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: fg, height: 1.4)),
                if (action != null) ...[const SizedBox(height: 4), action],
                if (action == null) const SizedBox(height: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _action(BuildContext context, Color fg, IconData icon, String label, VoidCallback? onPressed) =>
      TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: fg,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          minimumSize: const Size(0, 48),
          alignment: AlignmentDirectional.centerStart,
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
      );

  /// Limit tugagan: sarlavha, matn (ishlatilgani / limit) va "Tarifni tanlash".
  Widget _quota(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final q = failure.quota;
    final text = q != null && q.monthlyLimit > 0
        ? l.lawyerAiQuotaText(q.used, q.monthlyLimit)
        : l.lawyerAiQuotaTextShort;
    return AiChatReplyFrame(
      name: l.lawyerAiTitle,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(AppIcons.premium, size: 22, color: cs.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.lawyerAiQuotaTitle,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppButton(label: l.lawyerAiChoosePlan, wrapLabel: true, onPressed: () => context.push(Routes.plansAi)),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';

import 'package:tezkor_himoya_app/features/seller/logic/work/seller_event_toasts.dart';

/// Advokatning jonli qisqa xabari (to'lov, narx taklifi, shikoyat va bekor
/// qilish qarori, qayta biriktirish …) — tepada turadigan kichik karta, yangi
/// buyurtma banneri ([NewOrderBanner]) bilan bir uslubda: oq karta, fonsiz
/// bir rangli glif, sarlavha, qisqa matn va qaysi buyurtma ekani (xizmat
/// nomi yoki "ISH #raqam"); butun karta bosiladi ([onTap] — buyurtma
/// sahifasi), "×" — yopish. Hech narsa "…" bilan kesilmaydi; ekran o'quvchi
/// bir butun qilib o'qiydi.
class SellerEventToast extends StatelessWidget {
  const SellerEventToast({super.key, required this.toast, required this.onTap, required this.onClose});

  final SellerToast toast;
  final VoidCallback onTap;
  final VoidCallback onClose;

  /// Bosilganda ochiladigan sahifa: buyurtma; id yo'q bo'lsa — to'lovda
  /// "Hisob-kitob", qolganida — Buyurtmalar ("Faol"). Qaytarib olingan
  /// buyurtma endi advokatniki emas — Buyurtmalar "Yangi" ro'yxati.
  static String routeOf(SellerToast t) {
    final s = t.signal;
    if (s.kind == SellerToastKind.revoked) return Routes.sellerRequestsAt(Routes.sectionNew);
    if (s.orderId.isNotEmpty) return Routes.sellerOrder(s.orderId);
    return s.kind == SellerToastKind.payoutPaid ? Routes.sellerMoney : Routes.sellerRequestsAt(Routes.sectionActive);
  }

  static IconData iconOf(SellerToastKind k) => switch (k) {
    SellerToastKind.payoutPaid => AppIcons.wallet,
    SellerToastKind.orderPaid => AppIcons.success,
    SellerToastKind.priceOffer => AppIcons.price,
    SellerToastKind.complaintRework => AppIcons.refresh,
    SellerToastKind.complaintRefund || SellerToastKind.reviewRefund => AppIcons.refund,
    SellerToastKind.complaintClosed => AppIcons.shieldCheck,
    SellerToastKind.complaintOther => AppIcons.report,
    SellerToastKind.reviewCreated => AppIcons.hourglass,
    SellerToastKind.reviewContinue ||
    SellerToastKind.reviewNewPrice ||
    SellerToastKind.reviewCancel ||
    SellerToastKind.reviewReassign ||
    SellerToastKind.reviewOther => AppIcons.gavel,
    SellerToastKind.reviewChatOpened => AppIcons.chat,
    SellerToastKind.reviewChatClosed => AppIcons.lock,
    SellerToastKind.reassigned => AppIcons.group,
    SellerToastKind.extraApproved => AppIcons.coins,
    SellerToastKind.extraRejected => AppIcons.cancel,
    SellerToastKind.extraEscalated => AppIcons.support,
    SellerToastKind.extraExpired => AppIcons.timerOff,
    SellerToastKind.extraWarning => AppIcons.hourglass,
    SellerToastKind.refundApproved ||
    SellerToastKind.refundRejected ||
    SellerToastKind.refundProcessing => AppIcons.refund,
    SellerToastKind.revoked => AppIcons.group,
  };

  static String titleOf(AppLocalizations l, SellerToastKind k) => switch (k) {
    SellerToastKind.payoutPaid => l.sellerMoneyToastPayoutTitle,
    SellerToastKind.orderPaid => l.sellerMoneyToastPaidTitle,
    SellerToastKind.priceOffer => l.sellerMoneyToastOfferTitle,
    SellerToastKind.complaintRework => l.sellerMoneyToastReworkTitle,
    SellerToastKind.complaintRefund => l.sellerMoneyToastComplaintRefundTitle,
    SellerToastKind.complaintClosed => l.sellerMoneyToastComplaintClosedTitle,
    SellerToastKind.complaintOther => l.sellerMoneyToastComplaintOtherTitle,
    SellerToastKind.reviewCreated => l.sellerMoneyToastReviewCreatedTitle,
    SellerToastKind.reviewContinue ||
    SellerToastKind.reviewNewPrice ||
    SellerToastKind.reviewCancel ||
    SellerToastKind.reviewReassign ||
    SellerToastKind.reviewRefund ||
    SellerToastKind.reviewOther => l.sellerMoneyToastReviewResolvedTitle,
    SellerToastKind.reviewChatOpened => l.sellerMoneyToastChatOpenedTitle,
    SellerToastKind.reviewChatClosed => l.sellerMoneyToastChatClosedTitle,
    SellerToastKind.reassigned => l.sellerMoneyToastReassignTitle,
    SellerToastKind.extraApproved => l.sellerMoneyToastExtraApprovedTitle,
    SellerToastKind.extraRejected => l.sellerMoneyToastExtraRejectedTitle,
    SellerToastKind.extraEscalated => l.sellerMoneyToastExtraEscalatedTitle,
    SellerToastKind.extraExpired => l.sellerMoneyToastExtraExpiredTitle,
    SellerToastKind.extraWarning => l.sellerMoneyToastExtraWarningTitle,
    SellerToastKind.refundApproved => l.sellerMoneyToastRefundApprovedTitle,
    SellerToastKind.refundRejected => l.sellerMoneyToastRefundRejectedTitle,
    SellerToastKind.refundProcessing => l.sellerMoneyToastRefundProcessingTitle,
    SellerToastKind.revoked => l.newOrderLiveReassigned,
  };

  /// Matn; bekor qilish qarorida operator alohida chat ochgan bo'lsa — shu
  /// haqda ham.
  static String textOf(AppLocalizations l, SellerEventSignal s) {
    final text = switch (s.kind) {
      SellerToastKind.payoutPaid => l.sellerMoneyToastPayoutText,
      SellerToastKind.orderPaid => l.sellerMoneyToastPaidText,
      SellerToastKind.priceOffer => l.sellerMoneyToastOfferText,
      SellerToastKind.complaintRework => l.sellerMoneyToastReworkText,
      SellerToastKind.complaintRefund => l.sellerMoneyToastComplaintRefundText,
      SellerToastKind.complaintClosed => l.sellerMoneyToastComplaintClosedText,
      SellerToastKind.complaintOther => l.sellerMoneyToastComplaintOtherText,
      SellerToastKind.reviewCreated => l.sellerMoneyToastReviewCreatedText,
      SellerToastKind.reviewContinue => l.sellerMoneyToastReviewContinue,
      SellerToastKind.reviewNewPrice => l.sellerMoneyToastReviewNewPrice,
      SellerToastKind.reviewCancel => l.sellerMoneyToastReviewCancel,
      SellerToastKind.reviewReassign => l.sellerMoneyToastReviewReassign,
      SellerToastKind.reviewRefund => l.sellerMoneyToastReviewRefund,
      SellerToastKind.reviewOther => l.sellerMoneyToastReviewOther,
      SellerToastKind.reviewChatOpened => l.sellerMoneyToastChatOpenedText,
      SellerToastKind.reviewChatClosed => l.sellerMoneyToastChatClosedText,
      SellerToastKind.reassigned => l.sellerMoneyToastReassignText,
      SellerToastKind.extraApproved => l.sellerMoneyToastExtraApprovedText,
      SellerToastKind.extraRejected => l.sellerMoneyToastExtraRejectedText,
      SellerToastKind.extraEscalated => l.sellerMoneyToastExtraEscalatedText,
      SellerToastKind.extraExpired => l.sellerMoneyToastExtraExpiredText,
      SellerToastKind.extraWarning => l.sellerMoneyToastExtraWarningText,
      SellerToastKind.refundApproved => l.sellerMoneyToastRefundApprovedText,
      SellerToastKind.refundRejected => l.sellerMoneyToastRefundRejectedText,
      SellerToastKind.refundProcessing => l.sellerMoneyToastRefundProcessingText,
      SellerToastKind.revoked => l.newOrderRevokedText,
    };
    return s.groupChat ? '$text ${l.sellerMoneyToastReviewChat}' : text;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final s = toast.signal;
    final title = titleOf(l, s.kind);
    final text = textOf(l, s);
    final service = s.serviceTitle.trim();
    final work = s.workId.trim();
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final strong = muted!.copyWith(fontWeight: FontWeight.w600);
    // Qaysi buyurtma: xizmat nomi (katalog matni — tanlangan yozuvda), bo'lmasa
    // ish raqami (bir qatorda, kerak bo'lsa biroz kichrayadi — bo'linmaydi).
    final Widget? which = service.isNotEmpty
        ? FitText('«${serverText(context, service)}»', minScale: 0.7, style: strong)
        : work.isNotEmpty
        ? FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '${l.sellerOrdersCase} '),
                  TextSpan(
                    text: '#$work',
                    style: TextStyle(
                      color: dark ? cs.onPrimaryContainer : cs.primary,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              style: strong,
              maxLines: 1,
              softWrap: false,
            ),
          )
        : null;
    final large = MediaQuery.textScalerOf(context).scale(16) > 16 * 1.15;
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? cs.surfaceContainerHigh : cs.surface,
          borderRadius: BorderRadius.circular(18),
          border: dark ? Border.all(color: cs.outlineVariant) : null,
          boxShadow: [
            BoxShadow(
              color: cs.shadow.withValues(alpha: dark ? 0.4 : 0.14),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  onTapHint: l.commonOpen,
                  child: InkWell(
                    key: ValueKey('seller-toast-${s.kind.name}'),
                    onTap: onTap,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 64),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
                        child: Row(
                          children: [
                            IconTile(icon: iconOf(s.kind), size: 36),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Tor ekran va katta matnda so'z bo'linmaydi — shrift biroz kichrayadi.
                                  FitText(
                                    title,
                                    minScale: 0.6,
                                    style: theme.textTheme.titleSmall!.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  FitText(text, minScale: 0.7, style: muted),
                                  if (which != null) ...[const SizedBox(height: 3), which],
                                ],
                              ),
                            ),
                            // Katta matnda "›" yo'q — matnga joy (butun karta baribir bosiladi).
                            if (!large) ...[
                              const SizedBox(width: 4),
                              Icon(AppIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: l.commonClose,
                excludeSemantics: true,
                child: IconButton(
                  key: const ValueKey('seller-toast-close'),
                  onPressed: onClose,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  icon: Icon(AppIcons.close, size: 20, color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

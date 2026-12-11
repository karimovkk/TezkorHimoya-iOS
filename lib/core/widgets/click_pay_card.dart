import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../payments/click_pay_controller.dart';
import '../payments/click_payment.dart';
import '../payments/payments_providers.dart';
import '../router/routes.dart';
import '../theme/app_icons.dart';
import '../utils/money.dart';
import 'app_button.dart';
import 'app_card.dart';
import 'dialogs.dart';
import 'receipt/payment_receipt_screen.dart';
import 'fit_text.dart';
import 'icon_tile.dart';
import 'motion_size.dart';

/// Click yoki ATMOS to'lovi kartasi — hamma xaridlarda bir xil (xizmat, tarif,
/// hujjat, xususiy chat, buyurtma, qo'shimcha to'lov, SOS). Holat
/// [clickPayProvider] da, karta faqat ko'rsatadi (provayder nomi bor matnlar —
/// to'lov provayderiga qarab):
/// - hisob tayyor — "Click'da to'lash";
/// - Click kutilmoqda — "To'lovni Click sahifasida yakunlang", "Holatni
///   tekshirish" va "Click'ni qayta ochish" (havola bir martalik — qayta
///   ochishda yangisi olinadi; holat o'zi ham kuzatiladi);
/// - to'landi — "To'lov qabul qilindi" va chek (faqat shunda);
/// - havola eskirgan — "Yangi havola olish" (buyurtma o'sha);
/// - bekor/qaytarildi/xato — holat (qayta urinishni bo'lim o'zi beradi).
///
/// Dizayn: oq karta, fonsiz bir rangli belgilar (`IconTile`), asosiy tugma ko'k.
/// [onPaid] — to'lov `paid` bo'lganda bir marta (bo'lim o'z holatini yangilaydi).
/// [onRefresh] — to'lov yoki holati eskirgan (404, 409) yoki to'lov to'lanmay
/// yakunlangan (bekor, xato, qaytarildi): bo'lim o'z yozuvini (buyurtmani)
/// qayta o'qiydi (2026-11-17 Click shartnomasi §6–7).
class ClickPayCard extends ConsumerStatefulWidget {
  const ClickPayCard({super.key, required this.args, this.onPaid, this.onRefresh, this.autoOpen = false});

  final ClickPayArgs args;
  final VoidCallback? onPaid;
  final VoidCallback? onRefresh;

  /// Karta birinchi chizilganda Click sahifasini o'zi ochadi (xarid
  /// yuborilgandan keyin — "Click'da to'lash"ni bosish shart emas).
  final bool autoOpen;

  @override
  ConsumerState<ClickPayCard> createState() => _ClickPayCardState();
}

class _ClickPayCardState extends ConsumerState<ClickPayCard> {
  ClickPayArgs get args => widget.args;
  VoidCallback? get onPaid => widget.onPaid;

  @override
  void initState() {
    super.initState();
    if (widget.autoOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(clickPayProvider(args).notifier).autoOpen();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final provider = clickPayProvider(args);
    final s = ref.watch(provider);
    final c = ref.read(provider.notifier);
    ref.listen(provider, (prev, next) {
      if (prev?.isPaid != true && next.isPaid) {
        onPaid?.call();
      } else if (prev?.stale != true && next.stale) {
        widget.onRefresh?.call();
      } else if (prev?.isDone != true && next.isDone && !next.stale) {
        // Eskirgan holat (404/409) uchun bo'lim allaqachon yangilangan — bitta voqea, bitta yangilash.
        widget.onRefresh?.call();
      }
    });
    final lang = Localizations.localeOf(context).languageCode;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    final amount = args.payment.amount;
    final atmos = args.payment.isAtmos;
    // Provayder o'chirilgan (`GET /payments/providers` da `enabled: false` yoki
    // ro'yxatda yo'q; 2026-11-21 dan Click uchun ham): to'lov tugmalari yopiq,
    // sababi va yordam; "Holatni tekshirish" qoladi (avval to'langan bo'lishi
    // mumkin). Ro'yxat hali o'qilmagan yoki o'qilmasa — hech narsa yopilmaydi.
    // Provayderi noma'lum to'lov — Click (backend standarti).
    final via = args.payment.provider.isEmpty ? 'click' : args.payment.provider;
    final pv = ref.watch(paymentProvidersProvider).value;
    final providerOff = pv != null && !pv.isEnabled(via);
    final shownError = s.error ?? (providerOff ? ClickErrorKey.notConfigured : null);

    // Sarlavhalar katta matnda ham so'z o'rtasidan bo'linmaydi (ru "подтверждения" 320 pt × 2 da): shrift kichrayadi.
    final titleStyle = theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700);
    Widget headline(IconData icon, String title, {Color? color}) => Row(
      children: [
        IconTile(icon: icon, size: 40, color: color),
        const SizedBox(width: 12),
        Expanded(child: FitText(title, style: titleStyle)),
      ],
    );

    Widget primary(String label, VoidCallback? onTap, {IconData? icon}) => FilledButton.icon(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
      onPressed: s.busy ? null : onTap,
      icon: s.busy
          ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: cs.onPrimary))
          : Icon(icon ?? AppIcons.openExternal, size: 18),
      label: Text(label),
    );

    final children = <Widget>[
      // Sarlavha chapda, summa o'ngda; bir qatorga sig'masa (tor ekran, katta matn) summa keyingi
      // qatorga o'tadi — sarlavha tor ustunga siqilib, so'z o'rtasidan bo'linmaydi.
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 4,
        children: [
          Text(
            atmos ? l.commonAtmosTitle : l.commonClickTitle,
            style: theme.textTheme.labelLarge?.copyWith(color: cs.onSurfaceVariant),
          ),
          if (amount > 0)
            Text(formatSom(amount, lang), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
      const SizedBox(height: 14),
      ...switch (s.phase) {
        ClickPhase.ready => [
          headline(AppIcons.card, atmos ? l.commonAtmosReady : l.commonClickReady),
          const SizedBox(height: 16),
          primary(atmos ? l.commonAtmosPay : l.commonClickPay, providerOff ? null : c.open),
        ],
        ClickPhase.waiting => [
          Row(
            children: [
              SizedBox.square(
                dimension: 40,
                child: Center(
                  child: SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.6, strokeCap: StrokeCap.round, color: cs.primary),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: FitText(l.commonClickWaitTitle, style: titleStyle)),
            ],
          ),
          const SizedBox(height: 8),
          Text(atmos ? l.commonAtmosWaitText : l.commonClickWaitText, style: muted),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: AppButton.tonalStyle(context, minimumSize: const Size.fromHeight(48)),
            onPressed: s.checking ? null : () => c.check(),
            icon: s.checking
                ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: cs.primary))
                : const Icon(AppIcons.refresh, size: 18),
            label: Text(l.commonClickCheck),
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            // Havola bir martalik (2026-11-17 §5): qayta ochishda yangisi olinadi.
            onPressed: s.busy || providerOff ? null : c.renew,
            icon: const Icon(AppIcons.openExternal, size: 18),
            label: Text(atmos ? l.commonAtmosReopen : l.commonClickReopen),
          ),
        ],
        ClickPhase.paid => [
          headline(AppIcons.success, l.commonClickPaid),
          if (s.receiptUrl.isNotEmpty) ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              style: AppButton.tonalStyle(context, minimumSize: const Size.fromHeight(48)),
              onPressed: () async {
                // Ilova ichidagi chek (qog'ozdek, animatsiyali); ma'lumot o'qilmasa — rasmiy PDF.
                final info = await c.receiptInfo();
                if (!context.mounted) return;
                if (info != null) {
                  await showPaymentReceipt(context, info: info, onPdf: c.openReceipt);
                  return;
                }
                final ok = await c.openReceipt();
                if (!ok && context.mounted) showSnack(context, l.commonClickReceiptFailed);
              },
              icon: const Icon(AppIcons.receipt, size: 18),
              label: Text(l.commonClickReceipt),
            ),
          ],
        ],
        ClickPhase.expired => [
          headline(AppIcons.hourglass, l.commonClickExpiredTitle),
          const SizedBox(height: 6),
          Text(l.commonClickExpiredText, style: muted),
          const SizedBox(height: 16),
          primary(l.commonClickRenew, providerOff ? null : c.renew, icon: AppIcons.refresh),
        ],
        ClickPhase.cancelled => [headline(AppIcons.warning, l.commonClickCancelled, color: cs.error)],
        ClickPhase.failed => [
          headline(AppIcons.warning, l.commonClickFailed, color: cs.error),
          const SizedBox(height: 16),
          primary(l.commonRetry, providerOff ? null : c.retry, icon: AppIcons.refresh),
        ],
        ClickPhase.refunded => [
          headline(
            AppIcons.refund,
            s.status == PayStatus.partiallyRefunded ? l.commonClickPartlyRefunded : l.commonClickRefunded,
          ),
        ],
        // Backend 2026-12-02: 48 soat to'lanmagan to'lov bekor qilindi — yangi to'lov.
        // Backend qayta ochmagan (409 — buyurtma yopilgan): sababi, tugma yo'q.
        ClickPhase.lapsed => [
          headline(AppIcons.hourglass, l.commonPayLapsedTitle),
          const SizedBox(height: 6),
          Text(s.reopenRefused ? l.commonPayLapsedClosed : l.commonPayLapsedText, style: muted),
          if (!s.reopenRefused) ...[
            const SizedBox(height: 16),
            primary(l.commonPayLapsedAction, providerOff ? null : c.retry, icon: AppIcons.refresh),
          ],
        ],
      },
      if (s.linkFailed && !s.isDone) ...[
        const SizedBox(height: 10),
        Text(l.commonClickLinkFailed, style: theme.textTheme.bodySmall?.copyWith(color: cs.error)),
      ],
      // Yakunlangan holatda ham: amalga oshmagan to'lovning "Qayta urinish"i yoki muddati o'tgan to'lovning
      // «Yangi to'lov»i provayder o'chiqligi uchun yopiq bo'lsa — sababi va yordam (tugma nima uchun ishlamasligi).
      if (shownError case final e? when !s.isDone || (providerOff && _retryShown(s))) ...[
        const SizedBox(height: 10),
        Text(
          clickErrorText(l, e, provider: args.payment.provider),
          style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
        ),
        // Click vaqtincha ishlamayapti (§7: "support/retry"): qayta urinish —
        // yuqoridagi tugma, yordam — shu yerda.
        if (const {
          ClickErrorKey.notConfigured,
          ClickErrorKey.providerInvalid,
          ClickErrorKey.unavailable,
          ClickErrorKey.rejected,
          ClickErrorKey.urlRejected,
          ClickErrorKey.fiscalMismatch,
        }.contains(e))
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => context.push(Routes.support),
              icon: const Icon(AppIcons.support, size: 18),
              label: Text(l.commonSupport),
            ),
          ),
      ],
    ];
    return AppCard(
      // "Harakatni kamaytirish"da — darhol (MotionSize).
      child: MotionSize(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      ),
    );
  }
}

/// Yakunlangan holatdagi kartada qayta to'lash tugmasi bormi: amalga oshmagan to'lovning «Qayta urinish»i yoki
/// muddati o'tgan to'lovning «Yangi to'lov»i (backend qayta ochishni rad etmagan bo'lsa).
bool _retryShown(ClickPayState s) => s.phase == ClickPhase.failed || (s.phase == ClickPhase.lapsed && !s.reopenRefused);

/// Xato kaliti → mijozga matn (provayder imzosi, xom javob yoki texnik
/// tafsilot hech qachon ko'rsatilmaydi). [provider] — matndagi nom (Click/ATMOS).
String clickErrorText(AppLocalizations l, ClickErrorKey key, {String provider = 'click'}) => switch (key) {
  ClickErrorKey.unavailable => provider == 'atmos' ? l.commonAtmosErrUnavailable : l.commonClickErrUnavailable,
  ClickErrorKey.rejected => provider == 'atmos' ? l.commonAtmosErrRejected : l.commonClickErrRejected,
  ClickErrorKey.notConfigured ||
  ClickErrorKey.providerInvalid => provider == 'atmos' ? l.commonAtmosErrNotConfigured : l.commonClickErrNotConfigured,
  ClickErrorKey.urlRejected => l.commonPayErrUrlRejected,
  ClickErrorKey.fiscalMismatch => l.commonPayErrFiscal,
  ClickErrorKey.mismatch || ClickErrorKey.notPayable => l.commonClickErrStatusChanged,
  ClickErrorKey.currency => l.commonClickErrCurrency,
  ClickErrorKey.expired => l.commonClickExpiredTitle,
  ClickErrorKey.network => l.commonOffline,
  ClickErrorKey.notFound => l.commonClickErrNotFound,
  _ => l.commonServerError,
};

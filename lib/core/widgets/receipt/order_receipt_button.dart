import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/payments/click_payment.dart';
import 'package:tezkor_himoya_app/core/payments/payments_providers.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/file_opener.dart';
import 'package:tezkor_himoya_app/core/widgets/app_button.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/receipt/payment_receipt_screen.dart';

/// To'langan xizmat buyurtmasining «Chekni ochish» tugmasi (2026-12-03, egasi: "to'lov ustiga bosganda chekni
/// ko'rishni bosganda shu chiqsin") — buyurtmaning «To'lov» bo'limida (mijoz va advokat).
///
/// Bosilganda buyurtma qayta o'qiladi (`GET /marketplace/me/orders/{id}`, [fetchOrderPaymentStatus]) — to'lov
/// tasdiqlangan bo'lsa ilova ichidagi qog'oz chek ([showPaymentReceipt]); tepadagi ulashish — rasmiy PDF
/// (`GET /payments/{id}/receipt`). Summa va sana backenddan, ilova hech narsa hisoblamaydi.
class OrderReceiptButton extends ConsumerStatefulWidget {
  const OrderReceiptButton({super.key, required this.orderId, this.paymentId = ''});

  final String orderId;
  final String paymentId;

  @override
  ConsumerState<OrderReceiptButton> createState() => _OrderReceiptButtonState();
}

class _OrderReceiptButtonState extends ConsumerState<OrderReceiptButton> {
  bool _busy = false;

  Future<void> _open() async {
    final l = AppLocalizations.of(context);
    final api = ref.read(apiClientProvider);
    setState(() => _busy = true);
    PaymentStatusInfo? info;
    try {
      final read = await fetchOrderPaymentStatus(api, widget.orderId, paymentId: widget.paymentId);
      if (read.status == PayStatus.paid) info = read;
    } on ApiError {
      info = null;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (info == null) {
      showSnack(context, l.commonClickReceiptFailed);
      return;
    }
    final id = info.id;
    await showPaymentReceipt(
      context,
      info: info,
      onPdf: id.isEmpty
          ? null
          : () async {
              try {
                final file = await downloadReceipt(api, id);
                return await FileOpener.open(file, fallbackName: 'receipt.pdf');
              } catch (_) {
                return false;
              }
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FilledButton.icon(
      key: const ValueKey('order-receipt'),
      style: AppButton.tonalStyle(context, minimumSize: const Size.fromHeight(48)),
      onPressed: _busy ? null : _open,
      icon: _busy
          ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator.adaptive(strokeWidth: 2))
          : const Icon(AppIcons.receipt, size: 18),
      label: Text(l.commonClickReceipt),
    );
  }
}

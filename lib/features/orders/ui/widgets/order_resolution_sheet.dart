import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

import 'package:tezkor_himoya_app/features/orders/data/models/market_order.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_detail_controller.dart';
import 'package:tezkor_himoya_app/features/orders/logic/order_resolution_view.dart';
import 'package:tezkor_himoya_app/features/orders/ui/widgets/order_labels.dart';

/// Tanlov oynasi natijasi.
enum ResolutionDialogResult {
  /// Tanlov qabul qilindi.
  sent,

  /// Taklif allaqachon yopilgan yoki tanlov qilingan — buyurtma qayta o'qiladi.
  closed,

  /// Server rad etdi (403) — tanlov tugmalari yashiriladi.
  refused,
}

/// Tanlovni tasdiqlash sahifasi (2026-12-02 dan pastki oyna emas — to'liq sahifa, [openFormPage]): tepada belgi
/// va izoh kartasi, qaytarishda summa kartasi, ixtiyoriy izoh. Tanlov `Idempotency-Key` bilan bir marta
/// yuboriladi; javobi yo'qolgan so'rov o'zgarishsiz qayta yuboriladi: izoh qotadi va sahifadan chiqib bo'lmaydi
/// (orqaga tugmasi yo'q, iPhone'da surib ham — aks holda boshqa tanlov yangi kalit bilan ketishi mumkin edi).
Future<ResolutionDialogResult?> showOrderResolutionSheet(
  BuildContext context, {
  required MarketOrder order,
  required String choice,
}) => openFormPage<ResolutionDialogResult>(
  context,
  builder: (_) => OrderResolutionSheet(order: order, choice: choice),
);

class OrderResolutionSheet extends ConsumerStatefulWidget {
  const OrderResolutionSheet({super.key, required this.order, required this.choice});

  final MarketOrder order;

  /// `reassign` yoki `refund`.
  final String choice;

  @override
  ConsumerState<OrderResolutionSheet> createState() => _OrderResolutionSheetState();
}

class _OrderResolutionSheetState extends ConsumerState<OrderResolutionSheet> {
  final _note = TextEditingController();
  bool _busy = false;
  bool _done = false;
  bool _lost = false;
  String _error = '';
  String? _noteError;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _done) return;
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    setState(() {
      _busy = true;
      _error = '';
      _noteError = null;
    });
    try {
      await ref.read(orderDetailProvider(widget.order.id).notifier).chooseResolution(widget.choice, _note.text);
      if (mounted) {
        setState(() {
          _busy = false;
          _done = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      if (e is ApiError && resolutionClosedCodes.contains(e.errorCode)) {
        Navigator.of(context).pop(ResolutionDialogResult.closed);
        return;
      }
      if (e is ApiError && e.isForbidden) {
        final detail = errorText(context, e);
        showSnack(context, detail.isEmpty ? l.ordersResolutionError : '${l.ordersResolutionError}\n$detail');
        Navigator.of(context).pop(ResolutionDialogResult.refused);
        return;
      }
      final lost = isIdempotencyLost(e);
      final detail = lost ? l.ordersResolutionLost : errorText(context, e);
      // Izoh qotadi: o'sha so'rov o'zgarishsiz qayta yuboriladi.
      if (lost) FocusScope.of(context).unfocus();
      setState(() {
        _busy = false;
        _lost = lost;
        _noteError = fieldErrorsOf(e, lang)['reason'];
        _error = detail.isEmpty ? l.ordersResolutionError : '${l.ordersResolutionError}\n$detail';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final refund = widget.choice == ResolutionChoice.refund;
    final preview = refundPreviewOf(widget.order);
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35);
    return FormPage(
      title: refund ? l.ordersResolutionConfirmRefund : l.ordersResolutionConfirmReassign,
      // Qaytarish — buyurtma yopiladi (qaytarib bo'lmaydi): qizil tasdiq (belgi — ko'k).
      danger: refund,
      head: FormHeadCard(
        icon: refund ? AppIcons.duoWallet : AppIcons.duoUsers,
        title: '',
        subtitle: refund ? l.ordersResolutionConfirmTextRefund : l.ordersResolutionConfirmTextReassign,
      ),
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(ResolutionDialogResult.sent),
      canLeave: !_lost,
      dirty: _note.text.trim().isNotEmpty,
      error: _error,
      confirmLabel: refund ? l.ordersResolutionSubmitRefund : l.ordersResolutionSubmitReassign,
      onConfirm: _submit,
      framed: false,
      children: [
        if (refund)
          FormCard(
            title: l.ordersResolutionRefundAmount,
            gap: 6,
            children: [
              Text(
                preview.source == RefundSource.none
                    ? l.ordersResolutionNotCharged
                    : orderMoney(preview.amount, preview.currency, lang),
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(switch (preview.source) {
                RefundSource.none => l.ordersResolutionRefundNone,
                RefundSource.paid => l.ordersResolutionSumPaid,
                RefundSource.backend => l.ordersResolutionSumBackend,
              }, style: muted),
            ],
          ),
        FormCard(
          children: [
            // Javobi yo'qolgan so'rov o'sha izoh bilan qayta ketadi — izoh o'zgarmaydi.
            AbsorbPointer(
              absorbing: _lost,
              child: FormInput(
                controller: _note,
                enabled: !_busy && !_done,
                minLines: 4,
                maxLines: 8,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                label: l.ordersResolutionNote,
                hint: l.ordersResolutionNotePh,
                helper: l.ordersOptional,
                error: _noteError,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

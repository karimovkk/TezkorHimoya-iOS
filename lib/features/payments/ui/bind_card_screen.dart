import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/app_select_field.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';
import 'package:tezkor_himoya_app/core/widgets/help_action.dart';
import 'package:tezkor_himoya_app/features/payments/data/models/payment_card.dart';
import 'package:tezkor_himoya_app/features/payments/logic/autopay_controller.dart';
import 'package:tezkor_himoya_app/features/payments/ui/widgets/payments_page_title.dart';

/// «Kartani ulash» (web `BindCardForm`, alohida sahifa): karta turi
/// (pastki oynada tanlanadi), OXIRGI 4 raqam va amal qilish muddati
/// (ixtiyoriy, `MM/YY`). To'liq raqam va CVV hech qachon so'ralmaydi; karta
/// asosiy sifatida saqlanadi (`POST /clients/me/payment-methods`). Pul
/// yechilmaydi. Natija — `true` (qo'shildi).
class BindCardScreen extends ConsumerStatefulWidget {
  const BindCardScreen({super.key});

  @override
  ConsumerState<BindCardScreen> createState() => _BindCardScreenState();
}

class _BindCardScreenState extends ConsumerState<BindCardScreen> {
  final _form = GlobalKey<FormState>();
  final _last4 = TextEditingController();
  final _expires = TextEditingController();
  String _brand = PaymentCard.brands.first;
  bool _busy = false;
  String _error = '';
  Map<String, String> _fields = const {};

  @override
  void dispose() {
    _last4.dispose();
    _expires.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _error = '';
      _fields = const {};
    });
    if (!(_form.currentState?.validate() ?? false)) return;
    final last4 = cardLast4Of(_last4.text);
    if (last4 == null) return;
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).toString();
    setState(() => _busy = true);
    try {
      await ref.read(autopayCardsProvider.notifier).add(brand: _brand, last4: last4, expires: _expires.text);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiError catch (e) {
      if (!mounted) return;
      final fields = fieldErrorsOf(e, lang);
      setState(() {
        _fields = fields;
        _error = fields.isEmpty ? errorText(context, e) : '';
      });
    } catch (_) {
      if (mounted) setState(() => _error = l.paymentsBindFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final label = theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);
    return Scaffold(
      appBar: AppBar(actions: const [HelpAction()], title: PaymentsPageTitle(l.paymentsBindTitle)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            const Center(child: IconBadge(icon: AppIcons.duoCard, size: 72)),
            const SizedBox(height: 10),
            Text(
              l.paymentsBindNote,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
            ),
            const SizedBox(height: 22),
            // Yorliqlar maydon ustida (katta matnda ham to'liq; maydon ichida "…" bo'lmasin).
            Text(l.paymentsBindBrand, style: label),
            const SizedBox(height: 8),
            AppSelectField<String>(
              value: _brand,
              sheetTitle: l.paymentsBindBrand,
              prefixIcon: AppIcons.card,
              fitValue: true,
              errorText: _fields['brand'],
              options: [for (final b in PaymentCard.brands) SelectOption(value: b, label: b.toUpperCase())],
              onChanged: _busy ? null : (v) => setState(() => _brand = v ?? _brand),
            ),
            const SizedBox(height: 16),
            Text(l.paymentsBindLast4, style: label),
            const SizedBox(height: 8),
            TextFormField(
              controller: _last4,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
              validator: (v) => cardLast4Of(v ?? '') == null ? l.paymentsBindLast4Invalid : null,
              decoration: InputDecoration(
                hintText: l.paymentsBindLast4Hint,
                hintMaxLines: 6,
                errorText: _fields['last4'],
                errorMaxLines: 3,
                prefixIcon: const Icon(AppIcons.card, size: 20),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text(l.paymentsBindExpires, style: label),
            const SizedBox(height: 8),
            TextFormField(
              controller: _expires,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [_ExpiresFormatter()],
              onFieldSubmitted: (_) => _save(),
              validator: (v) => switch (cardExpiryProblem(v ?? '')) {
                CardExpiryProblem.format => l.paymentsBindExpiresFormat,
                CardExpiryProblem.past => l.paymentsBindExpiresPast,
                null => null,
              },
              decoration: InputDecoration(
                hintText: 'MM/YY',
                errorText: _fields['expires'],
                errorMaxLines: 3,
                prefixIcon: const Icon(AppIcons.calendar, size: 20),
                border: const OutlineInputBorder(),
              ),
            ),
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(_error, style: theme.textTheme.bodySmall?.copyWith(color: cs.error)),
            ],
            const SizedBox(height: 24),
            WideButton(label: l.paymentsBindSave, busy: _busy, onPressed: _busy ? null : _save),
          ],
        ),
      ),
    );
  }
}

/// `MMYY` → `MM/YY` (yozilayotganda chiziq o'zi qo'yiladi).
class _ExpiresFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final d = digits.length > 4 ? digits.substring(0, 4) : digits;
    final text = d.length > 2 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

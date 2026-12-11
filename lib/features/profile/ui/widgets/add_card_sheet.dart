import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';

import 'package:tezkor_himoya_app/features/profile/logic/payment_cards_controller.dart';
import 'package:tezkor_himoya_app/features/profile/logic/profile_validators.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/action_error.dart';
import 'package:tezkor_himoya_app/features/profile/ui/widgets/motion.dart';

/// Karta qo'shish sahifasini ochadi (2026-12-02 dan pastki oyna emas — to'liq sahifa, [openFormPage]).
/// Natija: true — qo'shildi.
Future<bool?> showAddCardPage(BuildContext context) =>
    openFormPage<bool>(context, builder: (_) => const AddCardSheet());

/// Karta yozuvini qo'shish: tur (to'rtta tanlov), OXIRGI 4 raqam va muddat
/// (ixtiyoriy). To'liq karta raqami va CVV hech qachon so'ralmaydi.
/// Natija: true — qo'shildi.
class AddCardSheet extends ConsumerStatefulWidget {
  const AddCardSheet({super.key});

  @override
  ConsumerState<AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends ConsumerState<AddCardSheet> {
  final _last4 = TextEditingController();
  final _expires = TextEditingController();
  String _brand = cardBrands.first;
  bool _busy = false;
  bool _done = false;
  String? _last4Error;
  String? _expiresError;
  Map<String, String> _serverErrors = const {};

  @override
  void dispose() {
    _last4.dispose();
    _expires.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || _done) return;
    final l = AppLocalizations.of(context);
    final last4 = cardLast4(_last4.text);
    setState(() {
      _serverErrors = const {};
      _last4Error = last4 == null ? l.profileCardLast4Invalid : null;
      _expiresError = switch (expiresProblem(_expires.text)) {
        ExpiresProblem.format => l.profileCardExpiresFormat,
        ExpiresProblem.past => l.profileCardExpiresPast,
        null => null,
      };
    });
    if (last4 == null || _expiresError != null) return;
    final lang = Localizations.localeOf(context).languageCode;
    setState(() => _busy = true);
    try {
      await ref.read(paymentCardsProvider.notifier).add(brand: _brand, last4: last4, expires: _expires.text.trim());
      if (mounted) setState(() => _done = true);
    } on ApiError catch (e) {
      if (!mounted) return;
      final fields = fieldErrorsOf(e, lang);
      setState(() => _serverErrors = fields);
      if (fields.isEmpty) showActionError(context, l.profileSaveFailed, e);
    } catch (e) {
      if (mounted) showActionError(context, l.profileSaveFailed, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locked = _busy || _done;
    return FormPage(
      title: l.profileCardsAdd,
      icon: AppIcons.duoCard,
      lead: l.profileCardsSafeNote,
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(true),
      dirty: _last4.text.isNotEmpty || _expires.text.isNotEmpty || _brand != cardBrands.first,
      confirmLabel: l.commonSave,
      onConfirm: _save,
      children: [
        FormLabeled(
          label: l.profileCardBrand,
          required: true,
          error: _serverErrors['brand'] ?? '',
          child: Row(
            children: [
              for (final (i, b) in cardBrands.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _BrandOption(
                    label: b.toUpperCase(),
                    selected: _brand == b,
                    onTap: locked ? null : () => setState(() => _brand = b),
                  ),
                ),
              ],
            ],
          ),
        ),
        FormInput(
          controller: _last4,
          label: l.profileCardLast4,
          required: true,
          hint: '1234',
          enabled: !locked,
          error: _last4Error ?? _serverErrors['last4'],
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          prefix: const Icon(AppIcons.card, size: 20),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
          onChanged: (_) => setState(() => _last4Error = null),
        ),
        FormInput(
          controller: _expires,
          label: l.profileCardExpires,
          hint: 'MM/YY',
          enabled: !locked,
          error: _expiresError ?? _serverErrors['expires'],
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          prefix: const Icon(AppIcons.calendar, size: 20),
          inputFormatters: [_ExpiresFormatter()],
          onChanged: (_) => setState(() => _expiresError = null),
          onSubmitted: (_) => _save(),
        ),
      ],
    );
  }
}

/// Karta turi tanlovi: tanlanganda ko'k chegara va och ko'k fon.
class _BrandOption extends StatelessWidget {
  const _BrandOption({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    const radius = BorderRadius.all(Radius.circular(14));
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: AnimatedContainer(
        duration: motionOf(context, const Duration(milliseconds: 200)),
        curve: Curves.ease,
        height: 48,
        decoration: BoxDecoration(
          color: selected
              ? cs.primary.withValues(alpha: dark ? 0.16 : 0.07)
              : (dark ? cs.surfaceContainerLow : cs.surface),
          borderRadius: radius,
          border: Border.all(color: selected ? cs.primary : cs.outlineVariant, width: selected ? 1.6 : 1),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    label,
                    maxLines: 1,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: selected ? cs.primary : cs.onSurface,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kiritilgan raqamlarni `MM/YY` ko'rinishiga keltiradi.
class _ExpiresFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = formatExpiresInput(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

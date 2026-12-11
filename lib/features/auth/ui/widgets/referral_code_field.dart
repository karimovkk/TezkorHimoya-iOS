import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/app_text_field.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_tile.dart';
import 'package:tezkor_himoya_app/features/auth/logic/referral_check_controller.dart';
import 'package:tezkor_himoya_app/features/auth/ui/widgets/smooth_size.dart';

/// Ro'yxatdan o'tishdagi taklif kodi (ixtiyoriy; 2026-11-21, MOBILE §5 —
/// backend talabi bilan qaytdi).
///
/// Ikki ko'rinish (egasi qarori 3; ikkalasi previewda):
/// - **A (tavsiya):** yig'ilgan qator "Taklif kodingiz bormi?" — bosilsa maydon
///   ochiladi va fokus oladi; forma qisqa qoladi;
/// - **B:** [initiallyExpanded] — maydon doim ko'rinadi.
///
/// Kod yozilayotganda tekshiriladi ([referralCheckProvider]: yozish
/// to'xtagach, eskirgan so'rov bekor): kichik aylana, "Taklif qilgan: {ism}"
/// (ism o'girilmaydi) yoki "Bunday taklif kodi topilmadi". Internet bo'lmasa
/// jim — `register/start` kodni baribir tekshiradi. [controller] da matn
/// bo'lsa (`?ref=` havolasi) — maydon ochiq va kod darhol tekshiriladi.
/// Havoladagi kod faqat shu maydonni to'ldiradi: hech narsa yuborilmaydi.
///
/// Ma'lum yaroqsiz kod (yo'q yoki ko'rinishi noto'g'ri) formaning
/// `validate()` sini to'xtatadi. [errorText] — server xatosi (422
/// `referral_code_invalid`): maydonni ochadi va uni ko'rsatadi.
class ReferralCodeField extends ConsumerStatefulWidget {
  const ReferralCodeField({
    super.key,
    required this.controller,
    this.errorText,
    this.initiallyExpanded = false,
    this.onState,
    this.enabled = true,
  });

  final TextEditingController controller;

  /// Server xatosi (bo'lsa — tekshiruv natijasidan ustun).
  final String? errorText;

  /// Maydon boshidan ochiq (B ko'rinish).
  final bool initiallyExpanded;

  /// Tekshiruv holati o'zgarganda (masalan, "Davom etish"ni to'xtatish uchun).
  final ValueChanged<ReferralCheckState>? onState;

  /// false — so'rov ketayotganda (forma qulflangan).
  final bool enabled;

  /// Kodning eng ko'p uzunligi (web `law/lib/referral.ts`).
  static const maxLength = 32;

  @override
  ConsumerState<ReferralCodeField> createState() => _ReferralCodeFieldState();
}

class _ReferralCodeFieldState extends ConsumerState<ReferralCodeField> {
  /// Qatordan ochilganda maydon fokus oladi (havola yoki B ko'rinishda — yo'q).
  bool _autofocus = false;
  late bool _open = widget.initiallyExpanded || widget.controller.text.trim().isNotEmpty;
  late String _last = widget.controller.text;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onText);
    // Havoladan kelgan kod — kutmasdan tekshiriladi.
    if (widget.controller.text.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(referralCheckProvider.notifier).check(widget.controller.text, immediate: true);
      });
    }
  }

  @override
  void didUpdateWidget(ReferralCodeField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_onText);
      widget.controller.addListener(_onText);
      _last = widget.controller.text;
    }
    if ((widget.errorText ?? '').isNotEmpty && !_open) setState(() => _open = true);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    super.dispose();
  }

  /// Faqat matn o'zgarganda (kursor yurganda emas).
  void _onText() {
    final text = widget.controller.text;
    if (text == _last) return;
    _last = text;
    if (text.trim().isNotEmpty && !_open) setState(() => _open = true);
    ref.read(referralCheckProvider.notifier).check(text);
  }

  void _expand() => setState(() {
    _open = true;
    _autofocus = true;
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final check = ref.watch(referralCheckProvider);
    ref.listen(referralCheckProvider, (_, next) => widget.onState?.call(next));
    // Holat matndagi kodga tegishli bo'lsagina ko'rsatiladi.
    final current = check.code == widget.controller.text.trim().toUpperCase() ? check : const ReferralCheckState();
    final serverError = (widget.errorText ?? '').trim();
    final String? error = serverError.isNotEmpty
        ? serverError
        : switch (current.status) {
            ReferralCheckStatus.invalid => l.authReferralNotFound,
            ReferralCheckStatus.badFormat => l.authReferralFormat,
            _ => null,
          };
    final String? helper = error != null
        ? null
        : switch (current.status) {
            ReferralCheckStatus.checking => l.authReferralChecking,
            ReferralCheckStatus.valid when current.referrerName.isNotEmpty => l.authReferralFrom(current.referrerName),
            // Bo'sh maydon: kod ixtiyoriy ekani.
            ReferralCheckStatus.idle when widget.controller.text.trim().isEmpty => l.authReferralHint,
            _ => null,
          };
    final Widget? suffix = switch (current.status) {
      ReferralCheckStatus.checking when error == null => const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2.2, strokeCap: StrokeCap.round),
        ),
      ),
      ReferralCheckStatus.valid when error == null => Icon(AppIcons.sealCheckFill, color: cs.primary, size: 22),
      _ => null,
    };

    final blocks = serverError.isEmpty && current.blocksSubmit;
    // Ma'lum yaroqsiz kod formaning `validate()` sini to'xtatadi. Xato matni
    // doim jonli holatdan ([error]) — tekshiruv tugab, kod tuzatilganda eski
    // validator matni maydonda qolib ketmaydi (validator o'zi hech narsa chizmaydi).
    final field = FormField<void>(
      validator: (_) => blocks ? error : null,
      builder: (_) => Semantics(
        liveRegion: true,
        child: AppTextField(
          key: const ValueKey('referral-code-field'),
          controller: widget.controller,
          autofocus: _autofocus,
          label: l.authReferralCode,
          enabled: widget.enabled,
          errorText: error,
          helperText: helper,
          suffix: suffix,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          keyboardType: TextInputType.visiblePassword,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9_-]')),
            LengthLimitingTextInputFormatter(ReferralCodeField.maxLength),
          ],
        ),
      ),
    );

    return SmoothSize(
      alignment: AlignmentDirectional.topStart,
      child: _open ? field : _Toggle(label: l.authReferralToggle, onTap: widget.enabled ? _expand : null),
    );
  }
}

/// Yig'ilgan qator: belgi, "Taklif kodingiz bormi?" va "+". Bosish maydoni
/// kamida 48 pt; matn o'raladi ("…" bilan kesilmaydi). Eng uzun so'z belgi
/// yonida sig'masa (tor ekran, katta matn — "приглашения?") belgi
/// chizilmaydi: so'z o'rtasidan bo'linmasin (m21-int-app, 2026-11-23).
class _Toggle extends StatelessWidget {
  const _Toggle({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  /// Belgi (32) va oralig'i (10).
  static const _lead = 42.0;

  /// "+" (20), oralig'i (8) va chetlar (2 + 8).
  static const _rest = 38.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = onTap == null ? cs.onSurfaceVariant : cs.primary;
    final style = theme.textTheme.labelLarge?.copyWith(color: color, fontWeight: FontWeight.w600);
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: InkWell(
        key: const ValueKey('referral-toggle'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: LayoutBuilder(
            builder: (context, c) {
              final painter = TextPainter(
                text: TextSpan(text: label, style: DefaultTextStyle.of(context).style.merge(style)),
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
                locale: Localizations.maybeLocaleOf(context),
              )..layout();
              final word = painter.minIntrinsicWidth;
              painter.dispose();
              final lead = !c.maxWidth.isFinite || word + 1 <= c.maxWidth - _lead - _rest;
              return Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(2, 8, 8, 8),
                child: Row(
                  children: [
                    if (lead) ...[
                      IconTile(icon: AppIcons.gift, size: 32, color: onTap == null ? cs.onSurfaceVariant : null),
                      const SizedBox(width: 10),
                    ],
                    Expanded(child: Text(label, style: style)),
                    const SizedBox(width: 8),
                    Icon(AppIcons.add, size: 20, color: color),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

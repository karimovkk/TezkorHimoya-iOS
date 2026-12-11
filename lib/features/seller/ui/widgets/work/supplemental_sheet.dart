import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/l10n/server_text.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/state_bar.dart';
import 'package:tezkor_himoya_app/core/widgets/tick_checkbox.dart';
import 'package:tezkor_himoya_app/core/widgets/motion_size.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/price_option_section.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/price_quote.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_order_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_fact_row.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_order_head.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/work_error_codes.dart';

/// Qo'shimcha to'lov sahifasini ochadi (2026-12-02 dan pastki oyna emas — to'liq sahifa, [openFormPage]).
/// [onRefused] — server bu buyurtma uchun ruxsat bermadi (403 yoki
/// `additional_payment_not_allowed`): kirish tugmasi yashiriladi.
/// So'rov ketayotganda orqaga qaytilmaydi.
Future<void> showSupplementalSheet(BuildContext context, SellerOrder order, {VoidCallback? onRefused}) =>
    openFormPage<void>(
      context,
      builder: (_) => SupplementalSheet(order: order, onRefused: onRefused),
    );

/// Qo'shimcha to'lov so'rash: tepada buyurtma kartasi, qoidalar, xizmat (paket) opsiyalaridan to'lanmaganlari
/// tanlanadi, yangi umumiy narx hisoblanadi, izoh bilan yuboriladi.
///
/// Web: `components/marketplace/SupplementalDialog.tsx`.
class SupplementalSheet extends ConsumerStatefulWidget {
  const SupplementalSheet({super.key, required this.order, this.onRefused});

  final SellerOrder order;
  final VoidCallback? onRefused;

  static const noteMax = 1000;

  /// Opsiyalar ro'yxatini qayta yuklashni talab qiladigan kodlar.
  static const reloadCodes = {
    'unknown_price_options',
    'duplicate_price_option',
    'negative_price_adjustment_forbidden',
    'additional_payment_must_increase_price',
  };

  @override
  ConsumerState<SupplementalSheet> createState() => _SupplementalSheetState();
}

class _SupplementalSheetState extends ConsumerState<SupplementalSheet> {
  final _note = TextEditingController();
  late Future<List<PriceOptionSection>> _sections = _load();
  final Set<String> _picked = {};
  PriceQuote? _quote;
  Object? _quoteError;
  bool _quoting = false;
  bool _busy = false;
  bool _done = false;
  bool _refused = false;
  String? _error;
  String? _noteError;
  Timer? _debounce;

  SellerOrderController get _ctl => ref.read(sellerOrderProvider(widget.order.id).notifier);

  Future<List<PriceOptionSection>> _load() => _ctl.priceOptions();

  @override
  void dispose() {
    _debounce?.cancel();
    _note.dispose();
    super.dispose();
  }

  void _toggle(String id) {
    setState(() {
      if (!_picked.remove(id)) _picked.add(id);
      _quote = null;
      _quoteError = null;
    });
    _debounce?.cancel();
    if (_picked.isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 250), _requote);
  }

  Future<void> _requote() async {
    final ids = [..._picked];
    setState(() => _quoting = true);
    try {
      final q = await _ctl.quote(ids);
      if (mounted && _sameIds(ids)) setState(() => _quote = q);
    } catch (e) {
      if (mounted && _sameIds(ids)) setState(() => _quoteError = e);
    } finally {
      if (mounted) setState(() => _quoting = false);
    }
  }

  bool _sameIds(List<String> ids) => ids.length == _picked.length && ids.every(_picked.contains);

  Future<void> _send() async {
    if (_busy || _done || _picked.isEmpty || _quoting) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _noteError = null;
    });
    try {
      await _ctl.requestSupplemental(optionIds: [..._picked], note: _note.text);
      if (!mounted) return;
      setState(() => _done = true);
    } catch (e) {
      if (!mounted) return;
      final noteError = fieldErrorsOf(e, Localizations.localeOf(context).languageCode)['note'];
      final msg = errorText(context, e, codes: workErrorCodes(l));
      setState(() {
        if (noteError != null) {
          _noteError = noteError;
        } else {
          _error = msg.isNotEmpty ? msg : l.sellerWorkSupError;
        }
      });
      if (e is ApiError && (e.isForbidden || e.errorCode == 'additional_payment_not_allowed')) {
        setState(() => _refused = true);
        widget.onRefused?.call();
      }
      if (e is ApiError && SupplementalSheet.reloadCodes.contains(e.errorCode)) {
        setState(() {
          _picked.clear();
          _quote = null;
          _sections = _load();
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final o = widget.order;
    final paid = {for (final x in o.selectedOptions) x.id};
    final paidNames = o.selectedOptions.map((x) => serverText(context, x.label)).where((x) => x.isNotEmpty).join(', ');
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4);
    final quote = _quote;
    return FormPage(
      title: l.sellerWorkSupTitle,
      head: sellerOrderHead(context, o, icon: AppIcons.duoWallet),
      busy: _busy,
      done: _done,
      onDone: () {
        showSnack(context, l.sellerWorkSupSent);
        Navigator.of(context).pop();
      },
      dirty: _picked.isNotEmpty || _note.text.trim().isNotEmpty,
      error: _error ?? '',
      confirmLabel: l.sellerWorkSupSubmit,
      onConfirm: _refused || _picked.isEmpty || _quoting ? null : _send,
      framed: false,
      children: [
        FormCard(
          gap: 8,
          children: [
            for (final rule in [l.sellerWorkSupRule24h, l.sellerWorkSupRulePause, l.sellerWorkSupRuleIncrease])
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(AppIcons.check, size: 16, color: cs.primary),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(rule, style: muted)),
                ],
              ),
            if (paidNames.isNotEmpty) ...[
              const SizedBox(height: 4),
              StateBar(icon: AppIcons.shieldCheck, title: l.sellerWorkSupAlreadyPaid, text: paidNames),
            ],
          ],
        ),
        FormCard(
          title: l.sellerWorkSupPickTitle,
          gap: 0,
          children: [
            FutureBuilder<List<PriceOptionSection>>(
              future: _sections,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(minHeight: 4),
                  );
                }
                if (snap.hasError) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.sellerWorkSupOptionsFailed, style: theme.textTheme.bodySmall?.copyWith(color: cs.error)),
                      TextButton(
                        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                        onPressed: () => setState(() => _sections = _load()),
                        child: Text(l.commonRetry),
                      ),
                    ],
                  );
                }
                final sections = [
                  for (final s in snap.data ?? const <PriceOptionSection>[])
                    (s, s.options.where((o) => !paid.contains(o.id)).toList()),
                ].where((x) => x.$2.isNotEmpty).toList();
                if (sections.isEmpty) return Text(l.sellerWorkSupNoOptions, style: muted);
                // Bitta bo'lim bo'lsa — uning sarlavhasi yo'q (ikki sarlavha ketma-ket turmasin).
                final titled = sections.length > 1;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (section, options) in sections) ...[
                      if (titled && section.title.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 2),
                          child: Text(
                            serverText(context, section.title),
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      for (final opt in options)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: AnimatedContainer(
                            duration: motionDurationOf(context, const Duration(milliseconds: 200)),
                            decoration: BoxDecoration(
                              color: _picked.contains(opt.id)
                                  ? cs.primary.withValues(alpha: dark ? 0.16 : 0.07)
                                  : (dark ? cs.surfaceContainerHigh : cs.surfaceContainerLow),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _picked.contains(opt.id) ? cs.primary.withValues(alpha: 0.6) : cs.outlineVariant,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                              child: TickCheckbox(
                                value: _picked.contains(opt.id),
                                onChanged: _busy || _done ? null : (_) => _toggle(opt.id),
                                label: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      serverText(context, opt.label),
                                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                    if (opt.description.isNotEmpty)
                                      Text(serverText(context, opt.description), style: muted),
                                    // Narxi tanlashdan oldin ham ko'rinadi (mijozdagi opsiya qatoridagidek).
                                    if (opt.value > 0)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: Text(
                                          opt.adjustmentType == 'percent'
                                              ? '+${opt.value} %'
                                              : '+${formatSom(opt.value, lang)}',
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            // Qorong'i temada ochroq ko'k (kontrast ≥ 4.5:1).
                                            color: dark
                                                ? Color.lerp(cs.primary, cs.onPrimaryContainer, 0.35)
                                                : cs.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                );
              },
            ),
            MotionSize(
              duration: const Duration(milliseconds: 220),
              child: _picked.isEmpty
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: dark ? cs.surfaceContainerHigh : cs.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SellerFactRow(label: l.sellerWorkSupPaidTotal, value: formatSom(o.price, lang)),
                              if (quote != null)
                                for (final line in quote.breakdown.where((x) => _picked.contains(x.id)))
                                  SellerFactRow(
                                    label: '+ ${serverText(context, line.label)}',
                                    value: formatSom(line.amount, lang),
                                  ),
                              const Divider(height: 14),
                              SellerFactRow(
                                label: l.sellerWorkSupNewTotal,
                                value: _quoting ? '…' : (quote != null ? formatSom(quote.totalPrice, lang) : '—'),
                                emphasize: true,
                              ),
                              if (_quoteError != null)
                                Text(
                                  l.sellerWorkSupQuoteFailed,
                                  style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
        FormCard(
          children: [
            FormInput(
              controller: _note,
              enabled: !_busy && !_done,
              minLines: 3,
              maxLines: 6,
              maxLength: SupplementalSheet.noteMax,
              textCapitalization: TextCapitalization.sentences,
              label: l.sellerWorkSupNoteLabel,
              hint: l.sellerWorkSupNotePh,
              error: _noteError,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ],
    );
  }
}

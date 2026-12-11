import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/money.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_page.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import 'package:tezkor_himoya_app/features/seller/data/work/models/order_negotiation.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/negotiation_inbox.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/negotiation_rules.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/order_negotiation_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/seller_order_controller.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/service_runtime_controller.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/seller_fact_row.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/work_error_codes.dart';
import 'package:tezkor_himoya_app/features/seller/ui/widgets/work/work_labels.dart';

/// "Narx bo'yicha kelishuv" kapsulasining ichi (sotuvchi): joriy narx, mijoz
/// taklifi (summa, izoh, javob muddati) va (bo'lsa) advokatning javobi;
/// navbat advokatda bo'lsa — "Qabul qilish", "O'z narximni aytish"
/// (pastki oynada: narx ≤ eng yuqori narx va izoh) va "Rad etish". Amallar
/// server bergan ro'yxatdan yoki navbatdan (qoidalar o'zgarmagan):
/// `PATCH /marketplace/negotiations/{id}`. 403 — amallar yashiriladi va
/// sababi yoziladi; "allaqachon hal qilingan" — buyurtma qayta o'qiladi.
///
/// Eng yuqori narx — kelishuvdagisi, bo'lmasa xizmat sozlamasidan
/// (`runtime-configuration` → `pricing.maximum_price`).
///
/// 2026-11-21 (MOBILE §9): advokat narxi ruxsat etilgan oraliqdan tashqarida
/// bo'lsa — `422 counter_price_invalid` va `minimum_price` / `maximum_price`
/// ([negotiationRangeOf]): maydon ostida "Narx … dan … gacha bo'lishi
/// kerak", oraliq eslab qolinadi va keyingi urinish yuborilishidan oldin
/// tekshiriladi ([counterProblem]).
///
/// [SellerNegotiationPanel.noted] — buyurtma hali yuklanmagan (to'lovdan
/// oldin `GET` topmaydi): hodisadan eslab qolingan taklif ([notedNegotiationProvider]),
/// joriy narx — hodisadagi `current_price`.
///
/// Web: `components/marketplace/order/NegotiationPanel.tsx` (sotuvchi qismi),
/// `OrderDetailPage.tsx` (`placeholder`).
class SellerNegotiationPanel extends ConsumerStatefulWidget {
  const SellerNegotiationPanel({super.key, required SellerOrder this.order}) : orderId = '', noted = false;

  /// Yuklanmagan buyurtmaning eslab qolingan taklifi (javob ham shu yerda).
  const SellerNegotiationPanel.noted({super.key, required this.orderId}) : order = null, noted = true;

  final SellerOrder? order;
  final String orderId;
  final bool noted;

  String get id => order?.id ?? orderId;

  /// Kapsula ostidagi qisqa qiymat: kelishuv holati.
  static String summary(AppLocalizations l, OrderNegotiation? n) {
    if (n == null) return '';
    return WorkLabels.negotiationState(l, negotiationStateOf(n, now: DateTime.now().toUtc()));
  }

  @override
  ConsumerState<SellerNegotiationPanel> createState() => _SellerNegotiationPanelState();
}

class _SellerNegotiationPanelState extends ConsumerState<SellerNegotiationPanel> {
  String _busy = '';
  bool _refused = false;
  String _error = '';

  String _money(num v) => v > 0 ? formatSom(v, Localizations.localeOf(context).languageCode) : '—';

  /// Javob yuborish — buyurtmaning yoki eslab qolingan taklifning o'z yo'li.
  Future<void> _send(String action, {num? amount, String note = ''}) => widget.noted
      ? ref.read(notedNegotiationProvider(widget.id).notifier).respond(action, amount: amount, note: note)
      : ref.read(orderNegotiationProvider(widget.id).notifier).respond(action, amount: amount, note: note);

  /// "Allaqachon hal qilingan" — ma'lumot qayta o'qiladi.
  void _stale() {
    if (widget.noted) {
      unawaited(ref.read(notedNegotiationProvider(widget.id).notifier).refresh());
    } else {
      unawaited(ref.read(sellerOrderProvider(widget.id).notifier).refresh().catchError((_) {}));
    }
  }

  /// Eng yuqori narx (kelishuvdagisi yoki xizmat sozlamasidagi).
  num? _cap(OrderNegotiation n) {
    final runtime = widget.noted ? null : ref.read(orderRuntimeProvider(widget.id)).value;
    return negotiationCap(n, runtimeMax: runtime?.maximumPrice ?? 0);
  }

  Future<void> _respond(String action, OrderNegotiation n) async {
    if (_busy.isNotEmpty) return;
    setState(() {
      _busy = action;
      _error = '';
    });
    try {
      await _send(action);
    } catch (e) {
      if (mounted) setState(() => _error = negotiationErrorText(context, ref, e, n, cap: _cap(n), onStale: _stale));
      if (e is ApiError && e.isForbidden && mounted) setState(() => _refused = true);
    } finally {
      if (mounted) setState(() => _busy = '');
    }
  }

  Future<void> _counter(OrderNegotiation n) async {
    final refused = await openFormPage<bool>(
      context,
      builder: (_) => _CounterSheet(negotiation: n, cap: _cap(n), send: _send, onStale: _stale),
    );
    if (refused == true && mounted) setState(() => _refused = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final n =
        (widget.noted ? ref.watch(notedNegotiationProvider(widget.id)) : ref.watch(orderNegotiationProvider(widget.id)))
            .value;
    if (n == null) return const SizedBox.shrink();
    // Xizmat sozlamasi (eng yuqori narx zaxirasi) oldindan yuklanib tursin.
    if (!widget.noted) ref.watch(orderRuntimeProvider(widget.id));
    final price = widget.order?.price ?? n.orderPrice;
    final st = negotiationStateOf(n, now: DateTime.now().toUtc());
    final viewer = ref.watch(sessionProvider.select((s) => s.user?.id ?? ''));
    final gate = sellerNegotiationGate(n, viewerId: viewer);
    final may = !_refused && gate.any && st == NegotiationState.proposed;
    // Kimdan javob kutilayotgani — ish kartasining holat qatorida (bir marta).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SellerFactRow(label: l.sellerWorkNegCurrentPrice, value: _money(price)),
        const SizedBox(height: 6),
        _Offer(
          label: l.sellerWorkNegClientOffer,
          amount: _money(n.amount),
          note: n.note,
          state: n.counterAmount > 0 ? '' : WorkLabels.negotiationState(l, st),
          expires: st == NegotiationState.proposed && n.expiresAt != null
              ? l.sellerWorkNegExpiresAt(formatDateTime(n.expiresAt))
              : '',
        ),
        if (n.counterAmount > 0) ...[
          const SizedBox(height: 8),
          _Offer(
            label: l.sellerWorkNegCounterOffer,
            amount: _money(n.counterAmount),
            note: n.responseNote,
            state: WorkLabels.negotiationState(l, st),
            mine: true,
          ),
        ],
        if (_error.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(_error, style: theme.textTheme.bodySmall?.copyWith(color: cs.error)),
        ],
        if (may) ...[
          if (gate.accept) ...[
            const SizedBox(height: 14),
            WideButton(
              label: l.sellerWorkNegAccept,
              icon: AppIcons.check,
              busy: _busy == 'accept',
              onPressed: _busy.isEmpty ? () => _respond('accept', n) : null,
            ),
          ],
          if (gate.counter) ...[
            const SizedBox(height: 10),
            WideButton(
              label: l.sellerWorkNegCounter,
              icon: AppIcons.edit,
              kind: WideButtonKind.tonal,
              onPressed: _busy.isEmpty ? () => _counter(n) : null,
            ),
          ],
          if (gate.reject) ...[
            const SizedBox(height: 10),
            WideButton(
              label: l.sellerWorkNegReject,
              kind: WideButtonKind.secondary,
              busy: _busy == 'reject',
              onPressed: _busy.isEmpty ? () => _respond('reject', n) : null,
            ),
          ],
        ],
      ],
    );
  }
}

/// Kelishuv javobi xatosi matni (ma'lum kodlar — o'z matni; "allaqachon hal
/// qilingan" — [onStale] bilan ma'lumot qayta o'qiladi, berilmasa buyurtma
/// [orderId]). 403 — server sababi. [cap] — eng yuqori narx (berilmasa —
/// kelishuvdagisi). Oraliq xatolari (`range`, `belowMin`) — xatodagi
/// `minimum_price` / `maximum_price` bilan ([negotiationRangeOf]).
String negotiationErrorText(
  BuildContext context,
  WidgetRef ref,
  Object e,
  OrderNegotiation n, {
  String orderId = '',
  num? cap,
  VoidCallback? onStale,
}) {
  final l = AppLocalizations.of(context);
  if (e is ApiError && e.isForbidden) return workRefusalText(context, e, l.sellerWorkNegErrRespond);
  final key = e is ApiError ? negotiationErrorKey(e.errorCode) : null;
  if (key == null) {
    final text = errorText(context, e);
    return text.isNotEmpty ? text : l.sellerWorkNegErrRespond;
  }
  cap ??= negotiationCap(n);
  if (key == 'alreadyResolved') {
    if (onStale != null) {
      onStale();
    } else if (orderId.isNotEmpty) {
      ref.read(sellerOrderProvider(orderId).notifier).refresh().catchError((_) {});
    }
  }
  final lang = Localizations.localeOf(context).languageCode;
  final range = negotiationRangeOf(e);
  return switch (key) {
    'range' => negotiationRangeText(l, lang, min: range?.min, max: range?.max ?? cap),
    'belowMin' => negotiationRangeText(l, lang, min: range?.min),
    'aboveMax' => cap != null ? l.sellerWorkNegErrAboveMax(formatSom(cap, lang)) : l.sellerWorkNegErrAboveMaxNoValue,
    'expired' => l.sellerWorkNegErrExpired,
    'notAvailable' => l.sellerWorkNegErrNotAvailable,
    'alreadyOpen' => l.sellerWorkNegErrAlreadyOpen,
    'alreadyResolved' => l.sellerWorkNegErrAlreadyResolved,
    _ => l.sellerWorkNegErrRespond,
  };
}

/// Narx oralig'i matni: ikkala chegara — "Narx … dan … gacha bo'lishi kerak";
/// faqat eng pasti — "… dan kam bo'lmasligi kerak"; faqat eng yuqorisi —
/// "… dan oshmasligi kerak"; hech biri — umumiy "ruxsat etilgan oraliqda".
String negotiationRangeText(AppLocalizations l, String lang, {num? min, num? max}) {
  final lo = min != null && min > 0 ? min : null;
  final hi = max != null && max > 0 ? max : null;
  if (lo != null && hi != null) return l.sellerWorkNegErrRange(formatSom(lo, lang), formatSom(hi, lang));
  if (lo != null) return l.sellerWorkNegErrBelowMin(formatSom(lo, lang));
  if (hi != null) return l.sellerWorkNegErrAboveMax(formatSom(hi, lang));
  return l.sellerWorkNegErrRangeNoValue;
}

/// Taklif bloki: kimdan, summa (katta), izoh, holat va javob muddati.
/// Advokatning o'z javobi ([mine]) — och ko'k fonda.
class _Offer extends StatelessWidget {
  const _Offer({
    required this.label,
    required this.amount,
    required this.note,
    required this.state,
    this.expires = '',
    this.mine = false,
  });

  final String label;
  final String amount;
  final String note;
  final String state;
  final String expires;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final muted = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: mine
            ? cs.primary.withValues(alpha: dark ? 0.14 : 0.06)
            : (dark ? cs.surfaceContainerHigh : cs.surfaceContainerLow),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelLarge?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text(amount, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            if (note.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(note, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
            ],
            if (state.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(state, style: muted?.copyWith(fontWeight: FontWeight.w600)),
            ],
            if (expires.isNotEmpty) ...[const SizedBox(height: 2), Text(expires, style: muted)],
          ],
        ),
      ),
    );
  }
}

/// "O'z narximni aytish" sahifasi (2026-12-02 dan pastki oyna emas — to'liq sahifa, [openFormPage]): narx (≤ eng
/// yuqori narx) va izoh; xatolar sahifada. 403 bo'lsa sahifa `true` bilan yopiladi (amallar yashiriladi).
/// Backend oraliq aytsa (`counter_price_invalid`) — u eslab qolinadi:
/// yo'riqnoma oraliqni ko'rsatadi va keyingi narx yuborilishidan oldin
/// tekshiriladi.
class _CounterSheet extends ConsumerStatefulWidget {
  const _CounterSheet({required this.negotiation, required this.cap, required this.send, required this.onStale});

  final OrderNegotiation negotiation;

  /// Eng yuqori narx (null — noma'lum).
  final num? cap;
  final Future<void> Function(String action, {num? amount, String note}) send;
  final VoidCallback onStale;

  @override
  ConsumerState<_CounterSheet> createState() => _CounterSheetState();
}

class _CounterSheetState extends ConsumerState<_CounterSheet> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  bool _busy = false;
  bool _done = false;
  String? _amountError;
  String? _noteError;
  String _error = '';

  /// Backend aytgan oraliq (`counter_price_invalid` → `minimum_price` /
  /// `maximum_price`); null — aytilmagan.
  num? _min;
  num? _max;

  /// Eng yuqori narx: backend aytgani, bo'lmasa kelishuv yoki xizmat sozlamasi.
  num? get _cap => _max ?? widget.cap;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || _done) return;
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final n = widget.negotiation;
    final amount = num.tryParse(_amount.text.replaceAll(RegExp(r'\s'), ''));
    final cap = _cap;
    final problem = counterProblem(amount, cap, minPrice: _min);
    if (problem != null) {
      setState(
        () => _amountError = switch (problem) {
          'positive' => l.sellerWorkNegErrPositive,
          // Oraliq ma'lum bo'lsa — butun oraliq (qaysi tomonga xato bo'lsa ham).
          'aboveMax' ||
          'belowMin' when _min != null && cap != null => negotiationRangeText(l, lang, min: _min, max: cap),
          'aboveMax' => l.sellerWorkNegErrAboveMax(formatSom(cap ?? 0, lang)),
          'belowMin' => negotiationRangeText(l, lang, min: _min),
          _ => l.sellerWorkNegErrRequired,
        },
      );
      return;
    }
    setState(() {
      _busy = true;
      _amountError = null;
      _noteError = null;
      _error = '';
    });
    try {
      await widget.send('counter', amount: amount, note: _note.text);
      if (mounted) {
        setState(() {
          _busy = false;
          _done = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      if (e is ApiError && e.isForbidden) {
        Navigator.of(context).pop(true);
        return;
      }
      final fields = fieldErrorsOf(e, lang);
      final key = e is ApiError ? negotiationErrorKey(e.errorCode) : null;
      // Backend aytgan oraliq eslab qolinadi (keyingi urinish oldindan tekshiriladi).
      final range = key == 'range' || key == 'belowMin' ? negotiationRangeOf(e) : null;
      setState(() {
        _busy = false;
        if (range != null) {
          _min = range.min ?? _min;
          _max = range.max ?? _max;
        }
        if (fields['amount'] != null || fields['note'] != null) {
          _amountError = fields['amount'];
          _noteError = fields['note'];
        } else if (key == 'range' || key == 'belowMin') {
          _amountError = negotiationRangeText(l, lang, min: _min, max: key == 'range' ? _cap : null);
        } else if (key == 'aboveMax') {
          _amountError = negotiationErrorText(context, ref, e, n, cap: cap, onStale: widget.onStale);
        } else {
          _error = negotiationErrorText(context, ref, e, n, cap: cap, onStale: widget.onStale);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cap = _cap;
    final min = _min;
    final lang = Localizations.localeOf(context).languageCode;
    final locked = _busy || _done;
    return FormPage(
      title: l.sellerWorkNegCounter,
      icon: AppIcons.duoTag,
      lead: min != null && cap != null
          ? l.sellerWorkNegCounterHintRange(formatSom(min, lang), formatSom(cap, lang))
          : (cap != null ? l.sellerWorkNegCounterHint(formatSom(cap, lang)) : l.sellerWorkNegCounterHintNoMax),
      busy: _busy,
      done: _done,
      onDone: () => Navigator.of(context).pop(false),
      dirty: _amount.text.trim().isNotEmpty || _note.text.trim().isNotEmpty,
      error: _error,
      confirmLabel: l.sellerWorkNegSendCounter,
      onConfirm: _send,
      children: [
        FormInput(
          controller: _amount,
          enabled: !locked,
          required: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          label: l.sellerWorkNegCounterLabel,
          error: _amountError,
          onChanged: (_) => setState(() => _amountError = null),
        ),
        FormInput(
          controller: _note,
          enabled: !locked,
          minLines: 3,
          maxLines: 6,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          label: l.sellerOrdersNote,
          hint: l.sellerWorkNegResponseNotePh,
          helper: l.sellerOrdersOptional,
          error: _noteError,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

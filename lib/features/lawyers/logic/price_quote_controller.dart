import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';

import 'package:tezkor_himoya_app/features/lawyers/data/lawyers_repository.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/price_options_form.dart';
import 'package:tezkor_himoya_app/features/lawyers/data/models/price_quote.dart';

/// Opsiyalar eskirgan bo'lsa (ro'yxat qayta yuklanadi).
const priceOptionErrors = {'unknown_price_options', 'duplicate_price_option', 'negative_price_adjustment_forbidden'};

/// Xizmatning qo'shimcha opsiyalari (`GET .../price-options`). null — opsiyalar yo'q (404).
final priceOptionsProvider = FutureProvider.autoDispose.family<PriceOptionsForm?, String>(
  (ref, serviceId) => ref.read(lawyersRepositoryProvider).priceOptions(serviceId),
);

/// Narx hisobi holati.
class QuoteState {
  const QuoteState({
    this.picked = const [],
    this.quote,
    this.quoteIds = const [],
    this.pending = true,
    this.error,
  });

  /// Tanlangan opsiyalar.
  final List<String> picked;

  /// Oxirgi muvaffaqiyatli hisob.
  final PriceQuote? quote;

  /// [quote] qaysi opsiyalar uchun so'ralgan (xaridda shular yuboriladi).
  final List<String> quoteIds;

  /// Hisob kutilmoqda (birinchi hisob kelguncha yuborish yopiq).
  final bool pending;
  final Object? error;

  /// Opsiya tanlangan va hisob xato — yuborish yopiq.
  bool get failed => error != null && picked.isNotEmpty;

  QuoteState copyWith({List<String>? picked, bool? pending, Object? error, bool clearError = false}) => QuoteState(
        picked: picked ?? this.picked,
        quote: quote,
        quoteIds: quoteIds,
        pending: pending ?? this.pending,
        error: clearError ? null : (error ?? this.error),
      );
}

/// Narx hisobi argumenti.
typedef QuoteKey = ({String serviceId, String lawyerUserId});

/// `POST /marketplace/services/{serviceId}/quote {selected_option_ids, lawyer_user_id}`:
/// ochilganda bo'sh tanlov bilan, keyin har tanlovdan 250 ms o'tib.
/// Web: `PriceOptions.tsx` → `usePriceOptions`.
final priceQuoteProvider =
    NotifierProvider.autoDispose.family<PriceQuoteController, QuoteState, QuoteKey>(PriceQuoteController.new);

class PriceQuoteController extends Notifier<QuoteState> {
  PriceQuoteController(this.key);

  final QuoteKey key;
  Timer? _debounce;
  int _seq = 0;

  @override
  QuoteState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(() => _request(const []));
    return const QuoteState();
  }

  void toggle(String optionId) {
    final picked = state.picked.contains(optionId)
        ? state.picked.where((x) => x != optionId).toList()
        : [...state.picked, optionId];
    state = state.copyWith(picked: picked, pending: true);
    _schedule(picked);
  }

  /// Opsiyalar qayta yuklangach mavjud bo'lmaganlari olib tashlanadi.
  void prune(Set<String> known) {
    if (state.picked.every(known.contains)) return;
    final picked = state.picked.where(known.contains).toList();
    state = state.copyWith(picked: picked, pending: true);
    _schedule(picked);
  }

  void retry() {
    state = state.copyWith(pending: true, clearError: true);
    _schedule(state.picked);
  }

  void _schedule(List<String> ids) {
    _debounce?.cancel();
    // Yo'ldagi eski so'rov javobi endi qabul qilinmaydi.
    _seq++;
    if (ids.isEmpty) {
      unawaited(_request(ids));
    } else {
      _debounce = Timer(const Duration(milliseconds: 250), () => _request(ids));
    }
  }

  Future<void> _request(List<String> ids) async {
    final my = ++_seq;
    try {
      final q = await ref
          .read(lawyersRepositoryProvider)
          .quote(key.serviceId, optionIds: ids, lawyerUserId: key.lawyerUserId);
      if (!ref.mounted || my != _seq) return;
      state = QuoteState(picked: state.picked, quote: q, quoteIds: ids, pending: false);
    } catch (e) {
      if (!ref.mounted || my != _seq) return;
      state = state.copyWith(pending: false, error: e);
      if (e is ApiError && priceOptionErrors.contains(e.errorCode)) ref.invalidate(priceOptionsProvider(key.serviceId));
    }
  }
}
